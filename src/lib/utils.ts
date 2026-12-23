import { clsx, type ClassValue } from "clsx";
import { twMerge } from "tailwind-merge";

export function cn(...inputs: ClassValue[]) {
	return twMerge(clsx(inputs));
}

// eslint-disable-next-line @typescript-eslint/no-explicit-any
export type WithoutChild<T> = T extends { child?: any } ? Omit<T, "child"> : T;
// eslint-disable-next-line @typescript-eslint/no-explicit-any
export type WithoutChildren<T> = T extends { children?: any } ? Omit<T, "children"> : T;
export type WithoutChildrenOrChild<T> = WithoutChildren<WithoutChild<T>>;
export type WithElementRef<T, U extends HTMLElement = HTMLElement> = T & { ref?: U | null };

const letters = (text: string) => text.normalize('NFD').replace(/[^\p{L}\p{N}]/gu, '').toLowerCase();

/** The aliases that say something the name does not: `#Op15O` adds nothing to `#Op15O (2013)`. */
export function otherNames(name: string, aliases: string[]) {
	const known = letters(name);
	const undated = letters(name.replace(/\(\d{4}\)/g, ''));
	return aliases.filter((alias) => !known.includes(letters(alias)) && !letters(alias).includes(undated));
}
