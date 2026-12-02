{% set title = repo.name ~ " files - Pi66" %}
{% set tab = "files" %}
{% set before_main %}
{% include "repo-nav.md" %}
{% endset %}

{% set page_content %}

| File | Size |
|---|---|
{% for f in repo.files -%}
| [{{ f.path }}]({{ f.url }}) | {{ f.size }} |
{% endfor %}
{.files-table}

{% endset %}

{% include "layout.md" %}
