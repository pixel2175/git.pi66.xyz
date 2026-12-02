{% set title = repo.name ~ " " ~ commit.short ~ " - Pi66" %}
{% set tab = "commits" %}
{% set before_main %}
{% include "repo-nav.md" %}
{% endset %}

{% set page_content %}

### {{ commit.subject }}

| | |
|-|-|
| **Author:** | {{ commit.author }} |
| **Date:**   | {{ commit.date }} |
| **Commit:** | {{ commit.short }} |

{.commit-meta}

{% if commit.body %}
```
{{ commit.body }}
```
{% endif %}

## Stat

| File | + | - |
|---|---|---|
{% for file in commit.stats.files -%}
| **{{ file.status }}** {{ "  " }}  {{ file.name }} | <span class="add">+{{ file.added|int }}</span> | <span class="del">-{{ file.removed|int }}</span> |
{% endfor %}

## Diff

<pre><code>{{ commit.patch|safe }}</code></pre>

{% endset %}

{% include "layout.md" %}
