# Solução — Chave ausente no ConfigMap

**Diagnóstico:**
```bash
kubectl get pods           # CreateContainerConfigError
kubectl describe pod <pod> # Error: couldn't find key FEATURE_FLAG in ConfigMap default/app-settings
```

**Correção:** adicionar `FEATURE_FLAG` aos `data` do ConfigMap, ou remover a env var que referencia a chave inexistente, ou usar `optional: true` no `configMapKeyRef` se a ausência for aceitável.

**Frase de teste prático:** "CreateContainerConfigError é diferente de CrashLoopBackOff — o container nem chega a iniciar, então `logs` não ajuda; o erro real está só no `describe`/`events`. É um dos poucos casos onde `kubectl logs` é uma perda de tempo."
