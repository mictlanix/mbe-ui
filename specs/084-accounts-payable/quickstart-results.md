# Quickstart results: Accounts Payable (084)

Run on 2026-12-15 against the dev tenant (`https://test.api.mbe.mictlanix.com`, and a local mbe-api with a mailer that serves the same database) as the administrator and as `qa084payables`. Task T027, manual-check issue mbe-ui#327.

**Setup.** `supplier_balance_cutoff` was already `2026-12-12 00:00:00`, set in the dev database for spec 082's checks (mbe-ui#319). Two suppliers carry balances after it: DEACERO (86) with orders 11097 and 11095 and payment #60 holding $75.13 of credit, and TRUPER (125) with order 11099. For the contact send, a throwaway supplier 292 ("QA 084 Correo") with contact 3614 was created and deleted afterwards.

## How it was verified

- **Live repository test**: `test/integration/accounts_payable_live_test.dart` passed 11/11 read-only against test.api, and 12/12 with `MBE_WRITE=true` against the local API, including "email the statement to MBE_TEST_EMAIL only".
- **Device test**: `integration_test/accounts_payable_quickstart_test.dart` on macOS passed steps 1, 2, 3, 4, 8 and 9. Steps 7 and 10 are skipped by design.
- **Manual pass** in the web build (Chrome, `BRAND_ID=xbe.cm`, English) against the local API.

## Results

| Step | What | Verified by | Result | Deviations / notes |
|---|---|---|---|---|
| 1 | Navigation; no entry for a no-access account | Device; rule | Pass | `qanoaccess` passes by rule. |
| 2 | Before go-live band | Device (2026-11-29, cutoff null); widget tests | Pass | The tenant now has a cutoff, so this state wasn't seen manually. |
| 3 | Summary with a cutoff | Manual | Pass | "Balances since 2026-12-12." Totals $1,319,714.22 = DEACERO $1,315,024.33 + TRUPER $4,689.89; DEACERO net $1,314,949.20 after $75.13 credit; used ⚠ 657.51 %. A supplier with no balance (292) is not listed, as designed. Sort by overdue/oldest and Overdue only weren't tried by hand (nothing is overdue on the tenant); they are covered by widget tests. **Bug:** large amounts and the supplier name are cut off at desktop width (mbe-ui#460). |
| 4 | Account | Manual | Pass | Orders 11097 (receipt CMZU-2999, due 2027-01-11) and 11095 ("No receipt", 0, Current); total − deductions − applied = balance on both. Order links open the purchase order. **Nit:** the link's hover highlight is off-centre, and record-number columns are centred or right-aligned on three tables (mbe-ui#461). |
| 5 | Apply | Manual | Pass | ⊕ on 11095: "Apply payment to 11095", amount defaulted to $75.13 (max $75.13). "Payment applied"; owed/net $1,314,949.20, credit $0, used 657.47 %, 11095 applied $575.13, payments-with-credit emptied. Reversed afterwards from payment 60 ("Application reversed."); the account returned to its earlier figures. |
| 6 | Refusal from a stale window | Manual, two tabs | Pass | Tab B's apply of #60 was refused with "What you're applying is more than the payment's available credit." and the account reloaded to the current figures. Nothing was written twice. |
| 7 | Rights (`qa084payables`) | Manual | Pass, with a gap | Only Accounts payable in the menu; order numbers plain text; no ⊕. `?party=86` narrows to DEACERO. **Gap:** the supplier picker is hidden (no Suppliers read), so the badge shows 1 filter but nothing names it; the "Proveedor #86" chip this step expected doesn't exist any more (mbe-ui#462). |
| 8 | Statement | Manual; device | Pass | PDF `estado-de-cuenta-86.pdf`, supplier wording, letterhead, both orders, aging, payments of the last 90 days, totals matching the account. Print preview fits one sheet, nothing clipped. An empty account (292) reads "Sin límite", "Sin documentos pendientes", "Sin pagos en el periodo". |
| 9 | Email | Live test; manual | Pass | Sent to `MBE_TEST_EMAIL` (received with the PDF, body "Adeudo: $1,315,024.33. Vencido: $0.00."). From the dialog, supplier 292's contact was listed and ticked; "Sent to … · 2026-12-15 19:17" and the mail arrived with its PDF. The `qa084payables` contacts message and the refused sends (none, 11, invalid) are covered by widget tests and the device test, not repeated by hand. |
| 10 | Phone width | Manual at 375 px | Pass | Cards stack, extra figures fold behind "More details", Statement / Send by email wrap onto their own row, ⊕ and To apply reachable by sideways scroll. Truncated cells at this width are expected. Largest text is covered by the widget test. |
| English | All screens and dialogs | Manual | Pass | No untranslated text outside the PDF, which is Spanish by design. |

## Issues found

- mbe-ui#460: large amounts truncated in the summary table at desktop width (likely in Accounts receivable too).
- mbe-ui#461: in-table record links: off-centre hover highlight, inconsistent column alignment.
- mbe-ui#462: a URL filter whose picker is hidden by rights is invisible in the filter sheet (likely in Accounts receivable too).

## Records left on dev

- `supplier_balance_cutoff` still `2026-12-12 00:00:00` (was NULL before spec 082's checks). Set it back to NULL if the tenant should look as before go-live.
- Payment #60 gained one more application to 11095 ($75.13, 2026-12-15 19:38), now reversed; its credit is $75.13 again.
- Supplier 292 and contact 3614 were deleted.
