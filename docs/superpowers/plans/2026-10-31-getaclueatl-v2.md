# getaclueatl.com v2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the 2027 Get A Clue site as a Jekyll site themed on the 2006 pbskids.org homepage, with a data-driven half-wheel that holds section doors before the hunt and the published clues after it.

**Architecture:** One Jekyll layout owns the chrome (top strip, logo, top links, footer); a second layout owns the inside-page house style (sky header, yellow nav, white panel). Every phase-dependent element reads one `phase` setting through `_data/phases.yml`. Tests build a throwaway copy of the site with config overrides and fixture files, then assert on the generated HTML with Nokogiri; the one piece of real JS logic (countdown) is tested with Node's built-in runner.

**Tech Stack:** Ruby 3.4.7 (asdf), `github-pages` gem 232 (Jekyll 3.10.0, kramdown), Minitest + Nokogiri + Rake for tests, vanilla ES-module JS, Node's `node --test`.

**Spec:** `docs/superpowers/specs/2026-10-31-getaclueatl-v2-design.md`. Visual reference: `docs/mockups/homepage-wheel.html` (card A) and `docs/mockups/inside-pages.html`. Port positions, sizes, and colors from those mockups rather than re-deriving them.

## Global Constraints

- Ruby `3.4.7` pinned in `.tool-versions`; `gem "github-pages", "~> 232", group: :jekyll_plugins`. No custom Ruby plugins and no plugins outside the GitHub Pages whitelist.
- No JS libraries. Vanilla JS only. No `Math.random` anywhere.
- Display font Lilita One (Google Fonts); body font `Verdana, Tahoma, sans-serif`.
- Colors from the spec’s token table, defined once as CSS custom properties in `assets/css/site.css`: patchwork `#8fd21f`/`#7dbd18`, sky `#d4f8fc`/`#c3eef5`, hills `#2f8f1f`→`#1b6611`, yellow `#fff200`, wedges `#b5e43c`/`#a1d22a`, rim `#86b814`, arrow orange `#f39200`, buttons blue `#3aa6ef`, red `#f04a1d`, yellow `#f7d331`, purple `#8a4fd8`.
- Top links, exact: `COUNTDOWN · CONTACT · HELP` linking `/countdown/`, `/contact/`, `/faq/`.
- Footer, exact: “Get A Clue is made possible by viewers like you.” and `Privacy Policy | Terms of Use | getaclueatl.com © 1989–{{ site.hunt.year }}`.
- Copy voice: a cheerful 2006 PBS Kids host; the GAC mascot speaks in speech bubbles. Unknown hunt facts render as friendly “coming soon” text, never the literal string `TBD`.
- Nothing is pushed and no git remote is added. `assets/manual.pdf` and `_clues/*.md` are never committed to `main`.
- `permalink: pretty`, so pages live at `/register/`, `/faq/`, and so on.
- Test command for every task: `bundle exec rake test` (runs Minitest, then `node --test test/js/`).

## Review Focus

1. **Hunt date still `TBD` or malformed** (`"2027-02-30"`): countdown shows `SOON!`, FAQ says “Spring 2027, exact date coming soon,” nothing shows `NaN` or `Invalid Date`. Tests in Task 2 and Task 3.
2. **Phase flipped to `after` with zero clue files**: the wheel falls back to the show doors and `/clues/` says clues are coming. Tests in Task 7 and Task 8.
3. **Phase typo** (`During`, `gameday`): the test suite fails before anything is pushed. Test in Task 1.
4. **Real art dropped in with any extension, or missing**: an `<img>` when `assets/art/<slug>.*` exists, otherwise the emoji stand-in; never a broken image. Test in Task 2.
5. **Phase `game` but the Manual PDF wasn’t committed**: the Manual page says it’s arriving any minute instead of linking a 404. Test in Task 4.

---

### Task 1: Toolchain, chrome layout, and test harness

**Files:**
- Create: `.tool-versions`, `Gemfile`, `Rakefile`, `.gitignore`, `_config.yml`, `_layouts/default.html`, `assets/css/site.css`, `index.html` (stub), `test/test_helper.rb`, `test/chrome_test.rb`

**Interfaces:**
- Produces:
  - `_config.yml` keys (all later tasks read these): `title`, `url: https://getaclueatl.com`, `permalink: pretty`, `phase: before`, `hunt: {year: 2027, date: "TBD", start_time: "TBD", location_name: "TBD", location_map_url: ""}`, `registration: {opens: "TBD", closes: "TBD", fee: "$50 per team", discount: "Teams with an active Georgia Tech Marching Band member get 20% off.", form_endpoint: "https://formspree.io/f/xdkaaooo", waiver_url: ""}`, `manual_pdf: /assets/manual.pdf`, `contact: {email: getaclueatl@gmail.com, instagram: getaclueatl, x: getaclueatl, bluesky: getaclue.bsky.social}`, `kramdown: {toc_levels: "3"}`, `exclude: [docs, test, Gemfile, Gemfile.lock, Rakefile, README.md, .tool-versions, vendor]`. Put a `# TBD: confirm for 2027` comment on `fee`, `discount`, and `form_endpoint`.
  - `_layouts/default.html`: full HTML document; reads `page.title`, `page.css` (optional extra stylesheet path), `page.body_class`; renders `a.logo[href="/"]` (CSS-drawn GAC head, “ATL” beneath), `nav.toplinks`, `{{ content }}`, `footer`.
  - `Site.build(config: Hash = {}, files: Hash = {}) -> String` (absolute path of the built `_site`) and `Site.html(dest, url_path) -> Nokogiri::HTML::Document` in `test/test_helper.rb`.

- [ ] **Step 1: Set up Ruby and gems**

Write `.tool-versions` (`ruby 3.4.7`) and `Gemfile` (`github-pages ~> 232` in `:jekyll_plugins`; `minitest` and `rake` in `:test`). Run `bundle install`.
Expected: `Bundle complete!`. If a later build complains about a missing default gem (`csv`, `base64`, `bigdecimal`, `logger`), add it to the Gemfile.

- [ ] **Step 2: Write `Rakefile` and `test/test_helper.rb`**

`Rakefile`: a `Rake::TestTask` named `test_site` (libs `test`, pattern `test/**/*_test.rb`), a `test_js` task running `sh "node --test test/js/"`, and `task test: %i[test_site test_js]`, `task default: :test`. Until Task 3 adds `test/js/`, guard `test_js` to skip when the directory is missing.

`Site.build` copies every top-level entry of the repo except `.git`, `_site`, `.jekyll-cache`, `vendor` into a `Dir.mktmpdir`, writes each `files` entry (relative path ⇒ content) into the copy, writes `config` as `_test_overrides.yml`, then runs `bundle exec jekyll build --quiet --source <copy> --destination <copy>/_site --config <copy>/_config.yml,<copy>/_test_overrides.yml` (raise on failure). Memoize on `[config, files]` so repeated calls in one run build once. `Site.html` maps `"/faq/"` to `<dest>/faq/index.html` and `"/"` to `<dest>/index.html`.

- [ ] **Step 3: Write the failing test `test/chrome_test.rb`**

```ruby
require "test_helper"

class ChromeTest < Minitest::Test
  def doc = Site.html(Site.build, "/")

  def test_top_links
    links = doc.css("nav.toplinks a").map { [_1.text.strip, _1["href"]] }
    assert_equal [["COUNTDOWN", "/countdown/"], ["CONTACT", "/contact/"], ["HELP", "/faq/"]], links
  end

  def test_footer_copy_and_links
    text = doc.at_css("footer").text.gsub(/\s+/, " ")
    assert_includes text, "Get A Clue is made possible by viewers like you."
    assert_includes text, "getaclueatl.com © 1989–2027"
    assert_equal ["/fine-print/#privacy", "/fine-print/#terms"], doc.css("footer a").map { _1["href"] }
  end

  def test_logo_links_home
    assert_equal "/", doc.at_css("a.logo")["href"]
  end

  def test_committed_phase_is_valid # Review Focus 3
    phase = YAML.load_file(File.join(Site::ROOT, "_config.yml"))["phase"]
    assert_includes %w[before game after], phase
  end
end
```

- [ ] **Step 4: Run it to see it fail**

Run: `bundle exec rake test`
Expected: FAIL (no layout, so `nav.toplinks` is missing).

- [ ] **Step 5: Implement `_config.yml`, `_layouts/default.html`, `assets/css/site.css`, and a stub `index.html`**

`site.css` holds the color tokens, fonts, top strip (patchwork via `repeating-conic-gradient`, as in the mockup), logo head, top links, and footer. Load Lilita One from Google Fonts in the layout head. `index.html` is just front matter (`layout: default`, `title: Get A Clue 2027`) for now. `.gitignore`: `_site/`, `.jekyll-cache/`, `.bundle/`, `vendor/`.

- [ ] **Step 6: Run the tests to see them pass**

Run: `bundle exec rake test`
Expected: 4 runs, 0 failures.

- [ ] **Step 7: Commit**

```bash
git add .tool-versions Gemfile Gemfile.lock Rakefile .gitignore _config.yml _layouts/default.html assets/css/site.css index.html test/
git commit -m "Add Jekyll toolchain, chrome layout, and test harness"
```

---

### Task 2: Inside-page house style, phases, art and mascot, FAQ, fine print

**Files:**
- Create: `_data/phases.yml`, `_layouts/page.html`, `_includes/art.html`, `_includes/mascot.html`, `_includes/hunt-date.html`, `faq.md`, `fine-print.md`, `test/page_test.rb`
- Modify: `assets/css/site.css` (house-style rules)

**Interfaces:**
- Consumes: Task 1 config keys and `default` layout.
- Produces:
  - `_data/phases.yml`, exactly these keys per phase:
    ```yaml
    before: {primary_label: REGISTER, primary_url: /register/, primary_blurb: "Get your library card!", countdown_url: /countdown/, countdown_text: ""}
    game:   {primary_label: MANUAL,   primary_url: /manual/,   primary_blurb: "Download it now!",       countdown_url: /manual/,    countdown_text: "TODAY!"}
    after:  {primary_label: CLUES,    primary_url: /clues/,    primary_blurb: "Every clue from 2027",   countdown_url: /clues/,     countdown_text: "SEE THE CLUES"}
    ```
    Read as `{% assign p = site.data.phases[site.phase] %}`.
  - `_layouts/page.html` (layout `default`): sky header `h1.sky-title` with `page.title`; `nav.yellow-nav` with HOME `/`, `p.primary_label` `p.primary_url`, FAQ `/faq/`, HISTORY `/history/`, CONTACT `/contact/`, marking the current one `aria-current="page"`; `main.panel` with `{{ content }}`.
  - `{% include art.html slug="arthur" emoji="📚" alt="Arthur" %}` ⇒ `<img class="art" src="/assets/art/arthur.<ext>" alt="Arthur">` if a static file with basename `arthur` exists under `/assets/art/` (any extension), else `<span class="art-emoji" role="img" aria-label="Arthur">📚</span>`. Find it with `site.static_files | where_exp: "f", "f.basename == include.slug"` filtered to paths containing `/assets/art/`.
  - `{% include mascot.html text="…" %}` ⇒ `div.mascot` holding `art.html` with `slug="mascot"` (emoji fallback 🟢 is fine, or the CSS head) and `p.bubble` with the text.
  - `{% include hunt-date.html %}` ⇒ `April 3, 2027` (`date: "%B %-d, %Y"`) when `site.hunt.date` is a date, else `Spring 2027, exact date coming soon`.

- [ ] **Step 1: Write the failing test `test/page_test.rb`**

```ruby
require "test_helper"

class PageTest < Minitest::Test
  def faq(**opts) = Site.html(Site.build(**opts), "/faq/")

  def test_house_style_frame
    d = faq
    assert_equal "Ask Game Control", d.at_css("h1.sky-title").text.strip
    assert_equal [["HOME", "/"], ["REGISTER", "/register/"], ["FAQ", "/faq/"], ["HISTORY", "/history/"], ["CONTACT", "/contact/"]],
                 d.css("nav.yellow-nav a").map { [_1.text.strip, _1["href"]] }
    assert_equal "/faq/", d.at_css('nav.yellow-nav a[aria-current="page"]')["href"]
    assert d.at_css("main.panel")
  end

  def test_primary_button_follows_phase
    assert_equal ["MANUAL", "/manual/"], faq(config: {"phase" => "game"}).css("nav.yellow-nav a")[1].then { [_1.text.strip, _1["href"]] }
    assert_equal ["CLUES", "/clues/"],   faq(config: {"phase" => "after"}).css("nav.yellow-nav a")[1].then { [_1.text.strip, _1["href"]] }
  end

  def test_faq_anchors_and_email
    d = faq
    assert d.at_css("#parents"), "GAC parents panel links here"
    assert d.at_css("#game-control"), "Meet Game Control links here"
    assert_equal ["mailto:getaclueatl@gmail.com"], d.css('a[href^="mailto:"]').map { _1["href"] }.uniq
    refute_includes d.text, "2024"
  end

  def test_hunt_date_tbd_and_set # Review Focus 1
    assert_includes faq.text, "Spring 2027, exact date coming soon"
    refute_includes faq.at_css("main").text, "TBD"
    assert_includes faq(config: {"hunt" => {"year" => 2027, "date" => "2027-04-03"}}).text, "April 3, 2027"
  end

  def test_art_falls_back_to_emoji_and_uses_any_extension # Review Focus 4
    assert faq.at_css(".mascot .art-emoji")
    with_art = faq(files: {"assets/art/mascot.jpg" => "jpg"})
    assert_equal "/assets/art/mascot.jpg", with_art.at_css(".mascot img.art")["src"]
  end

  def test_fine_print_anchors
    d = Site.html(Site.build, "/fine-print/")
    assert d.at_css("#privacy") && d.at_css("#terms")
  end
end
```

Note: config overrides replace whole top-level hashes, so the date test passes all of `hunt`.

- [ ] **Step 2: Run it to see it fail**

Run: `bundle exec rake test`
Expected: FAIL (no `/faq/`).

- [ ] **Step 3: Implement the layout, includes, phases data, and CSS**

Port the house style from `docs/mockups/inside-pages.html`: sky header with hills and outlined title, yellow nav buttons cycling green/blue/red/yellow/purple, white rounded panel with the thick green border and drop shadow. Inside pages reflow to one column on narrow screens.

- [ ] **Step 4: Write `faq.md` and `fine-print.md`**

`faq.md`: `layout: page`, `title: Ask Game Control`, a mascot bubble at the top. Carry over the 2025 questions in the PBS Kids host voice: what GAC is; when (uses `hunt-date.html` and `site.hunt.start_time`); where (`site.hunt.location_name`, coming soon if TBD); cost (`site.registration.fee`, `site.registration.discount`); no team (mailto `site.contact.email`); vehicles (anything legal with enough seatbelts); what clues are like (hints exist, you can skip); how to win (finish first with bonuses; winners host next year); `{#parents}` rules, waivers (link `site.registration.waiver_url` only if non-empty), what to pack; `{#game-control}` who runs the hunt. Questions use the colored round “?” bullets from the mockup. `fine-print.md`: `title: The Fine Print`, two short joke sections `{#privacy}` and `{#terms}` (“Always ask a grown-up before puzzling.”).

- [ ] **Step 5: Run the tests to see them pass**

Run: `bundle exec rake test`
Expected: 0 failures.

- [ ] **Step 6: Commit**

```bash
git add _data/phases.yml _layouts/page.html _includes/ faq.md fine-print.md assets/css/site.css test/page_test.rb
git commit -m "Add house-style page layout, phases, art fallback, FAQ"
```

---

### Task 3: Countdown

**Files:**
- Create: `assets/js/countdown.mjs`, `test/js/countdown.test.mjs`, `countdown.html`, `test/countdown_test.rb`

**Interfaces:**
- Consumes: `hunt-date.html`, `site.data.phases`.
- Produces:
  - `export function daysUntil(dateISO: string, now: Date): number | null` — whole calendar days from `now`’s local date to the target local date; negative after it; `null` unless `dateISO` is a real `YYYY-MM-DD` date.
  - `export function countdownText(days: number | null): string`.
  - On load in a browser, fills every `[data-countdown]` element with `countdownText(daysUntil(el.dataset.countdown, new Date()))`.

- [ ] **Step 1: Write the failing JS test `test/js/countdown.test.mjs`**

```js
import { test } from "node:test";
import assert from "node:assert/strict";
import { daysUntil, countdownText } from "../../assets/js/countdown.mjs";

test("counts calendar days, ignoring time of day", () => {
  assert.equal(daysUntil("2027-04-03", new Date(2027, 3, 1, 12)), 2);
  assert.equal(daysUntil("2027-04-03", new Date(2027, 3, 2, 23, 59)), 1);
  assert.equal(daysUntil("2027-04-03", new Date(2027, 3, 3, 18)), 0);
  assert.equal(daysUntil("2027-04-03", new Date(2027, 3, 5, 9)), -2);
  assert.equal(daysUntil("2027-03-15", new Date(2027, 2, 13, 12)), 2); // across the DST change
});

test("rejects missing or impossible dates", () => { // Review Focus 1
  for (const bad of ["TBD", "", undefined, "2027-02-30", "2027-13-01", "April 3"]) {
    assert.equal(daysUntil(bad, new Date(2027, 0, 1)), null);
  }
});

test("labels", () => {
  assert.equal(countdownText(null), "SOON!");
  assert.equal(countdownText(0), "TODAY!");
  assert.equal(countdownText(1), "1 DAY");
  assert.equal(countdownText(12), "12 DAYS");
  assert.equal(countdownText(-3), "DONE!");
});
```

- [ ] **Step 2: Run it to see it fail**

Run: `bundle exec rake test`
Expected: FAIL (module not found).

- [ ] **Step 3: Implement `assets/js/countdown.mjs`**

Validate with `/^\d{4}-\d{2}-\d{2}$/`, build `new Date(y, m - 1, d)`, and reject it unless the year, month, and day round-trip. Difference is `Math.round((target - todayMidnight) / 86_400_000)`, where rounding absorbs DST hours. Guard the browser auto-run with `typeof document !== "undefined"`.

- [ ] **Step 4: Run it to see it pass**

Run: `bundle exec rake test`
Expected: the Node tests pass.

- [ ] **Step 5: Write the failing page test `test/countdown_test.rb`**

```ruby
require "test_helper"

class CountdownTest < Minitest::Test
  def page(**o) = Site.html(Site.build(**o), "/countdown/")

  def test_before_runs_the_countdown
    d = page
    assert_equal "TBD", d.at_css("[data-countdown]")["data-countdown"]
    assert_equal "SOON!", d.at_css("[data-countdown]").text.strip
    assert d.at_css('script[type="module"][src="/assets/js/countdown.mjs"]')
    assert_includes d.text, "Spring 2027, exact date coming soon"
  end

  def test_game_and_after
    assert_includes page(config: {"phase" => "game"}).text, "TODAY!"
    assert page(config: {"phase" => "after"}).at_css('a[href="/clues/"]')
  end
end
```

- [ ] **Step 6: Run it to see it fail, implement `countdown.html`, run it to see it pass**

`countdown.html`: `layout: page`, `title: Countdown`. In `before`, a giant sun-yellow number `span[data-countdown="{{ site.hunt.date }}"]` showing `SOON!` until the JS replaces it, the label “days until clue #1,” and `hunt-date.html`. In `game`, it shows `p.countdown_text` and links the Manual. In `after`, it links `/clues/`.
Run: `bundle exec rake test`
Expected: 0 failures.

- [ ] **Step 7: Commit**

```bash
git add assets/js/countdown.mjs test/js countdown.html test/countdown_test.rb
git commit -m "Add countdown with tested day math"
```

---

### Task 4: Register, Manual, Contact

**Files:**
- Create: `register.html`, `manual.html`, `contact.html`, `test/sections_test.rb`
- Modify: `assets/css/site.css` (form and button styles)

**Interfaces:**
- Consumes: `page` layout, `site.registration`, `site.manual_pdf`, `site.contact`, `art.html`.

- [ ] **Step 1: Write the failing test `test/sections_test.rb`**

```ruby
require "test_helper"

class SectionsTest < Minitest::Test
  def html(path, **o) = Site.html(Site.build(**o), path)

  def test_register_form_before
    d = html("/register/")
    form = d.at_css("form")
    assert_equal "https://formspree.io/f/xdkaaooo", form["action"]
    assert_equal "post", form["method"].downcase
    required = form.css("[required]").map { _1["name"] }
    assert_equal %w[team-name captain-name email agree-to-pay], required
    assert_equal "email", form.at_css('[name="email"]')["type"]
    %w[band-member captain-payment].each { |n| refute form.at_css(%([name="#{n}"]))["required"], "#{n} must be optional" }
    ids = form.css("[id]").map { _1["id"] }
    assert_equal ids.uniq, ids, "2025 bug: checkboxes shared one id"
    form.css("label[for]").each { |l| assert form.at_css("##{l['for']}"), "label for=#{l['for']} has no input" }
    assert_includes d.text, "$50 per team"
  end

  def test_register_closed_after_before
    %w[game after].each do |ph|
      d = html("/register/", config: {"phase" => ph})
      assert_nil d.at_css("form")
      assert_includes d.text, "Registration is closed"
    end
  end

  def test_manual_by_phase # Review Focus 5
    assert_nil html("/manual/").at_css('a[href$=".pdf"]')
    assert_includes html("/manual/").text, "available when the hunt begins"
    missing = html("/manual/", config: {"phase" => "game"})
    assert_nil missing.at_css('a[href$=".pdf"]')
    assert_includes missing.text, "arriving any minute"
    ready = html("/manual/", config: {"phase" => "game"}, files: {"assets/manual.pdf" => "%PDF-1.4"})
    assert ready.at_css('a[href="/assets/manual.pdf"][download]')
  end

  def test_contact_links
    hrefs = html("/contact/").css("main a").map { _1["href"] }
    %w[https://instagram.com/getaclueatl https://x.com/getaclueatl https://bsky.app/profile/getaclue.bsky.social
       mailto:getaclueatl@gmail.com /clifford/].each { assert_includes hrefs, _1 }
  end
end
```

- [ ] **Step 2: Run it to see it fail**

Run: `bundle exec rake test`
Expected: FAIL.

- [ ] **Step 3: Implement the three pages**

`register.html` (`title: Register`, Arthur library-card flavor in the mascot bubble): opens and closes dates, fee, and discount from config. Form fields in this order: `team-name`, `captain-name`, `email`, checkbox `band-member` (“My team has an active GT Band member”), checkbox `captain-payment` (“I’m the captain, contact me for payment”), checkbox `agree-to-pay` (“I agree to pay by the deadline,” required). Below it, the 2025 note that every player signs a waiver. When `site.phase != "before"`, there is no form, just “Registration is closed” and a link to the primary page.
`manual.html` (`title: The GAC Manual`): `before` says it’s “available when the hunt begins.” Otherwise, if `site.static_files` has a file whose `path == site.manual_pdf`, show a big yellow `a[download]` button to it; else “The Manual is arriving any minute. Refresh soon!”
`contact.html` (`title: Send It to Game Control`, ZOOM flavor): one big colored button per channel built from `site.contact`, plus a Clifford button to `/clifford/` in the Raven’s old spot.

- [ ] **Step 4: Run the tests to see them pass**

Run: `bundle exec rake test`
Expected: 0 failures.

- [ ] **Step 5: Commit**

```bash
git add register.html manual.html contact.html assets/css/site.css test/sections_test.rb
git commit -m "Add Register, Manual, and Contact pages"
```

---

### Task 5: History

**Files:**
- Create: `history.md`, `test/history_test.rb`
- Modify: `assets/css/site.css` (history styles)

**Interfaces:**
- Consumes: `page` layout, `mascot.html`.

- [ ] **Step 1: Write the failing test `test/history_test.rb`**

```ruby
require "test_helper"

class HistoryTest < Minitest::Test
  def test_every_year_is_in_the_index
    src = File.read(File.join(Site::ROOT, "history.md"))
    headings = src.lines.count { _1.start_with?("### ") }
    assert_operator headings, :>=, 25
    d = Site.html(Site.build, "/history/")
    toc = d.css("#markdown-toc a")
    assert_equal headings, toc.size
    toc.each { |a| assert d.at_css(a["href"]), "#{a['href']} has no target" }
    assert_match(/\A1989/, d.at_css("main h3").text.strip)
  end
end
```

- [ ] **Step 2: Run it to see it fail**

Run: `bundle exec rake test`
Expected: FAIL.

- [ ] **Step 3: Create `history.md`**

Front matter: `layout: page`, `title: The History Books`. Then a mascot bubble with Reading Rainbow flavor (“But you don’t have to take my word for it…”), then `* TOC` / `{:toc}`, then the 2025 history file pasted unchanged:

```bash
gh api -H "Accept: application/vnd.github.raw" repos/Vanessa-Vencill/gac-2025-website/contents/gac-history-original.md
```

Style the TOC as a wrapping row of year chips and each `h3` as a colored year banner. If the build trips over `{{` or `{%` in the pasted text, wrap the body in `{% raw %}…{% endraw %}`, keeping `{:toc}` outside it.

- [ ] **Step 4: Run the tests to see them pass**

Run: `bundle exec rake test`
Expected: 0 failures.

- [ ] **Step 5: Commit**

```bash
git add history.md assets/css/site.css test/history_test.rb
git commit -m "Add History page from the 2025 history markdown"
```

---

### Task 6: Homepage scene (everything but the wheel)

**Files:**
- Modify: `index.html`
- Create: `assets/css/home.css`, `_includes/home-links.html`, `test/home_test.rb`

**Interfaces:**
- Consumes: `default` layout (`page.css: /assets/css/home.css`), `site.data.phases`, `mascot.html`, `art.html`, `countdown.mjs`.
- Produces: an empty `div.hub` positioned where the wheel’s center sits (top edge of the yellow bar), for Task 8. `{% include home-links.html %}` renders the three bar links (`p.primary_label`/`p.primary_url`, FAQ `/faq/`, HISTORY `/history/`) and is reused by the stage bar and the mobile bar.

- [ ] **Step 1: Write the failing test `test/home_test.rb`**

```ruby
require "test_helper"

class HomeTest < Minitest::Test
  def home(**o) = Site.html(Site.build(**o), "/")
  def pairs(nodes) = nodes.map { [_1.text.gsub(/\s+/, " ").strip, _1["href"]] }

  def test_scene_before
    d = home
    assert d.at_css(".stage .hub")
    assert_equal [["REGISTER", "/register/"], ["FAQ", "/faq/"], ["HISTORY", "/history/"]], pairs(d.css(".stage .bar a"))
    meds = d.css(".stage a.medallion")
    assert_equal ["/register/", "/countdown/", "/history/"], meds.map { _1["href"] }
    assert meds[1].at_css('[data-countdown="TBD"]')
    assert_equal "/register/", d.at_css(".stage a.go-circle")["href"]
    assert_equal "/faq/#game-control", d.at_css(".stage a.gc-circle")["href"]
  end

  def test_scene_after
    d = home(config: {"phase" => "after"})
    assert_equal ["CLUES", "/clues/"], pairs(d.css(".stage .bar a")).first
    assert_equal ["/clues/", "/clues/"], d.css(".stage a.medallion").first(2).map { _1["href"] }
    assert_includes d.css(".stage a.medallion")[1].text, "SEE THE CLUES"
  end

  def test_phone_bar_mirrors_stage_links # spec: phones
    d = home
    stage = d.css(".stage .bar a, nav.toplinks a").map { _1["href"] }
    assert_equal stage.sort, d.css(".mobile-bar a").map { _1["href"] }.sort
  end

  def test_below_the_picture
    d = home
    assert d.at_css(".intro .bubble") && d.at_css(".stage .intro").nil?, "intro sits outside the scaled picture"
    assert_equal ["/manual/", "/faq/#parents", "/secrets/"], d.css(".promos a").map { _1["href"] }
  end
end
```

- [ ] **Step 2: Run it to see it fail**

Run: `bundle exec rake test`
Expected: FAIL.

- [ ] **Step 3: Implement `index.html` and `home.css`**

Port card A of `docs/mockups/homepage-wheel.html` into classes: `.stage` (`container-type: inline-size`, `aspect-ratio: 1010 / 520`, max width 1010px, centered; the mockup’s top 74% down to the bottom of the yellow bar) containing sky, balloon, clouds, hills, three `a.medallion` on strings (primary: `p.primary_label` + `p.primary_blurb`; countdown: `span[data-countdown]` + “until clue #1” when `p.countdown_text` is empty, else `p.countdown_text`, linking `p.countdown_url`; history: “SINCE 1989”), `a.gc-circle` (“MEET GAME CONTROL”, `art.html slug="game-control" emoji="🎙️"`), `a.go-circle` (“GAC GO!” to `p.primary_url`), the empty `div.hub`, and `.bar` with `home-links.html`. Below the stage, in normal flow on the lower patchwork: `div.mobile-bar` (`home-links.html` plus the three top links; shown only under 640px, when `.stage .bar` and `nav.toplinks` hide), `div.intro` (`mascot.html` with placeholder intro copy, marked as a placeholder in an HTML comment), and `div.promos` with three links (The GAC Manual `/manual/`, GAC parents `/faq/#parents`, Secrets `/secrets/`). Load `countdown.mjs` as a module.

- [ ] **Step 4: Run the tests to see them pass**

Run: `bundle exec rake test`
Expected: 0 failures.

- [ ] **Step 5: Look at it**

Run `bundle exec jekyll serve` and open `http://127.0.0.1:4000/` beside `docs/mockups/homepage-wheel.html`, at 1280px and 375px wide.
Expected: it matches card A apart from the missing wheel, and at 375px the mobile bar shows readable buttons.

- [ ] **Step 6: Commit**

```bash
git add index.html assets/css/home.css _includes/home-links.html test/home_test.rb
git commit -m "Add the 2006 homepage scene"
```

---

### Task 7: Clues collection and pages

**Files:**
- Modify: `_config.yml` (`collections: {clues: {output: true, permalink: /clues/:name/}}`)
- Create: `_layouts/clue.html`, `clues.html`, `test/clues_test.rb`

**Interfaces:**
- Produces: clue front matter `title`, `order` (integer), `show` (display name), `slug` (art slug), `emoji` (fallback). The sorted list is `site.clues | sort: "order", "last"`. The wheel (Task 8) reads the same fields.

- [ ] **Step 1: Write the failing test `test/clues_test.rb`**

```ruby
require "test_helper"

class CluesTest < Minitest::Test
  CLUE = ->(title, order, show = "Arthur") { "---\ntitle: #{title}\n#{"order: #{order}\n" if order}show: #{show}\nslug: arthur\nemoji: \"📚\"\n---\nClue body for #{title}.\n" }
  FILES = {"_clues/second.md" => CLUE["Clue the Second", 2], "_clues/first.md" => CLUE["Clue the First", 1],
           "_clues/end.md" => CLUE["Clue the End", nil]}

  def test_index_lists_clues_in_order
    d = Site.html(Site.build(config: {"phase" => "after"}, files: FILES), "/clues/")
    assert_equal ["Clue the First", "Clue the Second", "Clue the End"], d.css("main li a").map { _1.text.strip }
    assert_equal "/clues/first/", d.at_css("main li a")["href"]
  end

  def test_clue_page
    d = Site.html(Site.build(config: {"phase" => "after"}, files: FILES), "/clues/first/")
    assert_equal "Clue the First", d.at_css("h1.sky-title").text.strip
    assert_includes d.text, "Clue body for Clue the First."
    assert d.at_css(".art-emoji")
  end

  def test_no_clues_yet # Review Focus 2
    assert_includes Site.html(Site.build(config: {"phase" => "after"}), "/clues/").text, "Clues appear here after the hunt"
  end
end
```

- [ ] **Step 2: Run it to see it fail, implement, run it to see it pass**

`_layouts/clue.html` (layout `page`) shows the show’s art and name above `{{ content }}`. `clues.html` (`title: The Clues`) lists clues in order, or shows “Clues appear here after the hunt!” when there are none.
Run: `bundle exec rake test`
Expected: 0 failures.

- [ ] **Step 3: Commit**

```bash
git add _config.yml _layouts/clue.html clues.html test/clues_test.rb
git commit -m "Add clues collection and pages"
```

---

### Task 8: The wheel

**Files:**
- Create: `_data/wheel.yml`, `_includes/wheel.html`, `assets/js/wheel.js`, `test/wheel_test.rb`
- Modify: `index.html` (`{% include wheel.html %}` inside `.hub`), `assets/css/home.css`

**Interfaces:**
- Consumes: Task 7 clue fields, `site.data.phases`, `art.html`, `div.hub` from Task 6.
- Produces: `_data/wheel.yml`, in this order, each with `show`, `label`, `url`, `slug`, `emoji`:
  Arthur / Register `/register/` 📚 · Mister Rogers / FAQ `/faq/` 👟 · Reading Rainbow / History `/history/` 🌈 · ZOOM / Contact `/contact/` ✉️ · Cyberchase / Secrets `/secrets/` 💻 · Curious George / Research `/research/` 🐵 · Between the Lions / Manual `/manual/` 🦁 · Clifford / A Surprise `/clifford/` 🐕. Slugs are the show names in kebab case.

**Slot rule (decided here):** items are the clues when `site.phase == "after"` and at least one clue exists, otherwise the wheel data. With `n` items, `repeat = ceil(12 / n)`, `total = n × repeat`, and slot `i` sits at angle `(i + 0.5) × 360 / total`, measured clockwise from straight up, holding item `i mod n`. Repeated slots (`i ≥ n`) get `aria-hidden="true"` and `tabindex="-1"`. Icon diameter is `min(5.4cqw, 86.4cqw / total)`.

- [ ] **Step 1: Write the failing test `test/wheel_test.rb`**

```ruby
require "test_helper"

class WheelTest < Minitest::Test
  def clues(n) = (1..n).to_h { ["_clues/c#{_1}.md", "---\ntitle: Clue #{_1}\norder: #{_1}\nshow: Arthur\nslug: arthur\nemoji: \"📚\"\n---\n"] }
  def wheel(**o) = Site.html(Site.build(**o), "/").at_css(".hub")
  def focusable(w) = w.css('a.ico:not([tabindex="-1"])')

  def test_before_shows_the_doors_twice
    w = wheel
    assert_equal 16, w.css(".slot").size
    assert_equal ["Arthur: Register", "Mister Rogers: FAQ", "Reading Rainbow: History", "ZOOM: Contact",
                  "Cyberchase: Secrets", "Curious George: Research", "Between the Lions: Manual", "Clifford: A Surprise"],
                 focusable(w).map { _1["aria-label"] }
    angles = w.css(".slot").map { _1["data-angle"].to_f }
    angles.each_with_index { |a, i| assert_in_delta (i + 0.5) * 22.5, a, 0.01 }
  end

  def test_after_uses_clues_at_any_count
    { 13 => 13, 3 => 12, 20 => 20 }.each do |n, total|
      w = wheel(config: {"phase" => "after"}, files: clues(n))
      assert_equal total, w.css(".slot").size, "#{n} clues"
      assert_equal n, focusable(w).size
      assert_equal "/clues/c1/", focusable(w).first["href"]
    end
  end

  def test_after_with_no_clues_falls_back_to_doors # Review Focus 2
    assert_equal 16, wheel(config: {"phase" => "after"}).css(".slot").size
  end

  def test_controls_are_accessible
    w = wheel
    assert_equal ["Turn the wheel left", "Turn the wheel right"], w.css("button.arrow").map { _1["aria-label"] }
    assert_equal "/countdown/", w.at_css("a.sun")["href"]
    assert_equal "SPIN THE WHEEL!", w.at_css(".sun-label").text.strip
    assert_includes File.read(File.join(Site::ROOT, "assets/css/home.css")), "prefers-reduced-motion"
  end
end
```

- [ ] **Step 2: Run it to see it fail**

Run: `bundle exec rake test`
Expected: FAIL.

- [ ] **Step 3: Implement `_data/wheel.yml`, `_includes/wheel.html`, and the wheel CSS**

Markup per slot: `div.slot[data-angle][style="transform: rotate(<angle>deg) translateY(-16cqw)"] > a.ico[href][aria-label="<show>: <label or title>"]` wrapping `art.html`. The `.wheel` carries `data-step="<360/total>"`. The wheel visuals (conic wedges, rim, sun, arrows) come from card A of the mockup, and the bottom half hides behind the yellow bar by z-order exactly as there. Add `@media (prefers-reduced-motion: reduce) { .wheel { transition: none; } }`.

- [ ] **Step 4: Implement `assets/js/wheel.js`**

The arrow buttons rotate `.wheel` by ∓/± `data-step` degrees. Hover or focus on an `a.ico` sets `.sun-label` to its upper-cased `aria-label`, and leaving or blurring restores “SPIN THE WHEEL!”. Focusing a slot rotates the wheel to `-data-angle` so a keyboard user never lands on a show hidden under the bar. Load it with `defer` on the homepage.

- [ ] **Step 5: Run the tests to see them pass**

Run: `bundle exec rake test`
Expected: 0 failures.

- [ ] **Step 6: Look at it**

Run `bundle exec jekyll serve`, compare against card A, click both arrows, Tab through the wheel, and hover a show. Then build once with `phase: after` and 13 throwaway files in `_clues/` (deleted afterward, never committed) to see the clue wheel.
Expected: it turns smoothly, the sun follows hover and focus, and the clue wheel looks evenly spaced.

- [ ] **Step 7: Commit**

```bash
git add _data/wheel.yml _includes/wheel.html assets/js/wheel.js assets/css/home.css index.html test/wheel_test.rb
git commit -m "Add the data-driven show wheel"
```

---

### Task 9: Easter eggs (Secrets, Research, Clifford)

**Files:**
- Create: `_data/secrets.yml`, `_data/research.yml`, `secrets.html`, `research.html`, `clifford.html`, `test/eggs_test.rb`
- Modify: `assets/css/site.css`

**Interfaces:**
- Produces: `_data/secrets.yml`, a list of `{text, url, tilt}` (tilt in degrees). `_data/research.yml` has `nodes: [{id, label, x, y}]` (x and y in a 0–100 viewBox) and `edges: [[from_id, to_id]]`. Both ship with placeholder content flagged in a YAML comment as Vanessa’s to replace.

- [ ] **Step 1: Write the failing test `test/eggs_test.rb`**

```ruby
require "test_helper"

class EggsTest < Minitest::Test
  def data(name) = YAML.load_file(File.join(Site::ROOT, "_data/#{name}.yml"))
  def html(path) = Site.html(Site.build, path)

  def test_secrets_render_every_note_with_its_tilt
    notes = data("secrets")
    d = html("/secrets/")
    assert_equal notes.map { _1["url"] }, d.css("a.note").map { _1["href"] }
    assert_equal notes.map { "--tilt: #{_1['tilt']}deg" }, d.css("a.note").map { _1["style"] }
    assert_empty d.css("main script"), "nothing random"
  end

  def test_research_graph_matches_data
    r = data("research")
    ids = r["nodes"].map { _1["id"] }
    r["edges"].flatten.each { assert_includes ids, _1, "edge points at unknown node #{_1}" }
    d = html("/research/")
    assert_equal r["edges"].size, d.css("main svg line").size
    assert_equal r["nodes"].size, d.css("main svg circle").size
  end

  def test_clifford_exists_and_eggs_stay_off_the_nav
    assert html("/clifford/").at_css("main.panel")
    nav = html("/").css("nav.toplinks a, .stage .bar a").map { _1["href"] } + html("/faq/").css("nav.yellow-nav a").map { _1["href"] }
    assert_empty nav & %w[/secrets/ /research/ /clifford/]
  end
end
```

- [ ] **Step 2: Run it to see it fail, implement, run it to see it pass**

`secrets.html` (`title: Top Secret`, Cyberchase flavor, cyber-green on dark panel): each note is an `a.note` styled as a tilted index card with `style="--tilt: {{ n.tilt }}deg"`. `research.html` (`title: Research`, Curious George flavor): an inline `<svg viewBox="0 0 100 100">` with one `line` per edge and one `circle` plus `text` per node, endpoints looked up with `where: "id"`. `clifford.html` (`title: A Surprise`): a short placeholder in a Clifford-red bubble.
Run: `bundle exec rake test`
Expected: 0 failures.

- [ ] **Step 3: Commit**

```bash
git add _data/secrets.yml _data/research.yml secrets.html research.html clifford.html assets/css/site.css test/eggs_test.rb
git commit -m "Add Secrets, Research, and Clifford easter eggs"
```

---

### Task 10: Link check, art list, and runbook

**Files:**
- Create: `test/links_test.rb`, `docs/ART.md`, `README.md`

- [ ] **Step 1: Write the failing test `test/links_test.rb`**

For each of three builds (`before`; `game` with `files: {"assets/manual.pdf" => "%PDF"}`; `after` with one fixture clue), walk every `*.html` in the build. Every `href` and `src` starting with `/` must resolve to a file (`path`, or `path/index.html`), and every `#fragment` must match an `id` on its target page (or the same page for bare `#…`). Skip `http(s):` and `mailto:` links. Fail with the page and the broken link.

- [ ] **Step 2: Run it**

Run: `bundle exec rake test`
Expected: PASS if every page from Tasks 1–9 is wired. Fix any reported link at its source page, not in the test.

- [ ] **Step 3: Write `docs/ART.md`**

A table of art slots: the eight show slugs from `_data/wheel.yml`, `game-control`, and `mascot`. For each, where it appears, a recommended size (show faces and `game-control` at least 200×200 square; `mascot` at least 300×300; transparent PNG welcome), and the rule: save as `assets/art/<slug>.<any image extension>` and nothing else changes. Clue art uses the clue’s `slug`; a show not on the list just needs a new file with that slug.

- [ ] **Step 4: Write `README.md`**

Short sections with exact commands:
- **Run it:** `asdf install`, `bundle install`, `bundle exec jekyll serve`, `bundle exec rake test`.
- **Fill in the facts:** every `TBD` key in `_config.yml`, plus the Formspree endpoint ownership check.
- **Phases:** what `before`, `game`, and `after` change, and that flipping one is a one-line edit to `_config.yml`.
- **Publishing:** keep `assets/manual.pdf` on a `game-day` branch and `_clues/*.md` on a `clues` branch. Merge and push each only at its moment, because anything pushed is public.
- **Going live (not yet):** create the GitHub repo, push, enable Pages from `main`, add a `CNAME` containing `getaclueatl.com`, and point DNS away from surge.sh.

- [ ] **Step 5: Run the full suite**

Run: `bundle exec rake test`
Expected: 0 failures, 0 errors.

- [ ] **Step 6: Commit**

```bash
git add test/links_test.rb docs/ART.md README.md
git commit -m "Add link check, art slot list, and runbook"
```
