# Solution — Service with no endpoints (selector mismatch)

**Diagnosis:**
```bash
kubectl get pods --show-labels
kubectl get svc backend-svc -o yaml   # check .spec.selector
kubectl get endpoints backend-svc     # <none> is the definitive signal
```
Pods running 100% healthy, but the Service has zero endpoints — a classic "everything looks green but
nothing works" case.

**Fix:** update the Service's `spec.selector.app` to `backend` (matching the pod's label).

**Practical test line:** "This is the kind of bug that never shows up in `kubectl get pods` — it only shows
up when you check `get endpoints`. It's a reminder to always check the full chain: Service → Endpoints →
Pod, not just the pod in isolation."
