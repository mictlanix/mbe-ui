# Quickstart results: Expense Vouchers (081)

Run on 2026-12-12 against the dev tenant (`https://test.api.mbe.mictlanix.com`) as the administrator (`MBE_POS_*`, employee 1, facility 51 CASA MAESTRA ZUMPANGO, drawer CC ZUMPANGO (01)), task T031, manual-check issue mbe-ui#314. The stale session #10446 was closed first. The checks then used session #10447 (opened that day, later closed for step 13) and #10448 (opened for step 14).

## How it was verified

- **Live repository test**: `test/integration/expense_vouchers_live_test.dart` with `MBE_WRITE=true` passed **25/25**. This was the write flow's first live run: create, lines, voucher and line notes set and then cleared with `''`, server refusal (422) of an amount of 0 and of a 3-decimal amount, refusal to confirm an empty voucher, confirm, refusal to edit after confirm, ticket PDF, void, and create-then-cancel.
- **Device test**: `integration_test/expense_vouchers_quickstart_test.dart` on macOS, run with `caffeinate -dims flutter test integration_test/expense_vouchers_quickstart_test.dart -d macos --dart-define-from-file=.env.settings --dart-define-from-file=.env`. The sixth run passed steps 1–10 (`01:32 +1: All tests passed!`). Step 13 is skipped by design.
- **Manual pass** in the web build (Chrome, `BRAND_ID=xbe.cm`), in English and in Spanish.

## Results

| Step | What | Verified by | Result | Deviations / notes |
|---|---|---|---|---|
| 1–5 | Navigation, session banner, create, lines (0 and 1.234 refused, 350.00 saved, second line removed), notes set and cleared | Device (1–5); live test | Pass | none |
| 6 | Confirm; the Cortes de caja detail shows expected cash lower by the total (SC-002) | Device (6); manual | Pass | Manual: session #10447 expected cash went from $0 to −$350 after confirming #21719, with no manual reload. |
| 7 | Ticket print | Device (7); manual | Pass | The print preview of #21720 shows the facility header, Folio 00021720, Fecha, Cajero, the line, the total, and the Entregó/Recibió lines. Printed from the browser preview. |
| 8 | Void with a reason restores expected cash | Device (8); manual | Pass | Manual: voiding #21719 with reason "Testing" brought expected cash back to $0. |
| 9 | Cancel a fresh draft | Device (9) | Pass | none |
| 10 | List, drawer facets, Estado narrowing, read-only confirmed detail | Device (10) | Pass | none |
| 11 | Facility scoping for a non-administrator | Manual, scratch account `qa081vouchers` (facility 51, ExpenseTicket 82 = 15) | Pass | No Sucursal column or filter. 7,033 vouchers, matching the API's count for facility 51. #21668 (facility 8) by URL shows "The requested item was not found." The account was made on test.api for this check only and is not in `tool/seed_test_accounts.py`. |
| 12 | Someone else's draft is read-only | Manual, `qa081vouchers` relinked to employee 76 | Pass | The seed tool links scratch users to employee 1 (the admin's own). The voucher compares creators by employee, so at first the scratch user counted as the creator and could edit. Relinked to another employee, admin's draft #21721 was read-only with no edit, confirm or cancel. |
| 13 | Closed session: "(closed)" label, only Print, no Void | Manual | Pass | #10447 closed (counted 0, expected −125). #21720 shows "Session 10447 · CC ZUMPANGO (01) (closed)" with only Print. |
| 14 | Draft from a closed session moves to the current one on confirm | Manual | Pass | Draft #21721, left in #10447, showed "When you confirm it, it moves to your current session 10448". The confirm prompt named both sessions, and it was confirmed into #10448. **Bug:** right after the confirm, the session fact showed a bare "10448" until reload (mbe-ui#421). |
| 15 | Largest text | Widget test `expense_vouchers_large_text_test.dart`; manual in Chrome at full width and 360 px | Pass | The facts and session label wrap, and the actions wrap at 360 px. At 360 px the list truncates cells and the frozen Número column scrolls over Estado (compact tables, expected until the mobile specs). |
| SC-001 | One-line voucher recorded and confirmed in under a minute | Manual | Pass | #21720 ($125) went from draft to confirmed in under a minute. |
| English / Spanish | Every screen and dialog in both languages | Manual | Pass | No untranslated text. |

## Issues found

- mbe-ui#415: the cash session detail layout is uneven (the header grid vs the full-width close section), and the "Payments taken this shift" heading shows with nothing under it.
- mbe-ui#416: on the voucher detail the trailing actions float mid-screen, and Cancel/Void lack danger styling. This led to constitution v1.17.0 (document action bar) and v1.18.0, and the audit mbe-ui#417.
- mbe-ui#421: after a moved draft is confirmed, its session shows a bare number until reload.
- mbe-ui#422: the empty-lines hint ("Add at least one expense to be able to confirm…") shows on cancelled and read-only vouchers.

## Device-test runs

The write steps had never run against a server before (T028 skipped them under the stale session).

- Run 1: steps 4, 6, 7 and 8 failed. Step 4's line dialog never closed, and 6–8 failed as a cascade.
- Runs 2–4: diagnostics. The expense pick worked. A second `enterText` into the amount field, which still had focus after the disabled Agregar tap, never reached it on macOS (the amount stayed "0"). The same trap hit 080 run 1.
- Run 5: `typeInto` now taps the field before typing, and the pick selects with Enter. Steps 5–10 passed, and step 4 failed only at its "total 350" wait. `allTextUnder` looked for `Text` below the key, but the key sits on the `Text` itself. Fixed with `matchRoot: true`.
- Run 6: 10 of 10 passed.

All failures were in the test harness. **No app bug was found by the device test; `lib/` was not changed.**

## Records left on dev

- Vouchers #21715–#21730. #21720 is confirmed in closed session #10447, and #21721 is confirmed in #10448. The rest are voided or cancelled. Device-run leftover drafts #21722, #21723 and #21725 were cancelled through the API.
- Sessions #10446 and #10447 closed. #10448 is open (admin, drawer 14).
- Scratch account `qa081vouchers` (employee 76, facility 51, 82 = 15). Credentials are in `.env` (`MBE_QA081_*`).
