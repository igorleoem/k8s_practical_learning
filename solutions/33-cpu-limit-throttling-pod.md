# Solução — CPU throttling mascarado por uso médio baixo

**Pré-requisito:** metrics-server instalado — veja `setup/01-setup-metrics-server.md` (o `kubectl top`
usado no diagnóstico abaixo depende dele; sem ele o comando falha com `error: Metrics API not
available`).

**Diagnóstico:**
```bash
kubectl top pod -l app=bursty-api
# CPU: ~15-20m  -- parece tranquilo, bem abaixo do limit de 100m

kubectl exec -it deploy/bursty-api -- cat /sys/fs/cgroup/cpu.stat
# nr_periods 1200
# nr_throttled 380       <- aqui está o problema real
# throttled_usec 41000000
```
(se o node usar cgroup v1 em vez de v2: `cat /sys/fs/cgroup/cpu/cpu.stat`, procurando os mesmos campos
`nr_periods`/`nr_throttled`/`throttled_time`)

O `kubectl top` mostra uma **média** de uso de CPU ao longo do intervalo de coleta (geralmente
alguns segundos) — isso esconde completamente picos curtos e intensos. O kernel aplica CFS quota em
janelas de **100ms por padrão**: se o container tenta usar mais CPU do que o `limit` permite dentro
de UMA dessas janelas de 100ms, ele é throttled (suspenso) até a próxima janela — mesmo que, em média,
o container esteja usando bem menos que o limite. `nr_throttled` alto é a prova disso: o processo foi
pausado à força centenas de vezes, mesmo com uso médio de 15-20%.

## Por que checar o pod/container, e não o node

Cada container tem seu **próprio cgroup**, independente dos outros containers no mesmo node — a
hierarquia real é aproximadamente:

```
/sys/fs/cgroup/
  kubepods.slice/                          <- agregado de tudo que é K8s no node
    kubepods-podXXXX.slice/                <- cgroup do POD (todos os containers dele)
      kubepods-podXXXX-containerYYY.scope/ <- cgroup do CONTAINER individual
        cpu.stat   <- é ESSE que checamos acima
        cpu.max
```

O `cpu.max`/CFS quota é configurado e **avaliado dentro desse cgroup específico** — o kernel não
pergunta "quanto o node inteiro está usando" pra decidir se aplica throttling; ele pergunta só "esse
cgroup específico excedeu a cota dele nessa janela de 100ms?". Por isso o node pode estar com 90% de
CPU **livre** e, ainda assim, um pod específico ser throttled — o limite que importa é o dele mesmo
(`100m` nesse cenário), não a capacidade real disponível no hardware.

Quando você roda `kubectl exec -it <pod> -- cat /sys/fs/cgroup/cpu.stat`, o kernel já resolve isso
automaticamente via namespaces: dentro do container, `/sys/fs/cgroup/cpu.stat` **é** o arquivo do
cgroup daquele container específico — você não precisa navegar a árvore manualmente.

Existe uma visão "de node" (`kubectl describe node` mostra `Allocated resources`; cAdvisor/node_exporter
expõem CPU agregada do node inteiro), mas nenhuma delas responde "o Pod X foi throttled Y vezes" —
throttling é uma propriedade de **um cgroup específico contra o próprio limite dele**, não uma
propriedade agregada do node.

**Correção:** aumentar o `limits.cpu` pra acomodar os picos reais (ex: `500m`-`1` dependendo do
workload), ou — em muitos casos — **remover o `limits.cpu` inteiramente** e manter só o `requests.cpu`.
Sem `limit`, o container ainda é priorizado corretamente via `requests` (CFS shares), mas não sofre
throttling artificial quando o node tem capacidade sobrando.

**Frase de teste prático:** "Isso é uma das causas mais comuns e mais mal diagnosticadas de latência
intermitente em produção — `kubectl top`/dashboards de média escondem throttling de rajada porque a
janela de enforcement do kernel (100ms) é muito menor que o intervalo de coleta de métricas (geralmente
15-30s). Eu sempre confiro `cpu.stat`/`nr_throttled` direto no cgroup do container quando a queixa é
'lento só às vezes, CPU parece OK' — throttling não é uma métrica de capacidade do cluster, é uma
métrica de configuração individual do workload, então uma visão de node nunca vai descartar isso."
