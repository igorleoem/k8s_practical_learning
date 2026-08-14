# Solution — Helm: wrong Service targetPort

**Diagnosis:**
```bash
helm install demo scenarios/11-helm-wrong-service-port-pod/chart
kubectl get endpoints demo-svc     # endpoint exists (pod is Ready), but...
kubectl run tmp --rm -it --image=busybox -- wget -qO- demo-svc:8080  # timeout/connection refused
kubectl get svc demo-svc -o yaml   # spec.ports[0].targetPort: 8080
kubectl get pods -o jsonpath='{.items[0].spec.containers[0].ports}'  # container only listens on 80
```

**Fix:** set `service.targetPort` to `80` in `values.yaml` (the container's actual port).

**Practical test line:** "This one is subtle because the Service *does* have an endpoint — the pod is healthy
and registered. The problem only shows up in an actual connectivity test, because `targetPort` points to
the wrong port inside the container. It teaches you not to trust `get endpoints` alone — you have to
test the connection for real."
