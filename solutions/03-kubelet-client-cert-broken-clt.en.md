# Solution — Node NotReady due to a missing/corrupted kubelet client certificate

> **Note:** this is an operational scenario — the bug does not come from a `kubectl apply`, but from an action run on the node/cluster. See `operational-scenarios/03-kubelet-client-cert-broken-clt/build-issue.md` to reproduce it.

**Diagnosis:**
```bash
kubectl get nodes                              # worker2 NotReady
docker exec -it debug-practice-worker2 systemctl status kubelet   # active (running)! different from scenario 02-clt
docker exec -it debug-practice-worker2 journalctl -u kubelet -n 50 --no-pager
# look for: "Unable to authenticate the request" / "x509: certificate signed by unknown authority"
# or "no such file or directory" pointing at kubelet-client-current.pem
```
This is the key contrast with scenario 02-clt: there, the process was stopped; here it's `active (running)`
but unable to communicate — the cause is in the TLS authentication layer, not the process itself.

**Fix:**
```bash
docker exec -it debug-practice-worker2 bash
mv /var/lib/kubelet/pki/kubelet-client-current.pem.bak /var/lib/kubelet/pki/kubelet-client-current.pem
systemctl restart kubelet
exit
kubectl get nodes -w
```
(in a real production scenario without a certificate backup, recovery normally means running
`kubeadm join` again on that node, which reissues credentials from scratch.)

**Practical test line:** "I learned to tell the two flavors of NotReady apart via `systemctl status`: stopped
process (the simple scenario) vs running process with a TLS authentication failure (this one). That
avoids wasting time restarting a service when the real problem is an expired/corrupted credential — a
real situation in old self-managed clusters, where 1-year certificates expire without automatic rotation
configured."
