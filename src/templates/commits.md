{% set title = repo.name ~ " commits - Pi66" %}
{% set nav = "repos" %}
{% set tab = "commits" %}
{% set before_main %}
{% include "repo-nav.md" %}
{% endset %}

{% set page_content %}

:::: section {.sec}

## Commits

::: div {.scroll}

| Date | Message | Author | + | - |
|---|---|---|---|---|
{% for c in repo.commits -%}
| {{ c.date }} | [{{ c.subject }}](/{{ repo.slug }}/commit/{{ c.short }}/) | {{ c.author }} | [+{{ c.stats.added|int }}]{.add} | [-{{ c.stats.removed|int }}]{.del} |
{% endfor %}

{.commits}

:::

::::

{% endset %}

{% include "layout.md" %}
