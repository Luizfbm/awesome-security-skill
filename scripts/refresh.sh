#!/usr/bin/env bash
# Baixa a versão atual do awesome-security e refaz references/catalog.md e references/status.tsv.
# Uso: bash scripts/refresh.sh        (leva alguns minutos: confere cada link do catálogo)
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
ref="$here/references"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

git clone --depth 1 -q https://github.com/sbilly/awesome-security.git "$tmp/repo"
commit=$(git -C "$tmp/repo" log -1 --format='%h %cs')

{
  printf '<!-- Cópia de https://github.com/sbilly/awesome-security (MIT, (c) 2014 sbilly), commit %s, baixada em %s. Não edite: rode scripts/refresh.sh. -->\n\n' "$commit" "$(date +%F)"
  cat "$tmp/repo/README.md"
} > "$ref/catalog.md"

# Uma linha por item do catálogo: categoria, nome, linha no catalog.md, url
awk '
  /^## /  { sec=substr($0,4); subsec=""; next }
  /^### / { subsec=substr($0,5); next }
  /^[[:space:]]*[-*] \[[^]]+\]\([^)]+\)/ {
    match($0, /\[[^]]+\]/); nome=substr($0, RSTART+1, RLENGTH-2)
    match($0, /\]\([^)]+\)/); url=substr($0, RSTART+2, RLENGTH-3)
    if (sec == "" || url !~ /^https?:/) next   # pula o sumário e links internos
    cat=(subsec=="" ? sec : sec " / " subsec)
    printf "%s\t%s\t%d\t%s\n", cat, nome, NR, url
  }' "$ref/catalog.md" | grep -v 'Contributing' > "$tmp/itens.tsv"

cut -f4 "$tmp/itens.tsv" | sort -u > "$tmp/urls.txt"
xargs -P 8 -I{} bash "$here/scripts/check-repos.sh" {} < "$tmp/urls.txt" > "$tmp/situacao.tsv"

{
  printf 'categoria\tnome\tlinha\turl\tsituacao\tultimo_push\testrelas\tobservacao\n'
  awk -F'\t' 'NR==FNR { s[$1]=$2"\t"$3"\t"$4"\t"$5; next }
              { print $0 "\t" (($4 in s) ? s[$4] : "erro\t-\t-\t-") }' "$tmp/situacao.tsv" "$tmp/itens.tsv"
} > "$ref/status.tsv"

printf 'catalog.md: commit %s\n' "$commit"
printf 'status.tsv: %s itens\n' "$(($(wc -l < "$ref/status.tsv") - 1))"
cut -f5 "$ref/status.tsv" | tail -n +2 | sort | uniq -c | sort -rn
