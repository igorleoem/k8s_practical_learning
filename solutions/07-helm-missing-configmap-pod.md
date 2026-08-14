# Solução — Helm: ConfigMap referenciado mas não criado

**Diagnóstico:**
```bash
helm install demo ./chart
kubectl get pods                 # CreateContainerConfigError
kubectl describe pod <pod>       # configmap "app-config" not found
helm get manifest demo | grep -A5 kind:   # confirma que ConfigMap não foi renderizado
```

**Correção:** setar `configMap.create=true` (via `values.yaml` ou `--set configMap.create=true`), ou remover o `envFrom` do deployment se o configmap realmente não deve existir.

**Frase de teste prático:** "Isso mostra a importância de rodar `helm template`/`helm get manifest` antes de assumir que um recurso existe — o `values.yaml` pode desabilitar algo silenciosamente e só estoura no runtime do pod."
