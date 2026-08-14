# Solution — OOMKilled

**Diagnosis:**
```bash
kubectl get pods    # RESTARTS climbing
kubectl describe pod <pod>   # Last State: Terminated, Reason: OOMKilled, Exit Code: 137
```
Exit code 137 = 128 + SIGKILL(9), the signature of the kernel/cgroup OOM killer.

**Fix:** raise `resources.limits.memory` to fit the process, or reduce the stress test's `--vm-bytes`
(in the real world: optimize the app's memory footprint / tune JVM heap, etc).

**Practical test line:** "I know how to distinguish a generic CrashLoopBackOff from a specific OOMKilled
by the exit code 137 and the Reason field in describe — that saves time debugging application logic
when it's really just insufficient allocated memory."
