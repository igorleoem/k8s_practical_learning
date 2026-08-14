# Solução — Ingress referenciando Service com nome errado

**Diagnóstico:**
```bash
kubectl get ingress catalog-ingress
kubectl describe ingress catalog-ingress
# Events: Service "catalog-service" not found  (ou 503 vindo do próprio ingress-nginx)
kubectl get svc   # confirma que o nome real é "catalog-svc"
```
Requisição direta ao pod funciona (por isso o port-forward "engana"), mas o Ingress aponta pra um Service
que não existe — o controller nem tem pra onde rotear.

**Correção:** ajustar `backend.service.name` para `catalog-svc`.

**Frase de teste prático:** "Testei via port-forward primeiro pra isolar: se o pod funciona sozinho, o
problema tá em alguma camada de roteamento acima dele — Service ou Ingress. `describe ingress` geralmente
entrega a causa direto no Events, sem precisar entrar no controller."
