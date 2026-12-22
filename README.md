# orquestrador-agentes

Skill do Claude Code que faz uma triagem do trabalho e usa só os agentes necessários.

| Nível | Quando | Fluxo |
|---|---|---|
| Trivial | Mudança pontual e clara | Direto, sem subagentes |
| Média | Poucos arquivos, um só contexto | Plano curto + 1 Worker. Reviewer só se houver risco |
| Grande | Várias partes independentes | Planner, Workers e Reviewer |

- **Planner** (Opus, effort high): esclarece as dúvidas com você e escreve o SDD.
- **Worker** (Sonnet, effort medium): desenvolve as tarefas do plano.
- **Reviewer** (Opus, effort high): confere o diff contra os critérios de aceite.

O desenvolvimento só começa depois que você responde às dúvidas e aprova o plano, salvo em `.orquestrador/<tarefa>/` no projeto.

## Instalar ou atualizar

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Copia a skill e os agentes para `~/.claude` e põe o bloco de [claude-md.md](claude-md.md) no `CLAUDE.md` global. A versão anterior do `CLAUDE.md` fica em `CLAUDE.md.bak`. Edite sempre aqui no repositório, rode o instalador de novo e abra uma sessão nova: a sessão em andamento pode continuar um tempo com a versão antiga dos agentes.

## Usar

Digite `/orquestrador-agentes <tarefa>` ou apenas peça o trabalho. A triagem informa o nível em uma linha, e você pode mudar.

## Arquivos

- [skills/orquestrador-agentes/SKILL.md](skills/orquestrador-agentes/SKILL.md): o fluxo, seguido pela sessão principal.
- [agents/](agents): instruções, modelo, effort e ferramentas de cada agente.

## Desinstalar

Apague `~/.claude/skills/orquestrador-agentes`, `~/.claude/agents/orquestrador-*.md` e o trecho entre os marcadores `orquestrador-agentes` no `CLAUDE.md` global.
