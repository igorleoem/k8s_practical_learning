# Solução — Service sem endpoints (selector mismatch)

**Diagnóstico:**
```bash
kubectl get pods --show-labels
kubectl get svc backend-svc -o yaml   # ver .spec.selector
kubectl get endpoints backend-svc     # <none> é o sinal definitivo
```
Pods rodando 100% saudáveis, mas o Service não tem nenhum endpoint — clássico de "está tudo verde mas não funciona".

**Correção:** ajustar `spec.selector.app` do Service para `backend` (bater com o label do pod).

**Frase de teste prático:** "Esse é o tipo de bug que não aparece em `kubectl get pods` — só aparece quando você olha `get endpoints`. Ensina a sempre checar a cadeia completa: Service → Endpoints → Pod, não só o pod isolado."
