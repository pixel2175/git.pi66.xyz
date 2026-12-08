{% set title = "Commits - Pi66" %}
{% set nav = "commits" %}
{% script "/static/js/commits.js" %}
{% set page_content %}

# Commits

My latest commits on [GitHub](https://github.com/pixel2175).
{.lead}

Loading commits...
{id="gh-status"}

<noscript>Enable JavaScript to load the commits.</noscript>

<button id="gh-more" class="btn" type="button" hidden>Show more</button>

{% endset %}

{% include "layout.md" %}
