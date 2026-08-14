# Solução — Pod preso em Pending por resource request

**Diagnóstico:**
```bash
helm install demo ./chart
kubectl get pods    # Pending, sem sair daí
kubectl describe pod <pod>   # Events: 0/1 nodes are available: 1 Insufficient cpu, 1 Insufficient memory
kubectl describe node <node> | grep -A5 Allocated
```

**Correção:** reduzir `resources.requests` no `values.yaml` para algo compatível com a capacidade real do node (`kubectl describe node` mostra Allocatable).

**Frase de teste prático:** "Diferencio isso de scheduling travado por taint/affinity: o describe do pod é bem explícito — 'Insufficient cpu' é sobre capacidade, não sobre regra de scheduling. São dois caminhos de troubleshooting diferentes que às vezes são confundidos."
