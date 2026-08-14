# Solução — HPA travado por falta do metrics-server

**Diagnóstico:**
```bash
kubectl get hpa web-worker-hpa
# NAME             REFERENCE               TARGETS         MINPODS   MAXPODS   REPLICAS
# web-worker-hpa   Deployment/web-worker   <unknown>/50%   1         5         1

kubectl describe hpa web-worker-hpa
# Warning FailedGetResourceMetric: unable to get metrics for resource cpu:
# unable to fetch metrics from resource metrics API: the server is currently unable to handle the request

kubectl top pods
# error: Metrics API not available
```
`<unknown>` no campo `TARGETS` é o sintoma definitivo — o HPA não consegue calcular *nenhuma*
porcentagem porque a fonte de métricas (`metrics.k8s.io`, servida pelo `metrics-server`) simplesmente
não existe no cluster. O `kubectl top` falhando com o mesmo tipo de erro confirma que não é um problema
específico desse HPA/Deployment, é ausência do componente inteiro.

**Correção:** instalar o metrics-server — veja `setup/01-setup-metrics-server.md` (kind precisa da flag
`--kubelet-insecure-tls`, sem ela o metrics-server nem sobe corretamente).

**Frase de teste prático:** "No EKS o metrics-server geralmente já vem instalado ou é um add-on de um
clique — é fácil esquecer que ele é uma dependência externa do HPA, não algo nativo do control plane.
`<unknown>` no TARGETS é sempre o primeiro sinal de que o problema é a fonte de métricas, não a
configuração do HPA em si."
