# Solution — Ingress without an ingressClassName

**Important environment note:** with the official `ingress-nginx` manifest for kind, the controller runs
with `--publish-status-address=localhost`, so `ADDRESS` **always** shows `localhost` — whether the
Ingress is being correctly processed or not. Don't use `ADDRESS` as a signal here (see
`setup/00-setup-ingress-nginx.en.md` for the required adjustment and the real connectivity test).

**Diagnosis:**
```bash
kubectl get ingress storefront-ingress
kubectl describe ingress storefront-ingress     # no relevant Events, Ingress never shows up in controller logs
kubectl get ingressclass                        # confirms which IngressClass actually exists (e.g. "nginx")

# real connectivity test, simulating the user's complaint
curl -H "Host: storefront.local" http://localhost/
# 404 from ingress-nginx's default backend = the Ingress was never picked up by the controller
```
Without `ingressClassName` (and no IngressClass marked as default, and with
`--watch-ingress-without-class=true` disabled — see the setup note), no controller picks up this Ingress
— it's left "orphaned," usually with no explicit error.

**Fix:**
```yaml
spec:
  ingressClassName: nginx
  rules: ...
```

**Practical test line:** "Since `IngressClass` became the standard (replacing the old
`kubernetes.io/ingress.class` annotation), an Ingress with no class defined simply isn't picked up by any
controller — it doesn't error, it just sits inert. It's the kind of 'silent' bug you only catch by
comparing against `get ingressclass`."
