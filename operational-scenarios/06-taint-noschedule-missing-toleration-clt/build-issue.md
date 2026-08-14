# How to trigger it

```bash
# 1. Taint the worker, simulating a reserved/dedicated node
kubectl taint node debug-practice-worker dedicated=gpu:NoSchedule

# 2. Regular deploy, no tolerations at all
kubectl apply -f - << 'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: regular-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: regular-app
  template:
    metadata:
      labels:
        app: regular-app
    spec:
      containers:
        - name: regular-app
          image: nginx:1.25
YAML
```
With only 1 other worker available (the cluster has 2 workers total), 1 or 2 replicas might still
schedule on the untainted worker, but the difference in behavior is clear.
