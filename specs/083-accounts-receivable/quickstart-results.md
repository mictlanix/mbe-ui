# Quickstart results: Accounts Receivable (083)

Run on 2026-12-16 against the dev tenant (`https://test.api.mbe.mictlanix.com`, and a local mbe-api with a mailer that serves the same database) as the administrator and as `qa083receivables`. Task T036, manual-check issue mbe-ui#324.

## How it was verified

- **Live repository test**: `test/integration/accounts_receivable_live_test.dart` with `MBE_WRITE=true` passed 14/14 against test.api, and again against the local API. It covers the summary and its invariants, sorts, "overdue only", one account reconciled, the statement PDF, the scoped reader limited to facility 51 (42 customers, facility 52 refused), and an apply of 0.01 then its reverse on order 337413 (91,035 → 91,034.99 → 91,035).
- **Email**: test.api answered `email.not_configured`. The local API sent the statement to `MBE_TEST_EMAIL` only, never to a customer contact.
- **Manual pass** in the web build (Chrome, `BRAND_ID=xbe.cm`, English) against the local API, unless noted.

## Results

| Check | Quickstart | Result | Deviations / notes |
|---|---|---|---|
| Apply from the screen | 6 | Pass, with a bug | On ING. CARLOS OLVERA (6579), $10 of payment 17528 on CMC1-32961 moved the order's balance, the 90+ header figure and 17528's "To apply" by $10. The whole $9,253 of CMC1-32983 from 18091 took the order off the list. Both were reversed from Pagos. **Bug:** after a reverse in Pagos the account stayed stale until reload; payables had the same gap (mbe-ui#474). |
| Refusal from a second window | 7 | Pass | The stale dialog was refused and the account reloaded. Window B applied to the same order, so the message was "already applied to this order" rather than "what's left of the payment"; same refusal-and-reload path. |
| Print / download | 8 | Pass | The statement preview matches the header (owed, overdue, credit, net, aging). Download `estado-de-cuenta-6579.pdf` (17.7 KB). Printing on a real printer was not captured. |
| Email, real send | 9 | Pass | Live test against the local API, to `MBE_TEST_EMAIL` only. |
| No mailer | 9b | Pass | Against test.api: "Email isn't set up on the server." in the dialog, recipient kept. |
| Phone width (375 px) | 12 | Pass | KPI tiles stack, "More details" holds the limit, aging and statement buttons, which stay in view. Compact tables cut columns, accepted for now. |
| Scoped reader (`qa083receivables`) | 4 | Pass | "Facility #51" (no Facilities read), only sort and "Overdue only" in the filters, folios plain text, every-facility note shown. Email dialog takes typed addresses only, with the scope note. Salesperson shows names rather than "—", because mbe-api#363 now sends `salesperson_name`. |

## Issues found

- mbe-ui#474: the account stays stale after a payment write elsewhere (Pagos reverse; supplier payments too). Fixed in PR #479.
- mbe-ui#475: the payment applications "Reversed" chip is cut ("Revers"). Fixed in PR #477.
- mbe-ui#476: the account header's figures become two rows of KPI tiles. Done in PR #478.

## Records left on dev

- Every application made during the checks was reversed. Customer 6579 is back to its starting balances.
