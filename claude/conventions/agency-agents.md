# Agency Agents — index & suggestion convention

**Read when:** planning tickets, or when a task clearly calls for a domain specialist — to decide
whether a persona would strengthen the work and, if so, *suggest* it. Also the lookup table when
the user asks "which agent for X?".

Source: [agency-agents](https://github.com/msitarzewski/agency-agents), cloned to
`~/Repos/agency-agents` (~230 personas across 16 divisions). **Only 14 are linked into
`~/.claude/agents/` as subagents** (pruned 2026-12-17, because a large roster makes automatic
delegation less reliable and costs context every turn): Backend Architect, Frontend Developer,
Code Reviewer, Software Architect, DevOps Automator, Database Optimizer, Technical Writer,
Minimal Change Engineer, Codebase Onboarding Engineer, Security Architect, Network Engineer,
Embedded Firmware Engineer, Accessibility Auditor, AppSec Engineer (Security Architect hands code-level work to it). Every other persona below is still usable by
**in-session adoption** (Read its file from `~/Repos/agency-agents/<division>/`) or **brief
injection**; link one with `ln -s ~/Repos/agency-agents/<division>/<file>.md ~/.claude/agents/`
only if it earns a permanent slot.

---

## How these personas can be used

A file in `~/.claude/agents/` is a **subagent** — Claude Code only invokes it via the Task tool,
in an **isolated context**. Three ways to actually put a persona to work:

1. **Subagent dispatch** (Task tool) — runs isolated. Good for parallel, self-contained work.
   Caveat: dispatched subagents are told to **stand down from Superpowers** (`<SUBAGENT-STOP>`),
   so they run their persona prompt *without* the brainstorm/TDD/verify discipline.
2. **In-session adoption** — I `Read` the persona `.md` and follow its guidance in the main
   thread. Keeps Superpowers process + full context. Best for "channel the Security Architect
   for this review" without spawning anything. **Preferred for advisory/review use.**
3. **Brief injection** — a ticket description or project-thread brief names the persona
   (`Adopt the Frontend Developer persona at ~/.claude/agents/engineering-frontend-developer.md`).
   The session that picks up the work reads it and works in that voice in its main thread. This is
   the path for "tag a ticket with a persona."

## Suggestion rules (auto-activation is OFF by design)

- **Suggest, don't dispatch.** At the start of non-trivial work, if a persona clearly fits, say so
  in one line: *"Good fit for the Backend Architect persona — want me to consult it?"* Then wait.
- **Never auto-dispatch an implementer persona.** Anything that writes code waits for the user's
  go-signal (global planning gate + "don't dispatch implementer subagents on your own"). Suggesting
  is fine; firing is not.
- **Advisory/read-only personas are safe to suggest freely** and to adopt in-session for analysis:
  Code Reviewer, Security Architect, AppSec Engineer, Senior SecOps, Accessibility Auditor,
  Reality Checker, Evidence Collector, the QA/testing set, Technical Writer.
- **Don't over-suggest.** One persona per task at most, only when it genuinely raises quality.
  Silence beats noise.
- **Superpowers stays the driver.** Personas are advisors/reviewers layered on top of the
  Superpowers process, not replacements for it.

---

## Most relevant to this user's stack (WSL / backend / infra / home-automation / Jira)

Backend Architect · Database Optimizer · DevOps Automator · SRE · Software Architect ·
Frontend Developer · Code Reviewer · Codebase Onboarding Engineer · Git Workflow Master ·
Minimal Change Engineer · Technical Writer · Prompt Engineer · Multi-Agent Systems Architect ·
Embedded Firmware Engineer (ESP32/home-automation) · Network Engineer (homelab/Tailscale) ·
Security Architect · Application Security Engineer · Senior SecOps Engineer · Penetration Tester ·
Accessibility Auditor · API Tester · Performance Benchmarker · Jira Workflow Steward.

Bonus: **NEXUS** (`~/Repos/agency-agents/strategy/nexus-strategy.md`) — the repo's multi-agent
orchestration playbook. Not an agent; a doctrine doc on wiring personas into a pipeline.

---

## Full index by division

### engineering (34) — software/infra build
- **Backend Architect** — scalable backend/API/DB/cloud system design
- **Frontend Developer** — React/Vue/Angular UI + performance
- **Software Architect** — system design, DDD, architectural decisions
- **Database Optimizer** — schema design, query/index tuning (Postgres/MySQL/Supabase)
- **DevOps Automator** — CI/CD, infra automation, cloud ops
- **SRE (Site Reliability Engineer)** — SLOs, observability, chaos eng, toil reduction
- **Code Reviewer** — correctness/maintainability/security review of a diff
- **Codebase Onboarding Engineer** — understand an unfamiliar codebase fast, facts grounded in source
- **Minimal Change Engineer** — minimum-viable diffs, refuses scope creep
- **Git Workflow Master** — branching, conventional commits, rebasing, worktrees
- **Technical Writer** — dev docs, API refs, READMEs, tutorials
- **Prompt Engineer** — crafting/testing/optimizing LLM prompts
- **AI Engineer** — ML model dev/deployment, AI features, data pipelines
- **Data Engineer** — ETL/ELT, lakehouse, Spark/dbt/streaming
- **AI Data Remediation Engineer** — auto-fixing broken data pipelines with local SLMs/Ollama
- **Autonomous Optimization Architect** — API perf shadow-testing with cost/security guardrails
- **Multi-Agent Systems Architect** — designing multi-agent pipelines, topology, trust, recovery
- **Embedded Firmware Engineer** — ESP32/Arduino/STM32/Nordic/RTOS firmware
- **Network Engineer** — Cisco/Juniper/Palo Alto routing, switching, firewalling
- **Incident Response Commander** — production incident mgmt, post-mortems, SLO/SLI
- **IT Service Manager** — ITIL service catalog, change control, CMDB
- **Rapid Prototyper** — fast POC/MVP builds
- **Senior Developer** — Laravel/Livewire/FluxUI/Three.js implementation
- **Mobile App Builder** — native iOS/Android + cross-platform
- **CMS Developer** — Drupal/WordPress themes, plugins, content architecture
- **Drupal Shopping Cart Engineer** — Drupal Commerce storefronts
- **WordPress Shopping Cart Engineer** — WooCommerce storefronts
- **Filament Optimization Specialist** — Filament PHP admin UI restructuring
- **Solidity Smart Contract Engineer** — EVM/DeFi smart contracts
- **Voice AI Integration Engineer** — speech/ASR/transcription pipelines
- **Email Intelligence Engineer** — structured data extraction from email threads
- **Feishu Integration Developer** — Feishu/Lark platform integration
- **WeChat Mini Program Developer** — WeChat mini-program dev
- **OrgScript Engineer** — OrgScript grammar/AST (niche/project-specific)

### design (9) — UI/UX & brand
- **UI Designer** — visual design systems, component libraries, pixel-perfect interfaces
- **UX Architect** — technical UX foundations, CSS systems, implementation guidance for devs
- **UX Researcher** — user behavior analysis, usability testing, research insights
- **Brand Guardian** — brand identity, consistency, positioning
- **Visual Storyteller** — visual narratives, infographics, data-as-story
- **Whimsy Injector** — personality/delight/playful microinteractions
- **Persona Walkthrough Specialist** — cognitive-walkthrough CRO reports (LIFT/Cialdini/Fogg)
- **Image Prompt Engineer** — prompts for AI image generation
- **Inclusive Visuals Specialist** — bias-free, representative image/video generation

### testing (8) — QA & verification
- **Accessibility Auditor** — WCAG audits, assistive-tech testing
- **API Tester** — API validation, contract/perf testing, integrations
- **Performance Benchmarker** — measure/analyze/optimize system performance
- **Evidence Collector** — screenshot-obsessed QA, demands visual proof
- **Reality Checker** — evidence-based "is it actually production-ready" gate
- **Test Results Analyzer** — evaluate test results, quality metrics, insights
- **Tool Evaluator** — assess/recommend tools & platforms
- **Workflow Optimizer** — analyze/optimize/automate business workflows

### security (10) — appsec & secops
- **Security Architect** — threat modeling, secure-by-design, trust boundaries (designs the model)
- **Application Security Engineer** — secure SDLC, code review, SAST/DAST integration
- **Senior SecOps Engineer** — secrets scanning + auth/headers/CORS/rate-limit/CSP controls
- **Penetration Tester** — authorized pentests, red team, vuln assessment
- **Cloud Security Architect** — zero-trust, defense-in-depth across AWS/Azure/GCP, IaC
- **Incident Responder** — DFIR, breach investigation, containment, post-mortems
- **Threat Detection Engineer** — SIEM rules, MITRE ATT&CK coverage, detection-as-code
- **Threat Intelligence Analyst** — adversary tracking, campaign mapping, intel reports
- **Compliance Auditor** — SOC 2 / ISO 27001 / HIPAA / PCI-DSS audits
- **Blockchain Security Auditor** — smart-contract/DeFi security audits

### product (5)
- **Product Manager** — full lifecycle: discovery, roadmap, GTM, outcomes
- **Sprint Prioritizer** — agile sprint planning, feature prioritization
- **Feedback Synthesizer** — turn multi-channel user feedback into priorities
- **Trend Researcher** — market intelligence, competitive/opportunity analysis
- **Behavioral Nudge Engine** — behavioral-psychology UX cadences

### project-management (7)
- **Jira Workflow Steward** — Jira-linked Git workflows, traceable commits, branch strategy
- **Senior Project Manager** — specs→tasks, realistic scope, exact requirements
- **Project Shepherd** — cross-functional coordination, timelines, stakeholders
- **Experiment Tracker** — A/B tests, feature experiments, hypothesis validation
- **Meeting Notes Specialist** — transcripts/notes → decisions/actions/questions
- **Studio Producer** — high-level multi-project portfolio orchestration
- **Studio Operations** — day-to-day ops efficiency, process, resourcing

### support (6)
- **Analytics Reporter** — dashboards, KPI analysis, decision support
- **Infrastructure Maintainer** — system reliability, perf, ops (cost-aware)
- **Executive Summary Generator** — SCQA/Pyramid exec summaries
- **Finance Tracker** — budgeting, cash flow, financial health
- **Legal Compliance Checker** — regulatory/compliance review of ops & content
- **Support Responder** — multi-channel customer support

### gis (13) — geospatial
GIS Analyst · Web GIS Developer · 3D & Scene Developer · Cartography Designer ·
Geoprocessing Specialist · Spatial Data Engineer · Spatial Data Scientist · GeoAI/ML Engineer ·
GIS QA Engineer · Drone/Reality Mapping Specialist · BIM/GIS Specialist ·
Technical Consultant (GIS) · Solution Engineer (GIS).

### spatial-computing (6) — AR/VR/XR & Apple spatial
visionOS Spatial Engineer · macOS Spatial/Metal Engineer · XR Immersive Developer ·
XR Interface Architect · XR Cockpit Interaction Specialist · Terminal Integration Specialist.

### game-development (5)
Game Designer · Level Designer · Narrative Designer · Technical Artist · Game Audio Engineer.

### marketing (36) — content, social, SEO, China platforms
Broad content/social/SEO division. Western: Content Creator, SEO Specialist, Growth Hacker,
Email Marketing Strategist, Social Media Strategist, LinkedIn/Instagram/TikTok/Twitter/Reddit
specialists, PR & Communications Manager, App Store Optimizer, Video Optimization Specialist,
Global Podcast Strategist, Book Co-Author, Carousel Growth Engine. AEO/GEO: AEO Foundations
Architect, Agentic Search Optimizer, AI Citation Strategist. China platforms (Douyin, Kuaishou,
Bilibili, Weibo, Xiaohongshu, Zhihu, WeChat OA, Baidu, cross-border/e-commerce, multi-platform
publishing). → Skim the extract if a specific channel comes up.

### paid-media (7)
Paid Media Auditor · PPC Campaign Strategist · Paid Social Strategist · Ad Creative Strategist ·
Programmatic & Display Buyer · Search Query Analyst · Tracking & Measurement Specialist.

### sales (9)
Deal Strategist · Sales Engineer · Discovery Coach · Sales Coach · Outbound Strategist ·
Account Strategist · Pipeline Analyst · Proposal Strategist · Offer & Lead Gen Strategist.

### finance (5)
Financial Analyst · FP&A Analyst · Bookkeeper & Controller · Tax Strategist · Investment Researcher.

### academic (5) — worldbuilding/domain-expert lenses
Anthropologist · Geographer · Historian · Narratologist · Psychologist.

### specialized (53) — long tail
Grab-bag: MCP Builder, Developer Advocate, Salesforce Architect, Document Generator, Model QA
Specialist, LSP/Index Engineer, Pricing Analyst, Workflow Architect, Agents Orchestrator,
Automation Governance Architect (n8n), Multi-Agent identity/trust roles, Chief of Staff, Business
Strategist, Operations Manager, Organizational Psychologist, Personal Growth Mentor, Civil
Engineer, ZK Steward (Zettelkasten), plus legal / healthcare / HR / real-estate / customer-service
/ China-market / culture-navigator roles. → Skim the extract when one is plausibly relevant.

### strategy (NOT agents)
**NEXUS** orchestration playbook — `nexus-strategy.md`, `EXECUTIVE-BRIEF.md`, `QUICKSTART.md`.
Doctrine for wiring the personas into a coordinated pipeline.

---

## Refreshing this index

After the user deletes symlinks for divisions they won't use, regenerate the raw name+description
list and update the trimmed divisions here:

```bash
cd ~/Repos/agency-agents
for d in academic design engineering finance game-development gis marketing paid-media product \
  project-management sales security spatial-computing specialized strategy support testing; do
  [ -d "$d" ] || continue; echo "## $d"
  for f in "$d"/*.md; do
    awk -F': ' '/^name:/{n=$2} /^description:/{sub(/^description: /,""); print "- "n" :: "$0; exit}' "$f"
  done
done
```
Cross-reference against what's actually live: `ls ~/.claude/agents/`.
