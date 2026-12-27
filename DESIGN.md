# MBE-UI Design Document

## 1. Overview

**mbe-ui** is the Flutter frontend for Mictlanix Business Essentials (MBE) —
sales, inventory control, invoicing, and accounting. It is part of a
ground-up rewrite that splits the legacy monolith (`mbe`) into:

- **mbe-api** — backend service (Python), built from scratch
- **mbe-ui** — this project, a Flutter client consuming mbe-api

### Target platforms

The Flutter project scaffold already includes `android`, `ios`, `web`,
`windows`, `macos`, and `linux`.

**Decision**: the first delivery targets desktop/web (`web`, `windows`,
`macos`, `linux`), with a desktop/web-oriented layout (§4.2). Mobile
(`android`, `ios`) remains scaffold-only for now — future mobile-specific
layouts may be developed for particular users/use cases (e.g. inventory
management on the warehouse floor).

---

## 2. Architecture

### 2.1 Layering

**Decision**: a simple three-layer split per feature, avoiding
over-engineering for a project this size.

```
presentation/   widgets, screens, view-models (state)
domain/         entities, business rules, repository interfaces
data/           DTOs, API clients, repository implementations
```

- **presentation** depends on **domain** only (never directly on `data`).
- **data** implements interfaces defined in **domain**.
- Keeps business modules (sales, inventory, invoicing, accounting)
  testable without spinning up the API.

### 2.2 Project structure — feature-first

**Decision**: organize by business feature/module rather than by technical
layer at the top level, since MBE's domains (sales, inventory, invoicing,
accounting) map cleanly to how the team will divide work.

```
lib/
  app/                  # app bootstrap, routing, theme, DI setup
  core/                 # shared utilities, networking, error types, widgets
  features/
    auth/
      data/
      domain/
      presentation/
    sales/
    inventory/
    invoicing/
    accounting/
  main.dart
```

**Alternative**: layer-first (`lib/presentation`, `lib/domain`, `lib/data`
each containing all features). Simpler for very small teams, but tends to
create merge conflicts and makes ownership boundaries fuzzier as modules
grow. Feature-first is recommended given the four distinct business domains.

### 2.3 State management

| Option | Recommendation | Notes |
|---|---|---|
| **Riverpod** | ✅ Decision | Compile-safe DI + state, testable without `BuildContext`, good fit for feature-first structure, async data (`AsyncValue`) maps naturally onto API calls. |
| Bloc/Cubit | Alternative | More boilerplate, but very explicit event/state contracts — useful if the team wants strict auditability of state transitions (relevant for accounting flows). |
| Provider only | Not recommended | Lighter-weight but less ergonomic for async/error states; Riverpod supersedes it. |

**Decision**: **Riverpod**, with `AsyncNotifier`/`Notifier` per feature for
data that comes from mbe-api, and plain `Notifier`/`StateProvider` for local
UI state (form state, filters, selections).

### 2.4 Navigation

**Decision**: **go_router**.

- Declarative routes map well to deep-linking on web (e.g.
  `/sales/invoices/123`).
- Supports nested navigation/shells — useful for a desktop/web layout with a
  persistent side nav plus per-module sub-routes.
- Integrates with Riverpod for auth-based redirect guards (e.g. redirect to
  login if no valid session).

Route structure should mirror the feature folders:
`/sales/...`, `/inventory/...`, `/invoicing/...`, `/accounting/...`,
`/auth/...`.

**Shell tabs are reached with `go`** (constitution v1.20.0, #450). A route
inside the `StatefulShellRoute` (a side-nav tab or a route nested in one)
is opened with `go` from any page outside the shell. `push` is for pages
outside the shell (records, forms) and for routes nested in the tab that
is already showing. A push of a shell route from outside the shell makes
go_router clone the shell onto the root navigator; the duplicate page keys
break the navigator until a reload (#426). `ShellSafeGoRouter` enforces
this: debug builds and tests throw with the fix in the message, and
release builds fall back to `go`.

**Addresses are in English** (constitution v1.24.0, #526). Every part of an
address that is hard-coded (paths, query keys, constants and enum values) is
in English, lowercase ASCII, with words joined by hyphens, whatever the app's
language: `/analytics/explore?period=last-month&show=table`. A Spanish or
accented value reads as part of the interface, and it can't follow the
language without breaking the link. Values that aren't the app's own words
keep their spelling: database records and user text (ids, codes, names,
searches), and mbe-api's keys (`m=net_sales`). A renamed key or value isn't
read under its old name, since an unknown one falls back to the default; a
choice the app remembers for the user is, so an update never loses it.

### 2.5 Dependency injection

Riverpod's provider graph doubles as DI: repositories, API clients, and
services are exposed as providers and overridden in tests with fakes/mocks.
No separate DI framework (e.g. `get_it`) needed unless Riverpod is rejected.

---

## 3. Backend Integration (mbe-api)

Since mbe-api is also being built from scratch, the UI and API contracts can
co-evolve — but the UI should be designed against a stable contract
(OpenAPI/JSON Schema) rather than ad-hoc shapes, to avoid churn.

### 3.1 HTTP client

| Option | Recommendation |
|---|---|
| **dio** | ✅ Decision — interceptors for auth headers, retry, logging; widely used with Riverpod. |
| `http` package | Alternative — minimal, but requires hand-rolled interceptor logic for auth refresh and error mapping. |

### 3.2 Auth

**Status**: implemented in a first version on mbe-api (`/api/v1/auth/*`,
`/api/v1/users/*`), per the published OpenAPI spec (§3.3).

- **Login**: `POST /api/v1/auth/login` — OAuth2 "password" grant
  (`application/x-www-form-urlencoded`, fields `username`/`password`),
  matching `dio`'s/`openapi-generator`'s standard `OAuth2PasswordBearer`
  client. Returns `{ access_token, token_type: "bearer" }`.
- **Token**: HS256 JWT, 8-hour expiry (`exp`), carrying `sub` (user_id),
  `session_version`, `administrator`, and `store_id`. There is **no refresh
  endpoint** — see open question in §7. An 8-hour token is workable for a
  single workday; plan for re-login rather than silent refresh for now.
- **Session invalidation**: every request is validated against
  `user.session_version` in the DB (incremented whenever an admin edits the
  user). A mismatch invalidates the token server-side even before `exp`.
  A `dio` interceptor should treat any 401 as "session no longer valid" and
  redirect to `/auth/login` — there's nothing to retry.
- **Current user / privileges**: decode `sub` (user_id) from the stored JWT,
  then `GET /api/v1/users/{user_id}` to fetch the full profile — `settings`
  (default store/POS/cash drawer) and `privileges` (per-module RBAC, §3.7).
  Cache this in a Riverpod `AuthNotifier`/session provider after login.
- **Password change/recovery**:
  `POST /api/v1/auth/change-password` (self-service, requires old password),
  `POST /api/v1/auth/recover` (consumes a signed recovery token),
  `POST /api/v1/users/{user_id}/recover-password` (admin-triggered, returns a
  signed time-limited recovery token — admin must relay it to the user).
- Store the access token via `flutter_secure_storage` (mobile/desktop); web
  storage has weaker guarantees but is acceptable for an 8-hour token with
  server-side `session_version` revocation as a backstop.
- A `dio` interceptor attaches the bearer token and redirects to login on 401
  (see above — no refresh-on-401 until mbe-api adds a refresh endpoint).

> Note: mbe-api currently stores passwords as SHA1 (matching the legacy `mbe`
> scheme) — a bcrypt/argon2 migration is planned per the migration spec
> (`mbe/docs/specs/12-users.md` §"Password Storage Migration") but not yet
> implemented. No action needed in mbe-ui; the hashing scheme is server-side.

### 3.3 Data models & serialization

**Decision**: mbe-api publishes an OpenAPI (Swagger) spec
(`GET /openapi.json`, currently `v0.1.0`). mbe-ui will generate its API
client and DTOs from that spec using `openapi-generator` with the `dio`
generator, keeping client models in sync with the backend automatically
rather than hand-maintained.

**Status**: the spec currently covers `health`, `auth`, and `users` (incl.
`UserResponse`, `PrivilegeResponse`, `UserSettingsResponse`, etc. — see §3.7).
Codegen for the `auth`/`users` feature modules can be bootstrapped now; the
spec will grow incrementally as mbe-api implements master data, sales,
inventory, invoicing, and accounting endpoints. Re-run codegen as the spec
expands rather than waiting for full coverage.

Generated DTOs sit in `data/`; map them to immutable domain entities
(`freezed`) in `domain/` so presentation code isn't coupled to generated/
API-shaped classes, and spec changes don't ripple directly into the UI.

**Repo boundary**: "co-evolve" means mbe-ui adapts to mbe-api's published
contract, not that an mbe-ui session edits mbe-api's source directly — even
though both are commonly checked out side by side locally, they're
independently owned and released. When a feature needs a backend change
that doesn't exist yet (a new endpoint, a schema/projection field, etc.),
file an issue against mbe-api describing the exact change and record it as
an external dependency in the feature's plan; implement the mbe-ui-side
consumption once it ships and the client is regenerated. (Prompted by
`specs/008-merge-products`, where a suggestion-row field the merge picker
needed — `sku` on the products-list projection — didn't exist yet.)

**File uploads (`multipart/form-data`)**: the `dio` generator has repeatedly
emitted `String`-typed parameters for endpoints whose OpenAPI schema marks a
field `format: binary` — the generated wrapper then sends the value as a
plain form field (`FormData.fromMap`/`encodeFormParameter`), not a real file
part. The server (FastAPI `UploadFile`) rejects that with `"Expected
UploadFile, received: <class ...>"`; a base64-encoded string is not an
acceptable substitute. Confirmed twice: `ProductRepositoryImpl.uploadPhoto`
(spec 004) and `TaxpayerCertificateRepositoryImpl.upload` (spec 015 — the
generated method originally shipped with `String certificate`/`String key`
params and base64-encoded bytes, which the live server rejected on first
real use). For any new binary-upload endpoint, verify the generated
signature against a live upload before trusting it; if it's `String`-typed,
bypass the generated wrapper and call `dio.post(path, data:
FormData.fromMap({..., 'field': MultipartFile.fromBytes(bytes, filename:
...)}))` directly, deserializing the response with
`appSerializers.deserialize` (`lib/core/network/api_serializers.dart`) the
same way the generated method would — never the raw `standardSerializers`,
which reads mbe-api's timestamps six hours off (spec 043,
mictlanix/mbe-ui#176).

### 3.4 Error handling

- Map API errors (validation errors, 4xx/5xx) to a small set of domain error
  types (`ValidationError`, `NotFoundError`, `AuthError`, `ServerError`,
  `NetworkError`, `CreditHoldError`).
- Surface these consistently in the UI via a shared error-display widget
  (snackbar/banner), rather than each screen handling raw exceptions.
- Show the user a message from the app's own translations, not the server's
  text. Since mbe-api spec 036, every error carries a stable `code` and raw
  `params` beside its English `detail`; the app keeps them on the error and
  builds the message in the current language when it is shown, formatting
  amounts and dates as everywhere else. An English sentence is no
  explanation in the `es-MX` default, and the server's prose can change
  without notice while a code cannot. The server's `detail` remains the
  fallback for a code the app has no message for, so a newer server never
  breaks an older app. Behaviour that depends on which refusal it was (a
  redirect, telling two refusals apart) reads the code too. Established by
  specs/058-localized-api-errors.

### 3.5 Offline / caching

**Decision**: the app is 100% online — no offline support. All reads and
writes go directly to mbe-api; no local persistence/sync layer is needed.

### 3.6 Document generation (PDF)

**Decision**: mbe-api generates PDFs server-side — both CFDI invoice
representations and POS sale tickets — replacing the legacy `mbe` pipeline
(jsreport + PhantomJS). mbe-ui does not generate PDFs; it fetches the
rendered bytes (e.g. `GET /invoices/{id}/pdf`) and uses the
[`printing`](https://pub.dev/packages/printing) package to preview, print,
download, or share them.

- CFDI representation PDFs are built by mbe-api from the stamped CFDI data
  (UUID, sello digital, QR), not relied upon from the PAC — mbe-api owns the
  full representation, consistent with the official format (per the attached
  sample).
- POS tickets follow a fixed-width template (per the attached sample),
  rendered by mbe-api the same way.
- mbe-api's templating/rendering library (e.g. WeasyPrint for HTML/CSS
  templates closest to the old jsreport approach, vs. ReportLab/fpdf2 for
  programmatic layouts) is an mbe-api implementation detail, out of scope for
  this document.

### 3.7 Authorization / permissions model

mbe-api carries over the legacy `mbe` RBAC model wholesale (see
`mbe/docs/specs/12-users.md` and `mbe/docs/constants.md` §`SystemObjects`/
§`AccessRight`):

- **`SystemObjects`**: a flat enum of ~114 integer codes, one per
  module/sub-feature/report (e.g. `0 = Products`, `7 = SalesOrders`,
  `92 = Users`, `44 = POS`, ...). This is effectively the permission gate
  catalog for every screen and action across sales, inventory, invoicing,
  and accounting.
- **`AccessRight`**: a `[Flags]` bitmask per `(user, SystemObject)` pair —
  `Create=1`, `Read=2`, `Update=4`, `Delete=8` (combine by OR; `15` = full
  access).
- `UserResponse.privileges` (from `GET /api/v1/users/{user_id}`) returns one
  `PrivilegeResponse` per `SystemObject` the user has a row for, each with
  the raw bitmask plus precomputed `allow_create`/`allow_read`/
  `allow_update`/`allow_delete` booleans.
- `administrator = true` bypasses all privilege checks (both server- and
  client-side equivalents should mirror this).
- Missing privilege row = no access (deny by default).

**Implications for mbe-ui**:

- Define a `SystemObject` enum/constant table in `core/` mirroring mbe-api's
  integer codes — generate or hand-maintain it alongside the OpenAPI client
  so values stay in sync as mbe-api adds modules.
- A session-scoped Riverpod provider (populated from `UserResponse` at login,
  §3.2) exposes `bool can(SystemObject, AccessRight)`, short-circuiting to
  `true` when `administrator`.
- **Navigation**: go_router redirects/guards and the side nav (§4.2) use
  `can(object, Read)` to hide/block routes the user has no access to —
  mirroring the legacy "menu item only visible if `AllowRead`" pattern.
- **Widgets**: shared list/detail screens (§4.3) use `can(object, Create|Update|Delete)`
  to show/hide action buttons (new, edit, delete) per screen, rather than
  each feature re-implementing the check.
- Each feature module's routes/screens should document which `SystemObject`
  code(s) they correspond to (most map 1:1, but some — e.g. `11 Addresses`,
  `12 Contacts` — gate inline sub-panels rather than top-level routes).

---

## 4. UI/UX Guidelines

### 4.1 Design system

**Decision**: mbe-ui adheres to **Material Design** (Material 3, Flutter's
default) — no platform-specific (Cupertino) UI branches. Material 3 gives
good defaults across all six target platforms and has built-in support for
adaptive layouts.

**White-labeling**: MBE is open source and deployed for multiple customers,
so branding (seed color, logo, app name, typography) must be configurable per
deployment rather than hardcoded:

- A `ThemeData` is built from Material 3's `ColorScheme.fromSeed`, but the
  seed color (and other brand tokens — logo asset, app display name) is read
  from a per-deployment configuration rather than a constant in `app/theme/`.
- **Decision**: configuration source is **build-time brand selection**
  (`--dart-define-from-file=deploy/<customer>.env` for app settings and
  in-app brand tokens, plus generated native build config for a brand's
  bundle/application id, display name and artwork — see
  `specs/045-deploy-scripts`), producing per-customer builds from one
  codebase, not a runtime tenant config fetched from mbe-api. Gradle/Xcode
  `--flavor` is deliberately not used: each flavor needs edits to shared
  native project files, so adding a customer would no longer be "add
  files only".
- All UI stays within Material 3 component shapes/structure regardless of
  theme — customization is limited to color scheme, typography, and branding
  assets, not layout/structure, to keep the design system consistent across
  customers.

**Identifiers and dates in mono** (#453): record identifiers (numbers,
folios, serials, RFCs, UUIDs, a draft's `#id`) and dates or date-times are
set in the bundled `RobotoMono` face (`typeRoles.recordId`,
`typeRoles.timestamp`) wherever they stand alone as a displayed value:

- table cells (`DataTableColumn.id`, `DataTableColumn.timestamp`);
- the value of a read-only detail field (`CompactField`) or fact, through
  `RecordIdText.inherit` / `TimestampText.inherit`, which keep the field's
  size and color and change only the face;
- a document header's folio (`RecordIdText.inherit`).

One that sits inside a sentence ("Solicitado por Ana el 2026-12-16") or
shares a line with other text ("Ana · 2026-12-16") stays in that text's face:
a line never switches face midway. Editable date inputs, amounts (the
tabular `money` role) and product codes (spec 022 FR-028) are not covered.

**Light/dark mode**: Generate both a light and dark `ColorScheme` from the
same per-customer seed color (`ColorScheme.fromSeed(seedColor: ..., brightness: Brightness.light/.dark)`),
and let the end user choose Light / Dark / System in app settings via
`MaterialApp.themeMode`, persisted locally (e.g. `shared_preferences`) per
user/device.

### 4.2 Responsive / adaptive layout

**Decision**: the first delivery targets the **Expanded** (desktop/web) tier
only — persistent side navigation rail/drawer, multi-pane layouts (e.g. list
+ detail), data tables and multi-column forms.

A **Compact** (phone) tier — single-column, bottom nav or drawer — is
deferred until a mobile-specific use case is scoped (e.g. inventory
management on the warehouse floor, per §1).

Even so, centralize `LayoutBuilder`/`MediaQuery` breakpoints in `core/` from
the start, so adding the Compact tier later doesn't require each feature to
retrofit its own breakpoints.

### 4.2.1 Catalog/list row actions — Edit-only, click-to-view

**Decision** (constitution §VI, amended 2026-07-05 per specs/007-catalog-ui-improvements-2):
every catalog/list screen's row exposes exactly one row-level icon action,
**Edit** — no per-row View or Delete icon. Clicking anywhere else on the row
opens the same detail screen **read-only** (titled as a "View" screen, not
"Edit"); from there, a user holding the update privilege gets an explicit
control, in the record's shared action area (§4.2.2, §4.3), to switch to the
editable form. Create stays toolbar-only. Delete/soft-delete moves off the
list entirely onto the record's own detail screen — typically a
warning-styled button in the form body, though a module may keep it as a
detail-screen app-bar action if a form-body button doesn't fit (the Users
admin screen does this).

**Rationale**: an earlier version of this rule (through constitution v1.4.0)
put View, Edit, and Delete all on the row as three separate icons. Usage
feedback showed this added visual noise without reducing risk: a stray click
anywhere on the row still opened the *editable* form, so "safe browsing" was
never actually the default. Defaulting row-click to read-only, and shrinking
the row's icon surface to just Edit, makes the safe path the path of least
resistance while keeping editing and deletion one deliberate step away.

### 4.2.2 Screen-level actions — buttons in the body, not AppBar icons

**Decision** (constitution §VI, amended 2026-07-19, **superseded**
2026-07-25 per specs/017-ui-consistency-filters — see below): `AppBar.actions`
was reserved for exactly one thing — the read-only-to-edit toggle from
§4.2.1 (and, optionally, a detail screen's own delete action, per the Users
admin screen precedent). Every other screen-level action — Create, a bulk
operation like Merge, or a shortcut into a related feature's own screen —
is a `FilledButton`/`OutlinedButton` in the screen body: beside the search
bar via `CatalogFilterBar`'s `actions` slot on list screens (as
`products_list_screen.dart` already does for Create and Merge), or in the
form body on detail screens.

**Rationale**: specs/011-product-pricing initially added a "view pricing"
shortcut to the product detail screen's `AppBar.actions` before it was
corrected to a products-list row action instead. Without a codified rule,
each new cross-feature shortcut risked landing back on the AppBar by default
since that's where the one legitimate icon action already lives. Naming the
AppBar as reserved, and the button-in-body placement as the default for
everything else, avoids re-litigating this per feature.

**Superseding decision** (constitution §VI, amended 2026-07-25 per
specs/017-ui-consistency-filters): the read-only-to-edit toggle **also**
moves out of `AppBar.actions`, into the record's own form body, as a labeled
`OutlinedButton` sitting alongside Save and Delete rather than as an
unlabeled app-bar icon separated from the actions it precedes. A record
detail screen's `AppBar.actions` is now empty by default; the previously-
allowed app-bar delete exception (Users admin screen precedent) is retained
verbatim for a module whose body genuinely cannot fit a delete button, but
no module uses it today.

This is implemented once, in `core/widgets/record_form_actions.dart`
(`RecordFormActions`, §4.3), and adopted by every one of the 18 record
detail screens — not reimplemented per screen. `RecordFormActions` renders,
in fixed left-to-right order: `[ Delete ]` (only while editing, only with
the delete privilege) then either `[ Edit ]` (read-only, only with the
update privilege) or `[ Save ]` (editable/create), so the same action area
holds the record's entire command surface across all three states, in the
same on-screen position, rather than splitting Edit into the app bar and
Save/Delete into the form. `Edit` renders as an `OutlinedButton` — visually
a lighter sibling of the `FilledButton` Save, ranking it correctly as a mode
switch rather than a commit. `Delete` also became `OutlinedButton`-styled in
the error color, rather than a filled error block, so the destructive action
reads as unmistakable without being the loudest thing on an otherwise
read-only-looking form.

**Rationale for the reversal**: user feedback found the split itself to be
the friction — the one control a user needs to *start* acting on a record
sat in a different visual location (an unlabeled top-right icon) from the
controls that appear the moment they do (bottom-of-form buttons), forcing
the user to learn two places for one continuous task. Centralizing the
whole action set in `RecordFormActions` also converts "move the affordance"
from an 18-screen edit into a one-component edit, the same lesson the
2026-07-19 amendment itself was trying to teach — it just drew the reserved
boundary one iteration too early, around the app bar, rather than around a
shared component. See specs/017-ui-consistency-filters/research.md §2 and §7
for the full before/after comparison and the amendment sequencing (the rule
change lands with the first converted screen, so no shipped screen is ever
mid-flight between the two rules).

### 4.2.3 Record surfaces — full screen vs. shared side panel

**Decision** (constitution §VI, amended 2026-08-30 per
specs/035-crud-ui-refinements): §4.2.1 and §4.2.2 are stated in terms of a
record's own **surface**, not literally a "detail screen" — a surface is
either a full detail screen (its own route) or the shared responsive side
panel opened over the entity's list screen
(`core/widgets/record_sheet.dart`, `showRecordSheet`). Which surface an
entity uses is a per-entity choice, decided by the form's complexity
(amended 2026-10-22). An entity gets a full detail screen when **any** of
the following holds:

- it owns nested child collections or linked-record sections;
- its form has **more than 15 own fields**;
- it needs its own per-record URL.

Every other entity uses the shared panel. "Own fields" counts the inputs on
the record itself: text fields, pickers, toggles and status. It excludes
linked-record sections, child collections, dividers and the action area.

At the time of writing, these entities use a full detail screen:
- Products, Facilities, Taxpayer Issuers, Users and User Profiles, for
  their child collections.
- Customers, which moved 2026-10-17 in specs/046-catalog-improvements when
  its addresses, contacts and taxpayer-recipient sections outgrew the panel.
- Suppliers, which moves with specs/050-supplier-sub-panels for its
  addresses, contacts, bank accounts and agreements.

The remaining catalogs use the panel, for example Labels, Employees,
Vehicles and Price Lists. Employees has the largest panel form, at about
13 own fields.

These lists are illustrations, not the rule: an entity moves when it
starts to meet a criterion. Both surfaces render the identical form via the same
`RecordFormActions` (§4.2.2, §4.3) and satisfy §4.2.1's row-click,
read-only-label, edit-toggle, and delete-placement rules identically. A
panel surface simply has no `AppBar` of its own, so its read-only-to-edit
toggle and Delete action live entirely within the shared
`RecordFormActions` body area — not an exception to the app-bar-empty
rule, just that rule trivially satisfied by a surface that never had an
app bar to begin with.

**Rationale**: specs/035-crud-ui-refinements converted fourteen catalogs'
create/view/edit presentation from a pushed full-screen route to the
panel, a deliberately lighter-weight flow for records that don't need a
deep-linkable per-record URL or nested child collections — the fourteen
converted entities accept losing that deep link in exchange for staying
on the list screen throughout create/view/edit. Every rule §4.2.1/§4.2.2
already stated held for the panel too once it existed (both render the
same form through the same shared component), so this decision names the
shared concept the two surfaces already had in common rather than writing
a second, parallel set of panel-specific rules that would drift from the
screen rules over time. See specs/035-crud-ui-refinements/research.md and
plan.md for the full before/after and the entity-by-entity conversion
list.

**Why criteria instead of a list** (2026-10-22): until v1.14.0 the
constitution enumerated which entities used which surface. The list was
only meant as examples, but it read as the rule, so every entity that
outgrew the panel needed a constitution amendment of its own (Customers
in v1.13.3, then Suppliers). Spec 035 already had a criterion: simple
records go in the panel, and records owning nested collections or needing
a deep link get a full screen. That criterion is now the rule. The
15-field ceiling was set so that no current panel form crosses it. At
about 13 own fields, Employees is the largest panel form today, while
Customers moved with about 11, because of its sections. So field count
was never what decided it. The ceiling exists so that a future
long-but-flat form does not get crammed into a 640 px panel.

### 4.2.4 Data tables — one line per cell, one vertical scroll

**Decision** (product owner, 2026-12-07, mbe-ui #330, #337, #340): a table
cell never wraps under the fixed row height and gets cut off. Manual checks
at the largest text size found folios cut in half ("Borrador #32086" on two
lines), status chips clipped to "Borrad", and product names in Existencias
losing their last word even at the normal size.

- **One line.** Every cell and header holds one line and ends in "…" when it
  doesn't fit, with the full text on hover. Rows and fixed column widths
  grow with the text size, so one line never clips.
- **What must not truncate gets its width.** Status chips, folios and
  amounts get a column that fits their content at the current text size.
  A status column is sized from the chip's longest label, not a guess.
- **Sideways scrolling is the last resort, not forbidden.** Truncating a
  descriptive column is still preferred. When the columns that must not
  truncate, plus a few characters for each of the others, can't fit the
  window, the table scrolls sideways rather than cutting a status or a
  folio.
- **One vertical scroll per screen.** The product owner's concern with
  sideways scrolling was the user having to work out which area of the
  screen scrolls. A table either fills the screen and scrolls itself, or
  sits in a scrolling page sized to its rows (`shrinkWrap`); never a
  scrolling table inside a scrolling page. The horizontal scrollbar sits at
  the bottom of the visible table.
- **The columns that identify a row stay put.** When a table scrolls
  sideways, its leading identifying columns (the folio, or the photo and
  code of a product) freeze, so a row stays recognisable while the rest
  scrolls. This reverses spec 007 FR-001 ("no column frozen"), which was
  written when tables never scrolled.

### 4.2.5 Document action bar — destructive leading, primary trailing

**Decision** (constitution §VI, amended 2026-12-12): a record that has
workflow actions beyond Edit/Save/Delete renders them through one shared
document action bar, not a per-screen row. Examples are Confirm, Cancel, Void,
Reject, Approve, Reverse and Print, on transactional documents: orders,
vouchers, requests, deliveries, payments, refunds and inventory documents.

The bar has two groups:

- **Leading:** actions that cancel, void, reject, reverse or delete the
  record. They use the same error style as `RecordFormActions`' Delete: an
  `OutlinedButton` with error foreground and border. Each one's confirm
  dialog marks its primary action destructive
  (`ResponsiveDialogAction(destructive: true)`), so the commit button is
  filled in the error colour too.
- **Trailing:** every other action, hugging the end edge with the primary
  (filled) action last and 8 dp between buttons.

Both groups wrap on narrow widths and never overflow. RBAC-gated actions are
absent, not disabled, as everywhere else. Catalog records keep
`RecordFormActions` (§4.2.2). The document bar is for records whose commands
are state transitions, not edits.

**Rationale**: `RecordFormActions` was built for the catalog's
Edit/Save/Delete. When the transactional documents arrived (specs 059–084),
their commands did not fit it. Each screen hand-rolled its own action row,
copying whichever screen it was modelled on. The #314 manual checks
(2026-12-12) found what that drift costs:

- On the expense voucher detail, the trailing group floated mid-screen. It
  sat in a loose `Flexible` holding half the row, and `WrapAlignment.end`
  only aligned within that slot (mbe-ui#416).
- A survey found danger styling on cancel/void/reject on only about half of
  the document screens. Only two confirm dialogs marked their action
  destructive (mbe-ui#417).

The earlier rule mentioned a "warning-styled" delete only as an example, so
nothing required it. This is the same lesson as §4.2.2: a placement or style
rule only holds once it lives in one shared component.

### 4.2.6 Rules scoped by criterion, not by record kind

**Decision** (constitution v1.18.0, 2026-12-12): several §4.2 rules were
written while the app was a set of catalogs. Each was scoped to the case in
front of it: "catalog records", "data tables", "multi-field forms", "list
screens", "create/update/delete". The transactional documents of specs
059–084 then fell outside the wording while still having the problem each
rule addresses. Each rule is now scoped by the criterion it protects:

1. **Two kinds of record.** A *form record* (a catalog entity) is edited by
   switching its surface from View to Edit. A *document* (order, voucher,
   request, delivery, payment, refund, inventory document) is editable or
   not according to its workflow state and the user's rights, and changes
   state through workflow actions (§4.2.5). The §4.2.1 row rules (Edit icon,
   read-only row click, View label, Edit toggle) bind form records. A
   document row opens the document as it stands, with editing controls
   only where state and rights allow. One criterion binds both: a row click
   never commits a change.
2. **Rights vs. preconditions.** Every action that changes server state is
   gated by rights, including workflow transitions (Confirm, Void, Approve,
   Stamp), not only create/update/delete. A missing right makes the action
   absent. An unmet precondition the user can resolve (no lines yet, total
   is zero, no open session) disables it, with a tooltip naming the reason.
   **Input is a precondition too** (v1.19.0, #424). A dialog's primary
   action is disabled while its input can't be sent. That covers a missing
   required field, a field or cross-field error (a row above its balance,
   a total above the amount) and a blocking state (no open session). An
   untouched field shows no error on open; its error appears once it has
   been edited, and the inline error then names the reason, so no tooltip
   is added. An empty required field is marked required (label or `*`)
   and needs no error text. A check that only the server or a fresh read
   can answer (the cash session re-read just before posting) still runs on
   press and shows its refusal inline. Full-screen form records
   (`RecordFormActions` with `Form.validate()`) keep validate-on-save,
   because their errors map to fields the user may have to scroll to.
3. **Truncation anywhere.** §4.2.4's fallback and never-truncate criteria
   bind any text the app shortens: fact strips, cards, chips, record
   headers, dialog summaries. They are not limited to table cells.
4. **One content column per screen.** Every section of a screen shares one
   max width and one leading edge: header grid, tables, sub-panels, totals
   and action bar. A section must not be width-capped while its sibling
   spans edge to edge.
5. **Unbounded means paged, wherever it renders.** Pagination, and search
   where the endpoint supports it, bind any list of an unbounded dataset: a
   detail screen's sub-section or tab, a panel, a dialog, a picker. They are
   not limited to list routes.
6. **No screen app-bar actions.** §4.2.2's empty `AppBar.actions` binds every
   screen, not only record detail screens. The Users-delete exception is
   kept.
7. **Destructive means confirmed.** Every destructive action asks for
   confirmation before it runs, wherever it appears (removing a draft line
   included). Void, reject and reverse also ask for a reason when the server
   records one.
8. **No decision before the data.** Text, a banner or an action chosen from
   loaded data waits for that data. It shows the region's loading state
   meanwhile, and an error resolves to the shared error display, never to a
   default branch.
9. **A number standing in for a name says what it numbers** (v1.21.0,
   #429). When a screen can't read a related record's name (no catalog
   right, a deleted record, a failed lookup), it shows the record's kind
   and number through `entityRef`: "Warehouse #12" / "Almacén #12", never a
   bare "#12". This holds even in a column or field already headed by the
   kind, so there is one rule to keep. Two cases keep the bare number. A
   document's own number is its name: a folio, "Draft #12", or a sales
   order or cash session referred to by number. And a sentence that names
   the kind right before the value ("Facility {name}", "Product: {code}")
   would otherwise read "Facility Facility #51".
10. **An identifier is not a number to compare** (v1.22.0, #469). A column
    whose values identify records (an order number, a folio, a serial, a
    draft's `#id`) starts at the leading edge, like text, header included.
    Right alignment is for figures that are compared or summed: amounts,
    quantities, counts, percentages. A row's number is read and matched, so
    it lines up with its header and with the record links of #461. This
    holds whether the column is built with `DataTableColumn.id`, a
    `DocumentFolio` or a link.

**Rationale**: the spec 081 manual checks (mbe-ui#314, 2026-12-12) turned up
three issues that a correctly scoped rule would have prevented:

- **#416, #417:** document action rows (item 1 and §4.2.5).
- **#415:** the cash session close section outside the header's content
  column (item 4).
- **#414:** the purchase order payments banner, which showed the "before
  cutoff" message while the supplier balance was still loading (item 8).

Items 3, 5 and 6 were already followed in most places by convention. Item 2
writes down a practice the voucher and purchase order screens already use.
Item 2's input clause came from the spec 082 manual checks (#319, #424):
the supplier payment dialog kept Registrar enabled with a total above the
amount, so a click did nothing visible. Every other record dialog already
disabled its primary action; the customer payment and new-refund dialogs
were the other two outliers.
Item 9 came from the same checks (#429): a user without Warehouses or
Facilities read saw a purchase order's receipt as "Receipt 32091 · Draft ·
#12 · #51". The bare fallback had been hand-written over 110 times.
Item 10 came from the #461 fix: sales lists put their numbers at the start
of the cell, while purchases, inventory, expense vouchers and itineraries
right-aligned them as numbers. "Numeric columns right-aligned" read either
way, so each screen copied the one it was modelled on.
The pattern repeats §4.2.3's v1.14.0 lesson: a rule stated through its
current examples reads as if the examples were the rule.

### 4.3 Shared component library

Build a small `core/widgets/` library early for things every module needs:
data tables with sorting/pagination, currency/quantity formatted fields, date
pickers, status badges (e.g. invoice status), and form field wrappers with
consistent validation-error display. This avoids four slightly-different
implementations across sales/inventory/invoicing/accounting.

**Record action area** (`core/widgets/record_form_actions.dart`,
`RecordFormActions`, added specs/017-ui-consistency-filters per §4.2.2):
the Edit/Save/Delete action set every record detail screen offers, plus the
delete confirmation dialog, defined once instead of hand-copied per screen.
Takes the screen's RBAC-derived callbacks (`null` ⇒ that action is absent,
never disabled) and its current `RecordFormMode` (`create`/`view`/`edit`),
and renders the mode-appropriate subset in fixed order, right-aligned and
content-sized rather than stretched across the form.

**Document action bar** (§4.2.5, to be added under mbe-ui#417): the
workflow-action counterpart of `RecordFormActions` for transactional
documents. It takes leading destructive actions and trailing actions. It
applies the error style and the destructive confirm dialog to the first
group, and keeps the primary action last at the end edge in the second.
Both groups wrap.

**Responsive forms — use space, don't waste it**: multi-field create/edit/
detail forms MUST NOT stretch single-column, full-width fields across a wide
desktop display — that leaves large empty gutters and long eye-travel. Instead
use the shared responsive form-grid widget (`core/widgets/responsive_form_grid.dart`,
`ResponsiveFormGrid`), which lays fields into a centered, max-width column grid:
one column on Compact, two on wider tiers, capped per screen via `maxColumns`
(most forms prefer **two** columns even on the widest tier — paired fields read
better than three narrow ones). Constitution §VI makes this binding.

Within a form, group related content and separate logical sections to aid
scanning:

- **Section dividers**: delimit distinct blocks (e.g. an attribute/toggle
  group, a labels section) with the standard Material 3
  `Divider` when it improves scanability or reclaims wasted vertical space —
  dividers are M3's idiomatic group separator.
- **Side-by-side grouping**: pair naturally related blocks into a two-column
  band on wide tiers (e.g. boolean attribute switches on the left, the labels
  picker on the right) rather than stacking each full-width; collapse to a
  vertical stack on Compact.

The product catalog detail screen (`features/catalog/presentation/product_detail_screen.dart`)
is the reference implementation of all three (two-column field grid, section
dividers, switches|labels two-column band).

**One formatting surface** — *in force since spec 028.*
specs/027-app-user-settings specified this and then **descoped it** (2026-08-16)
into a future spec, because the migration is ≈76 call sites across ~28 files
and is indivisible: the guard test could not land until the last call site
moved. specs/028-presentation-consistency built it, carrying the finished
design forward into its own `contracts/formatting-surface.md` and
`research.md` R1–R8, with two corrections found during that migration:
the default date is **ISO 8601** (`yyyy-MM-dd`), not the locale-derived
rendering the app used before — a deliberate choice, so one deployment
serving multiple locales still shows one unambiguous date everywhere; and the
guard's allowlist covers `lib/l10n/` (generated localizations), not
`lib/generated/` (the OpenAPI client) as first assumed.

Dates, date-times, currency, percentages and quantities render through a
single shared formatting component, `formattersProvider`
(`lib/core/formatting/`), driven by deployment-level app settings
(`DATE_FORMAT`, `DATE_TIME_FORMAT`, `CURRENCY_SYMBOL`, `CURRENCY_CODE`,
`CURRENCY_DECIMAL_DIGITS`, `PERCENT_DECIMAL_DIGITS`, `QUANTITY_DECIMAL_DIGITS`
— see `.env.template`) plus the active locale. This is not a style preference
— the app had drifted into three parallel paths (`core/widgets/money_formatters.dart`
with a hard-coded `$` and an `'es_MX'` default; the display helpers in
`features/sales/domain/money.dart` doing `Decimal.toStringAsFixed` and
hand-building `"16.00 %"`; and `taxpayer_certificates_section.dart` building
its own `DateFormat.yMd()` inline — all three now deleted), so the same kind
of value read differently depending on which screen rendered it. The surface
distinguishes *read-only display* formatting (`fmt.display.*`) from
*editable-field* formatting (`fmt.field.*` — a field the user types into
carries no `$`, and round-trips back to the stored value), and renders one
placeholder, `—`, for absent/unparseable input everywhere. Call sites do not
pass a locale by hand — the repeated
`Localizations.localeOf(context).toString()` boilerplate was itself a source
of drift, and dropped the country subtag Flutter's own locale resolution
discards, which surfaced as a real bug: the two screens that called it
directly (`cash_sessions_screen.dart`, `pos_sales_list_screen.dart`) were
rendering Spain-style numbers (`"3.240,00 $"`) instead of Mexican ones
(`"$3,240.00"`) without anyone noticing. `test/unit/core/formatting_guard_test.dart`
fails the suite when a raw formatter is introduced outside the surface,
naming the offending file and line.

**List-screen structure** (specs/027-app-user-settings): a list screen is a
filter row, a list, and pagination. Facet filters belong behind the shared
badged filters button and its panel (`CatalogFilterBar` +
`showCatalogFilterSheet`) — not inline in the filter row as chips, menus or
date pickers, which is what `pos_sales_list_screen.dart` had grown. A form
does not belong stacked above a list: `cash_sessions_screen.dart` had an
open-shift form there, and it moves into a sheet launched from a toolbar
action, with that action carrying the shift state the inline panel used to
show. Where a screen's endpoint has no free-text search, the shared filter row
omits the search control rather than each screen passing an empty placeholder.
The panel is a centred dialog, at most 640 px wide, from 600 px up, with its
fields in two columns (`FilterFieldGrid`, long-name pickers across both), and a
bottom sheet on phones (mbe-ui#406). The panel edits a draft:
the list, the address and the badge change only on **Aplicar**, all together,
and closing it any other way discards the changes (mbe-ui#571). "Limpiar
filtros" clears the panel's own fields, never the search text or a control
outside the panel. The phone's sheet has the same title and X as the wide
panels and starts below the status bar (mbe-ui#568). It was a 360 px right-hand side sheet,
which wrapped a product picker's names onto five lines on a wide screen.

**Alignment and symmetry** (specs/027-app-user-settings): within a row or
card, vertical padding is symmetric — the space above the content equals the
space below it — and controls sharing a horizontal band share a text baseline.
Padding and margin values come from the spec 022 design tokens
(`core/design/spacing.dart`), never ad-hoc literals. The POS sale line is the
worked example: getting its several control types to agree on one height
*and* one baseline took many iterations (see the derivation in
`features/sales/presentation/capture/sale_line_layout.dart`), and the
bottom-heavy, baseline-mismatched rendering reported for this feature was
re-investigated under the app's real `InputDecorationTheme` and did not
reproduce — a bare-`MaterialApp` test harness had been masking the real
decoration insets during the original diagnosis, and the mismatch itself was
already gone (most likely fixed incidentally by an earlier spec's change to
this file). What this feature actually changed is: the layout's fixed
constants became functions of the app's text-size level so scaling still
lands on-baseline at every level (§4.4 below), and the no-mismatch state is
now pinned by `sale_line_symmetry_test.dart` — measuring real insets and
baselines across all four text-size levels — rather than left to be
rediscovered by eye. Because this kind of alignment is hard to eyeball and
easy to regress, any screen with a comparable control band MUST assert it the
same way, per Constitution VI.

### 4.4 Localization

Mictlanix operates in Mexico — plan for **es-MX** as a first-class locale
(likely the default), with the Flutter `flutter_localizations` + `intl`
pipeline (`.arb` files) from the start even if English isn't needed
immediately. Currency/number formatting (MXN) and date formats should use
`intl` rather than manual string formatting.

**Two levels of configuration** (specs/027-app-user-settings). The app now
distinguishes them, and they must not be conflated:

- **App settings** are *deployment* configuration — the deployment's default
  locale, endpoints, brand tokens and POS defaults (plus, once the formatting
  surface above exists, its formatting options; those keys were descoped with
  it rather than shipped with no consumer). They resolve once at startup from build-time
  values supplied via `--dart-define-from-file=.env`, the mechanism
  `brand_config.dart`, `dio_client.dart`, `photo_url.dart` and
  `pos_defaults.dart` already use individually and which this consolidates
  into one documented place, with `.env.template` as the single source of
  that documentation. They are never reachable or mutable from the UI, and a
  malformed or absent value falls back to a documented default rather than
  breaking startup. Runtime-parsed config files were rejected: they would
  contradict §4.1's build-time brand rule, ship the file to the browser on
  web anyway, and add a dependency for no gain in this deployment model.
- **User display preferences** are *personal* and *device-local* — appearance
  (Light/Dark/System), one of four overall text-size levels for accessibility,
  and a language override among the supported locales (or follow-system).
  They persist via `shared_preferences` through a single
  `UserDisplayPreferencesController` (replacing the old, theme-only
  `ThemeModeController`, whose `theme_mode` storage key it reuses verbatim so
  existing installs keep their choice), and apply immediately with no
  restart. They are
  deliberately **not** synced through mbe-api: `UserSettingsResponse` carries
  the user's cash drawer and point of sale, which are operational assignments,
  not display taste — the two must stay distinguishable in naming and in
  storage. The consequence, accepted: preferences do not follow a user to
  another machine.

The deployment default applies to any user who has expressed no preference.

### 4.5 Theming

Light/dark mode support via Material 3's `ColorScheme.fromSeed`, with the
seed color matching Mictlanix branding. Keep the current scaffold's
placeholder theme (`Colors.deepPurple` seed) only as a temporary value.

The user's appearance choice, their text-size level and their language
override are surfaced together on a **user settings screen** reached from the
user menu (`core/widgets/user_menu_button.dart`), beside the existing
change-password entry (specs/027-app-user-settings). No RBAC gate applies —
display preferences are personal, available to every signed-in user. Text size
is the constraint to watch: it scales the whole app, and screens with a fixed
column budget (the POS capture surface above all, whose widths were tuned
against specific text sizes) must be verified at the largest level rather than
assumed to absorb it.

---

## 5. Feature / Domain Modules

High-level boundaries for `lib/features/`:

- **auth** — login, session, user profile, password change/recovery, and the
  admin-only **Users** screen (account CRUD + per-`SystemObject` privilege
  grid, §3.7). Backed by mbe-api's `auth`/`users` endpoints — the first
  modules with a published OpenAPI spec (§3.3), so this is the natural module
  to bootstrap codegen, the Riverpod session provider, and go_router auth
  guards against.
- **sales** — customers, sales orders, quotes.
- **inventory** — products, warehouses, stock levels, stock movements.
- **invoicing** — invoices, payments, CFDI/electronic invoicing
  considerations (relevant for Mexico).
- **accounting** — ledgers, accounts, financial reports.

Each module owns its `data/domain/presentation` layers and routes. Shared
entities (e.g. "Product" used by both inventory and invoicing) live in
`core/domain` or a shared `catalog` module to avoid duplication —
**this boundary should be settled with mbe-api's data model once defined**,
since duplicating entity definitions across modules vs. a shared kernel is
easier to get right when both UI and API are designed together.

**Signal from the legacy schema**: `mbe/docs/specs/01-master-data.md` groups
Products, Price Lists, Customers, Suppliers, Employees, Warehouses, Stores,
Points of Sale, Cash Drawers, Exchange Rates, and Vehicles under a single
"Master Data" area, all referenced by `SystemObjects` codes 0–13/29/43/88-89.
These are the entities shared across sales/inventory/invoicing/accounting.
Once mbe-api exposes these endpoints, a dedicated `master_data` (or
`catalog`) feature module — owning Product, Customer, Supplier, Warehouse,
PriceList, Store, etc. — is likely the right shared kernel, with
sales/inventory/invoicing/accounting depending on it rather than each
re-defining these entities.

---

## 6. Testing Strategy

- **Unit tests**: domain logic and repositories (mock API client).
- **Widget tests**: key shared components (`core/widgets`) and critical
  screens per module.
- **Integration tests**: golden-path flows (login → create invoice, stock
  adjustment, etc.) using `integration_test`, run against a test instance of
  mbe-api once available.

---

## 7. Open Questions

- ~~mbe-api OpenAPI spec — not yet published~~ **Resolved**: a draft spec is
  live (`auth`, `users`, `health`). Codegen (§3.3) can be bootstrapped for
  these now; revisit as mbe-api adds master data, sales, inventory,
  invoicing, and accounting endpoints.
- **Refresh tokens**: §3.2 originally assumed short-lived access + refresh
  tokens, but the current `auth` implementation issues only an 8-hour JWT via
  `/auth/login` with no refresh endpoint, relying on `session_version` for
  server-side revocation. Decide whether this is sufficient long-term (simple
  re-login on expiry/401) or whether mbe-api should add a refresh-token
  endpoint before other modules build on the same `dio` interceptor pattern.
- ~~**RBAC integration details** (§3.7): the "decode JWT `sub` →
  `GET /users/{user_id}` for `privileges`" pattern does not work for
  non-administrators~~ **Resolved**: `mictlanix/mbe-api#1` shipped
  `GET /api/v1/auth/me` → `UserResponse`, gated only by `get_current_user`
  (works for non-administrators). mbe-ui's session provider consumes
  `/auth/me` for bootstrap (see
  [contracts/mbe-api-auth-users.md](specs/001-user-authentication/contracts/mbe-api-auth-users.md)).
- Direct ESC-POS/thermal receipt printer access from cashier stations (§3.6)
  — browser/desktop print dialogs can't drive thermal printers directly;
  needs its own investigation if required for launch.
