# Solução — HPA precisa de `requests.cpu` pra calcular porcentagem, não só de métrica bruta

**Pré-requisito:** metrics-server instalado — veja `setup/01-setup-metrics-server.md`.

**Diagnóstico:**
```bash
kubectl top pods -l app=image-processor
# NAME                     CPU(cores)   MEMORY(bytes)
# image-processor-xxxx     3m           12Mi          <- a métrica bruta existe e funciona

kubectl get hpa image-processor-hpa
# TARGETS ainda <unknown>/60% !

kubectl describe hpa image-processor-hpa
# Warning FailedGetResourceMetric: failed to get cpu utilization: missing request for cpu
```
Diferente do cenário 34, aqui o `metrics-server` está funcionando perfeitamente (`kubectl top` prova
isso) — o problema é conceitual: `averageUtilization` é uma **porcentagem relativa ao `requests.cpu`**
do container (`uso atual / request configurado`). Sem `requests.cpu` definido, não existe denominador
pra essa conta — o HPA literalmente não tem como calcular a porcentagem, mesmo tendo o uso absoluto de
CPU disponível.

**Correção:** definir `resources.requests.cpu` no Deployment:
```yaml
resources:
  requests:
    cpu: "100m"
```

**Frase de teste prático:** "Isso mostra que HPA baseado em `Utilization` (porcentagem) depende de dois
componentes independentes: a métrica bruta (do metrics-server) E o `requests.cpu` do container (pra
virar denominador). Se eu não quiser depender de `requests` bem calibrado, dá pra usar
`target.type: AverageValue` em vez de `Utilization` — aí o HPA compara direto contra um valor absoluto
(ex: `500m`), sem precisar de request nenhum."
