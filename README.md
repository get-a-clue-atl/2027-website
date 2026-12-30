# getaclueatl.com

The site for Get A Clue 2027.. Jekyll, built by GitHub Pages.

## Run It

```sh
asdf install                # Ruby 3.4.7, from .tool-versions
bundle install
bundle exec jekyll serve    # http://127.0.0.1:4000
bundle exec rake test       # page tests, then the countdown math under node --test
```

## Phases

`phase` in `_config.yml` is the one switch, and flipping it is a one-line edit:

| Phase | What changes |
|---|---|
| `before` | Registration is open, the countdown runs, the Manual page says it's coming, and the wheel holds the show doors. |
| `game` | Registration closes, the Manual page offers `assets/manual.pdf` if it's committed (and says it's arriving any minute if not), the countdown says TODAY!, and the hotline's Call and Text buttons appear on the Contact page. |
| `after` | REGISTER becomes CLUES in the yellow bar and the medallion, the countdown medallion points at `/clues/`, and the wheel turns into the clues once at least one clue file exists. |

A typo in `phase` fails `rake test`.

## Going Live (Not Yet)

1. Create the GitHub repo and push `main`.
2. Turn on Pages, building from `main`.
3. Add a `CNAME` file containing `getaclueatl.com`.
