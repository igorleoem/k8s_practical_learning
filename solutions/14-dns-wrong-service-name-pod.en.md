# Solution — Wrong Service name (typo) causing DNS resolution failure

**Diagnosis:**
```bash
kubectl get pods                          # both Running, nothing obviously wrong
kubectl exec -it deploy/orders -- env | grep PAYMENT   # reveals the configured URL
kubectl run tmp --rm -it --image=busybox -- nslookup paymnet-svc   # NXDOMAIN
kubectl run tmp --rm -it --image=busybox -- nslookup payment-svc   # resolves fine
```
The app's generic "not found" error is actually the cluster's own DNS resolver (CoreDNS) returning
`NXDOMAIN` because the Service name doesn't exist — it's not a connection timeout, it's a name
resolution failure.

**Fix:** correct the env var to `http://payment-svc`.

**Practical test line:** "This kind of bug is deceptive because the app's error message is generic.
`nslookup`/`dig` from a temporary pod quickly isolates whether the problem is DNS (name doesn't exist)
or connectivity (name resolves but the connection fails) — two completely different troubleshooting
paths."
