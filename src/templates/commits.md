{% set title = repo.name ~ " commits - Pi66" %}
{% set tab = "commits" %}
{% set before_main %}
{% include "repo-nav.md" %}
{% endset %}

{% set page_content %}

| Date | Message | Author | + | - |
|---|---|---|---|---|
{% for c in repo.commits -%}
| {{ c.date }} | [{{ c.subject }}](/{{ repo.slug }}/commit/{{ c.short }}/) | {{ c.author }} | <span class="add">+{{ c.stats.added|int }}</span> | <span class="del">-{{ c.stats.removed|int }}</span> |
{% endfor %}

{.commits}

{% endset %}

{% include "layout.md" %}
