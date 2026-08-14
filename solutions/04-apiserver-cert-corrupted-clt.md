# Solução — apiserver não sobe por certificado corrompido

> **Nota:** este é um cenário operacional — o bug não vem de um `kubectl apply`, e sim de uma ação executada no node/cluster. Veja `operational-scenarios/04-apiserver-cert-corrupted-clt/causar-problema.md` pra reproduzir.

**Diagnóstico:**

`kubectl` não vai funcionar (o próprio apiserver está fora do ar), então o diagnóstico precisa ser feito
via `docker exec` direto no control-plane, usando `crictl`/`journalctl` — a mesma limitação que você teria
num cenário real de apiserver caído.

```bash
docker exec -it debug-practice-control-plane bash
crictl ps -a --name kube-apiserver          # container em estado Exited/CrashLoopBackOff
crictl logs <container-id>                  # erro de parse do certificado / "malformed" / "PEM"
```

**Correção:**
```bash
cp /etc/kubernetes/pki/apiserver.crt.bak /etc/kubernetes/pki/apiserver.crt
crictl rm -f <container-id-antigo-se-ainda-existir>
exit
kubectl get nodes   # confirma que a API voltou a responder
```

**Frase de teste prático:** "Esse cenário simula por que backup de PKI é crítico em cluster self-managed —
sem o `.bak`, a única saída seria regenerar os certificados com `kubeadm init phase certs apiserver` (o
que existe, mas exige acesso à CA do cluster, que também está em `/etc/kubernetes/pki`). No EKS essa
camada inteira é gerenciada pela AWS; aqui eu vi na prática o que 'gerenciada' está escondendo."
