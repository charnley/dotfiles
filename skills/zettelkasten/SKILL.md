---
name: zettelkasten
description: "Write into the user's zk notebook (a git repo at $ZK_NOTEBOOK_DIR): plain notes, meeting notes and tasks, and update existing tasks (status, priority, due, links). Use when asked to write or save a note, write up or take meeting notes, or add, update, close or list tasks in the notes. Commits each change with a \"Agent:\" message; no pull/push."
---

# zk notes

Write notes into the user's zk notebook: plain notes, meeting notes and tasks. Also update existing tasks.

Never write note files from scratch. Create each file with a `zk new-*` command (they apply the notebook's templates, filename format and unique ids), then edit the file they return.

## 1. Find the notebook

- The notebook is `$ZK_NOTEBOOK_DIR` (a git repo). Run all commands from there: `cd "$ZK_NOTEBOOK_DIR"`.
- If the variable is unset or the directory isn't accessible, ask the user for the notebook path (or request access to it) before doing anything.
- Only read or edit `*.md` files in the notebook root and in `tasks/`. Everything else is off limits, and only touch the files you were asked to change.

## 2. Commands

Each command creates the file without opening an editor and prints its path. Pass `--title "<Title>"`. Pass `--date YYYY-MM-DD` only when the note is for another day.

| Command | Creates |
| --- | --- |
| `zk new-note --title "<Title>"` | note in the notebook root |
| `zk new-meeting --title "<Title>"` | meeting note in the notebook root (filename includes the time) |
| `zk new-task --title "<Title>"` | task in `tasks/` |
| `zk task-ls` | list open tasks (path, priority, link, title) |

```bash
cd "$ZK_NOTEBOOK_DIR"
f=$(zk new-note --title "Some title")   # then Edit $f
```

Never overwrite an existing file. If a command fails, report the error instead of writing the file by hand.

Reuse existing tags, most used first:

```bash
zk tag --quiet --sort note-count- | head -40
```

## 3. Editing the created file

The templates leave placeholders (`Untitled`, empty `tags`). Replace all of them and never leave `Untitled` behind.

- Frontmatter `date:` is already set by the template. Don't change it.
- Tags: YAML flow list, lowercase, hyphenated (`[meeting, checkin, project]`). Prefer existing tags; add a new one only when nothing fits.
- Titles containing `:`, `#` or quotes must be double-quoted in the frontmatter, with inner quotes escaped.
- Body: follow the writing style below. `- [ ]` for action items, bare URLs as bullets.
- Add a `# References` bullet list at the bottom when needed, e.g. when summarizing papers.

### Writing style

Write notes the user can scan in seconds, months later. Less formatting and fewer words is better.

#### Structure

- One idea per note. If the input covers several ideas, write several notes.
- Title says what the note is about, ideally as a claim or a specific topic. Avoid "Notes on X".
- Conclusion first, then supporting details, like the opening of a Wikipedia article.
- Short body: terse `-` bullets, short sentences, usually 3-10 bullets.
- Don't pad, summarise or invent content the user didn't give. Keep the user's own wording.

#### Formatting

- Never use bold (`**`) or emoji. Use a single `*` only for rare emphasis.
- Group related points with nested `-` lists (one level deep) or `####` sub headings.
- Use `# Section` headings only when the note has distinct parts.
- In paragraphs, write one sentence per line. Add a line break after each sentence-ending `.`, with no blank line between sentences.

#### Quotes, tables and links

- Use `> ` for pasted messages and quotes from papers or articles, with a bullet above naming the source:
    - Quote verbatim, never paraphrase inside a quote.
- Use a small table for key numbers, e.g. the main metrics of a paper (method, metric, value):
    - A few rows and columns. Everything else stays as bullets.
- Link another note only when it adds something, and say why in a few words:
    - Don't link every mention. Use `[Title](filename.md)` links.
- Tags are for categories, 1-3 per note.

### Index notes

An index note is a list of other notes on one topic, like a Wikipedia category or "list of" page.
Make one only when the user asks, or when they have several notes on a topic and want an overview.

- One or two sentences saying what the topic is, then a bullet list of links, each with a short description.
- Group long lists under `# Section` headings.
- No content that belongs in the linked notes. Link to them instead of repeating them.
- Tag it with `index` plus the topic tag.

### Note

A note that's mainly a link/reference gets the `link` tag (plus `paper` for papers), with the URLs as bullets.

### Meeting note

Tags start with `meeting`, then the kind (`checkin`, `interview`, `seminar`, …), then project tags.
Typical titles: `Check-in with <Name>`, `Call with <Name>`, `<Topic> Meeting`.
If the meeting started earlier than now, mention the start time in the body since the filename carries the creation time.

When creating a meeting note with people outside the company, include their full name and email.

Body: an optional attendee line, then bullets grouped under `# <topic>` sections. Action items go in as `- [ ] …`, and open questions under `# Questions`.

### Task

Fill in the frontmatter the template created:

- `status`: `open` | `done` | `cancel` (lowercase).
- `priority`: 50 by default. Use 100 for urgent or high. Higher means more important.
- `tags`: as above.
- `depends`: `[]` unless the user names another task. Then use that task's filename stem.
- `link:` stays empty when there are no URLs. Otherwise list one URL per line, indented 4 spaces.
- `sessions:` stays empty unless the user names tmux sessions. Then list one per line, indented 4 spaces.
- `due: YYYY-MM-DD` only when a due date is given. Resolve relative dates ("next friday") against today. Omit the line otherwise.
- Body: no title heading, only context (pasted messages as `> ` quotes, notes as bullets).

### Updating a task

Find the task with `zk task-ls` or by grepping titles in `tasks/`. If several match, ask which one. Change only the needed frontmatter lines (`status`, `priority`, `due`, `link`, `tags`) or append to the body.

## 4. Commit (no pull/push)

After each logical change, commit only the files you touched:

```bash
git add -- <path(s)>
git commit -m 'agent: add meeting note "<Title>"'
```

- Messages always start with `agent:` so the user can see what the skill changed: `agent: add note "…"`, `agent: add meeting note "…"`, `agent: add task "…"`, `agent: update task "…" (status done)`.
- Never `git add -A` or `git commit -a`, because the user may have their own uncommitted work. If a file you're editing already had uncommitted changes, say so before committing.
- Don't pull or push. The user syncs the notebook themselves (`zk update`).

## 5. Report

Reply with one line per file: type, title and path, plus the commit hash.
