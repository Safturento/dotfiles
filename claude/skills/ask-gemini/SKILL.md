---
name: ask-gemini
description: Use whenever you make a UI change (components, styles, layout, screens, CSS, React/Vue/HTML views, WoW addon frames) before calling it done, to get Gemini 4 Neon's critique and improvement suggestions. Also use when you want a second opinion or extra exploratory work from a Google Gemini model, such as reviewing a design or diff, cross-checking a root-cause theory, brainstorming alternatives, or reading a large codebase area in parallel, or when the user says "ask Gemini", "get Gemini's take" or "second opinion from Gemini". Calls the Antigravity CLI (`agy`) headlessly on the owner's Google AI Pro sign-in. Read-only by default.
---

# Ask Gemini

Runs a one-shot Gemini prompt through the Antigravity CLI and prints the answer. The owner's Google AI Pro subscription pays for it (no API key).

## How to call

```bash
~/.claude/skills/ask-gemini/ask-gemini.sh [-m MODEL] [-t SECONDS] [-C DIR] "prompt"
```

- `-C DIR`: the workspace Gemini can read (default: current dir). Point it at the repo root so it can open files you name.
- `-m MODEL`: default `gemini-4-neon-high`. List models with `~/.local/bin/agy models`. Useful picks:
  - `gemini-4-neon-high` / `-xhigh`: strongest reasoning, use for reviews and hard questions
  - `gemini-4-carbon-medium`, `gemini-4-hydrogen-medium`: faster and cheaper on quota for exploration
  - The list also includes Claude models. Don't use them here, since the point is a non-Claude view.
- `-t SECONDS`: default 600.
- Pass `-` as the prompt to read it from stdin (useful for long prompts or piping a diff).
- `--allow-edits` switches from `plan` mode to `auto`. Only use it when the user asks Gemini to change files.

The answer goes to stdout. A one-line `[gemini: turns, time, tokens]` summary goes to stderr.

## Writing good prompts

Gemini starts with no context, so brief it like a peer:
- Give the goal, the constraints, and what you've already concluded. Ask it to challenge that conclusion, not confirm it.
- Name files by path relative to `-C`, and tell it to read them with its file-viewing tool, not shell commands. Plan mode denies shell, and a run that tries shell can end early with only a "let me read…" reply. If that happens (stderr shows `denied: Bash`), rerun with the wording above.
- For a diff, pipe it in: `git diff | ask-gemini.sh -C . -`, with the instructions at the top of the piped text.
- Ask for a specific output shape, such as "list findings with file:line, then a verdict".

## UI changes: always get a Gemini review

When you change UI, ask Gemini 4 Neon for a review before you report the work as done. Do this after your change renders and before any visual or completion checks such as `visual-fidelity-check` or `verification-before-completion`. Those checks still run as usual.

1. **Gather context.** Collect the diff of the UI files, the paths of the touched components or styles, and a screenshot if you have one or can take one (save it inside the `-C` workspace, such as a scratch folder in the repo, so Gemini can open it). Also note the design source of truth if there is one, such as a Figma frame, a design-system tokens file, or the project's own UI conventions.
2. **Ask Neon:**
   ```bash
   { echo "<brief>"; git diff -- <ui paths>; } | ~/.claude/skills/ask-gemini/ask-gemini.sh -C <repo root> -m gemini-4-neon-high -
   ```
   In the brief, cover what the UI is for and who uses it, what changed and why, the files and screenshot path to read (with its file-viewing tool), and any constraints such as the design system, tokens, accessibility, or platform limits. Ask for: (a) problems ranked by severity (visual hierarchy, spacing and alignment, consistency with the existing system, states such as hover, focus, empty, error and loading, accessibility and contrast, responsiveness), and (b) concrete improvements, each with the file and the change.
3. **Triage.** Apply suggestions that are clearly right and small, and that stay within the user's request, the design source of truth, and the project's conventions. Don't apply anything that contradicts the user's explicit choices or a Figma or design-system spec, or that widens scope. List those as suggestions instead.
4. **Report.** In your completion message, add a short "Gemini review" note covering what you adopted, what you proposed but didn't apply (and why), and anything you disagreed with.

Skip the review only for trivial UI edits, such as a copy or typo fix or a one-token color change, or when the user says to.

## Using the result

In plan mode Gemini often ends with an "implementation plan" link under `~/.gemini/antigravity-cli/brain/...` and a question like "want me to proceed?". Ignore both. You're the implementer.

Gemini's answer is a second opinion and is not authoritative. Verify claims against the code before acting on them, and tell the user where Gemini agreed or disagreed with you.

## Rules (Google Antigravity ToS §6)

Allowed: calling the unmodified `agy` headlessly as a tool or subagent.
Not allowed: reading, copying or forwarding agy's OAuth credentials, and using agy as a raw model proxy for another agent loop (for example, wiring it in as an inference backend). Keep to discrete ask-and-answer calls.

## Troubleshooting

- `Please sign in`: the owner needs to run `agy` in a terminal and sign in again.
- A run hangs: the script already closes stdin and sets a timeout (known non-TTY hang, antigravity-cli#318). If it still hangs, check `agy --version` and update agy with its installer.
- `agy` isn't on PATH in Remote Control sessions. The script uses `~/.local/bin/agy` directly, or set `AGY_BIN`.
