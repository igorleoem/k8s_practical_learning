# Solução — OOMKilled

**Diagnóstico:**
```bash
kubectl get pods    # RESTARTS subindo
kubectl describe pod <pod>   # Last State: Terminated, Reason: OOMKilled, Exit Code: 137
```
Exit code 137 = 128 + SIGKILL(9), assinatura de OOM killer do kernel/cgroup.

**Correção:** aumentar `resources.limits.memory` para acomodar o processo, ou reduzir o `--vm-bytes` do stress (no mundo real: otimizar consumo de memória da app / ajustar JVM heap etc).

**Frase de teste prático:** "Sei diferenciar CrashLoopBackOff genérico de OOMKilled especificamente pelo exit code 137 e pelo campo Reason no describe — isso evita perder tempo debugando lógica de aplicação quando é simplesmente falta de memória alocada."
