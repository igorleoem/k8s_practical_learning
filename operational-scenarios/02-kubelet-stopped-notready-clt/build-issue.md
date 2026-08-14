# How to trigger it

Get into the worker node's container (kind nodes run real systemd inside the container):

```bash
docker exec -it debug-practice-worker bash
systemctl stop kubelet
exit
```

Wait ~40s (the default `node-monitor-grace-period` timeout) and observe the node from outside.
