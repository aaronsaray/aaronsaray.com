# CLAUDE.md

aaronsaray.com: a static Astro site styled with Tailwind CSS v4, npm run
through Vite+'s `vp`, which installs the Node pinned in `.node-version`.
`make` lists the commands. `README.md` is the developer's authoring
how-to: posts, the CV, books, icons. Look Astro behavior up through the
`astro-docs` MCP server before stating it or relying on it.

## Hard Rules

* **URLs never change.** Blog permalinks are `/:year/:slug/`
  (filename = slug, date's year = year). Every page and feed URL
  keeps resolving.
* **The developer's prose is his**: `src/content/` and the page copy in
  `src/pages/`, punctuation and style included. Never edit it unasked
  or inside a mechanical change; frontmatter, markup, whitespace a
  linter flags, and code-block indentation (`README.md`, Code) need
  no asking. His habits, listed in
  `.claude/skills/blog-review/voice.md` with the spaced hyphen ` - `
  first, are never flagged or converted, in the content or in feedback
  on a draft. A draft he asks for goes into the file unmarked, under
  the em dash rule below; adding his habits is his edit. "Give me some
  options" gets several in chat, in his register.
* **No em dashes in what the agent writes**: docs, comments, drafted
  copy, commit messages. That covers the en dash used as one and the
  ASCII stand-ins ` - ` and ` -- `. Use a period, comma, colon, or
  parentheses.
* **A comment answers a question the code raises and cannot answer.**
  There are four, and a comment that answers none is cut:
  1. Can I delete or change this? No, and here is what breaks. The
     `crossorigin` on the font preloads in `Base.astro` is the model.
  2. Why is this shaped so strangely? An external fact a reader would
     not guess: a third-party ordering, a platform quirk, a tool that
     misbehaves under one condition.
  3. What elsewhere depends on this? Coupling across files: hexes that
     mirror tokens in another file, a script whose selectors depend on
     the DOM a plugin emits.
  4. Where does this number come from? The derivation or source of a
     value that is not self-evident.

  Comments describe the code as it stands, never as a diff. Lead with
  the fact, in the fewest words that carry it. Rationale that answers
  none of the four is written down nowhere.

  A file header sits on line 1 and says what the filename leaves out:
  what runs the file and how to run it, what it reads and writes, what
  it emits that other files depend on. A header that restates the
  filename ("the book component") is cut.
* **A guard stays only when, without it, the build or page carries on
  wrong.** One that rewords an error the platform already throws is
  cut, and so is one for a state the types rule out.
* **`README.md` is the developer's how-to, not a description of the site.** A
  line belongs there when he would open the file to find out how to do
  something, so a new feature earns one only when it changes what he
  types. The Tech list is one bullet per high-level tool, its name
  linked, saying what it does here.
* **A rule is written in one place.** Where it bears on one block of
  code (the palette tokens in `global.css`), that block carries the
  lines a person needs at the point they would break it, and nothing
  else repeats them.
* **`.DS_Store` files are always mistakes.** Delete one wherever it
  shows up, disk or index.

## Building and Verifying

Run every project command through `make`. `make help` lists the
targets, and a command needed regularly that has no target gets one
added to the `Makefile`.

```sh
make analyze        # astro check (TypeScript)
make lint           # zizmor, ESLint, Prettier check, markdownlint; changes nothing
make lint-fix       # applies what lint reports
make test-browser   # build, then the Playwright tests; takes arguments
make verify         # the gate: clean, analyze, lint, test
```

`make test-browser` hands the words after it to Playwright:

* No flags: type the words. `make test-browser tests/feeds.spec.ts`.
* Any flag, or a word holding `=`, `$`, or a space: every argument
  goes in `ARGS="..."`. `make test-browser ARGS="--grep 'copy button'"`.
* `ARGS` given together with words stops the run.

* `make verify` is the only gate: a new check goes inside it, never
  beside it, and CI runs nothing else before the deploy. It is slow, so
  it runs when the developer asks for it or once at the end of a
  feature, never after each small edit. A small change gets the
  narrowest target that would notice it (`make analyze`, `make lint`,
  `make test-browser ARGS="--grep copy"`), and the reply says which
  target ran and that verify did not.
* `package.json` scripts are single-tool leaves, each wrapped by one
  target; the Makefile composes them.
* `make lint-fix` formats and fixes. Never hand-format against
  Prettier. Every linter skips `src/content/`. Linters run through
  their make targets, never invoked directly.
* AI tooling is project-scoped: `.mcp.json`, `.claude/settings.json`,
  `.claude/skills/`, `.claude/rules/`. Never user-level config, apart
  from the Playwright MCP server, which the developer's user-level
  config supplies.
* `.npmrc` sets the supply-chain rules: a 3-day release cooldown, no
  install scripts, exact pins. Never weaken one to make an install
  work; tell the developer.
* **Stale content cache.** After a change to `src/plugins/` or
  `markdown` in `astro.config.ts`, a warm `make build` or `make test`
  serves stale post HTML. `make verify` cleans first; while iterating,
  `make clean` before believing an impossible result. The comment on
  `clean` in the Makefile has the mechanism.
* **Port 4321 in use: stop and tell the developer.** It is almost
  always his `make dev`. Never investigate or kill it. Say verify
  cannot finish because a dev server holds the port, and re-run once he
  says it is stopped.

## How the Site Works

* **A post's date string is the source of truth.** Its URL year is
  `date.slice(0, 4)`, sorting compares the strings, publishing compares
  it to today's date in Central time, and display splits the string.
  Parsing it into a `Date` moves it by the build machine's
  timezone, which can change a post's URL year.
* **An `@` in a filename under `public/` costs a redirect.** Workers
  answers the path with a 307 to its `%40` form, and `astro dev` and
  `astro preview` answer that form with a 404. Retina captures end in
  `-2x` or `-3x` for that reason.

## Rules That Load by Path

`.claude/rules/` holds rules that load when the Read, Write, or Edit
tool touches a file matching their `paths:` frontmatter. They carry
the same weight as this file. A rule that matters only to those files
goes there. Before changing such a file with a shell command, read its
rule.
