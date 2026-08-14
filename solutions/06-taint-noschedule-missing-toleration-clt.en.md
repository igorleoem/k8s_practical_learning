# Solution — Pod with no toleration for the node's taint

> **Note:** this is an operational scenario — the bug does not come from a `kubectl apply`, but from an action run on the node/cluster. See `operational-scenarios/06-taint-noschedule-missing-toleration-clt/build-issue.md` to reproduce it.

**Diagnosis:**
```bash
kubectl get pods -o wide                    # some Pending
kubectl describe pod <pending-pod>
# Warning FailedScheduling: 0/1 nodes are available: 1 node(s) had untolerated taint
# {dedicated: gpu}: {NoSchedule}. (counting only the tainted node; the other might already be full)

kubectl describe node debug-practice-worker | grep -A2 Taints
```
Taints and Tolerations work the opposite way from `nodeSelector`/affinity: instead of the **pod** saying
where it wants to run, it's the **node** saying who it refuses by default. Without a matching
toleration, no pod schedules there — even if the pod declared no preference at all.

**Fix:** two legitimate approaches, depending on intent:
- If the pod **shouldn't** run on that node: no manifest change needed — the taint is working as
  intended, the only issue is lack of capacity on the other nodes (add more workers if needed).
- If the pod **should** be able to run there when necessary (e.g. a GPU workload):
```yaml
spec:
  tolerations:
    - key: "dedicated"
      operator: "Equal"
      value: "gpu"
      effect: "NoSchedule"
```
Tolerating the taint **doesn't force** the pod to run there — it only removes the block. To actually
steer GPU workloads to that specific node, the toleration is normally paired with `nodeSelector` or
`nodeAffinity` combining both mechanisms.

**Practical test line:** "Taint/toleration and nodeAffinity solve opposite, complementary problems: a taint
is the node saying 'by default I refuse everyone,' a toleration is the pod saying 'I accept that kind of
refusal.' nodeAffinity is the pod saying 'I *want* this node.' To genuinely reserve a node (only GPU
runs there, and GPU only runs there), I need both: taint+toleration to block everyone else, and
affinity/nodeSelector to steer the right workload in."
