# k8s-debug-practice

Repositório de prática para teste técnico — cenários de debugging em Kubernetes usando `kind`.
Os cenários foram criados com o Claude.

## Setup

```bash
./reset.sh
```

Isso cria (ou recria do zero) um cluster kind chamado `debug-practice`, multi-node
(1 control-plane + 2 workers), usando `kind-multi-node.yaml`.

```bash
kubectl get nodes
# debug-practice-control-plane   Ready
# debug-practice-worker          Ready
# debug-practice-worker2         Ready
```

## Como praticar

1. Rode `./reset.sh` para começar limpo.
2. Escolha um cenário em `scenarios/` **sem olhar `broken.yaml`/`chart/` ainda**. Leia primeiro o `relato.md`
   — é o "chamado" de um usuário fictício reportando o sintoma, do jeito superficial que chegaria até
   você numa teste prático ou no trabalho real (sem spoiler técnico da causa).
3. Só depois de ler o relato, aplique o manifesto:
   ```bash
   kubectl apply -f scenarios/01-crashloop-bad-command-pod/broken.yaml
   ```
   (para os cenários Helm: `helm install demo scenarios/07-helm-missing-configmap-pod/chart`)
4. Diagnostique usando só `kubectl get/describe/logs/events` — cronometre quanto tempo leva até identificar a causa raiz.
5. Corrija o manifesto e reaplique até o pod ficar saudável.
6. Só depois, compare com `solutions/<nome>.md`.
7. Registre a tentativa em `progress-log.md` (resolveu sem olhar solução? quanto tempo levou? o que travou?).
8. Limpe antes do próximo: `kubectl delete -f scenarios/<nome>/broken.yaml` (ou `helm uninstall demo`) ou rode `./reset.sh` de novo.

**Para os cenários operacionais (`operational-scenarios/`):** o fluxo muda um pouco — leia `relato.md`,
depois execute os passos de `causar-problema.md` você mesmo (isso simula o incidente acontecendo),
diagnostique com `kubectl`/`docker exec`/`journalctl`, e só depois compare com `solucao.md`. Rode
`./reset.sh` antes e depois de cada um — eles mexem em estado do node/cluster, não só em objetos K8s.

## Estrutura de cada cenário

**Declarativos** (`scenarios/`):
```
scenarios/<nome>/
  relato.md       # o "chamado" do usuário — leia ANTES de aplicar o manifesto
  broken.yaml      # (ou chart/ para os cenários Helm) — o manifesto quebrado
```

**Operacionais** (`operational-scenarios/`) — o bug está no node/cluster, não num manifesto; você provoca
via `docker exec` no container do node kind:
```
operational-scenarios/<nome>/
  relato.md            # o "chamado" do usuário
  causar-problema.md   # passos pra provocar o bug intencionalmente
  solucao.md           # diagnóstico e correção
```

## Cenários declarativos (sufixo `-pod`)

| # | Cenário | Formato | Tema | O que treina |
|---|---|---|---|---|
| 01 | crashloop-bad-command-pod | YAML | App | Ler exit code e logs `--previous` |
| 02 | imagepullbackoff-pod | YAML | App | Diferenciar causas de ImagePullBackOff |
| 03 | service-selector-mismatch-pod | YAML | Rede | Cadeia Service → Endpoints → Pod |
| 04 | oomkilled-pod | YAML | App | Exit code 137, limits de memória |
| 05 | readiness-probe-wrong-port-pod | YAML | Rede | Pod Running mas não Ready |
| 06 | rbac-denied-pod | YAML | RBAC | `kubectl auth can-i --as=`, Role vs ClusterRole |
| 07 | helm-missing-configmap-pod | Helm | App | `helm template`/`get manifest`, values silenciosos |
| 08 | helm-pending-capacity-pod | Helm | Scheduling | Capacidade vs regra de scheduling |
| 09 | configmap-key-missing-pod | YAML | App | CreateContainerConfigError |
| 10 | pvc-pending-storageclass-pod | YAML | Storage | PVC Pending, StorageClass inexistente |
| 11 | helm-wrong-service-port-pod | Helm | Rede | Endpoint existe mas conexão falha |
| 12 | helm-liveness-crash-pod | Helm | App | kubelet matando container saudável |
| 13 | helm-nodeselector-mismatch-pod | Helm | Scheduling | FailedScheduling por afinidade |
| 14 | dns-wrong-service-name-pod | YAML | Rede/DNS | `nslookup`, NXDOMAIN vs falha de conexão |
| 15 | networkpolicy-default-deny-pod | YAML | Rede/NetworkPolicy | Timeout por policy vs Service quebrado |
| 16 | ingress-missing-ingressclass-pod | YAML | Ingress | Ingress "órfão" sem IngressClass |
| 17 | ingress-wrong-backend-service-pod | YAML | Ingress | `describe ingress`, backend inexistente |
| 18 | ingress-tls-cert-key-mismatch-pod | YAML | Ingress/TLS | Handshake falha: certificado e chave não correspondem |
| 19 | ingress-tls-secret-wrong-type-pod | YAML | Ingress/TLS | Secret TLS com tipo/chaves erradas, fallback silencioso |
| 20 | ingress-tls-san-mismatch-pod | YAML | Ingress/TLS | Handshake completa, mas SAN não bate com o host |
| 21 | podsecurity-admission-reject-pod | YAML | Admission | Rejeição no `apply`, PodSecurity restricted |
| 22 | limitrange-admission-reject-pod | YAML | Admission | Rejeição por `LimitRange` do namespace |
| 23 | drain-blocked-by-pdb-pod | YAML | Node lifecycle | `drain` travado por PodDisruptionBudget |
| 24 | resourcequota-exceeded-pod | YAML | Admission | Rejeição assíncrona (ReplicaSet, não no `apply`) |
| 25 | validatingadmissionpolicy-required-label-pod | YAML | Admission | ValidatingAdmissionPolicy nativa (CEL) |
| 26 | networkpolicy-missing-dns-egress-pod | YAML | Rede/NetworkPolicy | Egress liberado pro alvo, DNS bloqueado |
| 27 | networkpolicy-namespaceselector-missing-label-pod | YAML | Rede/NetworkPolicy | `namespaceSelector` por label, não por nome |
| 28 | podsecurity-baseline-hostpath-pod | YAML | Admission | `baseline` também bloqueia (hostPath) |
| 29 | podsecurity-warn-audit-only-pod | YAML | Admission | `warn`/`audit` não bloqueiam, só avisam |
| 30 | pvc-accessmode-mismatch-pod | YAML | Storage | PV/PVC accessModes incompatíveis |
| 31 | nodeaffinity-orlogic-multiple-terms-pod | YAML | Node affinity | `nodeSelectorTerms` é OR, não AND |
| 32 | podantiaffinity-insufficient-nodes-pod | YAML | Node affinity | `required` anti-affinity sem nodes suficientes |
| 33 | cpu-limit-throttling-pod | YAML | CPU/Performance | Throttling mascarado por uso médio baixo |
| 34 | hpa-missing-metrics-server-pod | YAML | HPA | `TARGETS <unknown>`, metrics-server ausente |
| 35 | hpa-missing-resource-requests-pod | YAML | HPA | Utilization precisa de `requests.cpu` como denominador |
| 36 | hpa-scaledown-not-blocked-by-pdb-pod | YAML | HPA/PDB | Mito: PDB não protege contra scale-down do HPA |

**Cenários 16, 17, 18, 19 e 20 exigem o Ingress Controller instalado — veja `setup/00-setup-ingress-nginx.md` antes.**
**Cenário 25 exige Kubernetes 1.30+ (ValidatingAdmissionPolicy estável) — confirme com `kubectl version`.**
**Cenários 33, 35 e 36 exigem o metrics-server instalado — veja `setup/01-setup-metrics-server.md` antes.**

## Cenários operacionais (sufixo `-clt`, numeração independente a partir de 01)

| # | Cenário | Tema | O que treina |
|---|---|---|---|
| 01 | coredns-down-clt | Rede/DNS | Reconhecer falha cluster-wide vs bug de app |
| 02 | kubelet-stopped-notready-clt | Node lifecycle/kubelet | NotReady por processo parado |
| 03 | kubelet-client-cert-broken-clt | Certificados | NotReady por falha de autenticação TLS (processo ativo) |
| 04 | apiserver-cert-corrupted-clt ⚠️ avançado | Certificados | Diagnóstico sem `kubectl` funcional, PKI do control-plane |
| 05 | pv-released-stuck-clt | Storage | `Retain` deixando o PV preso em Released |
| 06 | taint-noschedule-missing-toleration-clt | Taints/Tolerations | Node recusando agendamento por padrão |
| 07 | taint-noexecute-eviction-clt | Taints/Tolerations | Eviction ativa de pods já rodando |

**Total: 36 cenários declarativos (`scenarios/`, prefixo `-pod`) + 7 cenários operacionais
(`operational-scenarios/`, prefixo `-clt`) = 43 cenários. As duas pastas numeram independentemente a
partir de 01 — o sufixo (`-pod`/`-clt`) é o que desambigua, não o número sozinho.**

## Diagnóstico geral (regra de ouro)

```bash
kubectl get pods -o wide
kubectl get events --sort-by=.lastTimestamp
kubectl describe pod <pod>
kubectl logs <pod> [--previous] [-c <container>]
kubectl get endpoints <service>
kubectl auth can-i <verb> <resource> --as=<sa>
```

Comece sempre largo (`get events` cluster-wide) antes de focar em um pod específico — muitas vezes o evento revelador não está no `describe` do pod, está no `describe` do node ou em `get events` geral.
