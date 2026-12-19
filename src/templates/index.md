{% set title = "Git - Pi66" %}
{% set nav = "repos" %}
{% set page_content %}

:::: section {.sec}

## Repositories

::: div {.scroll}

| Repository | Description | Last commit |
|---|---|---|
{% for repo in repos -%}
| [{{ repo.name }}](/{{ repo.slug }}/) | {{ repo.description }} | {{ repo.age }} ago |
{% endfor %}

{.repos}

:::

::::

{% endset %}

{% include "layout.md" %}
