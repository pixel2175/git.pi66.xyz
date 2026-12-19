{% document title=title|default("Git - Pi66") lang="en" %}

{% meta name="viewport" content="width=device-width, initial-scale=1" %}
{% meta name="description" content="Pi66 - a web interface for browsing my Git repos." %}
{% meta name="theme-color" content="#ff8fcf" %}
{% meta property="og:title" content=title|default("Git - Pi66") %}
{% meta property="og:description" content="Pi66 - a web interface for browsing my Git repos." %}
{% meta property="og:image" content="https://git.pi66.xyz/static/img/keiko-stickers/1.webp" %}
{% meta property="og:type" content="website" %}
{% meta property="og:site_name" content="Pi66 Git" %}
{% meta property="og:url" content="https://git.pi66.xyz" %}
{% style "/static/style.css" %}
{% style "/static/css/tailwind.css" %}
{% script "/static/js/theme.js" %}
{% head theme_boot %}

::::::::  div {id="box"}

::::::: div tight
<button type="button" id="theme" title="Switch theme (T)" aria-label="Switch theme" class="theme !grid absolute min-[560px]:!hidden"> <svg class="moon" viewBox="0 0 24 24" width="16" height="16" fill="currentColor" aria-hidden="true"><path d="M21 14.5A9 9 0 0 1 9.5 3a9 9 0 1 0 11.5 11.5z"/></svg> <svg class="sun" viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><circle cx="12" cy="12" r="4.5" fill="currentColor"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M4.9 4.9l2.1 2.1M17 17l2.1 2.1M4.9 19.1L7 17M17 7l2.1-2.1"/></svg> </button>
:::::::

:::::::  header {.top}

::: div tight {.flex .justify-around .items-center .mx-12}

![Keiko with glasses num-10](/static/img/keiko-stickers/10.webp)
{ .s .l width="100" height="180" class="!hidden min-[560px]:!block" }

![Keiko down num-1](/static/img/keiko-stickers/1.webp)
{ .s .r .py-5 width="140" height="180"}

:::

# [Git.pi66.xyz](/)
{ class="logo !pb-3"}

a website for my git server.

all my repos are here. , idk, it's all here

<br>

:::::::

:::::::  nav tight { class="nav !pb-3 "}

<button type="button" id="theme" title="Switch theme (T)" aria-label="Switch theme" class="theme !hidden min-[560px]:!grid"> <svg class="moon" viewBox="0 0 24 24" width="16" height="16" fill="currentColor" aria-hidden="true"><path d="M21 14.5A9 9 0 0 1 9.5 3a9 9 0 1 0 11.5 11.5z"/></svg> <svg class="sun" viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><circle cx="12" cy="12" r="4.5" fill="currentColor"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M4.9 4.9l2.1 2.1M17 17l2.1 2.1M4.9 19.1L7 17M17 7l2.1-2.1"/></svg> </button>

- [Home](https://pi66.xyz)
- [About](https://pi66.xyz/about.html)
- [Gaza](https://pi66.xyz/gaza.html)
- [Repos](/){% if nav == "repos" %}{class="on"}{% endif %}
- [Commits](/commits/){% if nav == "commits" %}{class="on"}{% endif %}

:::::::

:::::::  main {.page}

{{ before_main }}

{% if tab %}
{% include "tabs.md" %}
{% endif %}

{{ page_content }}

:::::::

:::::::  div tight {.stamps}
{% for n in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10] %}![](/static/img/st-{{ n }}.webp){width="56" height="56" loading="lazy"}{% endfor %}
:::::::

:::::::  footer
Built with [Merodi](https://github.com/pixel2175/merodi) - 2026
:::::::

::::::::
