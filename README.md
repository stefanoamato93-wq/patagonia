# Patagonia 2026-27

Sito per gestire il viaggio in Patagonia (30 dic 2026 - 13 gen 2027).
Live: https://stefanoamato93-wq.github.io/patagonia/

Rule: every change to this app updates this README in the same commit.

## Data
- **Itinerary = the Google Sheet** `1dOBH2y8Riv4jWdyWjpuBGiWFsr9d6yeNCIdzvQlg1GQ` (gid 0, shared "anyone with link").
  The page reads it live on every open via `.../export?format=csv&gid=0` (CORS ok).
  Do NOT use the `gviz/tq` CSV: it drops mixed text/number cells (e.g. "100 senza giro ... / 500 con").
  Edit the sheet, then reload the site. Last good CSV is cached in `localStorage` (`patagonia_sheet_csv`);
  `FALLBACK_CSV` in `index.html` is a 6 Dec 2026 snapshot used only if nothing else works.
- Sheet columns (by position): 0 Date (d/m/yyyy), 1 city, 2 hotel, 3 platform, 4 booking nr, 5 hotel note,
  6 airline, 7 flight booking code, 8 flight `AAA-BBB hh.mm-hh.mm` (colon times), 9 flight note, 10 activity,
  11 meeting point, 12 activity booking detail, 13 cost EUR per person (first number is summed).
  Rows after the dates: col 2 and col 5 = ideas not yet booked (UPPERCASE cell = group title);
  any cell with a URL = link (label = cell before it); "Viaggiare sicuri" row opens the viaggiaresicuri ARG page.
- **Shared state = Firebase RTDB** `groceries-d6616`, node `taskApp/patagonia` (open, no sign-in, same rules as the Tasks app;
  a top-level `patagonia` node is denied by the rules):
  - `todos/{id}` = `{text, group, done, created}`
  - `booked/{yyyy-mm-dd}` = `true` when that day's activity is booked.
  An activity with a booking detail in column 12 counts as booked automatically.

## Screens
- **Giorni**: one card per day (flight, hotel with map link, activity with meeting point map link, cost,
  "da prenotare" / "prenotato" tag, tap to toggle). Today is highlighted and scrolled to; past days are dimmed.
  "GYG" in the activity text becomes a GetYourGuide search link. Tap any code to copy it.
- **Voli**: each flight with airports, times (+1 when overnight), airline and booking code.
- **Hotel**: stays grouped by consecutive nights with check-in/out.
- **Da fare**: shared to-do list (add, tick, delete) + list of activities to book/confirm.
- **Info**: activity costs per person, ideas not yet booked (+ Da fare adds them to the list), useful links, link to the sheet.
- Header: countdown / day X of N / total activity cost per person.

## Loading
- Firebase is loaded with a dynamic `import()` after the itinerary renders, so a slow CDN never leaves the page blank.
  Until it is ready, to-do/booked taps show "Attendi, carico la lista…".

## Conventions
- No zoom on double tap (viewport `maximum-scale=1, user-scalable=no` + `touch-action: manipulation`, inputs 16px).
- Icon set: `favicon.svg` (source), `icon-192/512.png`, `icon-180.png` (apple-touch), `manifest.webmanifest`.
- Version shown at the bottom of Info (`APP_VERSION`).

## Changelog
- v1 (6 Dec 2026): first version.
