# Solução — Egress liberado pro alvo, mas DNS bloqueado (falta regra pro CoreDNS)

**Diagnóstico:**
```bash
kubectl exec -it deploy/subscriptions -- nslookup billing-svc
# ;; connection timed out; no servers could be reached

kubectl exec -it deploy/subscriptions -- wget -qO- --timeout=3 10.x.x.x   # IP direto do pod billing FUNCIONA
```
A pista decisiva: conectar pelo **IP** do pod billing funciona (a regra de egress pra `app: billing`
está correta), mas resolver o **nome** `billing-svc` não funciona. A `NetworkPolicy` só liberou tráfego
de saída pro `billing`, mas não liberou tráfego de saída pra porta 53 (DNS) do CoreDNS no `kube-system` —
e assim que existe qualquer regra de `Egress` num pod, **todo** tráfego de saída não coberto por alguma
regra é bloqueado, incluindo a consulta DNS que a própria aplicação faz antes de tentar se conectar.

**Correção:** adicionar uma regra de egress liberando DNS pro CoreDNS:
```yaml
  egress:
    - to:
        - podSelector:
            matchLabels:
              app: billing
      ports:
        - port: 80
    - to:
        - namespaceSelector: {}
          podSelector:
            matchLabels:
              k8s-app: kube-dns
      ports:
        - port: 53
          protocol: UDP
        - port: 53
          protocol: TCP
```

**Frase de teste prático:** "Esse é um dos bugs mais comuns e mais caros de diagnosticar em NetworkPolicy
de egress — porque o sintoma parece que a regra pro alvo está errada, quando na verdade o alvo está
certo e o que falta é DNS. Testar com IP direto (pulando a resolução de nome) é o jeito mais rápido de
isolar isso: se IP funciona e nome não, é sempre suspeita de DNS antes de qualquer outra coisa."
