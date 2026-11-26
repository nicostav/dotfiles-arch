---
name: readme
description: Use when writing, rewriting, or restructuring a README, or when a README needs a bloat/quality pass. Produces minimal, reader-first READMEs; defines what to cut.
---
# README procedure

The failure mode is bloat, not incompleteness. Assume every sentence must
earn its place. Default to writing less than feels sufficient.

## 1. The reader and their five questions

One reader matters: a developer who just arrived, deciding in under a minute.
The README must answer, in this order:

1. What is this?
2. Why this instead of the obvious alternative?
3. How do I install and run it?
4. Show me one working example.
5. Where do I go next (docs, issues, license)?

Every section exists to answer one of these. A section that answers none is
deleted, however nice it looks.

## 2. Default structure

Only these, in this order:

```markdown
# name
2-3 sentences: what it is, what problem it solves, for whom. No adjectives.

[optional preview: one screenshot or short GIF (<10 s, compressed, stored
under assets/, NOT inlined as base64) showing the app in actual use. Only a
real capture of the running app; never a mockup or placeholder image.]

[banner: max 3 badges, only machine-checked ones like CI status or package version]

## Install
2-5 commands, copy-paste runnable, verified against this repo.

## Usage
ONE minimal worked example. A second example only if a core feature
is not covered by the first.

## Documentation / Configuration
One line linking to the detailed docs. Do not duplicate their content.

## License
One line + the LICENSE file.
```

Add other sections (Contributing, FAQ, Screenshots, API, Comparison,
Security, Changelog) only when a reader task requires them. For a solo or
private project, Contributing and Code of Conduct are boilerplate: cut them.

### Preview capture (TUI and web apps)

Most projects here are TUIs or web applications. Both can be captured
scripted, so never capture by hand and never fake a preview:

- **TUI / CLI**: write a VHS tape (`assets/demo.tape`) for the intro flow
  and render with `vhs assets/demo.tape`. Tapes are deterministic, so the
  GIF regenerates identically and stays true to the app's actual output.
- **Web app**: write a Playwright script that starts the app (compose
  service or dev server), seeds deterministic state, captures the primary
  view or a short video, and exports via ffmpeg to a compressed GIF.
- The capture script lives in the repo, next to the asset. A preview that
  cannot be regenerated is documentation rot: when the README or the app's
  entry surface changes, rerun the script instead of leaving a stale image.
- In a README task, refresh the preview first when the relevant code changed
  since the asset was generated.
- Store assets under `assets/` (or `docs/assets/`), keep total preview
  weight under ~2 MB, link relatively from the README.

## 3. Ban list: delete on sight

- Marketing adjectives: blazing, seamless, powerful, robust, streamlined,
  modern, ultimate, "simple yet powerful".
- AI-tell phrases: "In today's fast-paced world", "look no further",
  "whether you're a beginner or an expert", "It's worth noting".
- Emoji in headings. Emoji elsewhere only as status/warning markers.
- Hand-written tables of contents: GitHub generates one automatically.
- Feature bullet walls: pick the at most 5 that distinguish the project,
  link the rest.
- "Built with" / stack lists. Screenshots of plain terminal output pasted as
  images (use code blocks); a real in-use preview of the app is different
  and allowed.
- Placeholder or mockup "screenshots" rendered from an image tool: previews
  must be actual captures of the running application.
- Generated API reference dumps: link to docs/ instead.
- Explanations of underlying technology ("Docker is a tool that ..."):
  the reader already knows what they installed.
- "TODO" stubs and any heading with no content under it.
- Content that also lives in docs/, CONTRIBUTING.md, or the wiki:
  link, never duplicate.

## 4. Length budget

- Library / CLI / tool: under ~150 rendered lines.
- Application / service: under ~250 rendered lines.
- Over budget: cut until it fits. Do not "fix" length with collapsible
  sections; hide-and-seek is worse bloat.

## 5. Writing style

- Second person, present tense, imperative mood.
- One command beats one paragraph; one concrete example beats a feature
  list.
- Every claim verifiable against the repo: commands run, flags real,
  versions match the manifest. If a claim ("fast", "zero-config") needs
  an asterisk to be true, delete the claim.

## 6. Procedure

1. Read the repository first: manifest, entry points, CI config. Derive
   install and usage from what the repo actually does, not from generic
   templates. Verify every command and copy-paste block you write.
2. If unsure how far to trim, read `references/minimal-rewrite.md` in this
   skill's folder: a typical bloated README reduced to the lean version.
3. Draft once against the default structure, then run the deletion pass:
   - per section: which of the five questions does it answer?
   - per sentence: is this a claim or decoration?
4. Final checks: all commands run as written, relative links resolve from
   the README's location, badges point at live services, line budget met,
   and every statement describes what the code does today, not what is
   planned.
5. If the README includes a preview: its capture script (VHS tape or
   Playwright script) exists in the repo, produced the current asset, and
   the asset matches the code as it is today.

## 7. Maintenance rule

When the project changes: update examples over adding bullets. If the README
cannot stay within budget while covering something new, the detailed content
belongs in docs/, linked from the README.
