<script lang="ts">
	import { getContext } from 'svelte';
	import { MediaQuery } from 'svelte/reactivity';
	import { FilePlus2, Trash2 } from '@lucide/svelte';

	import { Button, type ButtonSize, type ButtonVariant } from '$lib/components/ui/button/index.js';
	import * as Dialog from '$lib/components/ui/dialog/index.js';
	import * as Drawer from '$lib/components/ui/drawer/index.js';
	import * as Field from '$lib/components/ui/field/index.js';
	import { Input } from '$lib/components/ui/input/index.js';
	import { Textarea } from '$lib/components/ui/textarea/index.js';
	import TurnstileField from '$lib/components/TurnstileField.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import {
		formatSubmissionErrors,
		newIncidentSubmissionSchema,
		type SubmissionErrors
	} from '$lib/submissions/schemas';

	type Props = {
		triggerLabel?: string;
		variant?: ButtonVariant;
		size?: ButtonSize;
		class?: string;
	};

	type LinkDraft = {
		id: string;
		url: string;
		description: string;
	};

	let {
		triggerLabel,
		variant = 'default',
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
					trigger: 'Reportar incidente',
					title: 'Reportar nuevo incidente',
					description: 'Comparte un titulo claro y al menos una fuente verificable.',
					titleLabel: 'Titulo del incidente',
					titlePlaceholder: 'Ejemplo: Filtracion de datos en...',
					linksLegend: 'Fuentes',
					linkUrl: 'Enlace',
					linkDescription: 'Que muestra',
					linkPlaceholder: 'https://...',
					linkDescriptionPlaceholder: 'Ejemplo: comunicado oficial, hilo del actor, reporte de prensa',
					removeLink: 'Quitar enlace',
					cancel: 'Cancelar',
					submit: 'Enviar incidente',
					submitting: 'Enviando...',
					success: 'Incidente recibido. Lo revisaremos antes de publicarlo.',
					formError: 'No se pudo enviar el incidente.'
				}
			: {
					trigger: 'Report incident',
					title: 'Report a new incident',
					description: 'Share a clear title and at least one verifiable source.',
					titleLabel: 'Incident title',
					titlePlaceholder: 'Example: Data leak affecting...',
					linksLegend: 'Sources',
					linkUrl: 'Link',
					linkDescription: 'What it shows',
					linkPlaceholder: 'https://...',
					linkDescriptionPlaceholder: 'Example: official statement, actor thread, media report',
					removeLink: 'Remove link',
					cancel: 'Cancel',
					submit: 'Send incident',
					submitting: 'Sending...',
					success: 'Incident received. We will review it before publishing.',
					formError: 'The incident could not be sent.'
				}
	);

	let nextLinkId = 0;
	const createLink = (): LinkDraft => ({
		id: `link-${++nextLinkId}`,
		url: '',
		description: ''
	});

	let open = $state(false);
	let title = $state('');
	let links = $state<LinkDraft[]>([createLink()]);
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
		title = '';
		links = [createLink()];
		errors = {};
		isSuccess = false;
		isSubmitting = false;
		resetProtection();
	}

	function openDialog() {
		resetForm();
		open = true;
	}

	function ensureTrailingLink(index: number) {
		const link = links[index];
		if (!link || index !== links.length - 1 || links.length >= 10) return;
		if (link.url.trim() || link.description.trim()) links.push(createLink());
	}

	function removeLink(linkId: string) {
		links = links.filter((link) => link.id !== linkId);
		if (!links.length) links = [createLink()];
	}

	function cleanedLinks() {
		return links
			.map((link) => ({
				url: link.url.trim(),
				description: link.description.trim() || undefined
			}))
			.filter((link) => link.url || link.description);
	}

	function payload() {
		return {
			title,
			links: cleanedLinks()
		};
	}

	async function handleSubmit(event: SubmitEvent) {
		event.preventDefault();
		errors = {};
		isSuccess = false;

		const result = newIncidentSubmissionSchema.safeParse(payload());
		if (!result.success) {
			errors = formatSubmissionErrors(result.error);
			return;
		}

		isSubmitting = true;

		try {
			const response = await fetch('/api/reports/incidents', {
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
				errors = responseBody?.errors ?? { form: responseBody?.message ?? copy.formError };
				resetProtection();
				return;
			}

			isSuccess = true;
			title = '';
			links = [createLink()];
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
	<FilePlus2 class="size-4" />
	{triggerLabel ?? copy.trigger}
</Button>

{#if isDesktop.current}
	<Dialog.Root bind:open>
		<Dialog.Content class="max-h-[calc(100vh-2rem)] overflow-y-auto sm:max-w-lg">
			<Dialog.Header>
				<Dialog.Title>{copy.title}</Dialog.Title>
				<Dialog.Description>{copy.description}</Dialog.Description>
			</Dialog.Header>
			{@render incidentForm()}
		</Dialog.Content>
	</Dialog.Root>
{:else}
	<Drawer.Root bind:open>
		<Drawer.Content>
			<Drawer.Header class="text-left">
				<Drawer.Title>{copy.title}</Drawer.Title>
				<Drawer.Description>{copy.description}</Drawer.Description>
			</Drawer.Header>
			<div class="overflow-y-auto px-4 pb-4">
				{@render incidentForm()}
			</div>
		</Drawer.Content>
	</Drawer.Root>
{/if}

{#snippet incidentForm()}
	<form class="grid gap-5" onsubmit={handleSubmit}>
		<Field.Group>
			<Field.Field>
				<Field.Label for="{id}-title">{copy.titleLabel}</Field.Label>
				<Input
					id="{id}-title"
					bind:value={title}
					placeholder={copy.titlePlaceholder}
					aria-invalid={Boolean(errors.title)}
				/>
				{#if errors.title}<Field.Error>{errors.title}</Field.Error>{/if}
			</Field.Field>
		</Field.Group>

		<Field.Set>
			<Field.Legend>{copy.linksLegend}</Field.Legend>
			<Field.Group>
				{#each links as link, index (link.id)}
					<div class="rounded-lg border border-border bg-card/40 p-3">
						<div class="mb-3 flex items-center justify-between gap-2">
							<p class="text-xs font-semibold text-muted-foreground">{copy.linksLegend} {index + 1}</p>
							{#if links.length > 1}
								<Button
									type="button"
									variant="ghost"
									size="icon-sm"
									aria-label={copy.removeLink}
									onclick={() => removeLink(link.id)}
								>
									<Trash2 class="size-4" />
								</Button>
							{/if}
						</div>

						<div class="grid gap-3">
							<Field.Field>
								<Field.Label for="{id}-{link.id}-url">{copy.linkUrl}</Field.Label>
								<Input
									id="{id}-{link.id}-url"
									value={link.url}
									type="url"
									placeholder={copy.linkPlaceholder}
									aria-invalid={Boolean(errors[`links.${index}.url`])}
									oninput={(event) => {
										link.url = event.currentTarget.value;
										ensureTrailingLink(index);
									}}
								/>
								{#if errors[`links.${index}.url`]}<Field.Error>{errors[`links.${index}.url`]}</Field.Error>{/if}
							</Field.Field>

							<Field.Field>
								<Field.Label for="{id}-{link.id}-description">{copy.linkDescription}</Field.Label>
								<Textarea
									id="{id}-{link.id}-description"
									value={link.description}
									rows={2}
									placeholder={copy.linkDescriptionPlaceholder}
									aria-invalid={Boolean(errors[`links.${index}.description`])}
									oninput={(event) => {
										link.description = event.currentTarget.value;
										ensureTrailingLink(index);
									}}
								/>
								{#if errors[`links.${index}.description`]}
									<Field.Error>{errors[`links.${index}.description`]}</Field.Error>
								{/if}
							</Field.Field>
						</div>
					</div>
				{/each}
				{#if errors.links}<Field.Error>{errors.links}</Field.Error>{/if}
			</Field.Group>
		</Field.Set>

		<input
			bind:value={botTrap}
			type="text"
			name="company"
			tabindex="-1"
			autocomplete="off"
			aria-hidden="true"
			class="absolute left-[-9999px] top-auto h-px w-px overflow-hidden"
		/>

		<TurnstileField bind:token={turnstileToken} resetKey={protectionResetKey} />

		{#if errors.form}
			<p class="rounded-md border border-destructive/20 bg-destructive/10 px-3 py-2 text-sm font-medium text-destructive">
				{errors.form}
			</p>
		{/if}

		{#if isSuccess}
			<p class="rounded-md border border-verified/25 bg-verified/10 px-3 py-2 text-sm font-medium text-verified">
				{copy.success}
			</p>
		{/if}

		<div class="flex flex-col-reverse gap-2 sm:flex-row sm:justify-end">
			<Button type="button" variant="outline" onclick={() => (open = false)}>{copy.cancel}</Button>
			<Button type="submit" disabled={isSubmitting}>{isSubmitting ? copy.submitting : copy.submit}</Button>
		</div>
	</form>
{/snippet}
