# Como provocar

⚠️ Faça isso no `k8s-worker2` (não no mesmo node do cenário 02-clt), pra não misturar as duas causas.

```bash
docker exec -it debug-practice-worker2 bash
mv /var/lib/kubelet/pki/kubelet-client-current.pem /var/lib/kubelet/pki/kubelet-client-current.pem.bak
systemctl restart kubelet
exit
```

Isso remove a credencial (client cert) que o kubelet usa pra se autenticar no apiserver — o processo
continua rodando normalmente, mas toda chamada dele à API vai ser rejeitada.
