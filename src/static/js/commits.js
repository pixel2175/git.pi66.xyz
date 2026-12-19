(() => {
	const USER = "pixel2175";
	const PER_PAGE = 15;
	const MAX = 1000;

	const status = document.getElementById("gh-status");
	const more = document.getElementById("gh-more");
	if (!status || !more) return;

	const seen = new Set();
	const days = new Map();
	let page = 1;
	let done = false;

	async function load() {
		const url = "https://api.github.com/search/commits?q=author:" + USER
			+ "&sort=author-date&order=desc&per_page=" + PER_PAGE + "&page=" + page;
		const res = await fetch(url, { headers: { Accept: "application/vnd.github+json" } });

		if (res.status === 403 || res.status === 429) {
			throw new Error("GitHub rate limit reached, try again in a minute.");
		}
		if (!res.ok) {
			throw new Error("GitHub answered with error " + res.status + ".");
		}

		const data = await res.json();
		done = data.items.length < PER_PAGE || page * PER_PAGE >= Math.min(data.total_count, MAX);
		page++;
		return data.items;
	}

	function listFor(day) {
		let list = days.get(day);
		if (!list) {
			const title = document.createElement("h3");
			title.className = "!pt-5 !text-[110%] !text-[var(--ink)]";
			title.textContent = `| ${day}`;
			list = document.createElement("ul");
			status.before(title, list);
			days.set(day, list);
		}
		return list;
	}

	function add(item) {
		if (seen.has(item.sha)) return;
		seen.add(item.sha);

		const name = document.createElement("strong");
		name.textContent = item.repository.name;

		const a = document.createElement("a");
		a.href = item.html_url;
		a.append(name, ": " + item.commit.message.split("\n")[0]);

		const row = document.createElement("li");
		row.append(a);
		listFor(item.commit.author.date.slice(0, 10)).append(row);
	}

	async function show() {
		let failed = false;
		more.disabled = true;
		status.hidden = false;
		status.textContent = "Loading commits...";

		try {
			(await load()).forEach(add);
			status.hidden = seen.size > 0;
			status.textContent = "No commits found.";
		} catch (err) {
			failed = true;
			status.textContent = err instanceof TypeError ? "Could not reach GitHub." : err.message;
		}

		more.hidden = done && !failed;
		more.disabled = false;
		more.textContent = failed ? "Try again" : "Show more";
	}

	more.addEventListener("click", show);
	show();
})();
