# Reminders (cross-session)

Read when I ask for a reminder ("remind me …"), when reviewing or resolving reminders, or when a reminder file is flagged malformed. Summary rule in `~/.claude/CLAUDE.md` "Reminders".

A reminder is a note-to-future-self that should surface in the right **project** (or globally), even one set from a different project. The canonical home is the file store at `~/.claude/reminders/` — surfaced by the `reminder-checkin.mjs` SessionStart hook. The store is a **living queue**: every active item (global + items for the current repo) surfaces at the start of *every* session — no per-day throttle, no hiding until a date. Items leave the queue only by being archived.

`due` is a **deadline / priority signal, not a visibility gate.** Most items have no `due` and just ride the queue, getting pushed back session after session until done — that's expected. Set `due` only when something genuinely must happen by a specific date. Dated items sort to the top (soonest first, then undated) and a passed deadline is flagged `OVERDUE` — meaning: do these before the undated ones, don't ignore them until the date arrives.

**Creating one.** When I say "remind me [next time in X / tomorrow / on DATE] to …" (or equivalent), write a file `~/.claude/reminders/<slug>.md`:

```markdown
---
name: <kebab-slug>
scope: global | project:<name>     # project:<name> = the target repo's directory name
device: <hostname>                 # OPTIONAL — restrict surfacing to one machine (e.g. Safturento-Desktop); omit = surfaces on all machines.
due: 2026-06-09                    # OPTIONAL deadline only — omit for ordinary queue items. Set just when there's a real do-by date (resolve "tomorrow"/"Friday" to absolute); dated items sort first + flag OVERDUE. NOT a hide-until date.
created: <today>
source_session: <this session id>
done_when: <plain-language completion condition>   # optional but encouraged
status: active
---

<the reminder body goes here>
```

**The opening and closing `---` fences are required** — the file must begin with `---` on line 1 and close the frontmatter with another `---` before the body. The hook parses only fenced frontmatter; a fence-less file is silently skipped (it never reaches the queue), and the SessionStart hook will flag it as a `⚠️ MALFORMED REMINDER FILE` until fixed. The body (what to do, why, links to `[[followup-anchor]]` / `KEY-NNN` / file paths) follows the closing fence. A reminder set from one project for another is just `scope: project:<other>` — the file lives in the global store, so it surfaces there regardless of where it was authored.

**Never** stash a cross-session reminder as a claude-mem memory, and **never** hand-edit a `SessionStart` hook blob in a project's `settings.local.json`. Both have silently failed before; the store + hook is the only mechanism.

**Resolving one.** Proactively mark a reminder done the moment there's **concrete evidence** its work shipped — its `done_when` is satisfied, or the described task lands this session (a commit, an opened/merged PR, the edits shipping). Don't wait to be told. Move the file to `~/.claude/reminders/archive/` with `status: done`, a `resolved: <date>` line, and a one-line outcome, then report it in passing ("✓ resolved reminder `<slug>` — landed in PR #NN"). Resolve only on concrete evidence (not mere discussion); when unsure, ask. Archiving (not deleting) makes erring toward done safe.

**Reviewing.** "review reminders" → discuss the surfaced set; per item act / defer (leave it — the queue re-raises it next session) / reprioritize (set or clear `due`) / dismiss (archive — the only way to stop an item resurfacing). "show all reminders" → read the whole store and list global + every project's active items, bypassing the per-project filter.
