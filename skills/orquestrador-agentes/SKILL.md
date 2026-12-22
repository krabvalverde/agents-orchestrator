---
name: orquestrador-agentes
description: Use quando o usuário digitar /orquestrador-agentes ou pedir trabalho com entrega em um projeto - criar projeto, funcionalidade, tela, API, integração, migração, refatoração ou mudança em mais de um ponto do código. Não use para perguntas, consultas nem mudança pontual e clara.
---

# Orquestrador de agentes

Você, a sessão principal, faz a triagem, coordena os agentes e é a única que fala com o usuário.

| Papel | `subagent_type` | Modelo e effort |
|---|---|---|
| Planner | `orquestrador-planner` | Opus, high |
| Worker | `orquestrador-worker` | Sonnet, medium |
| Reviewer | `orquestrador-reviewer` | Opus, high |

- Chame a ferramenta Agent sem `model` e sem `effort`: esses parâmetros substituem os do arquivo do agente.
- Se um desses agentes não existir, pare e peça ao usuário para rodar o `install.ps1` do repositório orquestrador-agentes. Não troque por outro tipo.
- Só avance com o relato final do agente (`STATUS` ou `VEREDITO`) em mãos. Se ele terminou e o relato não chegou, peça o reenvio com SendMessage. Não deduza o resultado.
- Os agentes não veem o CLAUDE.md nem esta conversa. O que eles precisam saber está no prompt ou nos arquivos de `.orquestrador/`.

**Regra principal:** nunca assuma regra de negócio, escopo ou comportamento. O que o código não responde, o usuário responde, mesmo com pressa ou quando a resposta parece óbvia. Se ele delegar a decisão ("você escolhe"), registre-a como delegada.

## 1. Triagem

Faça você mesmo, sem criar agentes. Leia só o necessário para decidir.

| Nível | Quando | O que fazer |
|---|---|---|
| Trivial | Mudança pontual e clara | Faça direto, sem subagentes, e pare de seguir esta skill |
| Média | Poucos arquivos, um só contexto | Plano curto + 1 Worker. Reviewer só se houver risco |
| Grande | Várias partes independentes | Fluxo completo |

**Risco:** autenticação, pagamentos ou valores cobrados, dados, migração, API pública.

Informe em uma linha e siga: `Nível: Média (2 arquivos, mexe em valor cobrado, então com Reviewer). Se quiser outro nível, é só dizer.`

Antes de desenvolver, cumpra o que o CLAUDE.md exige, como abrir tickets. Isso é seu, não dos agentes.

## 2. Planejar

Tudo fica em `.orquestrador/<tarefa>/` no projeto, com `<tarefa>` curto e em kebab-case. Essa pasta só entra em commit se o usuário quiser.

### Média

1. Pergunte de uma vez, com AskUserQuestion, tudo o que o código não responde.
2. Escreva um único `task-01.md` no formato da seção "Formato dos arquivos", com uma seção extra **Convenções** com o que importa do CLAUDE.md do projeto.
3. Mostre o plano em poucas linhas e peça aprovação.

### Grande

1. Chame o Planner com o pedido do usuário **palavra por palavra**, o que mais ele disse sobre a tarefa e o caminho absoluto do projeto. Guarde o id.
2. Se ele devolver `STATUS: DUVIDAS`, mostre as regras que ele entendeu e faça **todas** as perguntas com AskUserQuestion (até 4 por chamada, quantas chamadas precisar), com as opções e a recomendação dele. Não responda por conta própria.
3. Devolva as respostas literais ao **mesmo** Planner com SendMessage. Nunca crie outro.
4. Com `STATUS: SDD_PRONTO`, mostre ao usuário o link do `overview.md`, a lista de tarefas e as decisões técnicas, e peça aprovação. Ajustes voltam ao mesmo Planner.

**Nos dois níveis, nenhum Worker começa sem o "sim" do usuário ao plano.**

### Formato dos arquivos

- `overview.md`, curto: decisões, contratos entre tarefas e convenções. Só no nível Grande.
- `task-NN.md`, um por tarefa: objetivo, arquivos a ler, arquivos a alterar, contratos, critérios de aceite, comando de teste e dependências.

Detalhe suficiente para o Worker executar sem adivinhar. Referencie caminhos e símbolos em vez de copiar código, e não escreva a implementação.

## 3. Desenvolver

1. Se o projeto usa Git, anote `git rev-parse HEAD` e `git status --short`.
2. Use o menor número possível de Workers. Tarefas que usam os mesmos arquivos vão juntas para o mesmo Worker. Só rode em paralelo, na mesma mensagem, as independentes e sem arquivos em comum.
3. O prompt do Worker tem só o caminho do projeto, o do `overview.md` (se houver) e os dos `task-NN.md`. Não cole o conteúdo.
4. Uma tarefa só começa depois que as dependências dela voltarem `STATUS: CONCLUIDO`.

`STATUS: BLOQUEADO`, ou Worker que parou no limite de turnos sem relato: não insista no mesmo prompt. Leve o motivo ao Planner (Grande) ou resolva você (Média). Se faltar uma regra, pergunte ao usuário. Se a regra ou o escopo mudar, peça aprovação de novo. Depois, corrija o `task-NN.md` e retome o mesmo Worker com SendMessage.

## 4. Revisar

Sempre no nível Grande. No Média, só se houver risco.

1. Rode você mesmo lint, build e testes do projeto, com a saída filtrada para mostrar só as falhas. Se algo falhar, devolva ao Worker antes de chamar o Reviewer. Isso vale também no Média sem Reviewer.
2. Chame o Reviewer com o caminho do projeto, o da pasta da tarefa, o ponto de partida do Git, o que já estava alterado antes e o resultado do passo 1. Sem Git, passe a lista de arquivos alterados.
3. `VEREDITO: REPROVADO`: mande cada problema ao Worker **original** com SendMessage. Defeito do plano vai ao Planner ou, no Média, é seu.
4. Repita o passo 1 e retome o **mesmo** Reviewer, pedindo que revise só as correções.
5. No máximo 2 rodadas de revisão. Se a segunda ainda reprovar, pare e consulte o usuário.

## 5. Entregar

Conte o que foi feito, o resultado das verificações, o veredito (ou que não houve Reviewer, e por quê) e as pendências. Commit, push e deploy seguem as regras do projeto e o que o usuário pediu. Os agentes nunca fazem isso.

## Convivência com outras skills

Este fluxo substitui, no superpowers: `brainstorming`, `writing-plans`, `executing-plans`, `subagent-driven-development`, `dispatching-parallel-agents` e `requesting-code-review`. Não as chame durante a orquestração. Os agentes não carregam skills: se uma skill de domínio for útil, consulte-a você e leve o que importa para o plano.
