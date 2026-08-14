# Como provocar

Entre no container do node worker (nós do kind rodam systemd de verdade dentro do container):

```bash
docker exec -it debug-practice-worker bash
systemctl stop kubelet
exit
```

Espere ~40s (timeout padrão de `node-monitor-grace-period`) e observe o node externamente.
