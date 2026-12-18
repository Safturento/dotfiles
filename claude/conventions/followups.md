# Followups

Read when capturing, ticketing, resolving or splitting followups in a repo's `docs/followups.md`. Summary rule in `~/.claude/CLAUDE.md` "Followup detection".

Substantial design work surfaces items that don't belong in the current scope but shouldn't be lost: side tangents during brainstorming, deferred concerns in spec out-of-scope sections, "we should think about X" moments, small feature requests, gaps noticed during code review. These need to land somewhere or they evaporate — and a thin bullet captures *that* an idea existed without preserving the analysis that made it interesting. Aim for entries that survive being read cold months later.

Capture pattern: project-scoped, in `<repo>/docs/followups.md`. Versioned with the code so PR review can spot, add, and triage them. Not memory entries — memory is for user-level patterns (how I work, what I prefer); followups are project-scoped deferred work tied to specific code, tickets, or conversations.

Triggers — watch for:

- "We should follow up on X" / "worth revisiting Y" mid-conversation
- Side tangents that deserve their own focused thinking but don't fit current scope
- Small feature requests that aren't substantial enough to ticket immediately but shouldn't be lost
- Gaps noticed during code review that are out of scope for the current PR
- Jira tickets containing "follow up" or equivalent language
- Spec sections marked "out of scope" that name a *specific* deferred concern (not vague "future work" hand-waves)

Action when noticed:

1. Append a structured entry to `<repo>/docs/followups.md` under `## Active`, creating the file (with the scaffold below) if absent. Use the entry template — thin bullets become "dotted outlines of where an idea used to be" within weeks; useless when revisited.
2. Update the `## Contents` ToC with a link to the new entry.
3. Tell me, one line: "noted in docs/followups.md".

Entry template (each entry is an `###` header so the ToC can link to it via GitHub's auto-anchor):

````markdown
### YYYY-MM-DD — short title

**Ticket:** [KEY-123](https://safturento.atlassian.net/browse/KEY-123) — *omit this line until the followup is ticketed; add at ticket-creation time, remove on resolution.*

**What:** the gap or opportunity in one or two sentences.

**Why noticed:** what triggered surfacing this. PR/ticket sources can link out — the source carries the recoverable context. Conversation sources MUST summarize the surrounding context so "oh right, that thread" lands cold.

**Anchors:** file paths, ticket keys, PR numbers, dashboard views, session paths. What you'd grep for to re-orient.

**What's been considered:** alternatives discussed, tradeoffs surfaced, recommendations already formed. Skip when nothing was discussed.

**Shape of work:** rough decomposition — not a plan, just enough to size it ("small refactor in X" / "needs design pass on Y" / "two tickets, one for parser one for UI").

**Open questions:** things you'd need to decide before this could become a ticket. Skip when there are none.
````

File scaffold (use when creating `docs/followups.md` from scratch):

````markdown
# Followups

A queue between "noticed it" and "decided what to do about it." Items might become Jira tickets, get fixed inline during related work, or be explicitly abandoned. Triage periodically.

Format: see `~/.claude/conventions/followups.md`.

## Contents

- [Active](#active)
- [Resolved](#resolved)
- [Abandoned](#abandoned)

## Active

(entries here, newest at top)

## Resolved

(items move here when ticketed and shipped, or fixed inline — keep for historical context, prune when the file gets long)

## Abandoned

(items move here when explicitly decided against — note the reason in a one-line addendum so the decision is recoverable)
````

ToC maintenance: each entry's H3 title gets a child bullet under its parent section in `## Contents`. Use GitHub's slug rules (lowercase, spaces → `-`, em-dashes preserved as `--`, punctuation stripped) — easiest to copy the slug from the rendered view's "copy link" hover after a first commit if uncertain.

Scaling — splitting when the file grows large:

A single `docs/followups.md` is the default and right for most projects. But once the queue grows unwieldy — agents start loading it in chunks, the `## Active` section dwarfs everything else — split it into a directory. **The split changes only where entries physically live; the entry template, ticketing protocol, and Active/Resolved/Abandoned lifecycle above are unchanged.**

- **`docs/followups.md` stays as an index/router** — intro, this format pointer, and a topic→file table. It holds no entries (so the file path keeps resolving for any existing references). The per-entry `## Contents` ToC is retired; the topic table replaces it.
- **Active entries move into per-topic files** under `docs/followups/<category>.md`, partitioned by subject area (mirror the project's own doc/topic boundaries — e.g. an `.agents/<topic>.md` `covers:` split). An agent working in one area loads only its file.
- **Resolved and Abandoned become their own archive files** — `docs/followups/resolved.md`, `docs/followups/abandoned.md`.
- **Within each file, entries are `##` headings** (no category wrapper — the filename is the category), newest at top. Anchor slugs derive from heading *text*, so promoting `####`→`##` keeps existing `#anchor` links valid; only the file path changes.
- **Resolving an entry** cuts it from its topic file into the archive file — same atomic-in-the-PR protocol, just across files instead of across `##` sections.
- **The project's workflow doc names the concrete categories + the routing rule** for where a new entry goes (and the catch-all file for entries that don't fit cleanly).

Ticketing a followup — bidirectional link + atomic resolution:

When a followup graduates into a Jira ticket, mirror the link both directions and bake the move into the implementing PR so resolution is transactional rather than a thing-to-remember-later.

1. **Add `**Ticket:** [KEY-123](url)` line to the entry**, right under the H3 title (before "What:"). Lets a reader skim the file and instantly tell which entries are in flight vs still sitting.
2. **Include a "move to Resolved" acceptance criterion in the ticket description**, naming the followup file + anchor, e.g. `> Move the followup entry at \`docs/followups.md\` (anchor `2026-05-03--playwright-ignores-the-executable-path-override`) to Resolved as part of this PR.` This makes the move part of the ticket's deliverable, so the agent (or human) implementing it can't forget — the PR that ships the fix is also the PR that updates the file.
3. **The implementing PR moves the entry atomically.** Cut from `## Active` to `## Resolved`, update both ToC links, append `**Resolved YYYY-MM-DD:** one-line summary` to the entry body, and remove the `**Ticket:**` line (the Resolved section is the historical record — no need to keep an Active-state pointer once the work shipped). Same diff as the fix means the followup state can never drift from reality.

**Epic exception.** When a followup leads to a multi-ticket Epic rather than a single ticket, the rules shift:

- The `**Ticket:**` line points at the **Epic key** (e.g. `[KEY-94](url)`), not any individual child. Add a brief note that resolution is gated on Epic completion.
- Multiple followups can legitimately point at the same Epic — different concerns naturally fold into the same Epic during planning. That's expected, not a sign of mis-scoping.
- Don't move the followup to Resolved when individual children ship. Wait for the Epic itself to transition to Done. A followup represents user-facing scope; the Epic is the tracking unit for that scope.
- Trigger shifts from "implementing PR" to **Epic close ritual**: when transitioning an Epic to Done in Jira, scan `docs/followups.md` for any entries whose `**Ticket:**` line names that Epic and move them all to Resolved in a follow-on doc-only commit (or fold into the last child PR if timing allows). The Resolved addendum names the Epic and which child tickets covered the followup's scope.

Section transitions: when an entry moves between Active / Resolved / Abandoned, update the ToC link too. When abandoning, append a one-line `**Abandoned YYYY-MM-DD:** reason.` to the entry body so future readers can recover the decision.

Source-decay rule: PR/ticket-sourced entries can be thin (the source is the recoverable context). Conversation-sourced entries MUST be self-contained — the conversation evaporates otherwise.

At the start of substantial new work in a repo: skim `docs/followups.md` for items relevant to the current task. Some may be ready to fold in; others worth flagging to me before scoping.
