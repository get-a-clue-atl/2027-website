# getaclueatl.com

The site for Get A Clue 2027, dressed as pbskids.org in 2006. Jekyll, built by GitHub Pages on push, so there is no build step to run by hand. The design lives in `docs/superpowers/specs/2026-10-31-getaclueatl-v2-design.md`.

## Run It

```sh
asdf install                # Ruby 3.4.7, from .tool-versions
bundle install
bundle exec jekyll serve    # http://127.0.0.1:4000
bundle exec rake test       # page tests, then the countdown math under node --test
```

## Fill In the Facts

Every hunt fact lives in `_config.yml`. Replace each `TBD`:

- `hunt.date`, written as `"YYYY-MM-DD"`. Anything else reads as "coming soon" on the site and makes the countdown say SOON!.
- `hunt.start_time`, `hunt.location_name`, and `hunt.location_map_url`.
- `registration.opens`, `registration.closes`, `registration.fee`, and `registration.discount`. The dates are only text, so nothing opens or closes by itself.
- `registration.open`, the form's on/off switch. Set it to `false` and push on the closing date. The form also comes down when `phase` leaves `before`.

## Registration Form

The form posts to Formspree, which emails each registration to the form's owner. It's the same form as 2025, owned by Vanessa. To set it up again:

1. Sign in at https://formspree.io and open the form whose ID is `xdkaaooo`, the last part of `registration.form_endpoint`.
2. Check that the form is active and that its email action goes to the right address. A new address has to be added under Account before the form can use it.
3. If the form is gone, create a new one and paste its endpoint into `registration.form_endpoint`. Update the endpoint in `test/sections_test.rb` to match.
4. Submit a test registration on the site and check that the email arrives.

## Phases

`phase` in `_config.yml` is the one switch, and flipping it is a one-line edit:

| Phase | What changes |
|---|---|
| `before` | Registration is open, the countdown runs, the Manual page says it's coming, and the wheel holds the show doors. |
| `game` | Registration closes, the Manual page offers `assets/manual.pdf` if it's committed (and says it's arriving any minute if not), the countdown says TODAY!, and the hotline's Call and Text buttons appear on the Contact page. |
| `after` | REGISTER becomes CLUES in the yellow bar and the medallion, the countdown medallion points at `/clues/`, and the wheel turns into the clues once at least one clue file exists. |

A typo in `phase` fails `rake test`.

## Publishing

Anything pushed is public, so the hunt's secrets wait on local branches until their moment:

1. Keep `assets/manual.pdf` on a `game-day` branch. On game day morning, merge it into `main`, replace the placeholder `hunt.hotline` with the real number, set `phase: game`, and push. The Call and Text buttons then appear on the Contact page.
2. Keep the clue files (`_clues/*.md`, one per clue with `title`, `order`, `show`, `slug`, and `emoji` in the front matter) on a `clues` branch. After the hunt, merge it, set `phase: after`, and push.

Neither file is committed to `main` before then. Art slots and their file names are in `docs/ART.md`.

## Going Live (Not Yet)

1. Create the GitHub repo and push `main`.
2. Turn on Pages, building from `main`.
3. Add a `CNAME` file containing `getaclueatl.com`.
4. Point the domain's DNS at GitHub Pages instead of surge.sh.
