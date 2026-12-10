#!/usr/bin/env bash
# Resume em Markdown o que mudou entre duas versões do status.tsv.
# Uso: bash scripts/diff-status.sh antigo.tsv novo.tsv
set -eu
antigo=$1
novo=$2

awk -F'\t' '
  FNR == 1 { next }                                   # cabeçalhos
  NR == FNR { antes[$4] = $5; nome[$4] = $2; next }   # versão antiga, por url
  {
    if (!($4 in antes))          novos = novos sprintf("- %s (%s): %s\n", $2, $4, $5)
    else if (antes[$4] != $5)    mudou = mudou sprintf("- %s: %s → %s (%s)\n", $2, antes[$4], $5, $4)
    visto[$4] = 1
  }
  END {
    for (u in antes) if (!(u in visto)) saiu = saiu sprintf("- %s (%s)\n", nome[u], u)
    printf "### Mudanças de situação\n%s\n", (mudou ? mudou : "nenhuma\n")
    printf "### Itens novos no catálogo\n%s\n", (novos ? novos : "nenhum\n")
    printf "### Itens que saíram do catálogo\n%s\n", (saiu ? saiu : "nenhum\n")
  }' "$antigo" "$novo"

printf '### Totais\n'
tail -n +2 "$novo" | cut -f5 | sort | uniq -c | sort -rn | awk '{ printf "- %s: %s\n", $2, $1 }'
