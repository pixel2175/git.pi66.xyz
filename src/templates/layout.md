{% document title=title|default("Git - Pi66") lang="en" %}

{% meta name="viewport" content="width=device-width, initial-scale=1" %}
{% meta name="description" content="Pi66 - A web interface for browsing my Git repos." %}
{% meta name="theme-color" content="#ece3b4" %}

{% meta property="og:title" content=page_title %}
{% meta property="og:description" content="Pi66 - A web interface for browsing my Git repos." %}
{% meta property="og:image" content="/static/img/ado-smiling.jpg" %}
{% meta property="og:type" content="website" %}
{% meta property="og:site_name" content="Pi66 Git Server" %}
{% meta property="og:url" content="https://git.pi66.xyz" %}

{% style "/static/fonts.css" %}
{% style "/static/css/tailwind.css" %}
{% style "/static/style.css" %}

<header class="top">
<a class="logo" href="https://pi66.xyz">Pi66</a>
<nav>
<a href="https://pi66.xyz">Home</a>
<a href="/"{% if nav != "commits" %} class="on" aria-current="page"{% endif %}>Repos</a>
<a href="/commits"{% if nav == "commits" %} class="on" aria-current="page"{% endif %}>Commits</a>
<a href="https://pi66.xyz/about.html">About</a>
<a href="https://pi66.xyz/gaza.html">Gaza</a>
</nav>
</header>
<main>

{{ before_main }}

{% if tab %}
{% include "tabs.md" %}

---

{{ page_content }}
{% else %}
{{ page_content }}
{% endif %}

</main>
<footer class="foot">
<p>// Created by Pi66 · © 2026</p>
</footer>
