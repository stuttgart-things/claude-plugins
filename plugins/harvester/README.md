# harvester

Harvester Lab operations. The Harvester Lab is the demo lab: it runs one or
two days a week and adopts the base software from LabUL/LabDA, plus its own
types (Harvester VM, crossplane-mgmt).

| Skill | Use |
| --- | --- |
| `harvester-lab-sync` | before a lab day: compare the order-portal chain (Backstage, machinery-order-service, claim-machinery-api, machinery, sthings-portal) with LabUL/LabDA, collect new resources/config and open PRs, and write a prioritised catch-up list (P1/P2/P3). Read-only; changes only after an OK |

Needs `gh` with read access to `stuttgart-things/harvester`,
`stuttgart-things/stuttgart-things` and the service repos.

```text
/plugin install harvester@stuttgart-things
```
