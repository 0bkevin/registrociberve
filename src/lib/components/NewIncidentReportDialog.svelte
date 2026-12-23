<script lang="ts">
	import { getContext, tick, untrack } from 'svelte';
	import { MediaQuery } from 'svelte/reactivity';
	import { slide } from 'svelte/transition';
	import { expoOut } from 'svelte/easing';
	import { ChevronDown, FilePlus2, Plus, Trash2 } from '@lucide/svelte';

	import { Button, type ButtonSize, type ButtonVariant } from '$lib/components/ui/button/index.js';
	import * as Dialog from '$lib/components/ui/dialog/index.js';
	import * as Drawer from '$lib/components/ui/drawer/index.js';
	import * as Field from '$lib/components/ui/field/index.js';
	import { Input } from '$lib/components/ui/input/index.js';
	import { Textarea } from '$lib/components/ui/textarea/index.js';
	import SubmissionReceipt from '$lib/components/SubmissionReceipt.svelte';
	import TurnstileField from '$lib/components/TurnstileField.svelte';
	import { UI_CONTEXT, type UIState } from '$lib/ui';
	import {
		formatSubmissionErrors,
		createNewIncidentSubmissionSchema,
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
		open: boolean;
	};

	let {
		triggerLabel,
		variant = 'default',
		size = 'sm',
		class: className
	}: Props = $props();

	const id = $props.id();
	const isDesktop = new MediaQuery('(min-width: 768px)');
	const reducedMotion = new MediaQuery('(prefers-reduced-motion: reduce)');
	const slideIn = $derived({ duration: reducedMotion.current ? 0 : 200, easing: expoOut });
	const ui = getContext<UIState>(UI_CONTEXT);
	const lang = $derived(ui.lang);

	const copy = $derived(
		lang === 'es'
			? {
					trigger: 'Reportar incidente',
					triggerShort: 'Reportar',
					title: 'Reportar nuevo incidente',
					description: 'Hace falta al menos una fuente verificable.',
					titleLabel: 'Título del incidente',
					titlePlaceholder: 'Ejemplo: Filtración de datos en...',
					linksLegend: 'Fuentes',
					sourceItem: 'Fuente',
					linkUrl: 'Enlace',
					linkDescription: 'Qué muestra',
					linkPlaceholder: 'https://...',
					linkDescriptionPlaceholder: 'Ejemplo: comunicado oficial, hilo del actor, reporte de prensa',
					addLink: 'Añadir otra',
					emptySource: 'Sin completar',
					removeLink: 'Quitar enlace',
					cancel: 'Cancelar',
					close: 'Cerrar',
					again: 'Reportar otro',
					submit: 'Enviar incidente',
					submitting: 'Enviando...',
					success: 'Incidente recibido. Lo revisaremos antes de publicarlo.',
					formError: 'No se pudo enviar el incidente.'
				}
			: {
					trigger: 'Report incident',
					triggerShort: 'Report',
					title: 'Report a new incident',
					description: 'At least one verifiable source is required.',
					titleLabel: 'Incident title',
					titlePlaceholder: 'Example: Data leak affecting...',
					linksLegend: 'Sources',
					sourceItem: 'Source',
					linkUrl: 'Link',
					linkDescription: 'What it shows',
					linkPlaceholder: 'https://...',
					linkDescriptionPlaceholder: 'Example: official statement, actor thread, media report',
					addLink: 'Add another',
					emptySource: 'Not filled in',
					removeLink: 'Remove link',
					cancel: 'Cancel',
					close: 'Close',
					again: 'Report another',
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
		description: '',
		open: true
	});

	let open = $state(false);
	let form = $state<HTMLFormElement>();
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

	function addLink() {
		if (links.length >= 10) return;
		for (const link of links) link.open = false;
		links.push(createLink());
	}

	function toggleLink(linkId: string) {
		const link = links.find((item) => item.id === linkId);
		if (link) link.open = !link.open;
	}

	function removeLink(linkId: string) {
		links = links.filter((link) => link.id !== linkId);
		if (!links.length) links = [createLink()];
		if (!links.some((link) => link.open)) links[links.length - 1].open = true;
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

	function revealErroredLinks() {
		links.forEach((link, index) => {
			if (errors[`links.${index}.url`] || errors[`links.${index}.description`]) link.open = true;
		});
	}

	$effect(() => {
		const currentLang = lang;
		untrack(() => {
			if (!Object.keys(errors).length) return;
			const result = createNewIncidentSubmissionSchema(currentLang).safeParse(payload());
			errors = result.success ? {} : formatSubmissionErrors(result.error);
		});
	});

	/** Takes the reader to the first field that needs attention. */
	async function focusError() {
		await tick();
		form?.querySelector<HTMLElement>('[aria-invalid="true"]')?.focus();
	}

	async function handleSubmit(event: SubmitEvent) {
		event.preventDefault();
		errors = {};
		isSuccess = false;

		const result = createNewIncidentSubmissionSchema(lang).safeParse(payload());
		if (!result.success) {
			errors = formatSubmissionErrors(result.error);
			revealErroredLinks();
			void focusError();
			return;
		}

		isSubmitting = true;
		const requestLang = lang;

		try {
			const response = await fetch(`/api/reports/incidents?lang=${requestLang}`, {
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
				revealErroredLinks();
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
	{#if triggerLabel}{triggerLabel}{:else}<span class="max-sm:hidden">{copy.trigger}</span><span class="sm:hidden">{copy.triggerShort}</span>{/if}
</Button>

{#if isDesktop.current}
	<Dialog.Root bind:open>
		<Dialog.Content class="top-[max(1rem,7svh)] max-h-[calc(100svh-max(1rem,7svh)-1rem)] translate-y-0 overflow-y-auto sm:max-w-lg">
			<Dialog.Header>
				<Dialog.Title class="pr-8 text-2xl font-bold tracking-[-0.03em]">{copy.title}</Dialog.Title>
				<Dialog.Description>{copy.description}</Dialog.Description>
			</Dialog.Header>
			{@render incidentForm()}
		</Dialog.Content>
	</Dialog.Root>
{:else}
	<Drawer.Root bind:open>
		<Drawer.Content>
			<Drawer.Header class="text-left!">
				<Drawer.Title class="text-2xl font-bold tracking-[-0.03em]">{copy.title}</Drawer.Title>
				<Drawer.Description>{copy.description}</Drawer.Description>
			</Drawer.Header>
			<div class="overflow-y-auto overscroll-contain px-4 pt-1 pb-[max(1.25rem,env(safe-area-inset-bottom))]">
				{@render incidentForm()}
			</div>
		</Drawer.Content>
	</Drawer.Root>
{/if}

{#snippet incidentForm()}
	{#if isSuccess}
		<SubmissionReceipt message={copy.success} closeLabel={copy.close} againLabel={copy.again} onclose={() => (open = false)} onagain={resetForm} />
	{:else}
		<form class="grid gap-6" bind:this={form} onsubmit={handleSubmit} novalidate>
			<Field.Group>
				<Field.Field>
					<Field.Label for="{id}-title">{copy.titleLabel}</Field.Label>
					<Input
						class="rounded-lg px-3"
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
				<div class="flex flex-col divide-y divide-border">
					{#each links as link, index (link.id)}
						<div transition:slide={slideIn}>
							<div class="flex items-center gap-2">
								<button
									type="button"
									class="flex flex-1 items-center min-h-11 gap-2 rounded-md py-3 text-left outline-none focus-visible:ring-3 focus-visible:ring-ring/50"
									aria-expanded={link.open}
									aria-controls="{id}-{link.id}-panel"
									onclick={() => toggleLink(link.id)}
								>
									<ChevronDown
										class="size-4 shrink-0 text-muted-foreground transition-transform duration-200 {link.open
											? ''
											: '-rotate-90'}"
									/>
									<span class="shrink-0 text-sm font-semibold text-foreground">
										{copy.sourceItem} {index + 1}
									</span>
									{#if !link.open}
										<span
											class="min-w-0 flex-1 truncate text-sm {link.url.trim()
												? 'text-foreground/70'
												: 'text-muted-foreground'}"
										>
											{link.url.trim() || copy.emptySource}
										</span>
									{/if}
								</button>
								{#if links.length > 1}
									<Button
										type="button"
										variant="ghost"
										size="icon"
										class="tap size-8 text-muted-foreground hover:text-destructive"
										aria-label={copy.removeLink}
										onclick={() => removeLink(link.id)}
									>
										<Trash2 class="size-4" />
									</Button>
								{/if}
							</div>

							{#if link.open}
								<div
									id="{id}-{link.id}-panel"
									class="grid gap-3 pb-5 pl-6"
									transition:slide={slideIn}
								>
									<Field.Field>
										<Field.Label for="{id}-{link.id}-url">{copy.linkUrl}</Field.Label>
										<Input
											class="rounded-lg px-3"
											id="{id}-{link.id}-url"
											bind:value={link.url}
											type="url"
											placeholder={copy.linkPlaceholder}
											aria-invalid={Boolean(errors[`links.${index}.url`])}
										/>
										{#if errors[`links.${index}.url`]}<Field.Error>{errors[`links.${index}.url`]}</Field.Error>{/if}
									</Field.Field>

									<Field.Field>
										<Field.Label for="{id}-{link.id}-description">{copy.linkDescription}</Field.Label>
										<Textarea
											class="rounded-lg px-3.5 py-3"
											id="{id}-{link.id}-description"
											bind:value={link.description}
											rows={2}
											placeholder={copy.linkDescriptionPlaceholder}
											aria-invalid={Boolean(errors[`links.${index}.description`])}
										/>
										{#if errors[`links.${index}.description`]}
											<Field.Error>{errors[`links.${index}.description`]}</Field.Error>
										{/if}
									</Field.Field>
								</div>
							{/if}
						</div>
					{/each}
				</div>
				{#if errors.links}<Field.Error class="mt-1">{errors.links}</Field.Error>{/if}

				<Button
					type="button"
					variant="outline"
					class="tap h-8 w-fit px-3"
					onclick={addLink}
					disabled={links.length >= 10}
				>
					<Plus class="size-4" />
					{copy.addLink}
				</Button>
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

			<TurnstileField bind:token={turnstileToken} {lang} resetKey={protectionResetKey} action="report-incident" />

			{#if errors.form}
				<p class="rounded-lg bg-destructive/10 px-4 py-3 text-sm font-medium text-destructive" role="alert">
					{errors.form}
				</p>
			{/if}

			<div class="flex flex-col-reverse gap-2 sm:flex-row sm:justify-end">
				<Button type="button" variant="outline" class="tap px-3.5" onclick={() => (open = false)}>{copy.cancel}</Button>
				<Button type="submit" class="tap px-3.5" disabled={isSubmitting}>{isSubmitting ? copy.submitting : copy.submit}</Button>
			</div>
		</form>
	{/if}
{/snippet}
