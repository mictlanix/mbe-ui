# Feature Specification: Web hosting on DigitalOcean App Platform

**Feature Branch**: `093-web-hosting`

**Created**: 2026-12-28

**Status**: Draft

**Input**:
- **Roadmap:** mictlanix/mbe-roadmap#161 (`[UI] Web hosting on DigitalOcean App Platform`).
- **Builds on:** spec 045 (deployment scripts), which stopped at a built web bundle and left hosting out of scope.
- **Request:** `tool/release.sh web <deployment>` publishes the web app instead of only building it, with rollback, clean-up of old releases and a documented one-time setup.

## Context & Locked Decisions

Decided with the user before this spec; not open for re-litigation in clarify/plan:

1. **Host: DigitalOcean App Platform, as a container image** holding the
   prebuilt bundle. A static site was rejected because it can only be built
   from a git repository. This replaces locked decision 2 of spec 045 ("web is
   built, not hosted"); the rest of spec 045 stands.
2. **Region: San Francisco**, where the team's server is.
3. **Free registry plan** to start: one repository and about 500 MB for the
   whole team, with no paid overage.
4. **Local first, CI-ready** (from spec 045): scripts run on the operator's
   Mac, never prompt, and take credentials only from the environment.

A manual trial on 2026-12-28 proved the approach. The white-label demo runs at
`https://mbe-web-demo-7bpt7.ondigitalocean.app` for $5 a month, from an image
of about 43 MB. Sign-in, reloading an inner screen and the document preview all
work there. This feature makes that repeatable.

## User Scenarios & Testing *(mandatory)*

Actors:

- **Release operator** — a Mictlanix developer who runs a release.
- **Site user** — a prospective customer or a customer's employee using the
  web app.
- **Brand onboarder** — a Mictlanix developer setting up a customer.
- **Account owner** — whoever pays the hosting bill.

### User Story 1 - Publish a web release with one command (Priority: P1)

The release operator runs the web release for a deployment. The command builds
the branded app, publishes it, waits until the new version is what visitors
get, and prints the address. Today this last part is a manual copy to a server.

**Why this priority**: it is the feature. Everything else supports it.

**Independent Test**: change something visible, release `demo`, open the
printed address and see the change.

**Acceptance Scenarios**:

1. **Given** a hosted deployment and a clean, committed tree, **When** the operator runs its web release, **Then** the site serves the new build and the command prints the address, version, build number and commit.
2. **Given** a site that is already live, **When** a new release is published, **Then** its address does not change and visitors can use the site throughout.
3. **Given** a user with the previous version open, **When** they reload after the release, **Then** they get the new version without clearing any browser data.
4. **Given** the new version does not start or does not serve correctly, **When** the command finishes, **Then** it reports failure, and visitors still get the previous version whenever the host rejected the new one.
5. **Given** a missing or rejected hosting credential, **When** the operator runs the release, **Then** it stops before building and names the credential.
6. **Given** build-only mode, **When** the operator runs the web release, **Then** the bundle is built exactly as today, nothing leaves the machine and no hosting credential is needed.

---

### User Story 2 - Go back to an earlier release (Priority: P2)

A release turns out to be broken after it went live. The operator lists the
releases that can still be restored and puts one back without rebuilding.

**Why this priority**: publishing quickly is only safe if undoing it is
quicker. It needs Story 1 first.

**Independent Test**: publish two releases of `demo`, go back to the first,
and confirm the site reports the first build number.

**Acceptance Scenarios**:

1. **Given** several releases of a deployment, **When** the operator lists them, **Then** each shows its version, build number and publication time, and the live one is marked.
2. **Given** an earlier available release, **When** the operator restores it, **Then** the site serves that exact build, and the command checks and reports it as a release does.
3. **Given** a release that does not exist, was removed or belongs to another deployment, **When** the operator asks for it, **Then** nothing changes and the available ones are listed.
4. **Given** a site that was rolled back, **When** the operator publishes a new release, **Then** it goes live normally.

---

### User Story 3 - Stay within the free storage (Priority: P2)

Every release is stored so it can be restored. Old ones are removed
automatically so releases keep working on the free plan.

**Why this priority**: without it, publishing stops working after about twenty
releases.

**Independent Test**: publish more releases than are kept and confirm that
only the newest remain and the live one is among them.

**Acceptance Scenarios**:

1. **Given** a successful release, **When** the deployment has more stored releases than are kept, **Then** the oldest are removed and the output names them.
2. **Given** a site rolled back to an old release, **When** clean-up runs, **Then** the live release is kept however old it is.
3. **Given** clean-up fails, **When** the release itself succeeded, **Then** the release is reported as successful with a warning.
4. **Given** several deployments, **When** one is released, **Then** the others' releases are untouched.

---

### User Story 4 - Host another deployment (Priority: P3)

A brand onboarder wants a customer's site, or a separate test site for that
customer. They add its hosting settings, following the documentation, and run
the same command.

**Why this priority**: only `demo` needs hosting now, but customer sites are
the reason the tooling exists.

**Independent Test**: follow the documentation to host a second deployment
without changing any script.

**Acceptance Scenarios**:

1. **Given** a deployment without hosting settings, **When** its web release runs, **Then** it is built but not published, no paid resource is created and the output says why.
2. **Given** a deployment whose hosting settings were just added and committed, **When** its web release runs for the first time, **Then** its site is created and its address printed.
3. **Given** a customer with a test and a production deployment, **When** one is released, **Then** the other does not change.

### Edge Cases

- **Storage is full or the registry is briefly read-only** during its own
  clean-up: the release fails with that reason, and the live site is unaffected.
- **Interrupted release** (closed laptop, lost network): the live site stays on
  a complete version, and running the command again works.
- **Two releases of the same deployment at once**: visitors get one of them in
  full, and a command whose build did not end up live reports failure.
- **Same commit released twice**: each has its own build number and can be told
  apart.
- **Uncommitted changes**: refused by default; with the existing override, the
  published release is marked as such.
- **Site edited by hand in the hosting console**: the next release puts back the
  settings kept in the repository.
- **Slow start**: the command stops waiting after a fixed limit and reports
  failure instead of hanging. The stored release is kept, because the host may
  still make it live.
- **Releasing all platforms at once**: a hosted deployment's web app is
  published, as its iOS app is today; one platform failing never hides another.

## Requirements *(mandatory)*

### Functional Requirements

**Publishing**

- **FR-001**: The web release command MUST build the deployment's branded app, publish it to that deployment's site and wait until it is live.
- **FR-002**: The published app MUST be exactly the bundle the command built, not one rebuilt elsewhere.
- **FR-003**: Before reporting success, the command MUST confirm from the public address that the site serves the build number just released and that every file type the app needs to start and to preview documents is served correctly.
- **FR-004**: A release MUST NOT interrupt the site or change its address.
- **FR-005**: A release that cannot start MUST NOT replace the live one. Any failure MUST end the command with a non-zero result and a message naming the step that failed. A release the host rejected MUST be removed from storage, so it is never offered for restoring nor counted among the releases kept.
- **FR-006**: Users MUST get a new release on their next page load.
- **FR-007**: On success, the command MUST report the deployment, version, build number, commit and address, in the format releases already use.
- **FR-008**: Each published web release MUST be traceable to its commit afterwards, under the naming spec 045 set for releases.
- **FR-009**: Build-only mode MUST keep its current behaviour and need no hosting credential or tool.
- **FR-010**: Existing release rules (up-front checks, clean tree, secure API address, no prompts, exit codes) MUST apply to publishing. The up-front checks MUST include the hosting credential and required tools.

**Hosting settings**

- **FR-011**: Each hosted deployment's settings MUST be kept in the repository, and publishing MUST apply them.
- **FR-012**: A deployment without hosting settings MUST be built but not published, and the output MUST say so. Adding the settings is the explicit choice that starts a monthly charge.
- **FR-013**: The first release of a hosted deployment MUST create its site; later ones MUST update that same site. The existing demo site MUST be kept, with its address.
- **FR-014**: Each deployment MUST have its own site. A customer's test and production sites are two deployments, and releasing one MUST NOT affect the other.

**Going back**

- **FR-015**: Operators MUST be able to list a deployment's restorable releases, with the live one marked.
- **FR-016**: Operators MUST be able to restore one of them without rebuilding, with the same confirmation as FR-003.
- **FR-017**: Asking for an unavailable release, or another deployment's, MUST change nothing and list the available ones.

**Clean-up**

- **FR-018**: After a successful release, only the 3 newest releases of that deployment MUST be kept, plus the live one if it is older.
- **FR-019**: Clean-up MUST NOT touch another deployment's releases or the live release, and its failure MUST be a warning only.
- **FR-020**: Clean-up MUST free the storage, not only hide the old releases.

**Security and documentation**

- **FR-021**: The hosting credential MUST come only from the environment. It MUST NOT appear in output, in the repository or in the published release, and publishing MUST NOT leave registry credentials on the operator's machine.
- **FR-022**: `deploy/RELEASING.md` MUST document the one-time setup (account access, credential and its minimum permissions, tools), publishing, listing, restoring, hosting another deployment, taking a site down and the monthly cost. It MUST replace the instructions that say web is build-only.

### Key Entities

- **Deployment**: a brand plus its app settings (spec 045). Now optionally has hosting settings.
- **Hosting settings**: what a deployment's site needs: its name, region and size. Their presence is what makes a deployment hosted.
- **Site**: the running web app of one deployment, with one public address and one live release.
- **Web release**: one stored, immutable build of a deployment, identified by deployment, version and build number and traceable to a commit.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: An operator publishes a web release with one command and no manual steps, in under 10 minutes.
- **SC-002**: An operator restores an earlier release in under 5 minutes, without rebuilding.
- **SC-003**: During a release, requests to the site every few seconds all succeed.
- **SC-004**: In 100% of releases reported as successful, the public site serves the reported build number.
- **SC-005**: The free storage plan has room for 15 releases in a row of one deployment, shown by the measured size per release.
- **SC-006**: Hosting a second deployment takes only new settings and the documented steps, with no script change.
- **SC-007**: Each hosted deployment costs no more than $5 a month at the starting size, and no deployment costs anything until someone adds its hosting settings.

## Assumptions

- **Test and production are separate deployments, with no promotion step.** The
  API address and brand are fixed when the app is built, so a tested build
  cannot simply be moved to production; the same commit is built again. This
  follows spec 045, where the environment is part of the deployment. The
  staging-then-production process drafted for `gtu-go` has not been agreed for
  this project; adopting it later adds rules on top and changes nothing here.
- Only `demo` gets hosting settings in this feature. Casa Maestra (`cm`) stays
  build-only until its owner asks for a site, because it adds a monthly charge.
- Keeping 3 releases is a balance between rollback choice and free storage. It
  suits up to about five hosted deployments; more would need fewer kept
  releases or the $5 a month registry plan.
- Sites use the address the host assigns.
- Everything in the web app is public, as in any website. Deployment settings
  already hold no secrets.
- The API accepts requests from the new addresses, confirmed in the trial. If
  that is restricted later, it is an mbe-api matter.
- The operator's Mac can build container images; the tooling checks for this but
  does not install anything.

## Out of Scope

- Custom domains and DNS.
- Moving `test.mbe.mictlanix.com`, retiring its server, or the Android file it
  offers for download.
- CI workflows, and an approval or promotion process between environments.
- Hosting mbe-api, or the data behind the demo. The test API holds what looks
  like real Casa Maestra data, so prospects should not get a sign-in until that
  is settled; it needs its own issue.
- Monitoring, alerts and automatic scaling.
- Multi-threaded WebAssembly.
