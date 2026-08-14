# Solution — Ingress referencing a Service with the wrong name

**Diagnosis:**
```bash
kubectl get ingress catalog-ingress
kubectl describe ingress catalog-ingress
# Events: Service "catalog-service" not found  (or a 503 coming from the ingress-nginx controller itself)
kubectl get svc   # confirms the real name is "catalog-svc"
```
Direct pod access works (which is why port-forward is misleading), but the Ingress points to a Service
that doesn't exist — the controller has nowhere to route the request.

**Fix:** correct `backend.service.name` to `catalog-svc`.

**Practical test line:** "I tested via port-forward first to isolate the issue: if the pod works on its own,
the problem is in some routing layer above it — Service or Ingress. `describe ingress` usually gives you
the cause straight from the Events, no need to dig into the controller."
