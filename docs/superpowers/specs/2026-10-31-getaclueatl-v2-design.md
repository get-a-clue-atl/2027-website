# getaclueatl.com v2: PBS Kids 2006 design

Status: design, awaiting Vanessa’s approval. Written 2026-10-31.

## Intent

Get A Clue (GAC) is an all-day puzzle hunt across Atlanta, run every spring since 1989 by and for the Georgia Tech band community. getaclueatl.com is its front door. Version 1 (2025) was themed on *A Series of Unfortunate Events*. Version 2 is for the spring 2027 hunt, and the whole hunt lives in the world of PBS Kids circa 2005–06. The site should feel like landing on pbskids.org in 2006: the green patchwork, the sky with hanging show medallions, and the half-wheel of show faces you turn with orange arrows.

The site has three phases:

1. **Before the hunt.** Teams register, read the FAQ, and watch the countdown.
2. **Game day.** The Manual goes live as a PDF. Teams download it to phones in moving cars.
3. **After the hunt.** The site becomes the archive. The homepage wheel turns into the published clues, one slot per clue, the way the 2025 site now lists its thirteen clues.

## Goals

- The homepage is a faithful re-creation of the real 2006 pbskids.org layout, re-skinned for GAC.
- Every 2025 section carries over: Home, Register, FAQ, History, Manual, Countdown, Contact, Secrets, Research, and an easter egg in the Raven’s place. Clues is added after the hunt.
- The nav, header, and footer exist exactly once. The 2025 site pasted them into every page, and the copies drifted.
- Publishing a clue after the hunt, or adding a year to History, means adding or editing a markdown file. No code changes.
- Swapping placeholder show art for real art means dropping in an image file. No code changes.
- Every page is comfortable to use on a phone, and the Manual PDF is one tap away on game day.

## Non-goals

- Per-show page themes. Vanessa chose one shared house style for inside pages over dressing each page as its show (for example FAQ as Mister Rogers’ Neighborhood).
- Pixel-perfect copies of PBS assets. The layout is faithful; the art is our own placeholders until Vanessa swaps in real show art.
- Any backend, accounts, or CMS. Registration goes to a form service, as in 2025.
- Sound or autoplay audio. The 2006 site had sounds; this one stays silent. *Builder’s note: my call, not discussed.*

## Anti-goals (failure even if it technically works)

- The nav and footer are copy-pasted into page files again.
- Deploying needs a build step Vanessa has to run by hand.
- Pages are unreadable or untappable on a phone.
- The site leaks hunt content before the hunt. Before the hunt, the wheel holds nostalgia picks only, and the Manual and clues are not in any pushed commit.

## Constraints

- **Local only for now.** The repo lives at `~/Documents/git/gac-2027-website`. Nothing is pushed to GitHub until Vanessa says so.
- **Hosting target is GitHub Pages**, built with Jekyll by Pages itself. Use the `github-pages` gem locally so local previews match what Pages builds. Only plugins Pages supports.
- **Domain.** getaclueatl.com eventually points here. The 2025 README says the old site is served from surge.sh. Moving DNS is Vanessa’s job; the repo just needs a `CNAME` file when it goes live.
- **External scripts and fonts:** Google Fonts is fine. Avoid vendoring large libraries. The 2025 site vendored a 100 KB `leader-line.min.js` for the Research page; draw lines with inline SVG instead if Research still needs them.

## Decisions Vanessa made

| Topic | Decision |
|---|---|
| Theme scope | PBS Kids 2005–06 is the whole hunt’s theme, not just the site’s look. |
| Wheel contents | Real 2005-era PBS Kids shows sit on the wheel as doors to sections before the hunt. |
| Wheel after the hunt | The wheel becomes the clue archive, one slot per published clue. |
| Homepage layout | Option A: the real 2006 half-wheel rising out of the yellow button bar (see mockup). Not a single full wheel. |
| Inside pages | One PBS Kids house style for every inside page. Shows appear only as small mascots or icons. |
| Build | Jekyll on GitHub Pages. |
| Narrator | The GAC mascot host, a green head in the PBS Kids mascot style, greets visitors in speech bubbles. The homepage intro story is one of those bubbles. |
| Show art | Ship with drawn placeholders. Vanessa swaps in real art later. |
| Year | Spring 2027 hunt. Exact date not yet set. |
| Repo | New local repo, not on GitHub yet. |
| Manual | A PDF, published on game day. No offline web support needed. |
| 2025 clues | Out of scope. They already live, obfuscated, in the 2025 repo. |

## The homepage

Reference: the real pbskids.org in 2006, captured by Web Design Museum: <https://www.webdesignmuseum.org/uploaded/fullscreen/2006/pbs-kids-2006.png> (gallery: <https://www.webdesignmuseum.org/gallery/pbs-kids-in-2006>). The approved mockup is `docs/mockups/homepage-wheel.html`, card A. Open it in a browser; hovering a show updates the sun, and the arrows turn the wheel.

Top to bottom, matching the reference:

1. **Top strip.** Green patchwork. White chunky-caps links at the right: `COUNTDOWN · CONTACT · HELP` (Help goes to the FAQ).
2. **Sky band.** Pale cyan checker, puffy clouds, a small hot-air balloon at top left.
3. **GAC logo** where the PBS KIDS logo sat: a green circle head with “GAC” on top and Dash-style eyes, “ATL” beneath. *My call on the wording; Vanessa saw it in the mockup.*
4. **Three hanging medallions** on strings from the top strip: Register (“Get your library card”), the countdown (“XX days until clue #1”), and History (“Since 1989”).
5. **Dark green rolling hills.**
6. **The half-wheel.** Lime wedges with a darker green rim, rising out of the yellow bar. Show faces sit in small green circles around the rim. The bottom half of the wheel hides behind the yellow bar, so turning it rolls shows in and out from underneath. A yellow sun with a white rim sits in the center; it reads “SPIN THE WHEEL!” and shows the hovered show’s label. Yellow circles with orange curved arrows on either side turn the wheel one slot.
7. **Two corner circles** overlapping the bar: bottom-left “Meet Game Control” (a photo spot), bottom-right “GAC GO!” (a parody of the PBS Kids GO! button, linking to Register).
8. **Yellow bar** with three rounded buttons: REGISTER (blue), FAQ (red-orange), HISTORY (yellow).
9. **Lower patchwork** with three promo panels in the spot of the 2006 TeacherSource, PBS Parents, and Shop PBS panels: The GAC Manual, “GAC parents” (waivers, rules, what to pack), and Secrets.
10. **Footer.** The “Sponsored by” spot reads “Get A Clue is made possible by viewers like you.” Below it: `Privacy Policy | Terms of Use | getaclueatl.com © 1989–2027`.

**The mascot’s intro.** The homepage intro story appears as a speech bubble from the GAC mascot. Placement is the builder’s call; it must not cover the wheel or the bar. The story copy is Vanessa’s; ship placeholder copy in a cheerful 2006 PBS Kids host voice.

### Wheel slots before the hunt

*My call, shown to Vanessa in the mockup and playback without objection.* Each show opens one section:

| Show | Section |
|---|---|
| Arthur (library card) | Register |
| Mister Rogers’ Neighborhood | FAQ |
| Reading Rainbow | History |
| ZOOM (“send it to ZOOM!”) | Contact |
| Cyberchase | Secrets |
| Curious George | Research |
| Between the Lions | Manual |
| Clifford | the new easter egg replacing the Raven |
| the sun in the middle | Countdown |

### Wheel slots after the hunt

Each slot is one published clue, wearing the art of the show that clue was themed on, linking to that clue’s page. The 2025 hunt had thirteen (“Clue the First” through “Clue the End”). The wheel must handle whatever count is published. A plain list of clues on a Clues page backs it up.

## Inside pages (house style)

The approved mockup is `docs/mockups/inside-pages.html`, card A.

- Top strip with the GAC logo at left and the top links at right.
- Sky header with hills and the page title in white caps with a dark green outline.
- Yellow button bar with Home, Register, FAQ, History, Contact; the current page is highlighted.
- White rounded content panel with a thick green border and a drop shadow, on the green patchwork.
- FAQ-style content uses colored round “?” bullets cycling blue, red, yellow, purple.
- The GAC mascot can appear on inside pages with a speech bubble. *My guess; builder decides where it helps.*

## Visual tokens (from the reference and mockups)

| Token | Value |
|---|---|
| Patchwork greens | `#8fd21f`, `#7dbd18` |
| Sky checker | `#d4f8fc`, `#c3eef5` |
| Hills | `#2f8f1f` to `#1b6611` |
| Yellow bar and sun | `#fff200` |
| Wheel wedges and rim | `#b5e43c`, `#a1d22a`, rim `#86b814` |
| Arrow orange | `#f39200` |
| Button blue / red / yellow / purple | `#3aa6ef` / `#f04a1d` / `#f7d331` / `#8a4fd8` |
| Display font | Lilita One (Google Fonts), standing in for the 2006 chunky caps |
| Body font | Verdana, Tahoma, sans-serif (true to the era) |

## Sections

Source for carried-over content: <https://github.com/Vanessa-Vencill/gac-2025-website> (public). Fix the known 2025 bugs listed with each section.

- **Register.** Form posts to Formspree as in 2025 (endpoint `https://formspree.io/f/xdkaaooo`). Registrations go to whoever owns that form, so Vanessa confirms the endpoint before launch. Fields: team name, captain name, email, “team has an active GT Band member” discount box, “I am the team captain, contact me for payment” box, “I agree to pay by the deadline” box. 2025 bugs: all three checkboxes shared one `id` and all were `required`, so teams without a band member couldn’t submit. Only the payment agreement should be required.
- **FAQ.** Carry over the 2025 questions (what GAC is, when, where, cost, finding a team, vehicles, kind of clues, hints and skipping, how to win, who are you), rewritten in the PBS Kids voice. 2025 bugs: it said the 2025 hunt was in 2024, and the email link was misspelled `getalclueatl@gmail.com`.
- **History.** Source of truth is `gac-history-original.md` from the 2025 repo, copied in unchanged as a starting point. It runs from 1989 to 2025 with `### YEAR: title` headings and **Opening Clue** / **Memorable Clues** paragraphs. Adding a year means editing markdown. Presentation inside the house style is the builder’s call. The 2025 Python renderer and its twelve generated pages are retired.
- **Manual.** A placeholder before the hunt (“available when the hunt begins”). On game day the page offers the Manual PDF as a big, obvious download, and the PDF file itself is committed and pushed that morning. After the hunt it stays up.
- **Countdown.** Days until the hunt date from config. The sun on the homepage and the hanging medallion link here.
- **Contact.** Instagram `getaclueatl`, X `getaclueatl`, Bluesky `getaclue.bsky.social`, email `getaclueatl@gmail.com`. Replace the 2025 Raven icon with the Clifford easter egg.
- **Secrets.** The 2025 page scattered notebook-paper notes that linked to other pages, and one note carried a real hint about the first clue. Reimagine it in the PBS Kids world, behind Cyberchase. Content is Vanessa’s; ship placeholders.
- **Research.** The 2025 page drew a Greek-letter family tree that was random on every load. Reimagine it behind Curious George. Content is Vanessa’s; ship placeholders.
- **Clifford easter egg.** Replaces the 2025 “Please, don’t send a raven” page. Content is Vanessa’s; ship a placeholder.
- **Easter-egg rules** for Secrets, Research, and Clifford. *My call.* Their content comes from data files with nothing random, so Vanessa can fill them with real hints or pure flavor and get the same page every load. They stay off the main nav, as in 2025: reachable from the wheel, the Secrets promo panel, and links between each other.
- **Clues (after the hunt).** One markdown file per clue. Each clue page holds the clue’s show, title, and content (images and text). A clue file exists only on a branch that isn’t pushed until after the hunt, so a file’s presence means it is published.
- **Homepage links outside the sections.** *My call.* The “GAC parents” promo panel and the “Meet Game Control” circle link to FAQ answers (rules, waivers, packing; who runs the hunt). If a real waiver form exists, its URL is one config value.

## Phases and publishing

*My call; Vanessa can override.*

- **One phase setting** in config, flipped by Vanessa with a one-line edit: `before`, `game`, or `after`. Every phase-dependent element reads it. Before: Register is open, the countdown runs, the Manual is a placeholder. Game: registration is closed, the Manual PDF is linked. After: the wheel shows clues, REGISTER becomes CLUES in the yellow bar and medallion, the countdown medallion and sun point at the clues.
- **Publishing is a push.** GitHub Pages rebuilds only on push, and a free Pages site needs a public repo, so anything committed to the pushed branch is public. The Manual PDF and clue files wait on a local branch and are merged and pushed at the moment they should go live. No scheduled jobs, no browser-side gating.

## Data and config

All hunt facts live in one place so the copy never disagrees with itself: the hunt date and year, registration open and close dates, fee and discount text, start location name and map link, the form endpoint, and contact handles. Use placeholders clearly marked `TBD` until Vanessa supplies real values.

The pre-hunt wheel reads a small data list (show, label, link, art path). The post-hunt wheel reads the clue files. How the wheel switches modes is the builder’s call, but it must be a one-line change or automatic once clues exist.

## Placeholder art

Every show face, medallion image, the Game Control photo, and the mascot ship as simple drawn stand-ins. Each image slot has a documented file path and size, so Vanessa can drop in real art and nothing else changes. Keep that list in the repo.

## Phones

*My call; Vanessa confirmed it in playback.* The homepage scales down as one picture, keeping the 2006 composition. Inside pages reflow to a single column. Text and tap targets must stay usable at phone width. Where the scaled homepage would make the yellow-bar buttons or top links too small to read or tap, they move out of the picture into a normal-size bar.

## Accessibility

Wheel slots are real links with readable names and are reachable by keyboard. The arrows are buttons. Turning animations respect reduced-motion settings. Every main section (Home, Register, FAQ, History, Manual, Countdown, Contact, and Clues after the hunt) is reachable without the wheel, through the yellow bar, top links, medallions, and promo panels. The easter eggs are deliberately not.

## Left to the builder

- Wheel geometry, slot count, and how the wheel handles clue counts that aren’t a neat fraction of the circle.
- How History is presented inside the house style.
- Exact placeholder copy, in a cheerful 2006 PBS Kids host voice.
- Where the mascot’s speech bubbles sit on each page.
- Whether Privacy Policy and Terms of Use are joke pages, easter eggs, or plain text.
- Jekyll structure: layouts, includes, collections, data files.
