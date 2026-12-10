#!/usr/bin/env bash
# Confere se projetos ainda estão vivos antes de recomendar.
# Uso:  bash check-repos.sh URL [URL...]
#       grep ... | cut -f4 | bash check-repos.sh        (uma URL por linha no stdin)
# Saída (TSV): url  situacao  ultimo_push  estrelas  observacao
#   situacao: ativo | parado (sem push há mais de STALE_DAYS) | arquivado | sumiu
#             | site-no-ar | site-fora | erro
# Usa `gh api` se estiver logado; senão, a API pública do GitHub (60 consultas/hora).
set -u
STALE_DAYS=${STALE_DAYS:-730}
now=$(date -u +%s)

field() { # extrai um campo simples de JSON sem depender de jq
  printf '%s' "$1" | grep -o "\"$2\": *[^,}]*" | head -1 | sed -E 's/^"[^"]+": *//; s/^"//; s/"$//'
}

check_github() {
  local url=$1 repo=$2 json archived pushed stars full days situacao obs=""
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    json=$(gh api "repos/$repo" 2>/dev/null) || json=""
  else
    json=$(curl -fsSL --max-time 20 "https://api.github.com/repos/$repo" 2>/dev/null) || json=""
  fi
  if [ -z "$json" ]; then
    printf '%s\tsumiu\t-\t-\trepositório não encontrado (ou limite da API)\n' "$url"; return
  fi
  archived=$(field "$json" archived)
  pushed=$(field "$json" pushed_at)
  stars=$(field "$json" stargazers_count)
  full=$(field "$json" full_name)
  if [ -n "$full" ] && [ "$(printf '%s' "$full" | tr 'A-Z' 'a-z')" != "$(printf '%s' "$repo" | tr 'A-Z' 'a-z')" ]; then
    obs="movido para github.com/$full"
  fi
  days=$(( (now - $(date -u -d "$pushed" +%s 2>/dev/null || echo "$now")) / 86400 ))
  if [ "$archived" = "true" ]; then situacao=arquivado
  elif [ "$days" -gt "$STALE_DAYS" ]; then situacao=parado
  else situacao=ativo; fi
  printf '%s\t%s\t%s\t%s\t%s\n' "$url" "$situacao" "${pushed%%T*}" "$stars" "$obs"
}

check_site() {
  local url=$1 code
  code=$(curl -sSL -o /dev/null -w '%{http_code}' --max-time 15 -A 'Mozilla/5.0' "$url" 2>/dev/null) || code=000
  case $code in
    2*|3*) printf '%s\tsite-no-ar\t-\t-\tHTTP %s; atividade do projeto não verificada\n' "$url" "$code" ;;
    *)     printf '%s\tsite-fora\t-\t-\tHTTP %s\n' "$url" "$code" ;;
  esac
}

check_one() {
  local url repo
  url=$(printf '%s' "$1" | tr -d '\r' | sed -E 's/[[:space:]]+$//')
  [ -z "$url" ] && return
  repo=$(printf '%s' "$url" | sed -nE 's#^https?://(www\.)?github\.com/([^/]+)/([^/#?]+).*#\2/\3#p' | sed -E 's/\.git$//')
  if [ -n "$repo" ]; then check_github "$url" "$repo"; else check_site "$url"; fi
}

if [ $# -gt 0 ]; then
  for u in "$@"; do check_one "$u"; done
else
  while IFS= read -r u; do check_one "$u"; done
fi
