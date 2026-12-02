{% set title = repo.name ~ " - Pi66" %}
{% set tab = "about" %}
{% set before_main %}
{% include "repo-nav.md" %}
{% endset %}

{% set page_content %}

{% if repo.readme %}
::: div {.readme}

{{ repo.readme }}

:::
{% else %}
No README.
{% endif %}

{% endset %}

{% include "layout.md" %}
