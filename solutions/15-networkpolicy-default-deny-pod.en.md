# Solution — Default-deny NetworkPolicy with no exception carved out

**Diagnosis:**
```bash
kubectl get pods                     # both Running, normal endpoints
kubectl get networkpolicy            # reveals the default-deny-ingress policy
kubectl describe networkpolicy default-deny-ingress
kubectl exec -it deploy/sales -- wget -qO- --timeout=3 inventory-svc   # times out (not connection refused!)
```
Key signal to tell this apart from a Service bug: here `wget` hangs until it **times out**, not an
immediate "connection refused" — that's characteristic of packets being silently dropped by a
NetworkPolicy (the default behavior of `Ingress: deny`), unlike a closed port.

**Fix:** add an `ingress` rule allowing traffic from `sales` to `inventory`:
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-sales-to-inventory
spec:
  podSelector:
    matchLabels:
      app: inventory
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: sales
      ports:
        - port: 80
```

**Practical test line:** "NetworkPolicy is additive, not hierarchical — once any policy selects a pod,
everything not explicitly allowed becomes denied. That trips up a lot of people who expect firewall-like
behavior with explicit exception rules only."
