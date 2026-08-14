# Solução — NetworkPolicy default-deny sem exceção liberada

**Diagnóstico:**
```bash
kubectl get pods                     # ambos Running, endpoints normais
kubectl get networkpolicy            # revela a policy default-deny-ingress
kubectl describe networkpolicy default-deny-ingress
kubectl exec -it deploy/sales -- wget -qO- --timeout=3 inventory-svc   # timeout (não connection refused!)
```
Sinal chave pra diferenciar de bug de Service: aqui o `wget` trava até dar **timeout**, não erro imediato de
"connection refused" — isso é característico de pacote sendo dropado silenciosamente por NetworkPolicy
(comportamento padrão de `Ingress: deny`), diferente de porta fechada.

**Correção:** adicionar uma regra de `ingress` liberando tráfego de `sales` para `inventory`:
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-sales-to-inventory
spec:
  podSelector:
    matchLabels:
      app: inventory
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: sales
      ports:
        - port: 80
```

**Frase de teste prático:** "NetworkPolicy é aditiva, não hierárquica — quando existe qualquer policy que
seleciona um pod, tudo que não estiver explicitamente permitido vira negado. Isso pega muita gente que
espera um comportamento tipo firewall com regras de exceção explícitas apenas."
