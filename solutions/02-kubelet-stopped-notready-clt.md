# Solução — Node NotReady por kubelet parado

> **Nota:** este é um cenário operacional — o bug não vem de um `kubectl apply`, e sim de uma ação executada no node/cluster. Veja `operational-scenarios/02-kubelet-stopped-notready-clt/causar-problema.md` pra reproduzir.

**Diagnóstico:**
```bash
kubectl get nodes                          # STATUS NotReady no worker afetado
kubectl describe node debug-practice-worker
# Conditions: Ready False, Reason: KubeletNotReady / NodeStatusUnknown

docker exec -it debug-practice-worker systemctl status kubelet    # inactive/failed
docker exec -it debug-practice-worker journalctl -u kubelet -n 50 --no-pager
```
Isso confirma: o processo do kubelet não está rodando — diferente de um problema de rede entre kubelet e
apiserver (que também gera NotReady, mas com o processo ativo e logs mostrando erro de conexão TLS/timeout,
não "serviço parado").

**Correção:**
```bash
docker exec -it debug-practice-worker systemctl start kubelet
kubectl get nodes -w   # volta a Ready em alguns segundos
```

**Decisão de cluster admin:** antes de "reparar", vale decidir se o node deveria ser reparado ou
substituído — se os pods críticos já foram redistribuídos pros outros nodes (comportamento padrão do
scheduler após o node ficar NotReady por tempo suficiente), às vezes substituir é mais simples que
diagnosticar a causa raiz de um node individual "doente".

**Frase de teste prático:** "No EKS o Node Group cuida de substituir nodes não saudáveis automaticamente —
aqui simulei manualmente pra entender o que está por trás desse mecanismo: kubelet é quem reporta
heartbeat pro apiserver, e sem ele o node vira NotReady no timeout, mesmo a VM/container estando 100%
viva."
