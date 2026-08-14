# Solution — namespaceSelector doesn't match because the Namespace is missing the label

**Diagnosis:**
```bash
kubectl exec -n analytics-ns -it deploy/dashboard -- wget -qO- --timeout=3 reports-svc.reporting-ns

kubectl get namespace analytics-ns --show-labels    # confirms: no "team=analytics"
kubectl get networkpolicy -n reporting-ns allow-analytics-only -o yaml
```
The `NetworkPolicy` filters by `namespaceSelector: {matchLabels: {team: analytics}}` — this doesn't look
at the namespace's *name*, it looks at its **labels**. The namespace is called `analytics-ns` (a
suggestive name), but it never actually got the `team: analytics` label — to `NetworkPolicy`, this
namespace is indistinguishable from any other one without the label.

**Fix:** add the missing label:
```bash
kubectl label namespace analytics-ns team=analytics
```
(the fix here isn't editing the `NetworkPolicy` — it's labeling the Namespace. Easy to waste time
looking in the wrong place.)

**Practical test line:** "This reinforces something I already saw in scenario 15 from a different angle:
`NetworkPolicy` only ever sees labels, never names. A namespace with a self-descriptive name like
'analytics-ns' is deceiving — a quick read assumes it's already correctly identified, but for
networking, all that matters is what's actually in `metadata.labels`."
