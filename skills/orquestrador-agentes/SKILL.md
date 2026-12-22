---
name: orquestrador-agentes
description: Use quando o usuário digitar /orquestrador-agentes ou pedir qualquer trabalho com entrega em um projeto - criar projeto, funcionalidade, tela, API, integração, refatoração ou mudança que toca várias partes do código. Não use para perguntas, consultas nem ajuste pontual e óbvio (um texto, uma cor, uma linha).
---

# Orquestrador de agentes

Você, a sessão principal, coordena três agentes. Você não planeja, não escreve o código e não revisa: passa o trabalho adiante e é a única que fala com o usuário.

| Papel | `subagent_type` | Modelo e effort |
|---|---|---|
| Planner | `orquestrador-planner` | Opus, high |
| Worker | `orquestrador-worker` | Sonnet, medium |
| Reviewer | `orquestrador-reviewer` | Opus, high |

Modelo e effort estão fixados nos arquivos dos agentes. Chame a ferramenta Agent sem `model` e sem `effort`, porque esses parâmetros substituem os do arquivo.

Se um desses agentes não existir, pare e peça ao usuário para rodar o `install.ps1` do repositório orquestrador-agentes. Não troque por outro tipo de agente.

Os agentes podem rodar em segundo plano. Só avance de etapa com o relato final (`STATUS` ou `VEREDITO`) em mãos. Se o agente terminou e o relato não chegou, peça o reenvio com SendMessage. Não deduza o resultado.

**Se você é um subagente, ignore esta skill** e faça só a tarefa que recebeu.

## Regra principal

Nada é assumido. Dúvida sobre regra, escopo ou comportamento vai para o usuário, e só a resposta dele a resolve. Você não responde ao Planner por conta própria, nem quando a resposta parece óbvia. Pressa, tarefa simples ou "faça do seu jeito" não dispensam a etapa 1. Se o usuário delegar uma decisão ("você escolhe"), a escolha entra no SDD marcada como delegada.

## 0. Preparar

- Cumpra o que o CLAUDE.md exige antes de começar, como abrir tickets. Isso é seu, não dos agentes.
- Confirme a pasta do projeto. Se não estiver clara, pergunte.

## 1. Esclarecer (Planner)

1. Chame o Planner com o pedido do usuário **palavra por palavra**, o que mais ele disse sobre a tarefa na conversa e o caminho absoluto do projeto. Guarde o id do agente.
2. Ele devolve `STATUS: DUVIDAS`, com as regras que entendeu e as perguntas. Isso acontece sempre na primeira rodada, mesmo que só haja regras a confirmar.
3. Mostre as regras entendidas ao usuário e faça **todas** as perguntas com AskUserQuestion (até 4 por chamada, quantas chamadas forem necessárias). Mantenha o sentido, as opções e a recomendação do Planner.
4. Devolva as respostas literais ao **mesmo** Planner com SendMessage, para ele manter o contexto.
5. Repita até ele devolver `STATUS: SDD_PRONTO`.

## 2. Aprovar o SDD

Mostre ao usuário o link do SDD, um resumo curto, a lista de tarefas e as decisões técnicas que o Planner tomou. Pergunte se aprova.

- **Pediu ajuste:** mande ao mesmo Planner e volte a pedir aprovação.
- **Aprovou:** siga. Sem um "sim" do usuário a este SDD, nenhum Worker começa.

## 3. Desenvolver (Workers)

1. Se o projeto usa Git, anote `git rev-parse HEAD` e `git status --short`. O Reviewer precisa desse ponto de partida.
2. Siga as ondas do SDD. Em cada onda, chame um Worker por tarefa, todos na mesma mensagem. Tarefas que alteram um mesmo arquivo nunca ficam na mesma onda.
3. Passe a cada Worker o caminho do projeto, o caminho do SDD e o ID da tarefa. O SDD já tem os detalhes, então não os reescreva.
4. Só comece a próxima onda quando todas as tarefas da atual voltarem `STATUS: CONCLUIDO`.

Se um Worker devolver `STATUS: BLOQUEADO`, mande o motivo ao Planner. Ele corrige o SDD ou devolve perguntas para o usuário (etapa 1). Mudança de regra ou de escopo passa de novo pela etapa 2. Depois retome o mesmo Worker com SendMessage.

## 4. Revisar (Reviewer)

1. Chame o Reviewer com o caminho do projeto, o caminho do SDD, o ponto de partida do Git e os arquivos e desvios que os Workers relataram.
2. `VEREDITO: APROVADO`: vá para a etapa 5.
3. `VEREDITO: REPROVADO`: mande cada problema ao Worker da tarefa correspondente com SendMessage. Quando terminarem, peça nova revisão ao mesmo Reviewer.
4. Depois de 2 rodadas de correção ainda reprovadas, pare e leve os problemas restantes ao usuário para ele decidir.

## 5. Entregar

Conte ao usuário o que foi feito, o resultado das verificações, o veredito e qualquer desvio do SDD. Commit, push e deploy seguem as regras do projeto e o que o usuário pediu. Os agentes nunca fazem isso.

## Convivência com outras skills

Este fluxo substitui, no superpowers: `brainstorming`, `writing-plans`, `executing-plans`, `subagent-driven-development`, `dispatching-parallel-agents` e `requesting-code-review`. Não as chame durante a orquestração. Skills de apoio, como `test-driven-development`, `systematic-debugging` e as de domínio, continuam valendo dentro das tarefas.
