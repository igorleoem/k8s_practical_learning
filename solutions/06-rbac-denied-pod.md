# Solução — RBAC negando list/watch

**Diagnóstico:**
```bash
kubectl logs pod-watcher
# Error from server (Forbidden): pods is forbidden: User "system:serviceaccount:default:watcher-sa"
# cannot list resource "pods" in API group "" at the cluster scope

kubectl auth can-i list pods --as=system:serviceaccount:default:watcher-sa
# no
```

**Correção:** adicionar `list` e `watch` aos `verbs` do Role (ou trocar `Role`+`RoleBinding` por `ClusterRole`+`ClusterRoleBinding` se o objetivo for cluster-wide, já que o pod pede `--all-namespaces`).

**Frase de teste prático:** "`kubectl auth can-i --as=` é a ferramenta que uso pra simular a permissão de uma ServiceAccount sem precisar logar como ela — resolve 90% dos casos de 'app não consegue falar com a API do K8s'."
