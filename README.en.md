# k8s-debug-practice

Technical test practice repository — Kubernetes debugging scenarios using `kind`.
Scenarios were created using Claude!

## Setup

```bash
./reset.sh
```

This creates (or recreates from scratch) a kind cluster called `debug-practice`, multi-node
(1 control-plane + 2 workers), using `kind-multi-node.yaml`.

```bash
kubectl get nodes
# debug-practice-control-plane   Ready
# debug-practice-worker          Ready
# debug-practice-worker2         Ready
```

## How to practice

1. Run `./reset.sh` to start clean.
2. Pick a scenario under `scenarios/` **without looking at `broken.yaml`/`chart/` yet**. Read `complaint.md`
   first — it's a fictional user's "ticket" reporting the symptom, the same superficial way it would
   reach you in an practical test or at work (no technical spoiler about the cause).
3. Only after reading the report, apply the manifest:
   ```bash
   kubectl apply -f scenarios/01-crashloop-bad-command-pod/broken.yaml
   ```
   (for Helm scenarios: `helm install demo scenarios/07-helm-missing-configmap-pod/chart`)
4. Diagnose using only `kubectl get/describe/logs/events` — time yourself on how long it takes to find
   the root cause.
5. Fix the manifest and reapply until the pod is healthy.
6. Only then, compare with `solutions/<name>.md`.
7. Log the attempt in `progress-log.md` (solved without looking at the solution? how long did it take?
   what tripped you up?).
8. Clean up before the next one: `kubectl delete -f scenarios/<name>/broken.yaml` (or
   `helm uninstall demo`) or run `./reset.sh` again.

**For the operational scenarios (`operational-scenarios/`):** the flow is a bit different — read
`complaint.md`, then run the steps in `build-issue.md` yourself (this simulates the incident actually
happening), diagnose with `kubectl`/`docker exec`/`journalctl`, and only then compare with `solution.md`.
Run `./reset.sh` before and after each one — they touch node/cluster state, not just K8s objects.

## Structure of each scenario

**Declarative** (`scenarios/`):
```
scenarios/<name>/
  complaint.md       # the user's "ticket" — read it BEFORE applying the manifest
  broken.yaml      # (or chart/ for Helm scenarios) — the broken manifest
```

**Operational** (`operational-scenarios/`) — the bug lives at the node/cluster level, not in a manifest;
you trigger it via `docker exec` into the kind node's container:
```
operational-scenarios/<name>/
  complaint.md            # the user's "ticket"
  build-issue.md   # steps to intentionally trigger the bug
  solution.md           # diagnosis and fix
```

## Declarative scenarios (`-pod` suffix)

| # | Scenario | Format | Theme | What it trains |
|---|---|---|---|---|
| 01 | crashloop-bad-command-pod | YAML | App | Reading exit codes and `--previous` logs |
| 02 | imagepullbackoff-pod | YAML | App | Telling apart different ImagePullBackOff causes |
| 03 | service-selector-mismatch-pod | YAML | Networking | Service → Endpoints → Pod chain |
| 04 | oomkilled-pod | YAML | App | Exit code 137, memory limits |
| 05 | readiness-probe-wrong-port-pod | YAML | Networking | Pod Running but not Ready |
| 06 | rbac-denied-pod | YAML | RBAC | `kubectl auth can-i --as=`, Role vs ClusterRole |
| 07 | helm-missing-configmap-pod | Helm | App | `helm template`/`get manifest`, silent values |
| 08 | helm-pending-capacity-pod | Helm | Scheduling | Capacity vs scheduling rule |
| 09 | configmap-key-missing-pod | YAML | App | CreateContainerConfigError |
| 10 | pvc-pending-storageclass-pod | YAML | Storage | PVC Pending, nonexistent StorageClass |
| 11 | helm-wrong-service-port-pod | Helm | Networking | Endpoint exists but connection fails |
| 12 | helm-liveness-crash-pod | Helm | App | kubelet killing a healthy container |
| 13 | helm-nodeselector-mismatch-pod | Helm | Scheduling | FailedScheduling from affinity |
| 14 | dns-wrong-service-name-pod | YAML | Networking/DNS | `nslookup`, NXDOMAIN vs connection failure |
| 15 | networkpolicy-default-deny-pod | YAML | Networking/NetworkPolicy | Timeout from policy vs broken Service |
| 16 | ingress-missing-ingressclass-pod | YAML | Ingress | "Orphaned" Ingress without an IngressClass |
| 17 | ingress-wrong-backend-service-pod | YAML | Ingress | `describe ingress`, nonexistent backend |
| 18 | ingress-tls-cert-key-mismatch-pod | YAML | Ingress/TLS | Handshake fails: cert and key don't match |
| 19 | ingress-tls-secret-wrong-type-pod | YAML | Ingress/TLS | Wrong TLS Secret type/keys, silent fallback |
| 20 | ingress-tls-san-mismatch-pod | YAML | Ingress/TLS | Handshake completes, but SAN doesn't match the host |
| 21 | podsecurity-admission-reject-pod | YAML | Admission | Rejected at `apply`, PodSecurity restricted |
| 22 | limitrange-admission-reject-pod | YAML | Admission | Rejected by the namespace's `LimitRange` |
| 23 | drain-blocked-by-pdb-pod | YAML | Node lifecycle | `drain` stuck due to PodDisruptionBudget |
| 24 | resourcequota-exceeded-pod | YAML | Admission | Async rejection (ReplicaSet, not at `apply`) |
| 25 | validatingadmissionpolicy-required-label-pod | YAML | Admission | Native ValidatingAdmissionPolicy (CEL) |
| 26 | networkpolicy-missing-dns-egress-pod | YAML | Networking/NetworkPolicy | Egress allowed to target, DNS blocked |
| 27 | networkpolicy-namespaceselector-missing-label-pod | YAML | Networking/NetworkPolicy | `namespaceSelector` by label, not name |
| 28 | podsecurity-baseline-hostpath-pod | YAML | Admission | `baseline` also blocks (hostPath) |
| 29 | podsecurity-warn-audit-only-pod | YAML | Admission | `warn`/`audit` don't block, only warn |
| 30 | pvc-accessmode-mismatch-pod | YAML | Storage | Incompatible PV/PVC accessModes |
| 31 | nodeaffinity-orlogic-multiple-terms-pod | YAML | Node affinity | `nodeSelectorTerms` is OR, not AND |
| 32 | podantiaffinity-insufficient-nodes-pod | YAML | Node affinity | `required` anti-affinity without enough nodes |
| 33 | cpu-limit-throttling-pod | YAML | CPU/Performance | Throttling masked by low average usage |
| 34 | hpa-missing-metrics-server-pod | YAML | HPA | `TARGETS <unknown>`, metrics-server absent |
| 35 | hpa-missing-resource-requests-pod | YAML | HPA | Utilization needs `requests.cpu` as denominator |
| 36 | hpa-scaledown-not-blocked-by-pdb-pod | YAML | HPA/PDB | Myth: PDB doesn't protect against HPA scale-down |

**Scenarios 16, 17, 18, 19, and 20 require an Ingress Controller installed — see
`setup/00-setup-ingress-nginx.en.md` first.**
**Scenario 25 requires Kubernetes 1.30+ (ValidatingAdmissionPolicy stable) — confirm with
`kubectl version`.**
**Scenarios 33, 35, and 36 require metrics-server installed — see `setup/01-setup-metrics-server.en.md`
first.**

## Operational scenarios (`-clt` suffix, independent numbering starting at 01)

| # | Scenario | Theme | What it trains |
|---|---|---|---|
| 01 | coredns-down-clt | Networking/DNS | Recognizing a cluster-wide failure vs an app bug |
| 02 | kubelet-stopped-notready-clt | Node lifecycle/kubelet | NotReady from a stopped process |
| 03 | kubelet-client-cert-broken-clt | Certificates | NotReady from a TLS auth failure (process active) |
| 04 | apiserver-cert-corrupted-clt ⚠️ advanced | Certificates | Diagnosis without working `kubectl`, control-plane PKI |
| 05 | pv-released-stuck-clt | Storage | `Retain` leaving the PV stuck in Released |
| 06 | taint-noschedule-missing-toleration-clt | Taints/Tolerations | Node refusing scheduling by default |
| 07 | taint-noexecute-eviction-clt | Taints/Tolerations | Active eviction of already-running pods |

**Total: 36 declarative scenarios (`scenarios/`, `-pod` suffix) + 7 operational scenarios
(`operational-scenarios/`, `-clt` suffix) = 43 scenarios. The two folders number independently starting
at 01 — the suffix (`-pod`/`-clt`) is what disambiguates, not the number alone.**

## General diagnosis (golden rule)

```bash
kubectl get pods -o wide
kubectl get events --sort-by=.lastTimestamp
kubectl describe pod <pod>
kubectl logs <pod> [--previous] [-c <container>]
kubectl get endpoints <service>
kubectl auth can-i <verb> <resource> --as=<sa>
```

Always start broad (cluster-wide `get events`) before zooming in on a specific pod — the revealing event
is often not in the pod's `describe`, it's in the node's `describe` or in the general `get events`.
