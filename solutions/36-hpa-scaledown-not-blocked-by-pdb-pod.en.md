# Solution — PodDisruptionBudget does NOT protect against HPA scale-down (common myth)

**How to reproduce:** force CPU down (or simply wait for `averageUtilization` to drop below 50% with
low/no load) and watch the HPA scale down from 5 to `minReplicas: 2` — below the PDB's
`minAvailable: 4` — with no blocking at all.

```bash
kubectl get hpa payments-api-hpa -w
kubectl get pods -l app=payments-api -w
kubectl get pdb payments-api-pdb
```

**Why this happens — the core conceptual point:**

`PodDisruptionBudget` only kicks in for **voluntary disruptions made via the Eviction API**
specifically: `kubectl drain`, the descheduler, or any explicit call to a pod's `/eviction` endpoint.
When the HPA reduces a Deployment's `replicas` field, the path is completely different: the
**ReplicaSet controller** simply picks excess pods and **deletes them directly** (a normal `DELETE`
call on the Pod object) — this never goes through the Eviction API, so the PDB admission controller is
never consulted. From Kubernetes' point of view, Deployment/ReplicaSet scale-down isn't a "disruption"
in the sense the PDB understands — it's just normal reconciliation of "desired replica count".

**There's no manifest "fix" for this** — it's a design limitation you need to know exists. Real
mitigations:
- Tune the HPA's `minReplicas` to never go below what you actually need available (the real
  protective "floor" here is `minReplicas`, not the PDB)
- Use `behavior.scaleDown.stabilizationWindowSeconds` on the HPA to slow down sharp replica drops
- PDB is still essential for protecting against `drain`/node maintenance — it just doesn't apply to
  this specific case

**Practical test line:** "This is a genuinely common myth, so it's worth bringing up proactively in an
practical test: PDB protects against *involuntary infrastructure disruption* (node drain, upgrade), not
against the application's own *intentional* scaling decisions. HPA's `minReplicas` is the real floor
control here — PDB and HPA operate on different layers that don't intersect the way most people
assume."
