# Solution — CoreDNS down (cluster-wide failure)

> **Note:** this is an operational scenario — the bug does not come from a `kubectl apply`, but from an action run on the node/cluster. See `operational-scenarios/01-coredns-down-clt/build-issue.md` to reproduce it.

**Diagnosis:**
```bash
kubectl get pods -n kube-system -l k8s-app=kube-dns   # 0 pods, or CrashLoopBackOff
kubectl run tmp --rm -it --image=busybox -- nslookup kubernetes.default   # total timeout, any name
kubectl get events -n kube-system --sort-by=.lastTimestamp | tail -20
```
"Everything stopped at once, no recent deploy" is the biggest hint of a shared infrastructure component
failing (not a specific application) — CoreDNS is the classic suspect for this pattern.

**Fix:**
```bash
kubectl -n kube-system scale deployment coredns --replicas=2
kubectl -n kube-system rollout status deployment coredns
```

**Practical test line:** "On EKS, CoreDNS is usually a managed add-on, so this kind of failure is abstracted
away — but simulating taking it down manually helps you recognize the *pattern* of the symptom quickly
in a real production incident: correlated failure across unrelated services = suspect a shared component
(DNS, CNI, admission webhook), not an individual application bug."
