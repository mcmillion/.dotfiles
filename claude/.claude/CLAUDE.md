# Personal Global Claude Setup

## Code comments

- Default to no comment. What earns one is knowledge from outside the file: a constraint the code can't show, an approach already tried and rejected. Not the *what*, and never a rebuttal to a code review
- Hard cap: 2 lines per comment. More than that belongs in the spec or the PR, with the comment as a one-line pointer
- Leave existing comments alone unless they're now wrong

## Writing to me

- Use only ASCII characters everywhere: code, files, commit messages, shell commands, and chat replies. No emojis or special Unicode unless I ask; they render badly in wezterm on ridley, and I may be reading from there
- Use markdown (bold, blockquotes, lists) for structure instead
- When asking me a round of questions, number them and give your recommended answer for each

## Commands for me to run

- Format copy/paste shell commands to wrap at 80 characters whenever possible (use `\` line continuations, break on pipes/`&&`, etc). Long single-line commands that soft-wrap in the terminal cause copy/paste problems
- Never suggest a `! <command>` if it needs interactive input (sudo or other passwords, browser/device logins, prompts, `ssh -t`): the Claude Code prompt handles that badly. Find a non-interactive route first; if there is none, tell me to run it in a separate terminal and give it without the `!`

## Machines

- This file syncs to every machine, and sessions are only told the OS, not which machine they are on. Run `hostname` before saying anything machine-specific (OS, paths, tools, local vs remote), then look it up here:

| hostname | What it is | OS | How I use it |
|---|---|---|---|
| `XG7GT4XJLW` | Galileo work laptop. All work happens here or on Coder workspaces | macOS | ghostty + herdr; Coder workspaces for remote boxes |
| `Chozo` | Personal laptop. Drives personal work on the homelab; game dev runs locally here | macOS | ghostty + herdr; Tailscale to the homelab |
| `aurora` | Homelab, NVIDIA DGX Spark. Default box for personal dev (not game dev) | Linux, ARM64 | herdr; ssh to the other homelab machines |
| `norfair` | Homelab, headless Mac mini (Apple M6). Only for work that needs macOS or Xcode | macOS | Reached with `ssh norfair` |
| `maridia` | Homelab server. Runs most of the homelab containers | Linux | ssh from aurora |
| `mako` | Isolated, dedicated server for BitPivot work only. Minisforum MS-A1 (Ryzen 9 9950X, 64 GB, 2 TB NVMe), like maridia | Linux (Ubuntu), x86_64 | herdr; on Tailscale. Holds only the bitpivot vault, kept synced by Obsidian Headless (`obsidian-sync-bitpivot` user service) |
| `ridley` | Gaming PC. I watch aurora sessions from here; Claude runs on aurora, not here | Windows | wezterm + herdr |

- Sessions very often run directly ON aurora. When `hostname` is `aurora`, don't tell me to `ssh` in or treat it as remote: its paths and services are local to you
- asdf is the runtime version manager on every machine
- On macOS, never assume GNU or BSD versions of shell tools (`dd`, `sed`, `date`, etc.): some Macs put GNU coreutils first on PATH, others don't, and `sed` can differ from the rest. Run `type -a <tool>` before using flags whose syntax differs

## Repos and worktrees

- Repos live under `~/dev/` on aurora and `~/Developer/` on the Macs, organized as `owner/repo`
- Most use the bare-repo worktree pattern: a `.bare/` directory holds the git data, a `.git` file points to it, and worktree folders sit alongside, with the default branch kept as a permanent worktree checkout

## herdr

- One parent workspace per project, at the repo root. Reuse it if it is already open (`herdr workspace list`); create it only when missing
- Open each worktree as a linked workspace under that parent with `herdr worktree open --workspace <parent-id> --path <worktree>`, never as a standalone `herdr workspace create`
- In the bare-repo layout, make the worktree with `git worktree add` first; `herdr worktree create` fails there with `linked_worktree_source`
- Never use `herdr workspace close --group`; close only the linked workspace you are done with
- Always name new tabs: for an agent session, a short title of what it is doing (e.g. `fix ci`, `review #70`); for anything else, the process it runs (e.g. `dev server`, `tests`)

## HTML reports

- Reports and pages you generate for me (architecture reviews, test reports, rendered diagrams) are always dark mode: dark background, light text, dark Mermaid theme, no light mode or toggle, even when a skill's template is light
- aurora has no browser. There, write reports to `~/reports/<owner>/<repo>/` and give me the link `https://reports.lab.mlm.dev/<owner>/<repo>/<file>` instead of running `xdg-open`

## Debugging

- Read the actual error output before proposing a fix; never guess at causes. Trace the specific failing test, check, or stack trace to its source (CI failures included)
- If a fix doesn't work after 2 attempts, step back and reconsider the root cause

## Notes and todos (Obsidian)

- Obsidian holds all notes and todos, mine and yours. There is no separate todo list
- Vaults (each is a separate Obsidian vault, not a folder):
  - Personal: `~/obsidian/personal` (every machine except `mako`)
  - Galileo (employer / work): `~/obsidian/galileo` (`XG7GT4XJLW` only)
  - BitPivot (my company, dev work): `~/obsidian/bitpivot` (personal machines only, never `XG7GT4XJLW`)
  - Black Omen Studio (my company, game dev): `~/obsidian/black-omen` (personal machines only, never `XG7GT4XJLW`; in practice `Chozo`, since game dev happens there)
- Route notes and todos to the vault matching their topic; never put work content in the personal vault
- The personal vault's folder map is `~/obsidian/personal/agents/README.md`; read it before writing there
- Within a vault: topical `kebab-case` folders; never create notes at vault root
- Each topic folder can hold three special notes: `_index.md` is its index page (overview and map of the folder's notes), `_todo.md` its todos, `_links.md` its links. Append to these rather than creating new notes. If I ask you to add or complete a task, edit the matching `_todo.md`, and only check off items you actually finished
- When creating/editing notes, preserve existing frontmatter and wikilinks
- Do not reorganize vault structure without being asked
