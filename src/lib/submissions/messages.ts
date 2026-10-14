import type { Lang } from '$lib/ui';

const es = {
	invalidField: 'Revisa este campo.',
	invalidForm: 'Revisa los campos del formulario.',
	tooShort: (label: string) => `${label}: el texto es demasiado corto.`,
	tooLong: (label: string) => `${label}: el texto es demasiado largo.`,
	fieldTooLong: 'El texto de este campo es demasiado largo.',
	validUrl: 'Introduce una URL válida.',
	urlTooLong: 'La URL es demasiado larga.',
	httpUrl: 'Introduce una URL que empiece por http:// o https://.',
	validEmail: 'Introduce un correo electrónico válido.',
	emailTooLong: 'El correo electrónico es demasiado largo.',
	dateFormat: 'Usa el formato AAAA-MM-DD.',
	recordId: 'Identificador del registro',
	issue: 'Qué debemos revisar',
	incidentTitle: 'Título del incidente',
	minLinks: 'Añade al menos un enlace a una fuente.',
	maxLinks: 'Añade un máximo de 10 enlaces.',
	checkFields: 'Revisa los campos resaltados.',
	saveIncidentFailed: 'No se pudo guardar el reporte del incidente. Inténtalo más tarde.',
	saveCorrectionFailed: 'No se pudo guardar el reporte. Inténtalo más tarde.',
	verificationFailed: 'No se pudo verificar este envío.',
	verificationUnavailable: 'La verificación de envíos no está disponible.',
	completeVerification: 'Completa la verificación e inténtalo de nuevo.',
	tooManyRequests: 'Demasiadas solicitudes. Inténtalo más tarde.',
	invalidOrigin: 'El origen de la solicitud no es válido.',
	expectedJson: 'La solicitud debe usar el formato application/json.',
	payloadTooLarge: 'El contenido de la solicitud es demasiado grande.',
	invalidJson: 'El contenido JSON no es válido.'
};

const en: typeof es = {
	invalidField: 'Check this field.',
	invalidForm: 'Check the form fields.',
	tooShort: (label) => `${label} is too short.`,
	tooLong: (label) => `${label} is too long.`,
	fieldTooLong: 'This field is too long.',
	validUrl: 'Enter a valid URL.',
	urlTooLong: 'URL is too long.',
	httpUrl: 'Enter an http(s) URL.',
	validEmail: 'Enter a valid email address.',
	emailTooLong: 'Email is too long.',
	dateFormat: 'Use YYYY-MM-DD.',
	recordId: 'Record id',
	issue: 'What is wrong',
	incidentTitle: 'Incident title',
	minLinks: 'Add at least one source link.',
	maxLinks: 'Add no more than 10 links.',
	checkFields: 'Check the highlighted fields.',
	saveIncidentFailed: 'Unable to save the incident report right now.',
	saveCorrectionFailed: 'Unable to save the report right now.',
	verificationFailed: 'Unable to verify this submission.',
	verificationUnavailable: 'Submission verification is not configured.',
	completeVerification: 'Complete the verification and try again.',
	tooManyRequests: 'Too many requests. Try again later.',
	invalidOrigin: 'Invalid request origin.',
	expectedJson: 'Expected an application/json payload.',
	payloadTooLarge: 'Request payload is too large.',
	invalidJson: 'Invalid JSON payload.'
};

export function submissionCopy(lang: Lang) {
	return lang === 'es' ? es : en;
}
