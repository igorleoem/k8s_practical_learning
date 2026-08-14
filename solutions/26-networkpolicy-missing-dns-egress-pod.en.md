# Solution — Egress allowed to the target, but DNS blocked (missing CoreDNS rule)

**Diagnosis:**
```bash
kubectl exec -it deploy/subscriptions -- nslookup billing-svc
# ;; connection timed out; no servers could be reached

kubectl exec -it deploy/subscriptions -- wget -qO- --timeout=3 10.x.x.x   # direct billing pod IP WORKS
```
The deciding clue: connecting by the billing pod's **IP** works (the egress rule for `app: billing` is
correct), but resolving the **name** `billing-svc` doesn't. The `NetworkPolicy` only allowed outbound
traffic to `billing`, but didn't allow outbound traffic to port 53 (DNS) on CoreDNS in `kube-system` —
and once any `Egress` rule exists on a pod, **all** outbound traffic not covered by some rule gets
blocked, including the DNS lookup the application itself makes before it can even try to connect.

**Fix:** add an egress rule allowing DNS to CoreDNS:
```yaml
  egress:
    - to:
        - podSelector:
            matchLabels:
              app: billing
      ports:
        - port: 80
    - to:
        - namespaceSelector: {}
          podSelector:
            matchLabels:
              k8s-app: kube-dns
      ports:
        - port: 53
          protocol: UDP
        - port: 53
          protocol: TCP
```

**Practical test line:** "This is one of the most common and most expensive bugs to diagnose in egress
NetworkPolicy — because the symptom looks like the rule for the target is wrong, when actually the
target rule is fine and what's missing is DNS. Testing with a direct IP (skipping name resolution) is
the fastest way to isolate this: if IP works and the name doesn't, DNS is always the first suspect."
