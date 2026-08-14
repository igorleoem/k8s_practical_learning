# Setup opcional — metrics-server (necessário pros cenários 33, 35 e 36)

O kind não vem com `metrics-server` instalado por padrão — sem ele, `kubectl top` e qualquer `HPA`
baseado em CPU/memória não funcionam. O cenário 34 explora justamente essa ausência; os cenários 33, 35 e
36 assumem que o metrics-server **já está instalado**.

## 1. Instalar

```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
```

## 2. Ajuste necessário pro kind (⚠️ importante)

Os certificados TLS do kubelet dentro dos nodes do kind não são válidos pra verificação padrão do
metrics-server (comum em clusters locais/dev) — sem esse ajuste, o metrics-server fica em
`CrashLoopBackOff` ou nunca reporta métricas. Adicione a flag `--kubelet-insecure-tls`:

```bash
kubectl patch deployment metrics-server -n kube-system --type='json' \
  -p='[{"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--kubelet-insecure-tls"}]'

kubectl rollout status deployment metrics-server -n kube-system
```

## 3. Confirmar

```bash
kubectl top nodes
kubectl top pods -A
```

Se os dois comandos retornarem números (não erro), o metrics-server está funcional e os cenários 33, 35/36
podem ser praticados normalmente.
