{% set title = repo.name ~ " - Pi66" %}
{% set nav = "repos" %}
{% set tab = "about" %}
{% set before_main %}
{% include "repo-nav.md" %}
{% endset %}

{% set page_content %}

:::: section {.sec}


## README

{% if repo.readme %}
::: div {.readme}

{{ repo.readme }}

:::
{% else %}
No README.
{% endif %}

::::

{% endset %}

{% include "layout.md" %}
