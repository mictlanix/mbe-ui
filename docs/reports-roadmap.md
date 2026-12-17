I'd write one foundation spec first, then one small spec per report group, each extending the screen it touches. That matches how the repo has run so far: one spec per roadmap issue, combined only when two issues share a screen (as 066 did with #48 and #49).

## Proposed sequence

| # | Spec | Covers | Roadmap |
|---|---|---|---|
| 1 | **Analytics foundation**: the client for the `/analytics` routes and its models, the Análisis nav group, the Tablero with alerts and one section per family, drill-down, and export jobs (whether the server returns the file or a 202 background job) | Core of ui#233 | Part of #89 |
| 2 | **Explorar + Reportes index**: the report builder (measures, dimensions, date grain, comparison, top N) and the index of report groups that open it preset | Rest of ui#233 | Closes #89, #91, #93 |
| 3 | **Stock and kardex**: value, restock and history added to Existencias and Kardex | ui#238 (inventory) | Closes #95 |
| 4 | **Receivables and Cliente 360**: aging columns, balance as of a month-end, DSO and CEI, and the customer 360 screen | ui#238 (receivables) | Closes #97 |
| 5 | **Payments + CSV downloads**: salesperson filter and summary by payment method on Pagos, plus the Descargas CSV screen (privilege 113) | ui#233 (exports) | Closes #99, #105 |
| 6 | **Commissions**: the Provisional badge, grouping by agent, label or participation, and the 6-month chart (an agent with privilege 112 sees only their own lines) | ui#238 | Closes #101 |
| 7 | **Fiscal and purchases by supplier** | ui#238 | Closes #103 |
| 8 | **Saved views and scheduled sends** | Rest of ui#238 | none |

Why this split:
- **Spec 1 is the only real dependency.** Specs 3–8 all use its client and models, so once it is merged they can go on separate branches in any order, even in parallel.
- **Specs 3, 4, 6 and 7 extend existing screens**, as you decided. That keeps each one a small, reviewable diff with its own manual-check issue, like 083 and 084 had.
- **Specs 5 and 8 combine or stand alone deliberately.** #99 and #105 are each too small for a spec of their own. Saved views and schedules have no roadmap issue, so they can come last or wait.
- **"Preguntar" (generative UI) is not in any spec** until mbe-ui#458 decides it. It would build on spec 2's definitions anyway.

## How to run each one
- **Before `/speckit.specify`:** settle the mbe-ui#458 questions that touch that spec, or carry them into `/speckit.clarify`. At least the questions on Tablero layout and the Explorar defaults block specs 1 and 2.
- **Input line:** list the roadmap issues it covers (`mictlanix/mbe-roadmap#NN`), mbe-ui#233 or #238, and the canvas artboard link (`…#artboard-Stock` and so on). The canvas stands in for the wireframes step, so skip `speckit-wireframes-draft` unless a spec adds a screen the canvas doesn't show.
- **API contract:** point the plan at mbe-api specs 037 and 038, not the legacy reports doc. The rules that matter are already settled: the server computes every figure, cost fields are absent without the cost privilege, ratios come as fraction strings, and history starts in 2025.
- **PRs:** write `Closes mictlanix/mbe-roadmap#NN` per the table. Close ui#233 with spec 2's PR and ui#238 with whichever of specs 3–8 merges last.

Specs 1 and 2 could be one spec, but together they are the biggest piece of UI work in the batch, larger than anything since 075. I'd keep them apart so the dashboard can merge on its own.
