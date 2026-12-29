---
paths:
  - "tests/**"
  - "playwright.config.ts"
---

# Testing

A test is one page load, one piece of the site, one way of working
it, walked start to finish: focus the nav button, open the panel, move
inside, leave, close, reopen. The steps of that job are never separate
tests; `maxFailures: 1` stops the run at the first failed expect
either way, so splitting them buys a page load and nothing else. The
route sweep is the same unit on a page: one test per route runs every
check that load must pass.

What makes a second test:

* **A different input.** Keyboard, mouse, and touch each get their
  own, because each skips on a different fixture and a person notices
  "hover is broken" apart from "Tab is broken."
* **A different piece of the site.** The skip link, a nav panel, the
  copy button: never two controls in one test, even on one page.
* **A different page load.** A job that follows a link ends there; the
  new page is not the start of a second job in the same test.

The title says what a person would notice was broken, at a desktop
and a phone. A test that cannot name that does not get written, and a
title that needs "and also" across two controls is doing two tests'
work.

## Never tested

* **Geometry.** No `getBoundingClientRect`, baselines, gaps,
  alignment. That pins one day's math and fails on the next redesign
  without saying anything true.
* **Design choices.** Colors, spacing, DOM order, `alt=""`. The built
  site is the reference and the developer's eyes are the check.
* **Screenshots.** A Mac baseline fails on the Ubuntu runner: the same
  font files wrap at different words under FreeType.
* **Aria snapshots.** Every content edit fails them.

A computed style is asserted only when the style is the requirement
and the owning tool is blind to it. Prove that by breaking the thing
and running the tool; the comment names the blind spot.

## The tool that owns the concern

axe judges WCAG. A click judges a link. `request` judges bytes.
`DOMParser` judges XML. `getByRole` and `toHaveAccessibleName` judge
names. Nothing one of these owns gets a hand-rolled check.

## Writing one

* Fixtures are permanent posts, the comment saying why that post. A
  permanent post's values are known: assert the string or count the
  built page carries, never that two fields agree or that a count is
  above zero. A live page (CV, books, about, blog index) gets a shape
  check instead. Nothing goes in `src/content/` for a test.
* A new per-route check goes inside the sweep's one test in
  `tests/pages/all.spec.ts`.
* `test.skip(isMobile, "why")` or `hasTouch` only when one form factor
  cannot show the behavior.
* `expect(locator)` retries; `page.evaluate` only when no locator can
  ask. A test stops at its first failed expect and the run stops at
  its first failed test: never `expect.soft`, never a collected list
  of faults.
