# Solution — Helm: nodeSelector with no matching node

**Diagnosis:**
```bash
helm install demo scenarios/13-helm-nodeselector-mismatch-pod/chart
kubectl get pods                # Pending
kubectl describe pod <pod>      # Warning FailedScheduling: 0/3 nodes are available:
                                 # 3 node(s) didn't match node selector
kubectl get nodes --show-labels # confirms no node has disktype=ssd
```

**Fix:** remove the `nodeSelector` from values, or actually label a node:
```bash
kubectl label node debug-practice-worker disktype=ssd
```

**Practical test line:** "I compare this to scenario 08 (Pending from insufficient capacity) — the
FailedScheduling message looks structurally similar ('0/N nodes are available'), but the cause is an
affinity rule, not lack of resources. Knowing how to read the full Warning message is what tells the two
apart quickly."
