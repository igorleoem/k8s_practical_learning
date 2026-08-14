# Log de progresso

Preencha uma linha por tentativa. Rode o cronômetro simples com `date +%s` no início e no fim,
ou só estime "de cabeça" — o que importa é ser honesto pra identificar onde travar mais.

| Data | Cenário | Resolvido sem olhar solução? | Tempo (min) | O que travou / aprendi |
|---|---|---|---|---|
| 2026-08-07 | 01-crashloop-bad-command-pod | ✅ Sim | | Primeira tentativa, resolvido sem consultar solutions/ |
|  |  |  |  |  |

## Como cronometrar rápido

```bash
# antes de aplicar o manifesto
START=$(date +%s)

# ... você investiga e corrige ...

# depois de confirmar que o pod ficou saudável
END=$(date +%s)
echo "Levou $(( (END - START) / 60 )) min $(( (END - START) % 60 )) s"
```

## Metas de referência (ajuste conforme sua evolução)

- **1ª rodada (todos os 13):** só precisa terminar, tempo não importa ainda
- **2ª rodada:** meta de < 5 min por cenário simples (01, 02, 05, 09) e < 8 min pros mais sutis (03, 11, 12, 13)
- **3ª rodada (na véspera):** rodar 3-4 cenários aleatórios sem saber qual é qual antes, só pelo `relato.md`,
  narrando em voz alta como se fosse o teste prático de verdade
