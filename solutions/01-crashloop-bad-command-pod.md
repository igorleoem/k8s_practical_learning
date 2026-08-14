# Solução — CrashLoopBackOff por comando inválido

**Diagnóstico:**
```bash
kubectl get pods
kubectl describe pod <pod>   # olhar "Last State: Terminated, Reason: Error"
kubectl logs <pod> --previous
```
O log mostra que o nginx não reconhece a flag `--wrong-flag` e sai com código de erro.
Sinal chave: `RESTARTS` subindo rápido + `describe` mostrando `ExitCode != 0`.

**Correção:** remover a flag inválida do `command`, ou remover o `command` inteiro (deixar o ENTRYPOINT padrão da imagem).

**Frase de teste prático:** "Isso simula um erro de deploy onde alguém sobrescreveu o entrypoint com um argumento inválido — muito comum quando se copia um Dockerfile CMD errado para o command do K8s."
