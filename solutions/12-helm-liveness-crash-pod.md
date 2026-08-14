# Solução — Helm: liveness probe matando o container prematuramente

**Nota sobre o cenário:** o chart inclui um `sleep {{ startupDelaySeconds }}` antes do nginx subir,
simulando uma app com boot lento (JVM com cold start, por exemplo). Sem esse delay artificial, o nginx
sobe rápido demais e a probe nunca chega a pegá-lo "cru" — o bug simplesmente não se manifestaria.

**Diagnóstico:**
```bash
helm install demo scenarios/12-helm-liveness-crash-pod/chart
kubectl get pods -w         # RESTARTS subindo rápido, sem nunca estabilizar
kubectl describe pod <pod>  # Liveness probe failed... Killing container...
                             # Last State: Terminated, Reason: Error (morto pela kubelet, não pelo próprio processo)
```

**Correção:** aumentar `initialDelaySeconds` (dar tempo da app subir antes do primeiro check) e/ou `failureThreshold` (tolerar mais falhas antes de matar).

**Frase de teste prático:** "Diferente do cenário 01 (crash por comando inválido), aqui a aplicação em si está saudável — quem está matando o container é o próprio kubelet, por causa de uma liveness probe mal calibrada. É um dos bugs mais comuns em produção logo após deploy de app que demora pra subir (ex: JVM com cold start)."
