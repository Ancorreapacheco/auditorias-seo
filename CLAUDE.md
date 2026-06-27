# SEO Auditor: SEO Analysis Skill Suite for Opencode

This project provides comprehensive SEO analysis for any website. It includes 25 sub-skills and 18 specialist sub-agents covering technical SEO, content quality (E-E-A-T), Schema.org markup, AI search optimization (GEO), local SEO, backlinks, semantic clustering, search experience (SXO), drift monitoring, e-commerce SEO, international SEO, Google APIs, and PDF/Excel reporting.

## Architecture

```
auditorias-seo/
  .opencode/
    skills/                     # 25 auto-discovered skills (SKILL.md)
      seo/                      #   Main orchestrator skill
      seo-audit/                #   Full site audit
      seo-page/                 #   Single-page analysis
      seo-technical/            #   Technical SEO (9 categories)
      seo-content/              #   E-E-A-T content quality
      seo-schema/               #   Schema.org markup
      seo-sitemap/              #   XML sitemaps
      seo-images/               #   Image optimization
      seo-geo/                  #   AI search / GEO
      seo-local/                #   Local SEO
      seo-maps/                 #   Maps intelligence
      seo-plan/                 #   Strategic planning
      seo-programmatic/         #   Programmatic SEO
      seo-competitor-pages/     #   Competitor pages
      seo-hreflang/             #   International SEO
      seo-google/               #   Google SEO APIs
      seo-backlinks/            #   Backlink analysis
      seo-cluster/              #   Semantic clustering
      seo-sxo/                  #   Search Experience Optimization
      seo-drift/                #   SEO drift monitoring
      seo-ecommerce/            #   E-commerce SEO
      seo-dataforseo/           #   DataForSEO ext.
      seo-image-gen/            #   AI image generation ext.
      seo-flow/                 #   FLOW framework
      seo-content-brief/        #   Content brief generation
    agents/                     # 18 sub-agents (auto-discovered)
      seo-technical.md
      seo-content.md
      seo-schema.md
      ...
  scripts/                      # Python analysis scripts
    render_page.py              #   SPA-aware page fetching
    pagespeed_check.py          #   PageSpeed + CrUX API
    google_auth.py              #   Google API credential check
    ... (50 scripts)
```

## Quick Start

| When user says... | Delegate to... |
|------------------|---------------|
| "Audit this site" / full SEO audit | Orchestrate: spawn parallel sub-agents |
| "Check technical SEO" | @seo-technical sub-agent |
| "Analyze content quality / E-E-A-T" | @seo-content sub-agent |
| "Check schema / structured data" | @seo-schema sub-agent |
| "GEO / AI search optimization" | @seo-geo sub-agent |
| "Local SEO audit" | @seo-local sub-agent |
| "Backlink analysis" | @seo-backlinks sub-agent |
| "Check performance / Core Web Vitals" | @seo-performance sub-agent |
| "Sitemap analysis" | @seo-sitemap sub-agent |
| "Semantic clustering / topic clusters" | @seo-cluster sub-agent |
| "Search experience / SXO" | @seo-sxo sub-agent |
| "SEO drift monitoring" | @seo-drift sub-agent |
| "E-commerce SEO" | @seo-ecommerce sub-agent |
| "Hreflang / international SEO" | @seo-hreflang sub-agent |
| "Maps intelligence" | @seo-maps sub-agent |
| "Google API data (GSC, CrUX, GA4)" | @seo-google sub-agent |
| "Image optimization / visual analysis" | @seo-visual sub-agent |
| "Content brief for topic X" | @seo-content-brief skill |

## Full Site Audit Flow

When the user requests a comprehensive SEO audit:

1. **Detect business type** from homepage signals (SaaS, local, ecommerce, publisher, agency)
2. **Spawn parallel sub-agents** via the Task tool:
   - Always: @seo-technical, @seo-content, @seo-schema, @seo-sitemap, @seo-performance, @seo-visual, @seo-geo, @seo-sxo
   - Conditional (if local): @seo-local
   - Conditional (if Google API credentials): @seo-google
   - Conditional (if backlink APIs): @seo-backlinks
   - Conditional (if e-commerce): @seo-ecommerce
   - Conditional (if drift baseline exists): @seo-drift
   - Conditional (if content strategy): @seo-cluster
3. **Collect results** and generate unified report
4. **Calculate SEO Health Score** (0-100):
   - Technical SEO: 22% | Content Quality: 23% | On-Page SEO: 20%
   - Schema: 10% | Performance: 10% | AI Search: 10% | Images: 5%
5. **Synthesize** via the 10-principle framework (PERCEIVE → ANALYZE → VALIDATE → ACT)
6. **Create prioritized action plan** with falsifiable recommendations

## Synthesis Methodology (10 Principles)

Each recommendation must carry:
- The first-principle observation it rests on
- Dependency relationships to other recommendations
- A "how would we know this failed?" check
- A leading indicator to monitor

### PERCEIVE
- **OBSERVE (external)**: What does the SERP show? Competitors?
- **OBSERVE (internal)**: What does the site reveal about its strategy?
- **LISTEN**: What do users, reviews, and community signals say?

### ANALYZE
- **THINK**: Reduce to first principles
- **CONNECT (lateral)**: Cross-skill links (schema → AI visibility, CWV → local rankings)
- **CONNECT (system)**: Dependency graph (what must be fixed before what)

### VALIDATE
- **FEEL**: Pressure-test against UX. Would this make the site worse for humans?
- **ACCEPT**: Surface falsifiability

### ACT
- **CREATE**: Ship the artifact (report, schema, content plan)
- **GROW**: Set the feedback loop

## Industry Detection

| Type | Signals |
|------|--------|
| SaaS | pricing page, /features, /docs, "free trial" |
| Local Service | phone, address, service area, Maps embed |
| E-commerce | /products, /cart, product schema, "add to cart" |
| Publisher | /blog, /articles, article schema, author bios |
| Agency | /case-studies, /portfolio, client logos |

## Quality Gates

- WARNING at 30+ location pages (require 60%+ unique content)
- HARD STOP at 50+ location pages (require user justification)
- Never recommend HowTo schema (deprecated Sept 2023)
- FAQPage: Google retired FAQ rich results May 7, 2026 (keep for AI visibility, don't add for SERP benefit)
- Core Web Vitals: Always use INP, never FID

## Python Scripts

Scripts live in `scripts/` and are invoked via bash:
```bash
python scripts/render_page.py <URL> --mode auto --json
python scripts/pagespeed_check.py <URL> --json
python scripts/google_auth.py --check --json
```

- Use `render_page.py` for page fetching (SPA-aware, SSRF-safe). Never use raw requests/curl.
- `url_safety.py` provides SSRF and DNS-rebinding protection — never call `requests.get` directly on user-supplied URLs.

## Error Handling

| Scenario | Action |
|----------|--------|
| URL unreachable | Report error, suggest verifying URL |
| Sub-agent fails | Report partial results, note which agent failed |
| Ambiguous business type | List top 2 with signals, ask user to confirm |
| CrUX data missing | Fall back to Lighthouse lab data, note limitation |

## Ecosystem

Content derived from [claude-seo](https://github.com/AgriciDaniel/claude-seo) (MIT license) by AgriciDaniel.
