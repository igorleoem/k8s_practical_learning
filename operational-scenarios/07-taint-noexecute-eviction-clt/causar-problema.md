# Como provocar

```bash
# 1. Deploy normal, sem taint ainda — deixa rodar e confirmar que sobe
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
kubectl get pods -o wide -l app=legacy-app     # anote em qual node ficaram

# 2. Aplica um taint NoExecute no node onde os pods estão (sem toleration nenhuma nos pods)
kubectl taint node debug-practice-worker maintenance=true:NoExecute
```
