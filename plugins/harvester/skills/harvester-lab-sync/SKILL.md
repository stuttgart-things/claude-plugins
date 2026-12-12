---
name: harvester-lab-sync
description: Before a Harvester Lab day, collect what changed in LabUL/LabDA (versions of the order-portal chain, new resources and config, open PRs) and write a prioritised catch-up list for machinery-hv and platform. Use when the user says the Harvester Lab runs tomorrow/next, asks what the demo lab must catch up on, or asks to compare Harvester with LabUL/LabDA.
---

# Harvester Lab catch-up

LabUL and LabDA lead; development happens there. The Harvester Lab is the
demo lab: it runs only one or two days a week and adopts the base software,
plus its own types (Harvester VM, crossplane-mgmt). This skill builds, before
a lab day, the list of what has to be pulled up on that day.

## Hard rules

- Read-only. No commit, push, PR or merge without the user's OK for that
  exact change. Offer to prepare the PRs at the end.
- Read from the default branch (`gh api repos/<owner>/<repo>/contents/...`
  or a fresh clone), never from a stale local checkout.

## 0. Last sync

Find the date and open items of the last sync: the project memory
(`harvester-lab-sync` note) if there is one, otherwise ask the user or take
the last 14 days.

## 1. Compare versions

Show a table component x lab. Where to read them:

| Component | Harvester (`stuttgart-things/harvester`) | LabUL (`stuttgart-things/stuttgart-things`) | LabDA (`stuttgart-things/stuttgart-things`) |
| --- | --- | --- | --- |
| machinery-order-service | `clusters/machinery-hv/machinery-order-service.yaml` `MACHINERY_ORDER_SERVICE_VERSION` | `clusters/labul/vsphere/infra-sthings/apps/platform.yaml` | `clusters/labda/vsphere/sthings-infra/apps/platform.yaml` |
| claim-machinery-api + profile | `clusters/machinery-hv/claim-machinery-api.yaml` `CLAIM_MACHINERY_API_VERSION`, `CLAIM_MACHINERY_PROFILE_PATH` | `clusters/labul/proxmox/machinery-labul/cicd/platform.yaml` (Kargo from machinery-dev) | `clusters/labda/vsphere/machinery/cicd/platform.yaml` (Kargo only) |
| machinery | `clusters/machinery-hv/cicd-platform.yaml` `MACHINERY_VERSION` | `clusters/labul/proxmox/machinery-labul/cicd/platform.yaml` | `clusters/labda/vsphere/machinery/cicd/platform.yaml` |
| Backstage | `clusters/platform/apps/backstage.yaml` `BACKSTAGE_IMAGE_TAG` **and** the ConfigMap in `backstage-prereqs.yaml`, which wins: bump both | `clusters/labul/vsphere/platform-sthings/apps/platform.yaml` | `clusters/labda/vsphere/sthings-platform/apps/platform.yaml` |
| sthings-portal | grep `sthings-portal` under `clusters/machinery-hv/` | machinery-labul, platform-sthings | - |

Paths move: if a variable is not found, grep for
`depName=ghcr.io/stuttgart-things/<name>`. Also compare with the latest
release (`gh api repos/stuttgart-things/<repo>/releases/latest`) and read the
release notes since the Harvester version for breaking changes, new env
variables and new CRDs.

## 2. New resources and config

- `git log --since=<last sync>` in `stuttgart-things/stuttgart-things` for
  `clusters/labul/` and `clusters/labda/`: new ManagementCluster CRs, changed
  order-service config (allowedKinds, autoMerge, notifications, usage),
  auth/ZITADEL settings, network policies, new templates in the profile.
- claim-machinery-api: diff `profiles/harvester.yaml` against the LabUL/LabDA
  profiles. Missing templates? Changed kcl pins (`<module>-<version>` tags)?
- Workflows in `stuttgart-things/stuttgart-things` that harvester lacks
  (e.g. `pr-claim-delete.yaml`, `delete-claim-xr.yaml`).

## 3. Open PRs and issues

- harvester: open PRs (above all Renovate bumps of portal components) and
  open portal issues (see the master tracking issue).
- Open PRs/issues in machinery-order-service, claim-machinery-api, machinery
  and sthings-backstage that touch the Harvester Lab (Harvester VM,
  `XVirtualMachine`, crossplane-mgmt).

## 4. Harvester-only items

- VM orders through crossplane-mgmt (`XVirtualMachine`, the watch config of
  machinery there).
- Teardown on machinery-hv: orders stuck in `TearingDown`?
- The old claim-machinery-api on platform, until it is removed.

## 5. Result

A prioritised list, in the user's language (as a doc if a docs tool is
available, otherwise a message):

- **P1, first on the lab day:** version gaps in the order chain (Backstage ->
  machinery-order-service -> claim-machinery-api -> machinery), breaking
  changes, security updates.
- **P2:** new resources/config from LabUL/LabDA, open Renovate PRs.
- **P3:** Harvester-only development and cleanup.

Each item names the file, the target version, the PR or issue, and what to
check live on the lab day (e.g. a test order and its teardown).

## 6. Record

Write the date, the compared versions and the open items to the project
memory (`harvester-lab-sync` note), short.
