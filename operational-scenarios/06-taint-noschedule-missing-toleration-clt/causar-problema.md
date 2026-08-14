# Como provocar

```bash
# 1. Taint no worker, simulando reserva de node dedicado
kubectl taint node debug-practice-worker dedicated=gpu:NoSchedule

# 2. Deploy comum, sem toleration nenhuma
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
Com apenas 1 outro worker disponível (o cluster tem 2 workers no total), pode ser que 1 ou 2 réplicas
até consigam agendar no worker sem taint, mas fica evidente a diferença de comportamento.
