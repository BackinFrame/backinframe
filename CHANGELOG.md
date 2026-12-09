# Changelog

## 0.4.0 — 2026-12-09

- **People instead of separate lists.** Recipients, upload links and admins are now one list,
  *People*. Per person you tick what they do: *Receives photos*, *May add photos* (with their own
  album, named after them by default) and *Admin* (an invitation link appears right away). New
  people may add photos by default. Upload links and admins from before become people that do
  not receive photos; nothing is lost.
- **The web app works without setting anything.** Port 5079 always runs. Without
  `BACKINFRAME_APP_URL` its links use the address you open the admin page with, e.g.
  `http://192.168.1.100:5079`. `BACKINFRAME_APP_URL` is only needed for an https address
  (notifications). The bare address of port 5079 shows a short hint instead of *Not found*.
- **Add photos from the web app:** a person who may add photos and uses the web app gets an
  *Add photos* button in it.
- **A calmer admin page:** the menu is *People*, *Photos*, *Year review* and *Security*, with
  *Log out* on the right and everything lined up with the page. The collection and the hearts
  overview moved to *Photos*; the *Upload links*, *Admins* and *Hearts* pages are gone (old
  addresses lead to the right place).

## 0.3.1 — 2026-12-08

- The web app can be tried on your own network over plain http, e.g.
  `BACKINFRAME_APP_URL=http://192.168.1.10:5079` (private addresses and names like `tower.local`):
  photos, buttons and hearts work; the page explains that notifications need https, and the log
  warns at startup. Plain http to an internet address is still refused.
- Documentation brought up to date with 0.2 and 0.3: no folders to create, PUID/PGID, the new
  ports, how to update (Compose and Unraid), installing the Unraid template, the short ntfy topics,
  the button rule and the container's privileges.
- CI: fixed runner image (Ubuntu 24.04), a time limit per job, and ffmpeg from a cached static
  build instead of apt, which hung on the runners.
- CI is faster: the ZAP scan no longer waits for the tests, and the tests run on all cores
  (pytest-xdist). A push to main is checked in about 4 minutes.

## 0.3.0 — 2026-12-08

- New look for the admin page, the web app and the upload page, in line with backinframe.com:
  the Atkinson Hyperlegible Next typeface (served by Back in Frame itself, no outside requests),
  navy, blue and amber, the logo, and new app icons. The admin menu shows where you are.
- ntfy buttons: per notification the last button tapped counts, one step from the rhythm before
  that photo. Tapping *More* again changes nothing, but *Less* after *More* is possible again.

## 0.2.0 — 2026-12-08

Upgrading from 0.1.x: the ports inside the container changed. Map host ports to `5078` (admin
page) and `5079` (web app), and point your reverse proxy at the new web app port.

- New default ports: 5078 for the admin page, 5079 for the web app (were 8080 and 8081, which
  many other containers use).
- No more creating and chown-ing folders by hand: the container creates `/data` and gives it to
  `PUID:PGID` (default 1000:1000; Unraid template 99:100), then drops every privilege before Back
  in Frame starts. `--user` keeps working as before.
- ntfy buttons: taps arrive through a live subscription, so the confirmation comes within seconds
  instead of up to `POLL_SECONDS` later; polling remains as a fallback. Each notification changes
  the rhythm only once, however often its buttons are tapped.
- Shorter ntfy topics for new recipients, like `bif-k7m2-x9pq-r3ta-hn8w-v2cd`: lowercase letters
  and digits without look-alikes (0/o, 1/l/i). Existing recipients keep their topic.
- Admin page: a favicon, and *Recipients* as the first menu item to get back to the start page.
- Unraid: the container is called *BackinFrame*; PUID/PGID instead of `--user 99:100`.
- Image: Debian security updates are installed at build time again; CI back on the current
  versions of the GitHub Actions.

## 0.1.1 — 2026-11-19

- The image now installs the latest Debian security updates at build time (among them zlib,
  CVE-2026-85091).
- README: launch video and a section on how Back in Frame was made.
- CI: newer versions of the GitHub Actions; Trivy 0.76.2.

## 0.1.0 — 2026-11-15

First release.

- Admin page login with a login screen instead of the browser's password box, server-side
  sessions, and optional two-step verification (authenticator app, recovery codes,
  `backinframe reset-2fa` for a lost phone). Docs for putting the admin page behind Authelia,
  Authentik or Keycloak.
- Security checks after OWASP ASVS 5.0 and the OWASP Top 10 (2025), run with every test run
  (`pytest -m security`) and in CI with pip-audit, bandit, gitleaks and Trivy; see
  docs/security.md. Fixed on the way: security headers and no OpenAPI schema on the admin page, a
  throttle on admin password guesses, no inline script (strict CSP), cross-site checks that also
  use `Sec-Fetch-Site`, Nextcloud XML through defusedxml, decompression bombs skipped, and the
  compose files run the container read-only without capabilities.

- Photos from Immich (albums, through an API key with read rights only) and Nextcloud (a folder,
  through WebDAV with an app password), next to or instead of the photo folder. Copies are kept up
  to date every `SYNC_MINUTES`; the admin page shows the last sync and has a *Sync now* button.
- A step-by-step guide for the iPhone home screen, chosen by iOS version and browser (iOS 26,
  16.4–18, Chrome/Firefox/Edge, links opened inside other apps, too old), with an animation that
  can be paused or stepped through and stands still with *Reduce Motion*, and a *Copy link* button.
- Accessibility: WCAG 2.2 AA contrast in light and dark mode, visible keyboard focus, a skip link,
  labelled fields, no sideways scrolling at 320 px; checked with axe-core in the test suite.
- Sharing the work: "from …" per album or photo in every memory; upload links, so someone without
  access to the server adds photos to one album from their phone (checked, size-limited, never
  overwriting, revocable; uploaded photos can be removed again); and more admins, invited with a
  one-time link, each with their own password and optional two-step verification.
- Caption per photo: under *Photos* the admin can give a photo its own title (instead of the album
  name), a corrected date (kept over rescans, with the file's date to go back to) and a short note
  under the date. Used in every channel and in the web app.
- Hearts: recipients in the web app can put a heart on a memory (they are told the sender sees
  it). A photo with a heart comes back 1.5 times as often. The admin page has a *Hearts* page:
  the most loved photos, the share per album and per person, and photos sent three times or more
  that never got a heart. `BACKINFRAME_REACTIONS=false` turns it off.
- Year review: in the first two weeks of January every recipient gets one review of the past
  year, once, instead of a memory: a gallery page in the web app, a collage (no metadata) on the
  other channels. At least six memories are needed. The admin page shows it per recipient and can
  send it by hand; it can be turned off per recipient or with `BACKINFRAME_YEAR_REVIEW=false`.

- The Back in Frame web app for recipients: a personal link that installs to the home screen, with
  end-to-end encrypted Web Push notifications (VAPID, RFC 8291), a gallery of the last 60
  memories and the rhythm buttons. Runs on its own port, so the admin page stays private.
- Or delivery through ntfy (public ntfy.sh without open ports, or your own server).
- Or by e-mail (SMTP), Telegram (a bot, with buttons), Signal (signal-cli-rest-api, with text
  replies), Matrix (a bot account) or Discord (a webhook), chosen per recipient. Each channel is
  off until configured. Button presses are only accepted from the chat they were sent to.
- Eleven languages: English, Dutch, German, French, Spanish, Italian, Portuguese, Polish,
  Russian, Chinese and Japanese, with proper dates and plural forms. Each recipient can have
  their own language; text replies like "more" are understood in all of them.
- Sends photos and videos from a folder to phones, with a caption
  (folder name, date, "x years ago") and the buttons More, Less and Pause 1 week.
- Per-recipient schedule: photos per day, every N days, time window and minimum gap. Moments are
  random but fixed per day, and keep their local time across summer-time changes.
- Smart choice: photos from this day in earlier years get priority, there is a cool-down for
  recently sent items, and every folder gets a fair share.
- Photos are resized for phones; videos are transcoded to fit the server's attachment limit,
  which is detected automatically.
- HEIC/HEIF support for iPhone photos.
- Privacy by design: only the capture date is read from your files (never the location), and
  location and other metadata are stripped from photos and videos before sending; only the capture
  date is kept, so saved photos land on the right day. No telemetry, no AI.
- The QR code is an `ntfy://` deep link: on Android one scan subscribes on the right server.
- Admin page in eleven languages, with a QR code per recipient, an optional password and a
  "send now" button.
- Works with the public ntfy.sh (no open ports needed) or your own ntfy server.
- Docker image (amd64/arm64), Compose files and Unraid instructions.
- 428 tests, including end-to-end tests against a real ntfy server, a real SMTP server and a real browser, and accessibility checks with axe-core.
