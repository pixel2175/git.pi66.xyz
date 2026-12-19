{% set title = "Commits - Pi66" %}
{% set nav = "commits" %}
{% script "/static/js/commits.js" %}
{% set page_content %}

:::: section {.sec}

## Latest commits

my latest commits on [GitHub](https://github.com/pixel2175).

<p id="gh-status">Loading commits...</p>

<noscript>Enable JavaScript to load the commits.</noscript>

<p><button id="gh-more" class="btn" type="button" hidden>Show more</button></p>

::::

{% endset %}

{% include "layout.md" %}
