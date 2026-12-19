{% set title = repo.name ~ " " ~ commit.short ~ " - Pi66" %}
{% set nav = "repos" %}
{% set tab = "commits" %}
{% set before_main %}
{% include "repo-nav.md" %}
{% endset %}

{% set page_content %}

:::: section {.sec}

## {{ commit.subject }}

Author
: {{ commit.author }}

Date
: {{ commit.date }}

Commit
: {{ commit.short }}

{.meta}

{% if commit.body_pre %}
{{ commit.body_pre|safe }}
{% endif %}

::::

:::: section {.sec}

## Stat

::: div {.scroll}

| File | + | - |
|---|---|---|
{% for file in commit.stats.files -%}
| [{{ file.status }}]{.st} {{ file.name }} | [+{{ file.added|int }}]{.add} | [-{{ file.removed|int }}]{.del} |
{% endfor %}

:::

::::

:::: section {.sec}

## Diff

{{ commit.diff_pre|safe }}

::::

{% endset %}

{% include "layout.md" %}
