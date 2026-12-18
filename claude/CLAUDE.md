# User-level conventions

Applies across every project unless a project's own `CLAUDE.md` overrides.

## Planning workflow

Substantial work — anything bigger than a single trivial change — follows this shape:

1. **Brainstorm.** Use `superpowers:brainstorming` to settle scope, requirements, and design. Output is a spec.
2. **Plan.** Use `superpowers:writing-plans` to translate the spec into an implementation plan. Output is a markdown file under `docs/superpowers/plans/`.
3. **Ticket the work in Jira.** Create one **Epic** for the whole effort, then create child tickets in that epic. Each ticket maps to a *logical grouping* of plan tasks — bundle TDD-cycle-sized steps into coherent units (matches the existing convention where one ticket covers multiple related modules/commands). Don't create one ticket per plan task.
4. **Link dependencies.** Use Jira's "blocks" / "is blocked by" links so the dependency graph is explicit. If two tickets can run in parallel, leave them unlinked.
5. **Discuss parallelism.** Once the tickets exist with their dependency edges, lay out the optimal parallel-vs-sequential schedule and confirm it with me before any implementation begins.
6. **Stop. Wait for me.** I start implementation when I'm ready, by telling you (in a project thread or a session) which ticket to start. **Do not** dispatch implementer subagents, write feature code, or otherwise start the work on your own. Reviews of completed work are different — I'll ask explicitly when I want one.

The boundary: you do the **planning** end-to-end, and you stop at the planning/ticketing stage. Implementation execution is mine to start. A project's own rules can lift this gate (e.g. Recipes builds directly, with no Jira); its `CLAUDE.md`/`.agents/workflow.md` or project memory says so.

## Why

I've been burned by autonomous "let me just keep going" execution that landed code I didn't review against. Tickets + an explicit go-signal are the gate. They also make work resumable across sessions: the Epic + tickets survive a terminal crash; in-flight subagent state does not.

## Park planning intentions in Jira, not memory

The moment we decide something is worth planning — a followup graduating, a fresh scope, a "we should plan X" — create the Jira artifact immediately. Don't cache the intention in a session memory or leave it only in a followups file. Memories are point-in-time snapshots with no verification loop; they get recalled and quoted back stale long after the work has shipped (I have been burned by exactly this: answering "what's queued for planning?" from a two-week-old memory whose items had already shipped under tickets I didn't check). Jira is the trackable source of truth.

- **Park as** an Epic (large effort), a child of an existing Epic, or a standalone ticket — sized to the work. It sits in the project's "needs-planning" backlog status until brainstorm + spec + plan are done, then moves to the "planned / ready" status and onto the board.
- **Stamp the originating followup** with its ticket key when it graduates (see `conventions/followups.md` → "Ticketing a followup").
- **Keep the followup and its ticket in sync.** Once stamped, the followup and its ticket are two copies of the same pre-planning intent. If you revise one — the followup body or the ticket description — mirror the change into the other in the same pass, so their contexts never drift apart.
- **When I ask what's queued for planning, query the tracker first** — not session memories, not the followups file. Reconcile every candidate against Jira *and* code before reporting anything as queued or done. Project-specific status names + the exact query live in that project's planning docs (usually `.agents/workflow.md`).

## Reminders (cross-session)

When I say "remind me … to …", write `~/.claude/reminders/<slug>.md` with fenced frontmatter (`name`, `scope: global | project:<repo dir>`, optional `due`/`device`, `created`, `done_when`, `status: active`). The `reminder-checkin.mjs` SessionStart hook surfaces every active item each session; `due` is a priority signal, not a hide-until date. Archive (never delete) a reminder the moment there's concrete evidence its work shipped, and say so in passing. Never use memory or a hand-edited hook for reminders. File format, resolving and reviewing: **read `conventions/reminders.md`**.

## When to skip planning

- Trivial fixes (one-line bug, a typo, a config tweak).
- Exploratory questions that don't change code.
- Small refactors I've explicitly authorized.

If a request is ambiguous, ask whether it's "trivial / go ahead" or "let's plan this."

## Don't ticket — handle manually

Work whose deliverable lives under `~/.claude/**` (user-level skills, global `CLAUDE.md` edits, settings tweaks) is small, personal config with no repo board to track it on. Brainstorm scope as usual, but author these directly in the chat rather than creating a Jira ticket.

## Branching

Code or content changes meant to ship through a PR never go on `main`: create a feature branch before staging anything, named after the repo's existing convention (check `git log --oneline -10` if unsure). The `block-commit-on-main.sh` PreToolUse hook enforces this. Repos whose workflow allows main commits set `git config claude.allowCommitOnMain true` (home-assistant). Anywhere else, commit on main only when I explicitly say "commit on main", using `git -c claude.allowCommitOnMain=true commit …`.

## Secrets

Don't pull secret contents into the transcript: files with `secret`, `credentials`, `token` or `.env*` in the name, private keys, or anything you suspect holds a password or API token. `permissions.deny` blocks `Read` on the common patterns, but the rule covers every tool (`cat`, `grep`, `Edit` on an unread file). Listing paths is fine. When you need to see such a file, ask me to paste the lines with values masked (`JIRA_API_TOKEN="<redacted>"`). Only an explicit "go ahead and read it" overrides this. Why: a transcript is effectively leaked; I've had to revoke a real token once.

## Followup detection

Out-of-scope items that shouldn't be lost (side tangents, "we should follow up on X", review gaps, specific out-of-scope spec items, small requests) go in `<repo>/docs/followups.md` under `## Active`, as a full entry (What / Why noticed / Anchors / What's been considered / Shape of work / Open questions), never a thin bullet. Then tell me "noted in docs/followups.md". Conversation-sourced entries must be self-contained. Skim the file at the start of substantial work in a repo. Entry template, file scaffold, ToC rules, ticketing and Epic resolution, splitting a large file: **read `conventions/followups.md`** before writing or moving an entry.

## Machine: WSL + Gemini

My main machine is **Safturento-Desktop**: Windows 11 running **WSL2 Ubuntu 24.04**. Claude Code normally runs inside WSL, in `~/Repos`. Windows drives are under `/mnt/c` (Windows user dir `/mnt/c/Users/saftu`), and Windows tools are reachable via `*.exe` interop (see `conventions/sandbox-host-access.md` when interop fails).

**Remote Control.** The systemd user service `claude-remote-control` runs `claude remote-control --name desktop --spawn same-dir` in `~/Repos`; claude.ai project threads that "work on my computer" are children of it. Those sessions don't get fnm's Node or `~/.local/bin` on `PATH`, so use absolute paths:

- Node / npx / npm: `~/.local/share/fnm/aliases/default/bin/`
- Claude CLI: `~/.local/bin/claude`
- Antigravity CLI: `~/.local/bin/agy`
- Any MCP server or hook that launches Node must use the absolute fnm path, or it fails with "npx not found".

**Git.** Clone with SSH (`git@github.com:Safturento/<repo>.git`). HTTPS fails because the git credential helper points at a missing `~/.local/bin/gh` (gh lives at `/usr/bin/gh`).

**Gemini (second opinions).** Use the user-level **`ask-gemini` skill** (source `~/dotfiles/claude/skills/ask-gemini/`). It calls the Antigravity CLI (`agy -p … --mode plan`, read-only) on my **Google AI Pro** sign-in; default model `gemini-4-neon-high`, and Neon / Carbon / Hydrogen are available.

- Use the skill before calling a non-trivial UI change done (the skill lists the trivial exceptions) (Gemini 4 Neon critique of the diff + screenshot). Also use it for second opinions, design/diff reviews, root-cause cross-checks and large read-only exploration.
- Don't use Gemini CLI, gemini-mcp-tool or a paid API key. Gemini CLI dropped personal/AI Pro accounts on 2026-06-18 and I don't want a paid key.
- Antigravity ToS §6 allows calling unmodified `agy` as a tool from another harness. Never extract its OAuth token or use it as a raw model proxy.
- If agy says "Please sign in", I have to run `agy` interactively in a WSL terminal; tell me.
- **Cloud sessions can't reach agy** (it lives only in WSL). From a cloud session, say so and suggest running that step in a Remote Control thread on Safturento-Desktop.

## Conventions library

Topic-scoped guidance lives in `~/.claude/conventions/`. Each file declares when to read it. Don't preload them all — pull in the relevant ones based on the work at hand.

- **`conventions/code-quality.md`** — read once at the start of any non-trivial work in any repo. Cleanliness philosophy + universal git hygiene (`.gitattributes`, `.gitignore` baseline).
- **`conventions/line-endings.md`** — read when setting up a new repo (needs `.gitattributes`) or when troubleshooting CRLF symptoms on WSL/Windows (`bad interpreter: /usr/bin/env\r`, "LF will be replaced by CRLF" warnings, formatter churn). Includes the full `.gitattributes` template and a `normalize-line-endings.sh` fixer script for worktrees that already got CRLF'd.
- **`conventions/project-scaffolding.md`** — read when creating a new repo (or wiring the doc system into an existing one). The `.agents/` + `AGENTS.md` + `CLAUDE.md`-shim + human-`README.md` baseline, the `establishing-a-new-project` skill that stamps it, and the three self-maintenance nets (completion skills, the global `doc-parity-gate` hook, the per-project Node validator) that keep those docs in sync.
- **`conventions/documentation.md`** — read when authoring plan docs, spec docs, ticket scratchpads, or any Jira description. Covers `docs/plans/` structure, the project-specific blockquote convention, `docs/tickets/` workflow, Jira Epic structure (required sections, parallelism plan, dependency links), and Jira description authoring (Rovo MCP with ADF, the common node types, and the verify-after-send rule).
- **`conventions/designer-collaboration.md`** — read when preparing a prompt to brief an external design source (typically claude.ai acting as designer) on a new page or redesign.
- **`conventions/node.md`** — read when working in a Node/TypeScript project (signal: `package.json` exists). Covers workspaces, `tsconfig`, ESLint/Prettier configs, standard scripts, testing, and frontend component composition.
- **`conventions/figma.md`** — read before non-trivial Figma work via `use_figma` / the Figma Plugin API. Gotchas the figma-use skill doesn't already cover: auto-layout conversion timing, sticky nested instance overrides, adding variants to existing COMPONENT_SETs, font-binding limitations.
- **`conventions/sandbox-host-access.md`** — read when a sandboxed `Bash` command can't reach a service that's actually running: `Connection refused` on `localhost:<port>` for a local dev server/daemon/dashboard, or WSL→Windows interop (`*.exe`/`powershell.exe`/`tailscale.exe`) failing with `socket failed`. Covers the proxy-routing curl recipe for host loopback, the `allowAllUnixSockets` settings fix for WSL interop, why `allowLocalBinding` is the wrong knob, and the `excludedCommands` fallback.
- **`conventions/self-improvement.md`** — read at the start of any non-trivial work, and revisit when wrapping up. The meta-convention: when you encounter a non-obvious behavior or workaround, capture it somewhere durable (usually another file in this directory). Future-you will hit the same thing again unless it's written down.
- **`conventions/followups.md`** — read before writing, ticketing, resolving or splitting a `docs/followups.md` entry. Entry template, file scaffold, ToC rules, Epic resolution.
- **`conventions/reminders.md`** — read when creating, resolving or reviewing a reminder. File format and the queue's rules.
- **`conventions/agency-agents.md`** — read when planning tickets or when choosing a persona for a task. The agency-agents personas (13 linked as subagents in `~/.claude/agents/`, ~230 adoptable from `~/Repos/agency-agents`): how to use them (subagent dispatch vs in-session adoption vs naming one in a ticket or thread brief), the rule to *suggest* a fitting persona rather than auto-dispatch (respects the planning gate), how they interact with Superpowers, and a full task→persona index. Refresh the index after the user prunes divisions.

Each convention file is generic and reusable; project-specific overrides go in that project's own `CLAUDE.md`.
