> "I set up a PodDisruptionBudget to guarantee at least 4 replicas always available, specifically to
> protect against the HPA scaling down too much. But when traffic dropped and the HPA scaled down to 2
> replicas, nothing blocked it. Shouldn't the PDB have prevented that?"
