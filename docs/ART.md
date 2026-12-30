# Art slots

Every picture on the site ships as an emoji stand-in. To swap in real art, save an image as

```
assets/art/<slug>.<image extension>
```

and nothing else changes: on the next build the page uses your file instead of the stand-in. PNG, JPG, GIF, WebP, SVG, and AVIF work. Transparent PNG is welcome everywhere. Slugs are lowercase (`zoom.png`, not `Zoom.png`). iPhone HEIC photos and PSDs are ignored, because browsers can't show them; export them as JPG or PNG first.

| Slug | Where it appears | Recommended size |
|---|---|---|
| `logo` | Top-left of every page, where the PBS KIDS logo sat (a dashed LOGO box until then) | about 4:5 tall, at least 300 wide; transparent PNG |
| `arthur` | Homepage wheel (Register) | at least 200×200, square |
| `mister-rogers` | Homepage wheel (FAQ) | at least 200×200, square |
| `reading-rainbow` | Homepage wheel (History) | at least 200×200, square |
| `zoom` | Homepage wheel (Contact) | at least 200×200, square |
| `cyberchase` | Homepage wheel (Countdown) | at least 200×200, square |
| `curious-george` | Homepage wheel (GAC Parents) | at least 200×200, square |
| `between-the-lions` | Homepage wheel (Manual) | at least 200×200, square |
| `clifford` | Homepage wheel (Contact) | at least 200×200, square |
| `game-control` | Homepage “Meet Game Control” circle (the photo spot) | at least 200×200, square |

Wheel faces and the Game Control photo are cropped to a circle, so keep the face in the middle. The three hanging medallions on the homepage are text, not art slots.

## Clue art

After the hunt, each clue file’s `slug` picks its art, on the wheel and on the clue’s page. Reuse a show’s slug from the table, or for a show that isn’t listed, add a new file with that slug (for example `assets/art/zoboomafoo.png` for `slug: zoboomafoo`).
