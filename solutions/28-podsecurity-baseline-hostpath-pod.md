# Solução — hostPath bloqueado mesmo no perfil baseline (mais permissivo)

**Diagnóstico:**
```bash
kubectl apply -f broken.yaml
# Error from server (Forbidden): pods "log-reader" is forbidden: violates PodSecurity "baseline:latest":
# hostPath volumes (volume "host-logs")
```
A confusão comum aqui é achar que `baseline` é "quase sem restrição" — não é. O `baseline` já bloqueia
um conjunto específico de campos considerados perigosos por si só, incluindo `hostPath`, mesmo sem exigir
todo o resto que o `restricted` pede (`runAsNonRoot`, `seccompProfile`, etc). `hostPath` dá acesso direto
ao filesystem do node, o que é suficiente pra escapar do isolamento do container — por isso está banido
já no nível mais permissivo.

**Correção:** não existe forma de "consertar" o manifesto mantendo `hostPath` num namespace `baseline`
— as opções reais são:
- Usar um mecanismo mais seguro pra esse caso de uso (ex: um DaemonSet de log shipping rodando num
  namespace separado com perfil `privileged`, e enviar os logs via rede em vez de montar o disco direto
  na aplicação)
- Se o acesso a `hostPath` é genuinamente necessário e auditado, mover esse workload específico pra um
  namespace com `pod-security.kubernetes.io/enforce: privileged`

**Frase de teste prático:** "Isso mostra que os 3 perfis do PodSecurity não são um slider linear de
'mais ou menos restrito' — `baseline` já corta um conjunto fixo de vetores de escape conhecidos
(hostPath, hostNetwork, hostPID/IPC, containers privilegiados), independente de quão "leve" o resto do
manifesto pareça. Pedir hostPath é sempre um sinal de que aquele workload provavelmente precisa de um
namespace dedicado, não de uma exceção pontual."
