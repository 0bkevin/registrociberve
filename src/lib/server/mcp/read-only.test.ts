/// <reference types="bun" />

/**
 * Static guard for the MCP endpoint's read-only boundary: walks every project
 * module the endpoint can load at runtime (static, side-effect and dynamic
 * imports, parsed by Bun's TypeScript transpiler; type-only imports are
 * erased) and fails if it reaches code that writes to Appwrite (private
 * submissions and correction reports). Imports the walk cannot resolve fail
 * the test instead of being skipped.
 */
import { expect, test } from 'bun:test';
import { existsSync, readFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';

const root = resolve(import.meta.dir, '../../../..');
const entries = ['src/routes/mcp/+server.ts', 'src/lib/server/mcp/server.ts'];
const transpiler = new Bun.Transpiler({ loader: 'ts' });

/** SvelteKit virtual modules; they are resolved by the framework, not files. */
const isVirtual = (specifier: string) => /^\$(app|env)\//.test(specifier) || specifier === './$types';
const isProjectImport = (specifier: string) => specifier.startsWith('$lib') || specifier.startsWith('.');

function resolveProjectImport(from: string, specifier: string) {
	const base = specifier.startsWith('$lib')
		? join(root, 'src/lib', specifier.slice('$lib'.length))
		: resolve(dirname(from), specifier);
	for (const candidate of [base, `${base}.ts`, `${base}.js`, join(base, 'index.ts'), join(base, 'index.js')]) {
		if (/\.(ts|js)$/.test(candidate) && existsSync(candidate)) return candidate;
	}
	return null;
}

function moduleGraph() {
	const files = new Set<string>();
	const packages = new Set<string>();
	const problems: string[] = [];
	const queue = entries.map((entry) => join(root, entry));

	while (queue.length) {
		const file = queue.pop()!;
		if (files.has(file)) continue;
		files.add(file);
		const source = readFileSync(file, 'utf8');
		const relative = file.slice(root.length + 1);

		// Dynamic imports with a computed specifier cannot be analysed: refuse them.
		if (/\bimport\s*\(\s*[^'"\s)]/.test(source) || /\brequire\s*\(/.test(source)) {
			problems.push(`${relative}: non-literal dynamic import or require()`);
		}

		for (const { path: specifier } of transpiler.scanImports(source)) {
			if (isVirtual(specifier)) continue;
			if (!isProjectImport(specifier)) {
				packages.add(specifier);
				continue;
			}
			if (specifier.endsWith('snapshot.generated')) continue;
			const next = resolveProjectImport(file, specifier);
			if (next) queue.push(next);
			else problems.push(`${relative}: unresolved import "${specifier}"`);
		}
	}

	return { files: [...files].map((file) => file.slice(root.length + 1)), packages, problems };
}

test('the MCP endpoint cannot reach Appwrite write code', () => {
	const { files, packages, problems } = moduleGraph();

	expect(problems).toEqual([]);
	expect(files).toContain('src/lib/server/records/incident.ts');
	expect(files).not.toContain('src/lib/server/appwrite.ts');
	expect(files).not.toContain('src/lib/server/submission-protection.ts');
	expect(files.some((file) => file.startsWith('src/routes/api/reports/'))).toBe(false);
	expect([...packages].some((name) => name.startsWith('node-appwrite'))).toBe(false);
});

test('the import scan sees side-effect and dynamic imports', () => {
	const found = transpiler
		.scanImports(`import '$lib/server/appwrite'; const f = () => import('$lib/server/appwrite'); f;`)
		.map((item) => item.kind);
	expect(found).toEqual(['import-statement', 'dynamic-import']);
});

test('MCP tools are read-only and expose no raw SQL', () => {
	const server = readFileSync(join(root, 'src/lib/server/mcp/server.ts'), 'utf8');
	const tools = [...server.matchAll(/registerTool\(\s*'([a-z_]+)'/g)].map((match) => match[1]);
	const annotated = server.match(/\.\.\.READ_ONLY \}/g) ?? [];

	expect(tools.length).toBeGreaterThan(0);
	expect(annotated.length).toBe(tools.length);
	expect(tools.some((name) => /sql|query_db|execute|write|create|update|delete/.test(name))).toBe(false);
	expect(server).not.toMatch(/sql\.raw|\.execute\(|\.insert\(/);
	expect(server).toContain('withStoredTranslationsOnly(body)');
});
