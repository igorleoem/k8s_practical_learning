# Solution — multiple nodeSelectorTerms are combined with OR, not AND

**Setup (label the nodes so only one criterion matches at a time):**
```bash
kubectl label node debug-practice-worker disktype=ssd
kubectl label node debug-practice-worker2 environment=prod
# neither node has BOTH labels at the same time
```

**Diagnosis:**
```bash
kubectl get pod -o wide -l app=premium-cache   # the pod came up anyway, on one of the two nodes
kubectl get nodes --show-labels
```
The original manifest *looks* like it's asking for "SSD AND prod," but `nodeSelectorTerms` is a
**list** — and when there's more than one item in that list, Kubernetes requires the node to match **at
least one** entire `nodeSelectorTerm` (OR logic between terms). Within a single term, yes,
`matchExpressions` are combined with AND — but that doesn't carry across separate terms.

Since the manifest put `disktype=ssd` in one term and `environment=prod` in a separate term, the actual
result is "SSD **OR** prod" — exactly the opposite of what was intended.

**Fix:** put both conditions in the **same** `nodeSelectorTerm` (same `matchExpressions` list) to get a
genuine AND:
```yaml
nodeSelectorTerms:
  - matchExpressions:
      - key: disktype
        operator: In
        values: ["ssd"]
      - key: environment
        operator: In
        values: ["prod"]
```
With this structure, no node in the cluster matches (since none has both labels at once) — the pod
stays `Pending`, which is the correct behavior until a node with both labels exists.

**Practical test line:** "This is one of the most commonly cited `nodeAffinity` gotchas: the two-level
structure (`nodeSelectorTerms` is OR, `matchExpressions` inside one term is AND) is easy to assume is
AND everywhere, especially coming from someone who only used plain `nodeSelector` before. The practical
effect of getting this wrong isn't an obvious error — the pod comes up where it shouldn't, silently,
which is worse than an explicit Pending."
