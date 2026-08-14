> "Configurei um PodDisruptionBudget pra garantir no mínimo 4 réplicas sempre disponíveis, justamente
> pra me proteger de o HPA reduzir demais durante um scale-down. Só que quando o tráfego caiu e o HPA
> desceu pra 2 réplicas, ninguém bloqueou nada. Isso não deveria ter sido impedido pelo PDB?"
