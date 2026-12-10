#!/usr/bin/env bash
# Valida a skill antes de entrar na main. Uso: bash scripts/validate.sh
# Confere: sintaxe dos scripts, frontmatter do SKILL.md e formato do status.tsv.
set -u
cd "$(dirname "$0")/.." || exit 1
erros=0
falha() { printf 'ERRO: %s\n' "$1"; erros=$((erros + 1)); }

# 1. Scripts
for s in scripts/*.sh; do
  bash -n "$s" || falha "sintaxe inválida em $s"
done
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -S warning scripts/*.sh || falha "shellcheck apontou problemas"
else
  echo "aviso: shellcheck não instalado; só a sintaxe foi conferida"
fi

# 2. Frontmatter do SKILL.md
fm=$(awk 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit} NR>1 {print}' SKILL.md)
[ -n "$fm" ] || falha "SKILL.md sem frontmatter"
nome=$(printf '%s\n' "$fm" | sed -n 's/^name: *//p')
desc=$(printf '%s\n' "$fm" | sed -n 's/^description: *//p')
printf '%s' "$nome" | grep -Eq '^[a-z0-9-]+$' || falha "name ausente ou fora do padrão (letras minúsculas, números e hífen)"
[ -n "$desc" ] || falha "description ausente"
case $desc in "Use when"*) ;; *) falha "description deve começar com 'Use when'" ;; esac
[ "${#fm}" -le 1024 ] || falha "frontmatter com ${#fm} caracteres (máximo 1024)"

# 3. Índice de situação
tsv=references/status.tsv
[ -s "$tsv" ] || falha "$tsv vazio ou ausente"
[ "$(head -1 "$tsv")" = "$(printf 'categoria\tnome\tlinha\turl\tsituacao\tultimo_push\testrelas\tobservacao')" ] \
  || falha "cabeçalho de $tsv diferente do esperado"
ruins=$(awk -F'\t' 'NF != 8 {print NR}' "$tsv" | head -5 | tr '\n' ' ')
[ -z "$ruins" ] || falha "$tsv com linhas sem 8 colunas: $ruins"
invalidas=$(tail -n +2 "$tsv" | cut -f5 | sed 's/^$/(vazio)/' | grep -Evx 'ativo|parado|arquivado|sumiu|site-no-ar|site-fora|erro' | sort -u | tr '\n' ' ')
[ -z "$invalidas" ] || falha "situações desconhecidas em $tsv: $invalidas"
itens=$(($(wc -l < "$tsv") - 1))
[ "$itens" -ge 100 ] || falha "$tsv com só $itens itens (esperado pelo menos 100)"
head -1 references/catalog.md | grep -q 'sbilly/awesome-security' || falha "catalog.md sem o cabeçalho de origem"

if [ "$erros" -gt 0 ]; then
  printf '%s erro(s)\n' "$erros"; exit 1
fi
printf 'ok: scripts, SKILL.md e %s itens no índice\n' "$itens"
