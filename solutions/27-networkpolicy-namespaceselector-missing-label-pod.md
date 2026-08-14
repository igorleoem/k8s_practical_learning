# Solução — namespaceSelector não bate porque falta o label no Namespace

**Diagnóstico:**
```bash
kubectl exec -n analytics-ns -it deploy/dashboard -- wget -qO- --timeout=3 reports-svc.reporting-ns

kubectl get namespace analytics-ns --show-labels    # confirma: sem "team=analytics"
kubectl get networkpolicy -n reporting-ns allow-analytics-only -o yaml
```
A `NetworkPolicy` filtra por `namespaceSelector: {matchLabels: {team: analytics}}` — isso não olha o
*nome* do namespace, olha os **labels** dele. O namespace se chama `analytics-ns` (nome sugestivo), mas
nunca recebeu o label `team: analytics` de fato — pra `NetworkPolicy`, esse namespace é indistinguível
de qualquer outro sem o label.

**Correção:** adicionar o label que falta:
```bash
kubectl label namespace analytics-ns team=analytics
```
(a correção aqui não é editar a `NetworkPolicy`, é a rotulagem do Namespace — fácil de perder tempo
mexendo no lugar errado.)

**Frase de teste prático:** "Isso reforça algo que já vi no cenário 15 de outro ângulo: `NetworkPolicy` só
enxerga labels, nunca nomes. Um namespace com nome auto-descritivo tipo 'analytics-ns' engana — quem lê
por cima assume que ele já está identificado corretamente, mas pra rede o que importa é só o que está
em `metadata.labels`."
