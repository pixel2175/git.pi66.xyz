{% set title = repo.name ~ " refs - Pi66" %}
{% set nav = "repos" %}
{% set tab = "refs" %}
{% set before_main %}
{% include "repo-nav.md" %}
{% endset %}

{% set page_content %}

:::: section {.sec}

## Branches

::: div {.scroll}

| Name | Commit | Date | Message |
|---|---|---|---|
{% for r in repo.refs.branches -%}
| {{ r.name }}{% if r.current %} (HEAD){% endif %} | [{{ r.hash }}](/{{ repo.slug }}/commit/{{ r.hash }}/) | {{ r.date }} | {{ r.subject }} |
{% endfor %}

:::

::::

{% if repo.refs.tags %}
:::: section {.sec}

## Tags

::: div {.scroll}

| Name | Commit | Date | Message |
|---|---|---|---|
{% for r in repo.refs.tags -%}
| {{ r.name }} | [{{ r.hash }}](/{{ repo.slug }}/commit/{{ r.hash }}/) | {{ r.date }} | {{ r.subject }} |
{% endfor %}

:::

::::
{% endif %}

{% endset %}

{% include "layout.md" %}
