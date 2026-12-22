# Quickstart: Vistas guardadas and Envíos programados

**Contracts**: [contracts/ui-contract.md](contracts/ui-contract.md), [contracts/repository.md](contracts/repository.md) | **Research**: [research.md](research.md)

## Accounts (test.api)

| Account | Rights | Use |
|---|---|---|
| admin (`MBE_POS_*`) | Everything, administrator | Every story: share and recipient pickers, every schedule |
| `qa085salesdetail` (`MBE_QA085SALESDETAIL_*`) | Sales family, not an administrator | Save, open, copy, schedule without recipients. No pickers. Sees only own schedules; opens a view admin shares with it. |
| `qanoaccess` | None | Neither Análisis entry; `GET /analytics/views` is refused |

Live tests name what they create `qa092 …` and delete it at the end. A leftover can be removed with `DELETE /analytics/views/{id}`, which takes its schedules with it (R1).

## Automated runs

```bash
flutter test test/unit/features/analytics test/widget/features/analytics
flutter test test/golden/saved_views_golden_test.dart
# live, on its own:
flutter test test/integration/saved_views_live_test.dart \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
# device, on its own, with caffeinate -dims:
flutter test integration_test/saved_views_quickstart_test.dart -d macos \
  --dart-define-from-file=.env.settings --dart-define-from-file=.env
```

**What the live test checks:**
- **Round trip:** for each kind, a saved view's stored definition equals what `SavedViewTarget` built.
- **Resolved dates:** running a query view resolves `last_month` to the same dates as a hand-built query, and its totals match (SC-002).
- **Refusals:**
  - duplicate name → `resource.already_exists`;
  - an invalid definition → `analytics.view_invalid`;
  - a Tablero schedule in XLSX → `analytics.export_source_invalid`;
  - an ineligible recipient (`qanoaccess`) → `analytics.recipient_ineligible`, with `user` and `family`.
- **Schedules:** weekly and monthly-31 schedules come back with `next_run_time`; a PATCH of `enabled` sticks.
- **Sends:** a new schedule's history is empty (total 0).
- **Rights:**
  - the non-administrator is refused `GET /users` (why the pickers are absent);
  - it lists a view shared with it;
  - it can't PATCH that view.
- **Cleanup:** deleting a view removes its schedules.

**What the device test drives:** save from Explorar → find it in Vistas guardadas → open it → land on Explorar with the saved measures → schedule it → pause → delete.

## Manual walkthrough

1. **Save (US1):** as admin, build Explorar with Ventas netas by Sucursal on "Mes pasado".
   - Guardar vista → name "qa092 ventas" → Guardar. The snackbar shows; Ver opens the list.
   - Save the Tablero, a drill-down (Ventas › Pedidos) and a Cliente 360 too.
   - Saving a second "qa092 ventas" is refused under Nombre.
2. **Open (US2):** open each saved view.
   - Each lands on its screen with the saved choices and last month's dates.
   - Copy `/analytics/views/<id>` into a new tab: it reopens the view.
3. **Edit, share, copy, delete (US3):**
   - Rename a view, change its period to "Este trimestre", and share it with `qa085salesdetail`.
   - As `qa085salesdetail`: the view reads Compartida with only Abrir and Guardar una copia. Copying it creates an own view. There is no Compartir con field anywhere.
4. **Schedule (US4):**
   - As admin, Programar envío on a report view: Semanal, Lun y Jue, 08:00, PDF, with two recipients.
   - The list shows "Lun y jue · 08:00" and the next run.
   - Add `qanoaccess` as a recipient: the editor names them with the missing family, and nothing is saved.
   - Mensual day 31 shows the shorter-month caption.
   - On a Tablero view, only PDF is offered.
   - Pause and resume with the switch; filter by Activo; then open the schedule's history and delete it there (the confirmation's Eliminar is in the error colour).
5. **History (US5):** open a schedule's history. A new schedule reads "Este envío aún no se ha ejecutado". If the tenant has a sent or failed send, check the outcome chip, counts and the localized reason.
6. **Administrators (US6):**
   - As `qa085salesdetail`, schedule an own view without recipients.
   - As admin, the list shows it with Propietario "Otro usuario" and "Vista n.º <id>", with no Edit icon; its row opens the history, which has no Eliminar or Editar.
7. **Phone (US7):** at 360 wide and the largest text, repeat 1, 2 and 4. Dialogs are sheets, nothing is cut, and only the tables scroll sideways.
8. **Timed checks (SC-001, SC-003):** with a stopwatch, saving the report on screen takes under 30 seconds and reopening it from Vistas guardadas takes two taps (open the list, tap the view); scheduling a view weekly takes under 1 minute and its next run shows at once.
9. **No access:** as `qanoaccess`, neither entry is in Análisis.
