# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Stack

Astro, static output, deployed to GitHub Pages through a GitHub Actions workflow. React is added as an Astro integration only when a component genuinely needs client-side interactivity; pages ship as plain HTML by default.

Decision (user asked for a recommendation between Astro+React on GitHub Pages or Vercel, with zero spend, strong SEO, and a custom domain if possible):

- **Astro over plain React:** pre-rendered HTML with no JS by default is the best SEO and speed baseline; `@astrojs/sitemap` and per-page meta are first-party. It can also render the repo's existing Markdown docs later.
- **GitHub Pages over Vercel:** both are free, but Pages keeps site, code, and issues in one repo with no extra account, has no usage caps to watch for an OSS project, and serves custom domains with free HTTPS. Vercel's advantage (per-PR preview deploys) is not needed for a one-maintainer landing page.
- **Domain:** start on `nobregaigor.github.io/math-skills` (free). There is no reputable free custom domain for this project type; a custom domain is the one optional cost (roughly $10–15/year), and Pages supports it with a `CNAME` file and no other change. Open decision: whether to buy one.

## Users

Primary: software developers who use AI coding agents (Claude Code, Codex, Cursor, Copilot CLI, and others) and want those agents to reason rigorously about math in their work: proving a bound, designing and verifying an algorithm, checking a computation, or explaining why code works or fails.

Secondary: mathematicians, researchers, and formal-methods users who care about machine-checked results in Lean 4. The surface leads with developers and keeps a clear path for this group.

## Product Purpose

math-skills is an open-source (MIT) skill library that gives coding agents a dependable way to work through mathematics. One entry point, `math`, routes a plain-language request to one of seven workflows (solve, prove, algorithms, compute, formalize, code, explain), backed by 22 method guides and 63 reference notes loaded only when needed.

The web presence exists to get people to install and use the skills. Success is installs and adoption: a visitor understands what it does in seconds, trusts it, finds the install command for their agent, and runs it.

## Positioning

Every answer states what was actually established (proved, computed, machine-checked, or still open) and nothing is quietly upgraded. With Lean installed, the claims an answer depends on are checked as theorems. It works across many agents from one install, and keeps agent context small by loading detail on demand.

## Operating Context

- Discovered through search, GitHub, and agent-plugin marketplaces; evaluated by reading the page and README, then installing in under a minute.
- Install paths: Claude Code plugin marketplace, Codex plugin marketplace, GitHub Copilot CLI plugin marketplace, the `skills` CLI (`npx skills@latest add Nobregaigor/math-skills`) for Cursor, Antigravity, OpenCode, Windsurf and others, and a Python installer script for any other agent.
- Invocation differs per tool (`/math-skills:math`, `/math`, `$math`); users usually just ask in plain language.
- Optional tools that strengthen answers: Lean 4 (machine-checked proofs), Python 3 with SymPy, NumPy, SciPy, NetworkX. The agent asks before installing anything.

## Capabilities and Constraints

- Eight skills: `math` (router), `math-solve`, `math-prove`, `math-algorithms`, `math-compute`, `math-formalize`, `math-code`, `math-explain`. They link to each other and install together.
- Workflows hand off to each other carrying the same claim (proof → counterexample search, computation → certificate check, algorithm → Lean formalization).
- 41 covered domains, each with stated limits ([coverage matrix](docs/coverage/domain-coverage.md)).
- Lean is optional; without it claims are marked not machine-checked. Mathlib is installed only with the user's consent.
- Includes a Lean guide (`docs/lean/`) from first steps to verified algorithms, every example compiled.
- Zero hosting spend: no paid services.
- SEO matters: the site must be findable for queries about math, proofs, Lean, and AI coding agents.

## Brand Commitments

- Name: **math-skills**.
- Headline (site hero, README): "Math your agent can show its work on."
- One-line description, used everywhere else (README subtitle, page meta, GitHub About, plugin manifests, citation): "Math skills for coding agents: proofs, algorithms, and computation, with every claim marked proved, computed, machine-checked, or open." The page and citation title is "math-skills: proofs, algorithms, and computation for coding agents". The earlier tagline "Careful mathematical reasoning for your coding agent." is retired.
- Plugin icon: `.claude-plugin/icon.png`.
- Voice: plain, direct, honest about limits; persuasive in service of installs, never by overstating results.
- Style references the user named for later visual work (not yet expanded into a direction): Tines (intelligent workflow platform), Ethiack (autonomous ethical hacking), Zaro (AI transformation in a box).

## Evidence on Hand

All from `README.md` and `evals/README.md`; quote these, do not round them up:

- 47 math cases, 12 of 13 software cases, and 6 navigation cases have assessed answers.
- 19 cases also have Lean proofs checked with `--trust=0` (one covers its whole case, the rest cover part).
- Live Codex CLI runs showed workflows found and chosen from plain requests; later live runs had agents write Lean on three algorithm cases and, with Mathlib, a spectral-graph case and a game-theory case (game case proved in full). These are single runs with one model.
- Structural validator over every link, metadata field, and file-size limit; Python-stdlib test suite.

Absent, must not be fabricated: success rates, baseline comparisons, benchmarks, user counts, star counts, testimonials, company logos, or press.

## Product Principles

1. **Install is the goal.** Every surface shortens the path from "what is this" to the right install command for the visitor's agent.
2. **Honesty is the pitch.** The product's edge is never overstating results; the site sells that edge by being equally precise.
3. **Show, don't assert.** Concrete requests, real answer shapes, and linked evidence beat adjectives.
4. **Developers first, mathematicians welcome.** Plain language up front; depth (Lean, coverage, evals) one click away.
5. **Free and open.** MIT, zero-cost infrastructure, nothing gated.

## Accessibility & Inclusion

No product-specific requirement established; default to WCAG 2.2 AA.
