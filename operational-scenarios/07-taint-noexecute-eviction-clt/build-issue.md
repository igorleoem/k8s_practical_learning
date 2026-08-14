# How to trigger it

```bash
# 1. Regular deploy, no taint yet — let it run and confirm it comes up
kubectl apply -f - << 'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: legacy-app
spec:
  replicas: 2
  selector:
    matchLabels:
      app: legacy-app
  template:
    metadata:
      labels:
        app: legacy-app
    spec:
      containers:
        - name: legacy-app
          image: nginx:1.25
YAML

kubectl wait --for=condition=Ready pod -l app=legacy-app --timeout=60s
kubectl get pods -o wide -l app=legacy-app     # note which node they landed on

# 2. Apply a NoExecute taint on the node where the pods are (no tolerations on the pods)
kubectl taint node debug-practice-worker maintenance=true:NoExecute
```
