# Solution — Readiness probe on the wrong port

**Diagnosis:**
```bash
kubectl get pods    # READY 0/1, but STATUS Running (not a crash!)
kubectl describe pod <pod>   # Warning Unhealthy: Readiness probe failed: connection refused
kubectl get endpoints checkout-svc   # <none> - pod never becomes an endpoint since it's not Ready
```

**Fix:** set `readinessProbe.httpGet.port` to `80` (the actual port the app listens on).

**Practical test line:** "Unlike scenario 3, here the pod is Running but never becomes Ready — the describe
output shows a probe-failure Warning, not a crash. It's another flavor of 'Service getting no traffic'
with a different root cause."
