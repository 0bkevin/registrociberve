#!/usr/bin/env python3
"""Publish the taxonomy release to Appwrite, one explicit step at a time.

  upload    store the snapshot under a new private file id
  archive   create the versioned private table and insert every canonical row
  verify    read the table and the snapshot back and compare them with the staged files
  deploy    build an inactive deployment, then point the Site variables back to the live release
  status    show the build state of a deployment
  activate  point the variables to this release and activate a deployment that is ready

Run release/stage.ts first. Nothing is overwritten: the live table, snapshot and
deployment stay available for rollback. The variables are only read while building.
"""
from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[3]
WORK = ROOT / '.tmp/release'
RUNTIME = ROOT / '.tmp/runtime-taxonomy-20261222.tar.gz'
STAGED = json.loads((Path(__file__).parent / 'staged.json').read_text())
CLI = os.environ.get('APPWRITE_CLI', str(Path.home() / '.bun/install/cache/appwrite-cli-darwin-arm64@28.10.2@@@1/bin/appwrite'))
DB = ['--database-id', 'registrociberve']
SITE = ['--site-id', 'registrociberve']
BUCKET = ['--bucket-id', 'database-backups']
TABLE, FILE, LIVE = STAGED['table'], STAGED['runtime'], STAGED['replaces']
VARIABLES = {
	'appwrite-archive-table-id': ('APPWRITE_ARCHIVE_TABLE_ID', LIVE['table'], TABLE),
	'appwrite-snapshot-file-id': ('APPWRITE_SNAPSHOT_FILE_ID', LIVE['runtime'], FILE),
}
PACKAGED = [
	'src', 'static', 'scripts', 'docs/incident-registry-counts.json', 'package.json', 'bun.lock',
	'svelte.config.js', 'vite.config.ts', 'tsconfig.json', 'components.json', 'README.md',
]
WORKERS = 6


def cli(*args: str, parse: bool = True):
	env = {k: v for k, v in os.environ.items() if not k.startswith('APPWRITE_')}
	command = [CLI, '--config-file', str(ROOT / 'appwrite.config.json'), *args, '--json']
	done = subprocess.run(command, cwd=ROOT, env=env, capture_output=True, text=True, timeout=170)
	if done.returncode:
		raise RuntimeError(f'{args[0]} {args[1]} failed: {(done.stderr or done.stdout).strip()[:600]}')
	return json.loads(done.stdout) if parse and done.stdout.strip() else None


def assert_live_unchanged() -> None:
	live = cli('sites', 'get', *SITE)['deploymentId']
	assert live == LIVE['deployment'], f'Production moved to {live}: rebase the release first'


def canonical() -> dict[str, dict]:
	raw = (WORK / 'canonical-rows.json').read_bytes()
	assert hashlib.sha256(raw).hexdigest() == STAGED['canonicalSha256'], 'Canonical file changed since staging'
	rows = {}
	for r in json.loads(raw)['rows']:
		identity = f"{r['source_table']}:{r['source_key']}"
		rows[hashlib.sha256(identity.encode()).hexdigest()[:36]] = {
			'source_table': r['source_table'],
			'source_key': r['source_key'],
			'payload': json.dumps(r['payload'], ensure_ascii=False, sort_keys=True, separators=(',', ':')),
		}
	assert len(rows) == STAGED['rows'], 'Row ids are not unique'
	assert max(len(r['payload']) for r in rows.values()) <= 65535, 'A payload does not fit its column'
	assert max(len(r['source_key']) for r in rows.values()) <= 256, 'A key does not fit its column'
	return rows


def batches(rows: dict[str, dict]):
	batch, size = [], 0
	for row_id, row in rows.items():
		item = {'$id': row_id, **row}
		length = len(json.dumps(item, ensure_ascii=False).encode())
		if batch and (len(batch) == 100 or size + length > 600_000):
			yield batch
			batch, size = [], 0
		batch.append(item)
		size += length
	yield batch


def upload() -> None:
	assert hashlib.sha256(RUNTIME.read_bytes()).hexdigest() == STAGED['runtimeSha256'], 'Snapshot changed since staging'
	created = cli('storage', 'create-file', *BUCKET, '--file-id', FILE, '--file', str(RUNTIME))
	assert not created.get('$permissions'), 'The snapshot is not private'
	print('uploaded', created['$id'], created['sizeOriginal'])


def wait_available(kind: str, expected: int) -> None:
	for _ in range(20):
		items = cli('tables-db', 'get-table', *DB, '--table-id', TABLE).get(kind, [])
		if len(items) == expected and all(i['status'] == 'available' for i in items):
			return
		time.sleep(1)
	raise RuntimeError(f'{kind} did not become available')


def remote_rows(expected: int) -> dict[str, dict]:
	def page(offset: int) -> list[dict]:
		query = [json.dumps(q) for q in (
			{'method': 'orderAsc', 'attribute': '$id'},
			{'method': 'limit', 'values': [500]},
			{'method': 'offset', 'values': [offset]},
		)]
		return cli('tables-db', 'list-rows', *DB, '--table-id', TABLE, *[a for q in query for a in ('--queries', q)]).get('rows', [])

	with ThreadPoolExecutor(WORKERS) as pool:
		remote = [r for rows in pool.map(page, range(0, expected + 500, 500)) for r in rows]
	actual = {r['$id']: {k: r[k] for k in ('source_table', 'source_key', 'payload')} for r in remote}
	assert len(actual) == len(remote), 'The archive listing repeated a row'
	return actual


def archive() -> None:
	rows = canonical()
	if TABLE not in {t['$id'] for t in cli('tables-db', 'list-tables', *DB, '--queries', '{"method":"limit","values":[100]}')['tables']}:
		cli('tables-db', 'create-table', *DB, '--table-id', TABLE, '--name', TABLE)
		for key, size in (('source_table', 64), ('source_key', 256), ('payload', 65535)):
			cli('tables-db', 'create-string-column', *DB, '--table-id', TABLE, '--key', key, '--size', str(size), '--required', 'true')
		wait_available('columns', 3)
		for key in ('source_table', 'source_key'):
			cli('tables-db', 'create-index', *DB, '--table-id', TABLE, '--key', f'{key}_idx', '--type', 'key', '--columns', key)
	wait_available('columns', 3)
	wait_available('indexes', 2)
	# Resumable: rows that are already there are compared later by `verify`, never overwritten.
	present = remote_rows(len(rows))
	missing = {row_id: row for row_id, row in rows.items() if row_id not in present}
	if not missing:
		print('nothing to insert')
		return

	def send(batch: list[dict]) -> int:
		cli('tables-db', 'create-rows', *DB, '--table-id', TABLE, *[a for row in batch for a in ('--rows', json.dumps(row, ensure_ascii=False))], parse=False)
		return len(batch)

	with ThreadPoolExecutor(WORKERS) as pool:
		print('rows inserted:', sum(pool.map(send, batches(missing))))


def verify() -> None:
	expected = canonical()
	table = cli('tables-db', 'get-table', *DB, '--table-id', TABLE)
	assert not table.get('$permissions') and not table.get('rowSecurity'), 'Archive table is not private'
	actual = remote_rows(len(expected))
	assert actual == expected, f'Archive differs: {len(actual)} of {len(expected)} rows'
	with tempfile.TemporaryDirectory() as folder:
		target = Path(folder) / 'snapshot.tar.gz'
		cli('storage', 'get-file-download', *BUCKET, '--file-id', FILE, '--destination', str(target), parse=False)
		digest = hashlib.sha256(target.read_bytes()).hexdigest()
	assert digest == STAGED['runtimeSha256'], 'Downloaded snapshot differs from the staged file'
	print(f'verified {len(actual)} rows and snapshot {digest}')


def set_variables(target: int) -> None:
	for variable_id, values in VARIABLES.items():
		cli('sites', 'update-variable', *SITE, '--variable-id', variable_id, '--key', values[0], '--value', values[target])


def assert_variables(target: int) -> None:
	for variable_id, values in VARIABLES.items():
		current = cli('sites', 'get-variable', *SITE, '--variable-id', variable_id)['value']
		assert current == values[target], f'{values[0]} is {current}, expected {values[target]}'


def build_state(deployment_id: str) -> tuple[str, str]:
	deployment = cli('sites', 'get-deployment', *SITE, '--deployment-id', deployment_id)
	return deployment['status'], deployment.get('buildLogs', '')


def deploy() -> None:
	assert_live_unchanged()
	assert_variables(1)
	dirty = subprocess.run(['git', 'status', '--porcelain'], cwd=ROOT, capture_output=True, text=True, check=True).stdout
	assert not dirty, 'Commit the changes first: the package is built from HEAD'
	commit = subprocess.run(['git', 'rev-parse', 'HEAD'], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()
	package = WORK / f'source-{commit[:7]}.tar.gz'
	# Tracked files only, so no secrets, local data or generated snapshot; the build downloads it from Storage.
	subprocess.run(['git', 'archive', '--format=tar.gz', '-o', str(package), 'HEAD', *PACKAGED], cwd=ROOT, check=True)
	set_variables(2)
	try:
		created = cli('sites', 'create-deployment', *SITE, '--code', str(package))
		assert not created.get('activate'), 'The deployment would activate itself'
		print(json.dumps({'deploymentId': created['$id'], 'commit': commit, 'sourceSha256': hashlib.sha256(package.read_bytes()).hexdigest(), 'sourceBytes': package.stat().st_size}), flush=True)
		status = created['status']
		for _ in range(100):
			if status in ('ready', 'failed', 'canceled'):
				break
			time.sleep(5)
			status, _logs = build_state(created['$id'])
		print('build:', status)
	finally:
		set_variables(1)
	assert_variables(1)
	assert_live_unchanged()


def status(deployment_id: str) -> None:
	state, logs = build_state(deployment_id)
	print(state)
	print(logs[-2500:])


def activate(deployment_id: str) -> None:
	assert_live_unchanged()
	state, logs = build_state(deployment_id)
	assert state == 'ready', f'Deployment is {state}'
	assert 'Edge distribution finished successfully' in logs, 'Edge distribution is not finished'
	set_variables(2)
	site = cli('sites', 'update-site-deployment', *SITE, '--deployment-id', deployment_id)
	assert site['deploymentId'] == deployment_id
	print('active deployment:', deployment_id)


if __name__ == '__main__':
	steps = {'upload': upload, 'archive': archive, 'verify': verify, 'deploy': deploy, 'status': status, 'activate': activate}
	if len(sys.argv) < 2 or sys.argv[1] not in steps:
		sys.exit(__doc__)
	steps[sys.argv[1]](*sys.argv[2:])
