{% set title = "Git - Pi66" %}
{% set page_content %}

::: div {.hero }

::: div { .flex  .items-center .gap-8 .mb-6}

![Ado in a black sweater carrying a bag :)](/static/img/ado-smiling.jpg){width="1000" height="1000"}
{.panel .hero-img}

::: div
# Git

A web interface for browsing my Git server.
{.lead}


:::
:::



| Repository | Description | Last commit |
|---|---|---|
{% for repo in repos -%}
| [{{ repo.name }}](/{{ repo.slug }}/) | {{ repo.description }} | {{ repo.age }} ago |
{% endfor %}

{.repos}

{% endset %}

{% include "layout.md" %}
