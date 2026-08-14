# Solution — NoExecute actively evicts already-running pods (unlike NoSchedule)

> **Note:** this is an operational scenario — the bug does not come from a `kubectl apply`, but from an action run on the node/cluster. See `operational-scenarios/07-taint-noexecute-eviction-clt/build-issue.md` to reproduce it.

**Diagnosis:**
```bash
kubectl get pods -o wide -l app=legacy-app    # pods that were on this node disappeared or moved elsewhere
kubectl get events --sort-by=.lastTimestamp | grep -i evict
# Normal TaintManagerEviction: Marking for deletion Pod default/legacy-app-xxxx
kubectl describe node debug-practice-worker | grep -A2 Taints
```
The crucial difference between taint `effect` values:
- **`NoSchedule`** — only blocks **new** scheduling; pods already running there keep running normally
  (that's what scenario 06-clt showed).
- **`NoExecute`** — besides blocking new scheduling, it **actively removes** (evicts) any already-running
  pod that doesn't have a toleration for that specific taint. This is the mechanism behind automated node
  decommissioning.

**Fix:** depends on the actual intent:
- If the goal really was to drain this node for maintenance: no fix needed, this is the expected
  behavior — the Deployment will automatically recreate the lost replicas on another node (which is why
  it's "safe" for stateless workloads with multiple replicas).
- If the pod should hold on for a while before being evicted (e.g. to give it time to finish in-flight
  requests before leaving):
```yaml
spec:
  tolerations:
    - key: "maintenance"
      operator: "Equal"
      value: "true"
      effect: "NoExecute"
      tolerationSeconds: 120   # tolerates for 2 minutes, then gets evicted anyway
```

**Practical test line:** "`tolerationSeconds` is the detail that's usually missing from people who only
memorized 'toleration ignores the taint' — with `NoExecute`, even while tolerating, you can set a
limited grace window instead of tolerating forever. It's exactly the mechanism Kubernetes uses
internally to handle a NotReady/unresponsive node: every pod implicitly gets a built-in toleration with
`tolerationSeconds: 300`, giving it 5 minutes of grace before eviction due to transient node
instability."
