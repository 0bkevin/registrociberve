<script lang="ts">
	import { browser } from '$app/environment';
	import { getContext, untrack } from 'svelte';
	import { MediaQuery } from 'svelte/reactivity';
	import { Flag } from '@lucide/svelte';

	import { Button, type ButtonSize, type ButtonVariant } from '$lib/components/ui/button/index.js';
	import * as Dialog from '$lib/components/ui/dialog/index.js';
	import * as Drawer from '$lib/components/ui/drawer/index.js';
	import * as Field from '$lib/components/ui/field/index.js';
	import { Input } from '$lib/components/ui/input/index.js';
	import { Textarea } from '$lib/components/ui/textarea/index.js';
	import TurnstileField from '$lib/components/TurnstileField.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import {
		createCorrectionReportSchema,
		formatSubmissionErrors,
		type CorrectionReportInput,
		type SubmissionErrors
	} from '$lib/submissions/schemas';

	type Props = {
		recordType: CorrectionReportInput['recordType'];
		recordId: string;
		recordTitle?: string | null;
		triggerLabel?: string;
		variant?: ButtonVariant;
		size?: ButtonSize;
		class?: string;
	};

	let {
		recordType,
		recordId,
		recordTitle = null,
		triggerLabel,
		variant = 'outline',
		size = 'sm',
		class: className
	}: Props = $props();

	const id = $props.id();
	const isDesktop = new MediaQuery('(min-width: 768px)');
	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);

	const copy = $derived(
		lang === 'es'
			? {
					trigger: 'Reportar error',
					title: {
						incident: 'Reportar error del incidente',
						attacker: 'Reportar error del atacante',
						objective: 'Reportar error del objetivo'
					},
					description: 'Cuéntanos qué debemos revisar. Una fuente ayuda a confirmar el cambio.',
					issueLabel: 'Qué debemos revisar',
					issuePlaceholder: 'Ejemplo: la fecha del incidente parece incorrecta porque...',
					sourceLabel: 'Fuente opcional',
					sourcePlaceholder: 'https://...',
					cancel: 'Cancelar',
					submit: 'Enviar reporte',
					submitting: 'Enviando...',
					success: 'Reporte recibido. Lo revisaremos antes de cambiar el registro.',
					formError: 'No se pudo enviar el reporte.'
				}
			: {
					trigger: 'Report issue',
					title: {
						incident: 'Report an incident issue',
						attacker: 'Report an attacker issue',
						objective: 'Report an objective issue'
					},
					description: 'Tell us what to review. A source helps confirm the change.',
					issueLabel: 'What should we review',
					issuePlaceholder: 'Example: the incident date appears incorrect because...',
					sourceLabel: 'Optional source',
					sourcePlaceholder: 'https://...',
					cancel: 'Cancel',
					submit: 'Send report',
					submitting: 'Sending...',
					success: 'Report received. We will review it before changing the record.',
					formError: 'The report could not be sent.'
				}
	);

	let open = $state(false);
	let issue = $state('');
	let sourceUrl = $state('');
	let errors = $state<SubmissionErrors>({});
	let isSubmitting = $state(false);
	let isSuccess = $state(false);
	let turnstileToken = $state('');
	let botTrap = $state('');
	let formStartedAt = $state(Date.now());
	let protectionResetKey = $state(0);

	function resetProtection() {
		turnstileToken = '';
		botTrap = '';
		formStartedAt = Date.now();
		protectionResetKey += 1;
	}

	function resetForm() {
		issue = '';
		sourceUrl = '';
		errors = {};
		isSuccess = false;
		isSubmitting = false;
		resetProtection();
	}

	function openDialog() {
		resetForm();
		open = true;
	}

	function payload() {
		return {
			recordType,
			recordId,
			recordTitle: recordTitle ?? undefined,
			pageUrl: browser ? window.location.href : undefined,
			issue,
			sourceUrl
		};
	}

	$effect(() => {
		const currentLang = lang;
		untrack(() => {
			if (!Object.keys(errors).length) return;
			const result = createCorrectionReportSchema(currentLang).safeParse(payload());
			errors = result.success ? {} : formatSubmissionErrors(result.error);
		});
	});

	async function handleSubmit(event: SubmitEvent) {
		event.preventDefault();
		errors = {};
		isSuccess = false;

		const result = createCorrectionReportSchema(lang).safeParse(payload());
		if (!result.success) {
			errors = formatSubmissionErrors(result.error);
			return;
		}

		isSubmitting = true;
		const requestLang = lang;

		try {
			const response = await fetch(`/api/reports/correction?lang=${requestLang}`, {
				method: 'POST',
				headers: { 'content-type': 'application/json' },
				body: JSON.stringify({
					...result.data,
					turnstileToken,
					botTrap,
					formStartedAt
				})
			});
			const responseBody = (await response.json().catch(() => null)) as
				| { message?: string; errors?: SubmissionErrors }
				| null;

			if (!response.ok) {
				errors = requestLang === lang
					? responseBody?.errors ?? { form: responseBody?.message ?? copy.formError }
					: { form: copy.formError };
				resetProtection();
				return;
			}

			isSuccess = true;
			issue = '';
			sourceUrl = '';
			resetProtection();
		} catch {
			errors = { form: copy.formError };
			resetProtection();
		} finally {
			isSubmitting = false;
		}
	}
</script>

<Button type="button" {variant} {size} class={className} onclick={openDialog}>
	<Flag class="size-4" />
	{triggerLabel ?? copy.trigger}
</Button>

{#if isDesktop.current}
	<Dialog.Root bind:open>
		<Dialog.Content class="max-h-[calc(100vh-2rem)] overflow-y-auto sm:max-w-md">
			<Dialog.Header>
				<Dialog.Title>{copy.title[recordType]}</Dialog.Title>
				<Dialog.Description>{copy.description}</Dialog.Description>
			</Dialog.Header>
			{@render correctionForm()}
		</Dialog.Content>
	</Dialog.Root>
{:else}
	<Drawer.Root bind:open>
		<Drawer.Content>
			<Drawer.Header class="text-left">
				<Drawer.Title>{copy.title[recordType]}</Drawer.Title>
				<Drawer.Description>{copy.description}</Drawer.Description>
			</Drawer.Header>
			<div class="overflow-y-auto px-4 pb-4">
				{@render correctionForm()}
			</div>
		</Drawer.Content>
	</Drawer.Root>
{/if}

{#snippet correctionForm()}
	<form class="grid gap-4" onsubmit={handleSubmit} novalidate>
		<Field.Group>
			<Field.Field>
				<Field.Label for="{id}-issue">{copy.issueLabel}</Field.Label>
				<Textarea
					id="{id}-issue"
					bind:value={issue}
					rows={4}
					placeholder={copy.issuePlaceholder}
					aria-invalid={Boolean(errors.issue)}
				/>
				{#if errors.issue}<Field.Error>{errors.issue}</Field.Error>{/if}
			</Field.Field>

			<Field.Field>
				<Field.Label for="{id}-source-url">{copy.sourceLabel}</Field.Label>
				<Input
					id="{id}-source-url"
					bind:value={sourceUrl}
					type="url"
					placeholder={copy.sourcePlaceholder}
					aria-invalid={Boolean(errors.sourceUrl)}
				/>
				{#if errors.sourceUrl}<Field.Error>{errors.sourceUrl}</Field.Error>{/if}
			</Field.Field>
		</Field.Group>

		<input
			bind:value={botTrap}
			type="text"
			name="company"
			tabindex="-1"
			autocomplete="off"
			aria-hidden="true"
			class="absolute left-[-9999px] top-auto h-px w-px overflow-hidden"
		/>

		<TurnstileField bind:token={turnstileToken} {lang} resetKey={protectionResetKey} action="report-correction" />

		{#if errors.form}
			<p class="rounded-md border border-destructive/20 bg-destructive/10 px-3 py-2 text-sm font-medium text-destructive">
				{errors.form}
			</p>
		{/if}

		{#if isSuccess}
			<p class="rounded-md border border-success/25 bg-success/10 px-3 py-2 text-sm font-medium text-success">
				{copy.success}
			</p>
		{/if}

		<div class="flex flex-col-reverse gap-2 sm:flex-row sm:justify-end">
			<Button type="button" variant="outline" onclick={() => (open = false)}>{copy.cancel}</Button>
			<Button type="submit" disabled={isSubmitting}>{isSubmitting ? copy.submitting : copy.submit}</Button>
		</div>
	</form>
{/snippet}
