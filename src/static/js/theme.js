const root = document.documentElement;
const media = matchMedia("(prefers-color-scheme: dark)");

function toggle() {
	const now = root.dataset.theme || (media.matches ? "dark" : "light");
	const next = now === "dark" ? "light" : "dark";
	root.dataset.theme = next;

	try {
		localStorage.setItem("theme", next);
	} catch {}
}

document.addEventListener("DOMContentLoaded", () => {
	document.querySelectorAll(".theme").forEach((button) => {
		button.addEventListener("click", (e) => {
			e.preventDefault();
			toggle();
		});
	});
});

document.addEventListener("keydown", (e) => {
	if (e.key.toLowerCase() !== "t" || e.ctrlKey || e.metaKey || e.altKey) return;
	if (/^(input|textarea|select)$/i.test(e.target.tagName)) return;
	toggle();
});
