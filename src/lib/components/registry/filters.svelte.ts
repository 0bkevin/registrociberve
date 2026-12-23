import { untrack } from 'svelte';
import { browser } from '$app/environment';
import { afterNavigate, replaceState } from '$app/navigation';
import { page as pageState } from '$app/state';
import { rememberList } from './trail';

/**
 * Search, multi-select facets, order and page of a list filtered in the
 * browser, mirrored in the URL so a view can be shared and survives going back.
 * Create it during component initialisation.
 */
export class ListFilters<F extends string, S extends string> {
	#search = $state('');
	#lists = $state.raw({} as Record<F, string[]>);
	#sort: S;
	page = $state(1);

	constructor(
		readonly facets: readonly F[],
		readonly sorts: readonly [S, ...S[]]
	) {
		this.#sort = $state(sorts[0]);
		this.#read();
		afterNavigate(() => this.#read());
		rememberList();
		$effect(() => {
			const query = this.#query();
			const timer = setTimeout(() => {
				if (query !== location.search) replaceState(`${location.pathname}${query}${location.hash}`, pageState.state);
			}, 200);
			return () => clearTimeout(timer);
		});
	}

	#read() {
		// The address bar, not the page state: SvelteKit restores an entry changed
		// by `replaceState` without the parameters added to it.
		const params = browser ? new URLSearchParams(location.search) : untrack(() => pageState.url.searchParams);
		this.#search = params.get('search') ?? '';
		this.#lists = Object.fromEntries(
			this.facets.map((facet) => [facet, (params.get(facet) ?? '').split(',').filter((v) => v && v !== 'all')])
		) as Record<F, string[]>;
		this.#sort = this.sorts.find((s) => s === params.get('sort')) ?? this.sorts[0];
		this.page = Math.max(1, Math.trunc(Number(params.get('page'))) || 1);
	}

	#query() {
		const params = new URLSearchParams(location.search);
		const put = (key: string, value: string) => (value ? params.set(key, value) : params.delete(key));
		put('search', this.#search.trim());
		for (const facet of this.facets) put(facet, this.#lists[facet].join(','));
		put('sort', this.#sort === this.sorts[0] ? '' : this.#sort);
		put('page', this.page > 1 ? String(this.page) : '');
		const query = params.toString();
		return query ? `?${query}` : '';
	}

	get search() {
		return this.#search;
	}
	set search(value: string) {
		this.#search = value;
		this.page = 1;
	}
	get sort() {
		return this.#sort;
	}
	set sort(value: S) {
		this.#sort = value;
		this.page = 1;
	}
	get active() {
		return this.#search.trim() !== '' || this.facets.some((facet) => this.#lists[facet].length > 0);
	}

	list(facet: F) {
		return this.#lists[facet];
	}
	set(facet: F, values: string[]) {
		this.#lists = { ...this.#lists, [facet]: values };
		this.page = 1;
	}
	toggle(facet: F, value: string) {
		const now = this.#lists[facet];
		this.set(facet, now.includes(value) ? now.filter((v) => v !== value) : [...now, value]);
	}
	/** True when nothing is chosen for the facet or the value is among them. */
	allows(facet: F, value: string | null | undefined) {
		const chosen = this.#lists[facet];
		return chosen.length === 0 || (value != null && chosen.includes(value));
	}
	clear() {
		this.search = '';
		for (const facet of this.facets) this.set(facet, []);
	}
}

/** Case and accent insensitive form of a text, for searching. */
export const fold = (value: string) => value.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase();
