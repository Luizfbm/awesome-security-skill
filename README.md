# awesome-security-skill

Skill de agente (Claude Code, Codex e outros que leem `SKILL.md`) para escolher ferramentas de segurança open source a partir do catálogo [sbilly/awesome-security](https://github.com/sbilly/awesome-security), conferindo antes se cada projeto ainda está vivo.

O catálogo original não remove itens mortos: em dez/2026, só 104 dos 312 links estavam ativos. A skill traz um índice com a situação de cada link e um script que confere os finalistas na hora.

## Instalação

```bash
git clone https://github.com/Luizfbm/awesome-security-skill.git ~/.claude/skills/awesome-security
git clone https://github.com/Luizfbm/awesome-security-skill.git ~/.agents/skills/awesome-security   # Codex
```

Instale só por clone e não edite os arquivos instalados: mudanças entram por PR neste repositório.

## Atualização

- **No GitHub:** o workflow `refresh` roda toda segunda às 09:00 UTC (e sob demanda em Actions → refresh → Run workflow). Ele refaz `references/catalog.md` e `references/status.tsv`, valida e entrega por um PR que é mergeado na hora. O corpo do PR lista o que mudou de situação.
- **Na máquina:** basta um `git pull --ff-only` em cada pasta instalada. No Windows, uma tarefa agendada faz isso todo dia:

  ```powershell
  $cmd = 'git -C "$env:USERPROFILE\.claude\skills\awesome-security" pull --ff-only -q; git -C "$env:USERPROFILE\.agents\skills\awesome-security" pull --ff-only -q'
  $acao = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -WindowStyle Hidden -Command $cmd"
  Register-ScheduledTask -TaskName 'awesome-security-skill pull' -Action $acao -Trigger (New-ScheduledTaskTrigger -Daily -At 10am) -Settings (New-ScheduledTaskSettingsSet -StartWhenAvailable)
  ```

  No Linux/macOS, uma linha no `crontab -e`: `0 10 * * * git -C ~/.claude/skills/awesome-security pull --ff-only -q`.

## Desenvolvimento

- Toda mudança entra por issue → branch → PR com `Closes #n`.
- `bash scripts/validate.sh` confere scripts, frontmatter e índice; o workflow `validate` roda o mesmo em todo PR.
- `bash scripts/refresh.sh` refaz catálogo e índice localmente (uns 2 minutos); `bash scripts/diff-status.sh antigo.tsv novo.tsv` resume o que mudou.

## Licença

Código e texto da skill: MIT (ver `LICENSE`). O catálogo copiado em `references/catalog.md` é de sbilly/awesome-security, também MIT (ver `references/LICENSE-awesome-security`).
