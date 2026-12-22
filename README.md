# orquestrador-agentes

Skill do Claude Code que divide um trabalho entre três agentes:

1. **Planner** (Opus, effort high): investiga, esclarece as dúvidas com você e escreve o SDD.
2. **Workers** (Sonnet, effort medium): desenvolvem as tarefas do SDD, em paralelo quando são independentes.
3. **Reviewer** (Opus, effort high): confere o resultado contra o SDD e devolve o que precisa de correção.

O desenvolvimento só começa depois que você responde às dúvidas e aprova o SDD, salvo em `docs/sdd/` do projeto.

## Instalar ou atualizar

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Copia a skill e os agentes para `~/.claude` e põe o bloco de [claude-md.md](claude-md.md) no `CLAUDE.md` global, que torna o orquestrador o fluxo padrão. A versão anterior do `CLAUDE.md` fica em `CLAUDE.md.bak`. Edite sempre aqui no repositório e rode o instalador de novo.

## Usar

Digite `/orquestrador-agentes <tarefa>` ou apenas peça o trabalho. Para pular o fluxo, diga "sem orquestrador".

## Arquivos

- [skills/orquestrador-agentes/SKILL.md](skills/orquestrador-agentes/SKILL.md): o fluxo, seguido pela sessão principal.
- [agents/](agents): instruções, modelo e effort de cada agente.

## Desinstalar

Apague `~/.claude/skills/orquestrador-agentes`, `~/.claude/agents/orquestrador-*.md` e o trecho entre os marcadores `orquestrador-agentes` no `CLAUDE.md` global.
