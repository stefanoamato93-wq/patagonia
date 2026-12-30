# Patagonia 2026-27

Sito per gestire il viaggio in Patagonia (30 dic 2026 - 13 gen 2027).
Live: https://stefanoamato93-wq.github.io/patagonia/

Rule: every change to this app updates this README in the same commit.

## Data (self-sustained, Firebase only)
Since v2 the site does NOT read the Google Sheet any more. All data lives in **Firebase RTDB**
`groceries-d6616`, node `taskApp/patagonia` (open, no sign-in, same rules as the Tasks app;
a top-level `patagonia` node is denied by the rules). Everything is edited from the site.

- `trip/days/{yyyy-mm-dd}` = `{city, hotel, platform, booking, hotelNote, hotelLink, airline, flightCode,
  flight, flightNote, flightLink, extraLinks, acts}` (all strings; links optional, http/https only).
  - `extraLinks` (v4) = any number of links for the day, one per line, optional name before the URL ("Meteo https://...").
    Shown as a 🔗 row on the day card and in the editor's Link section.
  - `acts/{id}` (v4, several activities per day) = `{order, activity, meet, actDetail, cost, actStatus, actLink}`.
    **Legacy (v1-v3):** a day may still carry those activity fields directly on the day instead of `acts`;
    `rawActs()` reads them as one activity with id `a0`. Saving the day in the editor, or tapping its status tag,
    rewrites it to `acts` and drops the legacy fields. Backup of the data before v4: `backup_trip_2026-12-06_before-v4.json`.
  Activity fields:
  - `flight` format: `FCO-EZE 18:15-4:40` (arrival earlier than departure = +1 day).
  - `cost` = EUR per person; the first number is summed (e.g. "100 senza giro / 500 con" counts 100).
  - `actStatus` = activity status (v3): `ok` = paid and confirmed (green), `booked` = booked, not paid yet
    (green, dashed tag and hollow dot; counted as green in the header), `pending` = chosen but to pay
    or confirm (yellow), `choose` = still to choose (red). Set it by tapping the status tag
    (cycles red -> yellow -> booked -> paid -> red)
    or in the day editor ("Stato"). If empty, a default is guessed: booking detail (`actDetail`), "non serve prenotare"
    or an old `booked` flag = ok; activity written = pending; no activity = choose.
  - A day shows one row per activity. A day with a hotel and no activity (travel days included, e.g. Ushuaia day 1)
    shows one red "Attività da scegliere" placeholder (its tag opens the editor). Night-flight days with no hotel show no row.
  - Day editor: "Attività" section with one block per activity, "+ Aggiungi attività", ↑ / ↓ to reorder
    (saved as `order` = position), "Rimuovi" per block.
    A block with nothing written (status alone) is not saved.
- `trip/ideas/{id}` = `{text, group}` (group = zone, UPPERCASE, e.g. USHUAIA).
- `trip/links/{id}` = `{label, url}` (only http/https links are opened).
- `todos/{id}` = `{text, group, done, created}` shared to-do list.
- `booked/{yyyy-mm-dd}` = legacy v2 flag, only read as "ok" when `actStatus` is empty; no longer written.

Flights and hotel stays are derived from the days (a stay = consecutive nights in the same hotel + booking nr).
The last synced copy is kept in `localStorage` (`patagonia_data_v2`), so the page opens at once and offline.

Seeded on 6 Dec 2026 from the old Google Sheet; that seed is kept as `backup_trip_2026-12-06_1610.json`.
To restore it: PUT the file to `.../taskApp/patagonia/trip.json` (overwrites the trip data, not todos/booked).
Info -> Backup downloads the full current data as `patagonia_YYYY-MM-DD_HHMM.json`.

## Screens
- **Giorni**: one card per day (flight, hotel with map link, activity with meeting point map link, cost).
  The activity row is coloured by status (green / yellow / red) with a tag; tap the tag to change it. Today is highlighted and scrolled to; past days are dimmed.
  ✏️ on a day opens the editor (all fields, change date, delete, "copy hotel from the day before").
  The editor starts with a "Link" section: hotel map, meeting point map, GetYourGuide, any URL typed in a field.
  "+ Aggiungi giorno" at the bottom (date defaults to the day after the last one).
  "GYG" in the activity text becomes a GetYourGuide search link. Tap any code to copy it.
- **Voli**: each flight with airports, times, airline and booking code; ✏️ opens that day.
- **Hotel**: stays grouped by consecutive nights with check-in/out.
- **Da fare**: shared to-do list (add, tick, delete) + "Stato attività": "Ordina: Colore | Giorno" chips.
  Colore = grouped red, yellow, green; Giorno = one list in date order with a colour dot. The choice is kept per device
  (`localStorage` `patagonia_sort`). Tapping an activity's text opens that day's editor on top of Da fare; saving or closing it
  (backdrop tap included) leaves you in Da fare at the same position (the status tag still cycles the colour).
- **Info**: per-day cost recap with pagato/non pagato flags and live totals (see v5.4), meal estimate (EUR per person per day, default 75, editable, stored in `trip/mealsPerDay`; total = value x number of days, per person and for two), ideas (add / delete / "+ Da fare"), useful links (add / delete), backup download.
- Header: countdown / day X of N / total activity cost per person / count of green, yellow, red activities.

## Loading
- Firebase is loaded with a dynamic `import()` after the cached data renders, so a slow CDN never leaves the page blank.
  Until it is connected, edit taps show "Attendi, mi collego…".

## Conventions
- **No emoji anywhere (Stefano's rule for all his apps).** Icons are simple line SVGs in `IC` (built with `SVG()`,
  24x24, stroke 1.7, `currentColor`), the same style as Expense Tracker v2. Static HTML uses `<span data-ic="name">`,
  filled at start-up; templates use `${IC.name}`. Typographic arrows in text (→) are fine.
- No zoom on double tap (viewport `maximum-scale=1, user-scalable=no` + `touch-action: manipulation`, inputs 16px).
- Editor dismissal: tapping the backdrop or Chiudi with unsaved edits asks Salva / Continua a modificare / Annulla modifiche
  (`askDiscard` + `#confirmModal`); with no edits it just closes.
- Icon set: `favicon.svg` (source), `icon-192/512.png`, `icon-180.png` (apple-touch), `manifest.webmanifest`.
  Re-render PNGs with `_render_icons.ps1`.
- Version (`APP_VERSION`) is shown next to the title in the header and at the bottom of Info.
  Bump it on every change, so Stefano can see the push landed.

## Changelog
- v5.7 (8 Dec 2026): meals renamed 'Vita' (daily living costs). Each day's Vita amount is editable in its row and saved in trip/lifeCost/<dayKey>; empty or equal to the base (mealsPerDay, 'Vita: EUR a persona al giorno (base)') removes the override. '(stima)' shows only while the day uses the base.
- v5.9 (10 Dec 2026): currencies and partial payments. Each activity has 'Valuta' (empty = EUR, USD, ARS) and 'Già pagato a persona' (paidPart, same currency). Costs are converted to EUR with live rates from open.er-api.com (cached 6 h per device in localStorage patagonia_fx, fallback rates offline); the rate shows under the Info heroes. In the Info recap, unpaid activities have a 'Già pagati' input: that part counts in Pagato, the rest in Da pagare, and the tag reads 'in parte'.
- v5.10 (10 Dec 2026): the 'già pagati' input moved from its own row into a small line under the activity name, so the recap columns stay aligned. It shows only for unpaid activities with a cost above 0.
- v6.0 (10 Dec 2026): the Info tab is now 'Costi', the cost control page, and every cost is typed there (a persona). Sections: summary (Pagato / Da pagare heroes, table by Voli / Hotel / Attività / Vita with Totale, Pagato, Da pagare, in due, exchange rate), Voli (one row per flight), Hotel (one row per stay), Attività e vita per giorno. Each row: amount, currency (EUR/USD/ARS), pagato tag, già pagati (partial), escludi. Flights and hotels are stored in trip/costs/<f_dayKey | h_firstNightKey> {amt, cur, part, paid}; activities keep cost/cur/paidPart/actStatus on the activity. The day editor no longer shows cost fields but keeps the stored values on save and move. Idee, Link utili and Backup moved to the bottom of Da fare.
- v6.1 (10 Dec 2026): 'Debts' flag on every unpaid cost row (flights, hotels, activities, Vita), stored in trip/debts/<rowKey>: true. A flagged row's unpaid rest is already booked as an expense in Debts, so it leaves Da pagare and shows in the new 'In Debts' column of the summary table. The flag is hidden on paid rows and ignored there.
- v6.2 (10 Dec 2026): in Costi, a row whose 'già pagati' equals its cost counts as paid: the tag reads 'pagato' and the Debts flag is hidden. All amounts are per person (Stefano, 10 Dec 2026).
- v6.3 (10 Dec 2026): third hero box 'Totale' (per person, with 'in due') after Pagato and Da pagare in Costi.
- v6.4 (10 Dec 2026): tidier Costi rows on mobile. Every row (flights, hotels, activities, Vita) has the same three lines: title with the EUR value on the right; amount and currency on the left with the tags on the right; 'già pagati' only when unpaid. Smaller heroes, table and tags under 480 px.
- v6.5 (10 Dec 2026): hero numbers really shrink to 22 px on phones (the mobile rule lost to a later .hero .big rule).
- v6.6 (10 Dec 2026): transfers ('spostamenti') per day in trip/days/<k>/moves/<id> {text, risk max|high|mid|low, note, status, order, cost, cur, paidPart}, seeded from Kiro's 9 Dec transport assessment (13 legs). Shown in Giorni (car icon, risk, note, status tag that cycles like activities), in a new Spostamenti card in Da fare (with open count) and in Costi as a 'Spostamenti' category with cost rows in each day card (paid = status ok). The day editor keeps moves when it rewrites a day.
- v6.7 (10 Dec 2026): transfers have a fifth status 'non serve prenotare' (status nobook), dark green like 'prenotata e pagata' and not counted as open. Tap cycle for transfers: da prenotare, prenotata, prenotata e pagata, non serve prenotare, da prenotare.
- v6.19 (30 Dec 2026): flights with 'Chi vola' set now also get the entrambi / solo io / solo Marta cost tag. It starts from Chi vola; costWho 'B' = entrambi (a one-person ticket split 50/50, e.g. FTE-USH Stefano 415 and Marta 405 on Splitwise). Costs aligned to Splitwise / the HOLIDAYS Argentina-Jan27 books on 30 Dec; Holafly eSIM added on 30 dic (solo io, 44).
- v6.18 (30 Dec 2026): EUR only. Costi has no currency menu, no FX line and no 'in contabilità' field (v6.17 removed); type the euros from your books, future costs as a euro estimate. All USD/ARS costs in RTDB were converted once to whole euros at the 30 Dec rate (1 € = 1,065 US$ / 1.736 ARS) and their cur cleared; backup in backup_trip_2026-12-30_1540_before-v618.json. Editors no longer offer a currency. Excel: no currency columns, no 'Per valuta' sheet. CUR/toEur code is kept, so an old cur value would still convert.
- v6.17 (30 Dec 2026): 'in contabilità €' field on every non-EUR cost line that is paid, part paid or in Debts (not solo Marta, not excluded). Type the euros the card charged / the Debts row: trip/eurBooked/<exKey>. Stefano's boxes then use those euros instead of today's FX, so Pagato da te = the HOLIDAYS / Argentina-Jan27 sum in finance-sankey. Empty = back to the FX estimate. Excel column 'In contabilità EUR (tu)'.
- v6.16 (30 Dec 2026): (1) Costi tab hidden by default. Open the site once with ?costi=1 on a device to show it there (localStorage patagonia_costi); ?costi=0 hides it. Hidden, not locked: the RTDB node is open and the repo is public. (2) The three Costi boxes now show Stefano's own share: Pagato da te = paid + in Debts (matches his books), Da pagare, Totale tuo; 'in due' lines stay. The 'Tu (Stefano)' row is gone; the category table stays a persona.
- v6.15 (30 Dec 2026): Costi shows a 'Tu (Stefano)' row above the a-persona table: Pagato, In Debts, Pagato + Debts (matches the HOLIDAYS / Argentina-Jan27 sum in finance-sankey, apart from the FX of the day), Da pagare, Totale. Stefano's share = the per-person amount, full amount for 'solo io', 0 for 'solo Marta' (ME, filled by costItem and the Vita rows). US$/pesos use today's rate, so a few euros of gap vs the books is FX.
- v6.14 (30 Dec 2026): the Costi tag cycles entrambi -> solo io -> solo Marta (costWho "M": Marta's share only, Quota Stefano 0 in the Excel) -> entrambi.
- v6.13 (30 Dec 2026): Costi has a 'entrambi / solo io' tag on every cost line (hotel, attività, spostamenti, vita, and flights without 'Chi vola'). 'solo io' writes trip/costWho/<exKey> = "S": the amount is Stefano's only, so it counts half in the per-person totals (like a one-person ticket) and the Excel shows Chi = Stefano, Quota Marta 0.
- v6.12 (29 Dec 2026): Excel 'Voce' no longer carries the 'solo Stefano/Marta' tag text (it is in the 'Chi' column).
- v6.11 (29 Dec 2026): Costi has 'Scarica Excel per riconciliare' (exportXlsx, SheetJS 0.20.3 loaded from cdn.sheetjs.com on click). File patagonia_costi_YYYY-MM-DD_HHMM.xlsx. Sheet 'Voci': one row per cost line (Voli, Hotel, Attività, Spostamenti, Vita) with Categoria, Data, Voce, Chi, Persone, Importo a persona, Valuta, Cambio, EUR a persona, Totale valuta, Totale EUR, Quota Stefano / Marta EUR, Stato, Già pagato, In Debts, Da pagare, plus a TOTALE row; excluded rows count 0. Sheet 'Per valuta': totals by currency. Rows are collected in XROWS while renderInfo runs.
- v6.10 (29 Dec 2026): sleeping apart. The day editor has 'Chi dorme qui' (hotelWho) on the hotel and a 'Secondo hotel (se dormite separati)' section (hotel2, platform2, booking2, hotelNote2, hotelLink2, hotelWho2). A night in either slot extends a stay with the same hotel + booking nr ending the night before (e.g. Marta's extra night at Konke on 4 Jan makes the Konke stay 4 nights). Giorni shows both hotels with the who tag; the Hotel tab lists one-person nights; the stay editor writes each night's own slot (stay.nightList = [{k, sx, who}]).
- v6.9 (29 Dec 2026): each flight has its own 'Data volo' (flightDate, flightDate2; empty = the day's date), so the two of us can fly on different days. Giorni shows a flight on the card of its own date (on the day that stores it, with 'volo del <data>', if that date has no card); Voli is sorted by flight date. Costs keep the key of the day that stores the flight.
- v6.8 (29 Dec 2026): separate flights. The day editor has 'Chi vola' (Entrambi / Stefano / Marta, field flightWho) on the flight and a 'Secondo volo (se viaggiate separati)' section (airline2, flightCode2, flight2, flightNote2, flightLink2, flightWho2). Giorni, Voli and Costi show both flights with a 'solo Stefano' / 'solo Marta' tag. Cost key of the second flight: trip/costs/f_<dayKey>_2. A one-person ticket is typed at its full price and counts half in the per-person totals (so 'in due' is the real total).
- v5.6 (8 Dec 2026): each activity and each day's meals in the Info recap has an 'escludi' tag. Tapping it saves trip/costExcl/<dayKey>_<actId> (or <dayKey>_meal) = true, greys and strikes the row and leaves it out of the day total, Pagato and Da pagare. Tap 'esclusa' to include it again.
- v5.5 (8 Dec 2026): the recap top card shows two hero numbers side by side, Pagato and Da pagare (per person, with 'in due' below), then the total in small text.
- v5.4 (8 Dec 2026): Info 'Recap costi a persona' replaces the cost list and meal card: totals on top (total, in two, Pagato, Da pagare, meal EUR/day input), then one card per day with each activity, its cost and a pagato / non pagato tag (tap toggles status ok <-> booked), plus meals (estimate, always non pagato) and the day total.
- v5.3 (8 Dec 2026): Info gets a 'Stima pasti' card: EUR per person per day (default 75, editable) x trip days, per person and for two.
- v5.2 (6 Dec 2026): the hotel name (day cards, Hotel tab, editor Link section) opens the saved `hotelLink`
  (`hotelUrl()`); only without a link it falls back to a Google Maps search. No separate hotel link row any more.
- v5.1 (6 Dec 2026): pencil on each stay in the Hotel tab opens a hotel editor (`openStayEditor` / `saveStay`):
  name, platform, booking nr and link are written to every night of the stay; the note goes to the first night.
- v5.0 (6 Dec 2026): all emoji replaced by simple line SVG icons (`IC`): title, bottom bar, flight/hotel/activity rows,
  links, map pin, ticket, edit pencil, reorder arrows, backup, copy hotel. Status menu and "move to day" menu are text only.
- v4.6 (6 Dec 2026): Giorni grouped by place: consecutive days with the same city get a header (place, date range, number of days)
  and their own colour (left edge, light tint, date number). The same place keeps the same colour when you come back
  (e.g. Buenos Aires). Colours: `PLACE_COLORS`; grouping: `placeGroups()`.
- v4.5 (6 Dec 2026): statuses renamed and recoloured (keys unchanged, so saved data keeps working):
  `choose` = "da definire" (red), `pending` = "individuata, da prenotare" (yellow), `booked` = "individuata e prenotata"
  (green), `ok` = "individuata, prenotata e pagata" (dark green, solid tag). Tag tap cycles red -> yellow -> green -> dark green -> red.
- v4.4 (6 Dec 2026): each activity block in the editor has "↪ Sposta in un altro giorno…": pick a day, confirm, and the
  activity moves at once (`moveActivity`, appended at the end of the target day; legacy days are converted to `acts` first
  via `legacyToActs`). The rest of the open form is untouched.
- v4.3 (6 Dec 2026): header shows only "Patagonia" + version (subtitle, countdown, costs and colour counts removed;
  `renderHeader` skips when `#sub` is missing). Each day card starts with a date badge on the left (weekday, day, month;
  filled in accent colour on today), city and "Giorno N" next to it, ✏️ on the right.
- v4.2 (6 Dec 2026): a hotel or flight note that says it is confirmed (`confermat`/`confirmed`, not `da confermare`) is green; other notes stay yellow.
- v4.1 (6 Dec 2026): ↑ / ↓ buttons to reorder a day's activities in the editor.
- v4.0 (6 Dec 2026): several activities per day (`acts`), each with its own status, cost and link; "Altri link" per day
  (`extraLinks`, any number). Old single-activity days are read as before and converted when saved.
- v3.7 (6 Dec 2026): optional link per hotel, flight and activity (`hotelLink`, `flightLink`, `actLink`), set in the day editor,
  shown as "🔗 site" on day cards, Voli and Hotel, and in the editor's Link section.
- v3.6 (6 Dec 2026): new status "prenotata, da pagare" (green, dashed tag).
- v3.5 (6 Dec 2026): day editor shows a "Link" section at the top (hotel map, meeting point map, GetYourGuide, any URL typed in a field);
  URLs typed in the activity text are clickable on the day card too.
- v3.4 (6 Dec 2026): editor opened from Da fare no longer jumps to Giorni; closing it stays in Da fare.
- v3.3 (6 Dec 2026): version number shown in the header.
- v3.2 (6 Dec 2026): Da fare -> tap an activity to open that day's editor in Giorni.
- v3.1 (6 Dec 2026): Da fare -> Stato attività can be sorted by colour or by day. A cost of 0 is shown ("€ 0 a persona");
  only an empty cost is hidden.
- v3 (6 Dec 2026): activity status in three colours (green paid+confirmed, yellow to pay/confirm, red to choose), replaces the booked flag.
- v2 (6 Dec 2026): self-sustained. Data moved from the Google Sheet to Firebase; day editor, ideas and links editable on the site; JSON backup download.
- v1 (6 Dec 2026): first version, read live from the Google Sheet.
