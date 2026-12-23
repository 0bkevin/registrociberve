/** The page's figures, in order. Shared links carry these names, so they do not change. */
export const FIGURES = [
	'activity', 'peaks', 'types', 'sectors', 'sides', 'victims', 'sankey', 'turn', 'actorTypes', 'actors',
	'evidenceLevels', 'levelYears', 'theft', 'volume', 'responseTypes', 'response', 'sourceMix', 'sourceYears', 'assets', 'techniques'
] as const;
export type FigureName = (typeof FIGURES)[number];
export const isFigure = (name: string | null): name is FigureName => FIGURES.some((figure) => figure === name);
