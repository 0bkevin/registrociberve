/** What the marks of the figures stand for. */
export type ChartFilterMeta = {
	range?: { from: string; to: string };
	filters?: { param: string; values: string[] }[];
};

export type Row = { label: string; value: number; filter?: ChartFilterMeta };
