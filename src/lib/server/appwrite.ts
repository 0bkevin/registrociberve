import { env } from '$env/dynamic/private';
import * as staticPrivateEnv from '$env/static/private';
import { Client, ID, TablesDB } from 'node-appwrite';

const staticEnv = staticPrivateEnv as Record<string, string | undefined>;
const databaseId = env.APPWRITE_DATABASE_ID?.trim() || 'registrociberve';

function configuration() {
	return {
		endpoint:
			env.APPWRITE_SITE_API_ENDPOINT?.trim() ||
			env.APPWRITE_ENDPOINT?.trim() ||
			staticEnv.APPWRITE_SITE_API_ENDPOINT?.trim() ||
			'https://nyc.cloud.appwrite.io/v1',
		projectId:
			env.APPWRITE_SITE_PROJECT_ID?.trim() ||
			env.APPWRITE_PROJECT_ID?.trim() ||
			staticEnv.APPWRITE_SITE_PROJECT_ID?.trim() ||
			'',
		apiKey:
			env.APPWRITE_API_KEY?.trim() || staticEnv.APPWRITE_SITE_API_KEY?.trim() || ''
	};
}

function tables() {
	const config = configuration();
	if (!config.projectId || !config.apiKey) {
		throw new Error('Appwrite project credentials are not configured for server writes.');
	}

	const client = new Client()
		.setEndpoint(config.endpoint)
		.setProject(config.projectId)
		.setKey(config.apiKey);

	return new TablesDB(client);
}

function compact<T extends Record<string, unknown>>(value: T) {
	return Object.fromEntries(Object.entries(value).filter(([, field]) => field !== undefined));
}

async function createPrivateRow(tableId: string, data: Record<string, unknown>) {
	return tables().createRow({
		databaseId,
		tableId,
		rowId: ID.unique(),
		data: compact(data),
		permissions: []
	});
}

export function saveIncidentSubmission(data: {
	title: string;
	description?: string;
	incidentDate?: string;
	targetName?: string;
	attackerName?: string;
	links: unknown[];
	contactEmail?: string;
}) {
	return createPrivateRow('incident_submissions', {
		title: data.title,
		description: data.description,
		incident_date: data.incidentDate,
		target_name: data.targetName,
		attacker_name: data.attackerName,
		links_json: JSON.stringify(data.links),
		contact_email: data.contactEmail,
		status: 'new'
	});
}

export function saveCorrectionReport(data: {
	recordType: 'incident' | 'attacker' | 'objective';
	recordId: string;
	recordTitle?: string;
	pageUrl?: string;
	issue: string;
	suggestedCorrection?: string;
	sourceUrl?: string;
	contactEmail?: string;
}) {
	return createPrivateRow('record_correction_reports', {
		record_type: data.recordType,
		record_id: data.recordId,
		record_title: data.recordTitle,
		page_url: data.pageUrl,
		issue: data.issue,
		suggested_correction: data.suggestedCorrection,
		source_url: data.sourceUrl,
		contact_email: data.contactEmail,
		status: 'new'
	});
}
