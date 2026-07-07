(function () {
	try {
		var m = document.cookie.match(/(?:^|;\s*)theme=(light|dark)/);
		var dark = m ? m[1] === 'dark' : matchMedia('(prefers-color-scheme: dark)').matches;
		document.documentElement.classList.toggle('dark', dark);
	} catch (e) {}
})();
