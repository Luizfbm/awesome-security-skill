---
name: awesome-security
description: Use when choosing, comparing, recommending or looking up open-source security tools or resources (honeypot, WAF, IDS/IPS, SIEM, scanner, pentest, forense/forensics, memória/memory forensics, threat intelligence, VPN, firewall, antivírus/anti-malware, autenticação, Docker de pentest, ebooks de segurança), or when an awesome-security / awesome list de segurança is mentioned.
---

# awesome-security

Cópia local do catálogo [sbilly/awesome-security](https://github.com/sbilly/awesome-security) (MIT) com a situação de cada link já conferida.

**Princípio:** a lista dá candidatos, não recomendações. Na conferência de dez/2026, só 104 dos 312 itens estavam ativos. Kippo (substituído pelo Cowrie), Rekall (arquivado) e Volatility 2 (substituído pelo volatility3) continuam no catálogo.

## Arquivos (na pasta desta skill)

| Arquivo | Para quê |
|---|---|
| `references/status.tsv` | Comece aqui. Uma linha por item: `categoria`, `nome`, `linha`, `url`, `situacao`, `ultimo_push`, `estrelas`, `observacao` |
| `references/catalog.md` | Texto original, com a descrição de cada item. A primeira linha traz o commit e a data da cópia |
| `scripts/check-repos.sh` | Confere a situação agora: `bash <pasta da skill>/scripts/check-repos.sh URL [URL...]` |
| `scripts/refresh.sh` | Baixa a lista de novo e refaz os dois arquivos (cerca de 2 min) |

## Como responder

1. **Candidatos:** use `grep -i` com o tema em `status.tsv` (categoria ou nome). Leia a descrição em `catalog.md` pela coluna `linha`. Se a categoria apontar uma awesome list própria do tema (ex.: awesome-honeypots), ela é a fonte melhor.
2. **Lacunas:** conte só os candidatos `ativo` que fazem exatamente o que foi pedido (uma ferramenta de captura não conta como ferramenta de análise). Se forem menos do que o usuário pediu, ou se faltar a ferramenta atual de referência que você conhece, complete com o seu conhecimento e marque o item como "fora da lista".
3. **Conferir agora:** rode `check-repos.sh` com a URL de cada ferramenta que vai entrar na resposta, inclusive as que estão fora da lista. O `status.tsv` envelhece.
4. **Resposta:** para cada ferramenta, dê o nome, o link conferido, o que ela faz, a situação com o último push (ex.: "ativo, push 2026-12") e a origem ("na lista" ou "fora da lista"). Item `parado`, `arquivado` ou `sumiu` só aparece como aviso: "evite X (arquivado desde 2020); use Y".

## Situação

| Valor | Significado | O que fazer |
|---|---|---|
| `ativo` | Push nos últimos 2 anos e não arquivado | Pode recomendar |
| `parado` | Mais de 2 anos sem push | Procure o sucessor; recomende só com a ressalva |
| `arquivado` | Repositório arquivado | Não recomende; procure fork ou sucessor (ex.: nbs-system/naxsi → wargio/naxsi) |
| `sumiu` | Repositório removido | Não recomende |
| `site-no-ar` | Site responde, mas pode ser um domínio estacionado | Ache o repositório do projeto e confira nele |
| `site-fora` | Link morto | Não use o link |

## Erros comuns

- Recomendar só porque está na lista: a lista mistura ferramentas mortas com vivas, sem distinção.
- Copiar o link do catálogo quando o projeto mudou de endereço (o T-Pot aponta para um post de 2017; o atual é github.com/telekom-security/tpotce). A coluna `observacao` avisa quando o GitHub redireciona.
- Confiar na coluna `situacao` sem rodar `check-repos.sh`.
- Indicar ferramenta ofensiva (scanner, exploit, red team) sem contexto autorizado: pentest contratado, CTF, laboratório ou rede própria.
