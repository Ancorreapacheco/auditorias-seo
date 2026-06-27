# SEO Auditor — Opencode SEO Skill Suite

Comprehensive SEO analysis for any website. 25 sub-skills and 18 specialist agents covering technical SEO, E-E-A-T content quality, Schema.org, AI search optimization (GEO), local SEO, backlinks, semantic clustering, search experience (SXO), drift monitoring, e-commerce SEO, international SEO, Google APIs, and PDF reporting.

Built on content from [claude-seo](https://github.com/AgriciDaniel/claude-seo) by AgriciDaniel (MIT).

## Quick Start

```bash
# Clone
git clone https://github.com/YOUR_USER/auditorias-seo.git
cd auditorias-seo

# Install (Windows)
powershell -ExecutionPolicy Bypass -File install.ps1

# Install (Unix/Mac)
bash install.sh

# Launch opencode
opencode
```

Then ask opencode:

> "Audit https://example.com for SEO issues"
> "Check technical SEO on https://example.com"
> "Analyze the schema markup of https://example.com"
> "Run a local SEO analysis on https://example.com"

## What's Included

| Component | Count | Description |
|-----------|-------|-------------|
| SEO Skills | 25 | Auto-discovered SKILL.md files for every SEO domain |
| Sub-Agents | 18 | Specialist agents invoked via `@` mention or Task tool |
| Python Scripts | ~50 | SPA-aware rendering, PageSpeed, CrUX, GSC, GA4, backlinks, schema generation |
| MCP Extensions | 8 opt. | DataForSEO, Firecrawl, Ahrefs, SE Ranking, Profound, Bing, Unlighthouse, Banana |

## Features

- **Full site audits** with up to 15 parallel sub-agents
- **Technical SEO**: crawlability, indexability, security, Core Web Vitals (INP), JS rendering
- **Content quality**: E-E-A-T scoring, readability, thin content detection, AI citation readiness
- **Schema.org**: detection, validation (Rich Results Test + Schema Markup Validator), JSON-LD generation
- **AI search (GEO)**: passage citability scoring, llms.txt, AI crawler management
- **Local SEO**: GBP signals, NAP consistency, citations, reviews, local schema
- **Maps intelligence**: geo-grid rank tracking, GBP audit, competitor radius
- **Backlinks**: Moz API, Bing Webmaster, Common Crawl web graph
- **Semantic clustering**: SERP-based topic clusters with visualization
- **SEO drift monitoring**: SQLite baseline snapshots with 17 comparison rules
- **E-commerce SEO**: product schema validation, marketplace intelligence
- **Hreflang / international**: multi-language SEO audits
- **Google APIs**: PageSpeed, CrUX, Search Console, GA4, Indexing API (4-tier credentials)
- **PDF reporting**: A4 reports via WeasyPrint + matplotlib

## SEO Health Score (0-100)

| Category | Weight |
|----------|--------|
| Technical SEO | 22% |
| Content Quality | 23% |
| On-Page SEO | 20% |
| Schema / Structured Data | 10% |
| Performance (CWV) | 10% |
| AI Search Readiness | 10% |
| Images | 5% |

## Available Commands

When opencode is running, you can request any of these analyses:

| Request | What it does |
|---------|-------------|
| "Audit this site" | Full site audit, parallel sub-agents |
| "Check technical SEO" | Crawlability, indexability, security, CWV |
| "Analyze content quality" | E-E-A-T, readability, thin content |
| "Check schema markup" | Detect, validate, generate schema |
| "Analyze AI search readiness" | GEO / AI Overview optimization |
| "Run local SEO audit" | GBP, NAP, citations, reviews |
| "Analyze backlinks" | Moz, Bing, Common Crawl |
| "Check performance" | Core Web Vitals, PageSpeed |
| "Analyze sitemap" | XML validation, coverage |
| "Semantic clustering" | Topic clusters from SERP data |
| "E-commerce SEO audit" | Product schema, marketplace |
| "Hreflang analysis" | International SEO audit |

## Requirements

- [opencode](https://opencode.ai) CLI
- Python 3.10+
- Git

Optional:
- Playwright Chromium (for SPA rendering)
- Google API credentials (for enriched CWV / GSC / GA4 data)
- MCP extensions (DataForSEO, Firecrawl, etc.)

## Python Scripts

Python analysis scripts are installed to `scripts/`:

```bash
# SPA-aware page rendering (SSRF-safe)
python scripts/render_page.py <URL> --mode auto --json

# PageSpeed + CrUX field data
python scripts/pagespeed_check.py <URL> --json

# Google API credential status
python scripts/google_auth.py --check --json

# Semantic clustering from a seed keyword
python scripts/seo_cluster.py analyze <keyword>
```

## Architecture

Skills and agents are auto-discovered by opencode from `.opencode/skills/` and `.opencode/agents/`. The orchestrator skill (`seo`) handles industry detection, parallel sub-agent dispatch (up to 15 simultaneously), and synthesis through a 10-principle framework (PERCEIVE → ANALYZE → VALIDATE → ACT).

Every recommendation carries:
- The first-principle observation it rests on
- Dependency relationships to other recommendations
- An explicit "how would we know this failed?" check
- A leading indicator to monitor

## Updates

To update skills and scripts from upstream:

```bash
powershell -ExecutionPolicy Bypass -File install.ps1
```

This re-clones claude-seo and refreshes all components.

## License

Content derived from [claude-seo](https://github.com/AgriciDaniel/claude-seo) by AgriciDaniel.
Both projects: MIT License.
