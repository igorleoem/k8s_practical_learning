# Solução — Readiness probe na porta errada

**Diagnóstico:**
```bash
kubectl get pods    # READY 0/1, mas STATUS Running (não é crash!)
kubectl describe pod <pod>   # Warning Unhealthy: Readiness probe failed: connection refused
kubectl get endpoints checkout-svc   # <none> - pod nunca vira endpoint por não estar Ready
```

**Correção:** ajustar `readinessProbe.httpGet.port` para `80` (a porta real que a app escuta).

**Frase de teste prático:** "Diferente do cenário 3, aqui o pod está Running mas nunca fica Ready — o describe mostra Warning de probe falhando, não um crash. É outro tipo de 'Service sem tráfego' com causa raiz diferente."
