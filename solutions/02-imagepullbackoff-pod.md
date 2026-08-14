# Solução — ImagePullBackOff

**Diagnóstico:**
```bash
kubectl get pods
kubectl describe pod <pod>   # Events: Failed to pull image ... manifest unknown
```

**Correção:** corrigir a tag da imagem para uma que exista (`nginx:1.25`).

**Pegadinha pra citar em teste prático:** diferenciar isso de um problema de *registry privado sem imagePullSecrets* — o sintoma no `describe` é parecido (`ImagePullBackOff`), mas a mensagem de erro muda: "manifest unknown" (tag não existe) vs "unauthorized"/"pull access denied" (falta de credencial).
