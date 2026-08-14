# Progress log

Fill in one row per attempt. Time yourself with a simple `date +%s` before/after, or just estimate
roughly — what matters is being honest about where you're getting stuck most.

| Date | Scenario | Solved without looking at the solution? | Time (min) | What tripped me up / what I learned |
|---|---|---|---|---|
| 2026-08-07 | 01-crashloop-bad-command-pod | ✅ Yes | | First attempt, solved without checking solutions/ |
|  |  |  |  |  |

## Quick timing

```bash
# before applying the manifest
START=$(date +%s)

# ... you investigate and fix it ...

# after confirming the pod is healthy
END=$(date +%s)
echo "Took $(( (END - START) / 60 )) min $(( (END - START) % 60 )) s"
```

## Reference targets (adjust as you improve)

- **1st round (all 24):** just finish, time doesn't matter yet
- **2nd round:** aim for < 5 min per simple scenario (01, 02, 05, 09) and < 8 min for the more subtle
  ones (03, 11, 12, 13)
- **3rd round (the day before):** run 3-4 random scenarios without knowing which one it is beforehand,
  just from `relato.md`, narrating out loud as if it were the real practical test
