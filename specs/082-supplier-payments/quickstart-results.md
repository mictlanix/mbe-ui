# Quickstart results: Supplier Payments (082)

Run on 2026-12-12 and 2026-12-13 against the dev tenant (`https://test.api.mbe.mictlanix.com`) as the administrator (`MBE_POS_*`, facility 51 CASA MAESTRA ZUMPANGO). Task T040, manual-check issue mbe-ui#319.

**Setup.** The tenant had no balance cutoff, so no order carried a balance. `supplier_balance_cutoff` (one row, id 1) was set to `2026-12-12 00:00:00` straight in the dev database; no route changes it. Spec 079/080 checks left confirmed DEACERO (supplier 86) orders 11095, 11096 and 11097 after that date, and all of the following used them.

## How it was verified

- **Live repository test**: `test/integration/supplier_payments_live_test.dart` with `MBE_WRITE=true MBE_SP_SUPPLIER=86` passed **21/21**. This was the write flow's first live run. The test gained `MBE_SP_SUPPLIER`, so the balance and write steps can name a supplier with orders after the cutoff; without it they take the sampled payment's supplier, which had none.
- **Device test**: `integration_test/supplier_payments_quickstart_test.dart` on macOS passed steps 1, 2, 2b, 3 and 10.
- **Manual pass** in the web build (Chrome, `BRAND_ID=xbe.cm`), in English and in Spanish, with two scratch accounts for step 11.

## Results

| Step | What | Verified by | Result | Deviations / notes |
|---|---|---|---|---|
| 1–3, 2b | List, facets, a legacy payment, the record dialog opens | Device | Pass | none |
| 4 | Record with applications ("Apply in order" fills the oldest first); over-balance row and over-amount total refused before sending | Manual | Pass | Payment #57 ($1,316,000) applied 11095 $1,315,457.88, 11097 $466.45 and 11096 $34.87. **Bug:** with an invalid row the error shows but Record stays enabled; clicking it does nothing (mbe-ui#424). |
| 5 | The order's Payments section: Total / Paid / Balance, the payment as a link | Manual | Pass | 11095 listed #57 and its balance dropped. |
| 6 | Apply later from a payment with credit | Manual | Pass | Credit and the order's Balance both dropped. |
| 7 | From the order: Record payment with the supplier fixed and the balance prefilled; Apply credit; the section refreshes in place | Manual | Pass | Navigating back with the browser's Back also showed the refreshed section. |
| 8 | Reverse an application with a reason; cancel a payment; repeat both from a stale tab | Manual | Pass | #57's 11096 application was reversed, then #57 was cancelled. The stale tab showed the "already cancelled" message. **Bug:** that refusal leaves the dialog open, and closing it then asks to discard (mbe-ui#425). |
| 9 | Cash from the drawer (SC-004) | Manual | Pass | #58, $10 cash on 11096 in session 10449: the banner named the session, the date row was hidden, the detail links the session. Expected cash went from $0 to −$10.00. Closing 10449 (counted $0, over $10) produced a cut ticket with "Pagos a proveedores: $10.00". #58 then shows "This payment's cash session is closed; it can no longer be cancelled." and no Cancel payment. With no session, a stale dialog switched to "To pay in cash you need a cash session opened today." on Record, and a new dialog disabled Record as soon as Cash was chosen. **Nit:** the session's advisory note ("…minus expenses and cash refunds") doesn't mention supplier payments, though the figure includes them. |
| 10 | Supplier record → "View payments" | Device; manual | **Fail, fixed** | The device test passed because it starts outside the shell. In the browser, with the shell already in the stack, the push crashed with `!keyReservation.contains(key)` and every later navigation failed until a reload (mbe-ui#426, fixed in PR #427 with `go`). |
| 11 | Rights | Manual, scratch accounts `qa082spread` (Read on 21, 20, 3) and `qa082nopay` (Read on 20, 3), facility 51 | Pass | `qa082spread`: list and #60 open with no Record payment, Apply, Cancel payment or ↶; order 11096's section has no actions; DEACERO shows "View payments" (whose crash is #426, not a rights issue). `qa082nopay`: no menu entry, no Payments section on 11096, no "View payments". The typed-URL redirect is covered by the router test. `qanoaccess` passes by rule. The accounts were made on test.api for this check only and are not in `tool/seed_test_accounts.py`. **Note:** with no Warehouses/Facilities read, 11096's receipt row reads `#12 · #51` with no kind (mbe-ui#429). |
| 12 | A server refusal | Manual, two tabs each applying $24.87 to 11096 | Pass | Tab 2 recorded #59. Tab 1 got "The amount is more than the purchase order's balance. Another payment may have been applied meanwhile.", the dialog stayed open and the balance reloaded (11096 gone). The API confirmed nothing after #59. #59 was then cancelled to restore 11096. **Nit:** after the reload the amount shows as "Left as credit $24.87", so a second Record would save a credit-only payment without a further prompt. |
| 13 | Largest text | Widget test `supplier_payments_large_text_test.dart`; manual at Extra large in Chrome | Pass | List, detail and order section hold. Sidebar labels truncate (compact, expected). |
| SC-001 | A transfer recorded and applied to three orders in under 2 minutes | Manual | Pass | #60, $1,000 typed by hand as 500 / 400 / 24.87 on 11095, 11097 and 11096: three applications, Credit $75.13, serial 7. About 31 s from the supplier search to the detail. |
| SC-005 / SC-006 | Legacy equivalents; no action without its right | Code review (T040); step 11 | Pass | none |
| English / Spanish | Every screen and dialog in both languages | Manual | Pass | No untranslated text. |

## Issues found

- mbe-ui#424: the record dialog keeps Record enabled while a row is invalid.
- mbe-ui#425: an "already reversed/cancelled" refusal leaves the dialog open, then asks to discard.
- mbe-ui#426: "View payments" on the supplier record crashes the navigator (fixed in PR #427).
- mbe-ui#428: no global error panel. A crash like #426 leaves a red (debug) or grey (release) screen with no way out.
- mbe-ui#429: `#id` fallbacks don't name the record kind ("#12" instead of "Warehouse #12").
- Danger styling for Cancel payment is part of the audit mbe-ui#417.

## Records left on dev

- `supplier_balance_cutoff` = `2026-12-12 00:00:00` (was NULL). Accounts payable (#327) can use it; set it back to NULL afterwards if the tenant should look as before.
- Payments #54–#57 and #59 cancelled. #58 (cash, $10, in closed session 10449) and #60 ($1,000, three applications, $75.13 credit) active.
- Cash session 10449 closed. The admin has no open session.
- Scratch accounts `qa082spread` and `qa082nopay` (facility 51). Credentials are in `.env` (`MBE_QA082R_*`, `MBE_QA082N_*`).
