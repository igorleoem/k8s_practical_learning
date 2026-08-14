# Solution — CrashLoopBackOff from an invalid command

**Diagnosis:**
```bash
kubectl get pods
kubectl describe pod <pod>   # look at "Last State: Terminated, Reason: Error"
kubectl logs <pod> --previous
```
The log shows nginx doesn't recognize the `--wrong-flag` flag and exits with an error code.
Key signal: `RESTARTS` climbing fast + `describe` showing `ExitCode != 0`.

**Fix:** remove the invalid flag from `command`, or drop `command` entirely (fall back to the image's default ENTRYPOINT).

**Practical test line:** "This simulates a deploy error where someone overrode the entrypoint with an invalid argument — very common when copying a Dockerfile CMD incorrectly into the K8s command field."
