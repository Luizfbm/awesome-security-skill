# awesome-security-skill

Skill de agente (Claude Code, Codex e outros que leem `SKILL.md`) para escolher ferramentas de segurança open source a partir do catálogo [sbilly/awesome-security](https://github.com/sbilly/awesome-security), conferindo antes se cada projeto ainda está vivo.

O catálogo original não remove itens mortos: em dez/2026, só 104 dos 312 links estavam ativos. A skill traz um índice com a situação de cada link e um script que confere os finalistas na hora.

## Instalação

```bash
git clone https://github.com/Luizfbm/awesome-security-skill.git ~/.claude/skills/awesome-security
git clone https://github.com/Luizfbm/awesome-security-skill.git ~/.agents/skills/awesome-security   # Codex
```

Para atualizar: `git -C ~/.claude/skills/awesome-security pull --ff-only`.

## Licença

Código e texto da skill: MIT (ver `LICENSE`). O catálogo copiado em `references/catalog.md` é de sbilly/awesome-security, também MIT (ver `references/LICENSE-awesome-security`).
