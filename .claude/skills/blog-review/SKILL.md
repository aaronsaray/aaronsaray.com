---
name: blog-review
description: Review of one post in src/content/blog, reported in chat. Covers proofreading, run-ons, voice, sense, code and fact checks, and placeholders to fill in. Changes the post only for the item numbers Aaron names.
argument-hint: "[slug, title words, or path]"
disable-model-invocation: true
allowed-tools: Bash(git status:*), Read, Glob, Grep
---

# Blog Review

Aaron wrote the post, often by dictation, and knows the subject. This
is the one pass a peer would give it before it goes out: what a word
processor would have underlined, the run-ons dictation leaves behind, a
sentence that reads as generated instead of like him, a spot where a
reader gets lost, code that does not do what the prose says, a claim of
the kind that goes stale, and the placeholders he left for research.
Precision is the whole value. A short list he can trust beats a long
one he has to sort.

## The file is his

This holds for the whole conversation, not only the first report. The
post changes only when he names items, and then only for those items.
Naming is an item number, or words that can mean only one set of items
("all", "both fill-ins"); when an answer could mean more than one set,
ask. Everything else stays in chat: the report, a lookup result, a
drafted fill-in. While applying an item, fix nothing beside it, even a
typo on the same line.

## Find the post

Requested: $ARGUMENTS

If nothing follows `Requested:`, or what follows is an unfilled
placeholder, nothing was requested. An existing path is the post.
Otherwise the request is a slug or title words: glob
`src/content/blog/*.md` for filenames containing each word and grep
`title:` lines for the same words; one hit is the post, several means
list them and ask. With nothing requested, run
`git status --porcelain -- src/content/blog`; exactly one modified or
untracked post is the post, and anything else means list what you
found and ask. Never pick on a guess.

## Read

Read `voice.md` in this folder first, then "Writing a Blog Post" in
`README.md` through its Images section, then the post. The never-flag
list has to be in mind before the prose is, so a habit is recognized
as a habit on first sight instead of queued as a finding and argued
away later. The README section is how a post is built, and the
structure checks read the post against it.

Then read the post again as code and as claims. Nothing gets executed,
linted, or fetched from the web in this pass; the only other files
opened are the ones the structure checks name. It is
closed-book so that it is fast, and so that he can see which items
come from the post contradicting itself, which from memory, and which
will need a source.

## Report

One numbered list in chat, numbered straight through so he can answer
by number, with no headings. Fixes come first in the order below, then
lookups after a blank line, then fill-ins after another; `look up:`
and `fill in:` after the arrow mark those two kinds. Each item starts
with the line number and the exact text, because the quote is what he
searches for and what the edit has to match. Quote the words that
change, and enough of them to be found only once in the post. The same
slip on several lines is one item that lists every line, and naming it
changes all of them. Two findings that would change the same words are
one item. A quick fix stays inline after `->`. When a rewrite explains
the problem better than a note can, put it in a blockquote under the
item. End with one question.

```markdown
1. 12: "recieve" -> receive
2. 18, 31: "all mail" -> All Mail, as Gmail names it
3. 22: "I opened the settings and I looked for the option and it was not there so I went back" -> run-on
   > I opened the settings and I looked for the option. It was not there. So I went back
4. 31: "It's not about speed, it's about trust" -> contrast frame, not his
   > Speed matters less than trust here.
5. 40: Who is "they", the client or the team?
   > The client had already signed off, so the team moved on.
6. 52: "array_map($array, $fn)" -> callback comes first

7. 12: "supported in every browser since 2023" -> look up: I believe Safari was later; caniuse

8. 24: "*INSERT INSTRUCTIONS* bullet point list" -> fill in: steps to create a Gmail label, from Google's help pages

Which numbers?
```

Two unnumbered lines may sit between the list and the question: the
count of run-ons left out, and the one reminder (see Voice). Nothing
to report is one line: `No issues.` That is expected on many posts.

**Mechanical** is every item a spellchecker or a careful copyeditor
would mark: spelling, homophones (its/it's, whose/who's, their/there,
your/you're), doubled words, a missing apostrophe, a sentence that
lost a word. Dictation adds its own: a word that sounds like the one
he meant, and a product or feature name transcribed in lowercase. Two
more a spellchecker cannot make: a command or file name in prose that
the post elsewhere puts in code font, and an identifier named in prose
that the code block does not define.

**Structure** is how the post is built. `README.md` is the rule, and
anything under "Writing a Blog Post" that the post breaks is an item.
The ones that go wrong most:

* **Frontmatter:** `date` quoted and starting `YYYY-MM-DD`, every tag
  has a file in `src/content/tags/`, no key outside the blog schema in
  `src/content.config.ts`, and `<!--more-->` present and above the
  first code fence.
* **Headings:** the body starts at H2, a level is never skipped on the
  way down (an H4 sits under an H3), a section that belongs inside the
  one before it is one level deeper and not its sibling, and no
  heading breaks the pattern of the post's others (a trailing period,
  a different case).
* **Code:** an odd count of lines starting with three backticks, a
  fence with no language around what is plainly code, terminal output
  outside an `output` fence, a block the prose introduces as a named
  file that carries no `filename="..."`, a filename written any other
  way, and indentation other than 2 spaces.
* **Callouts:** a `:::callout` without its closing `:::`.
* **Images:** empty alt text, a path with no file under `public/`, an
  image that shares its paragraph with other text, and an `@` in the
  file name.
* **Links:** every internal link `/YYYY/slug/` resolves to
  `src/content/blog/slug.md` with a date starting `YYYY`.

**Run-ons** are sentences a reader loses the thread of: independent
clauses chained with and, so, but, or because until the first one is
forgotten, or two thoughts with no joint between them. A long sentence
that holds one thought, with or without a parenthetical, is his and is
not a run-on. The fix is a period at a joint he already spoke. The
and, but, or so that stood at the joint either opens the new sentence,
since that is how he opens sentences anyway, or drops out. Every other
word stays where it is: add no word, swap no word, reorder nothing,
and never join with a semicolon or a dash. A sentence that cannot be
saved by periods alone is a sense item instead. Report the five worst;
when there are more, say how many in one line after the list.

**Voice** flags a sentence only when it reads as generated rather
than like him: a tell from the list in `voice.md`, a shift in
register, a construction he never uses. He writes well, and a
well-made sentence is not a tell; what gives generated text away is
the pattern out of his register, not the quality. Say what
specifically reads as off, and show the sentence in his register in
the blockquote. At most one reminder per report, as an unnumbered line
after the list in the form "you usually ...", when the post departs
from something under "How he writes" in `voice.md`; omit it when
nothing stands out.

**Sense** holds at most three items, only where a reader would get
lost: a contradiction, a reference to something never introduced, a
setup with no payoff, a pronoun whose referent changed within a
sentence, one thing called by two names that a reader could take for
two things. Phrase each as a question, with one possible answer as the
rewrite in the blockquote. Naming the number puts that rewrite in;
answering the question puts his answer in. Rank and cut to three,
never append.

**Code** is read the way he reads it: he can see that a block would
not parse, or does not do what the prose says, without running it, and
so can you. Check each block against the sentences around it: the line
before promises one thing and the block does another, the prose names
a return value or a number the block does not produce, a step uses a
file or variable an earlier step never created or later renamed, the
prose explains a flag the command does not pass. Then check the blocks
against each other: an argument order that is wrong for that function,
an identifier that changes name between blocks, a variable used before
any block defines it. A version named in prose that disagrees with the
`context:` frontmatter is the same kind of error.

**Claims** are read against what you would say without looking
anything up, and the line is drawn at hedging. A claim is a fix only
when you would state the correction flatly, and only for a fact that
does not move: what a well-known function takes, what an exception is
called, what a term means. On this blog a `>` blockquote is his own
aside, never a quotation to attribute.

**Lookups** are the claims that move: a version number, a support
matrix, a package's current API, a quote, a statistic, a date, "the
docs say". These are lookups even when you are sure, because a
confident wrong answer there costs more than a check. What he reports
seeing or doing himself is his evidence, and how a product works in
general terms is a claim judged as above; neither is a lookup. Give
the line, the claim, and what it would be checked against. An
expectation goes in the line; it shows him your recall without
asserting it.

**Fill-ins** are lines that are a note to himself rather than part of
the post: `*INSERT INSTRUCTIONS*`, a TODO, a bracketed reminder, a
sentence addressed to the agent. The words after the marker are the
brief. Say what would be researched and where.

## After he answers

A number means act on that item. A number can come with a change
("3, but keep the so", "yes, and add the keyboard shortcut"); then his
version is what goes in, word for word where he gave words. That holds
for a drafted fill-in too. He edits between turns, so re-read the post
first and find each item by its quoted text, not its line number; when
the quote is gone, say so and leave that item. He reads everything
again after and may alter it, so nothing applied is announced as final
or defended. One line says which numbers went in.

* **A fix** goes into the file exactly as the report showed it: the
  text after `->`, or the blockquote. An item that showed no
  replacement has nothing to apply, so ask for his words.
* **A lookup** gets checked and reported in one line under the same
  number: the verdict, the source as a URL, and the corrected fact
  when the post is wrong. "Confirmed" is a verdict and gets its line.
  A correction becomes a new item with the next free number; it is not
  applied on the strength of the lookup.
* **A fill-in** gets researched, then drafted in chat under its
  number with its sources. It goes into the file, replacing the whole
  placeholder line, when he says yes to the draft; a bare yes covers
  every draft shown in the turn before it. Write it to the brief.
  Where the brief is silent, steps are bulleted with UI labels in
  bold, as `voice.md` has them. When the research contradicts a
  sentence in the post, say so under the draft as a new item with the
  next free number.

Do the web work in subagents, one per item and all launched together:
the Agent tool, `general-purpose`, model `sonnet`. Pages are large and
stay out of this conversation that way. Give each the claim or the
brief word for word. Ask for the verdict or the steps, the passage
quoted, and the URL it was fetched from, and tell it that a truncated
fetch gets rendered with the Playwright MCP before it reports. Cite
only a URL a fetch returned; a remembered URL is the kind of fact this
pass exists to check.

A UI label that no fetched source shows for the product and version in
the brief is not guessed. Ask him for a screenshot in the project
root, read it, and once the fill-in is in the file, delete that
screenshot by its exact name and say so.

## Calibration

* Nothing on the never-flag list in `voice.md` is an issue.
* Prefer a no-op to an uncertain flag, and never add an item to fill
  the list.
* Punctuation placement and colloquial grammar are his. Flag
  punctuation only for a missing apostrophe or an unclosed pair, and
  grammar only when the sentence is wrong or a run-on, not when it is
  loose.
* Opinions, predictions, advice, and judgment calls are never items,
  including ones stated flatly in the middle of technical prose. He is
  allowed to be sure.
* A different way to do the same thing is a preference, not a fix.
* Never suggest a change of tone or formality. Casual is the register.
* No scores, no praise, no summary of what the post is about.
* In your own text, including rewrites and fill-ins, no em dashes and
  no spaced hyphens. A rewrite of his sentence keeps the spaced
  hyphens he wrote.
