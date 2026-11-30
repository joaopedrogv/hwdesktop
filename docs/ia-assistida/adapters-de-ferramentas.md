# Adapters de ferramentas de IA

## Objetivo

O HWDESKTOP pode ser usado por diferentes ferramentas de IA sem tornar nenhuma delas
dona das regras do projeto. `AGENTS.md` e `.ai/` continuam sendo as fontes
canônicas; os arquivos específicos de cada ferramenta apenas traduzem caminhos,
formatos e pontos de entrada.

Detalhes de instalação, configuração local, limitações e exemplos ficam em um guia
separado por ferramenta:

- [OpenCode](ferramentas/opencode.md)
- [Codex](ferramentas/codex.md)
- [Antigravity](ferramentas/antigravity.md)
- [Kilo Code](ferramentas/kilo-code.md)

## Escopo das fontes

A raiz contém .ai/ para processo e orientações gerais; Modern/.ai/ conserva os
padrões do módulo. Os adapters são instalados na raiz do HWDESKTOP e encaminham
cada Skill ou Command para sua origem. Nenhuma integração aplica a arquitetura de
Modern ao legado automaticamente.

## Mapeamento atual

| Ferramenta | Entrada do projeto | Skills | Command de feature | Agents |
|---|---|---|---|---|
| OpenCode | `AGENTS.md` | wrappers em `.agents/skills/` | `.opencode/commands/` gerado | `.opencode/agents/` gerado |
| Codex | `AGENTS.md` | wrappers gerados em `.agents/skills/` | Skill de despacho ou linguagem natural | agente principal como Orchestrator e sete Specialists em `.codex/agents/` |
| Claude Code | `AGENTS.md` quando habilitado | `.claude/skills/` | Skill de despacho ou linguagem natural | `.claude/agents/` gerado |
| Antigravity | `AGENTS.md` e Rule de roteamento | `.agents/skills/` | Skill de despacho ou linguagem natural | `.agents/agents/` gerado para sessões com Custom Agents |
| Kilo Code | `AGENTS.md` | wrappers gerados em `.agents/skills/` | `.kilo/commands/` gerado | sete adapters gerados em `.kilo/agents/` |

Esse quadro indica integração, não autoridade. Um adapter deve sempre encaminhar ao
artefato canônico correspondente e nunca manter uma cópia independente de regras,
conhecimento ou procedimentos.

Os cinco papéis canônicos são compartilhados. Kilo e OpenCode usam o perfil
`coordinator` como agente principal. Codex, Claude Code e Antigravity usam o
agente principal como orquestrador e geram sete especialistas.

O script `_automation/ai/Sync-AIProfiles.ps1` instala os adapters locais a partir
de `_automation/ai/tool-setup/`. Shared gerencia as pontes em `.agents/`.
O Antigravity gera seus agentes na mesma raiz, com ownership separado.

O orquestrador despacha cada tentativa pelo mecanismo escolhido para a atribuição.
As [preferências locais](../../_automation/ai/README.md#preferências-por-papel)
podem encaminhar a revisão independente ao Codex e a implementação ao Claude Code.
A aceitação do resultado continua no mesmo Workflow.

Para aplicar ou conferir o setup de Claude Code, use `-Tool Claude` no script de
setup. Os wrappers encaminham para `AGENTS.md` e as fontes canônicas. Se a sessão
usar `CLAUDE.md`, configure a leitura conjunta de `AGENTS.md` na ferramenta ou
importe o arquivo nele. O setup preserva as instruções locais.
[Instruções de projeto no Claude Code](https://code.claude.com/docs/en/memory).

## Uso portátil

Uma operação pode ser solicitada em linguagem natural em qualquer ferramenta:

```text
Execute a Command implement-erp-feature para esta demanda:
...
```

Uma Skill também pode ser chamada diretamente:

```text
Use delphi-usecase-testing para criar os testes deste Use Case.
```

A Command é útil como ponto de entrada estável para uma operação maior. Ela não é
obrigatória para acessar uma Skill e não concede autorizações adicionais.

O próprio setup pode ser gerenciado por linguagem natural:

```text
Configure o setup do Kilo.
Mude para o Codex.
Adicione o Codex.
Remova o setup do Kilo.
```

Essas solicitações usam a Command canônica `manage-ai-tool-setup` e nunca substituem
o script por cópias ou exclusões ad hoc.

## Modelos e perfis de execução

Os papéis e requisitos mínimos são definidos de forma portátil em `.ai/agents/`.
Cada ferramenta pode associá-los aos modelos disponíveis em sua própria
configuração. Os mapeamentos atuais são hipóteses de calibração e devem ser
reavaliados com tarefas representativas antes de se tornarem definitivos.

## Segurança e manutenção

- Templates, manifestos e mapeamentos aprovados são versionados no pacote de setup;
  destinos gerados, overrides locais, credenciais, tokens e configurações pessoais
  não são versionados.
- `.kilo/`, `.opencode/`, `.codex/`, `.claude/` e `.agents/` são ignorados pelo Git.
- Confirmações técnicas da ferramenta não substituem autorização do desenvolvedor
  para build, testes ou outras operações protegidas.
- Procedimentos mudam primeiro em `.ai/`; adapters só são atualizados quando o
  formato ou o encaminhamento da ferramenta mudar.
- Um adapter deve conter o mínimo necessário para descoberta e roteamento.

## Fontes canônicas relacionadas

- [`AGENTS.md`](../../AGENTS.md)
- [Metadata canônico](../../.ai/metadata.md)
- [Command de implementação de feature](../../.ai/commands/implement-erp-feature.md)
- [Command de gerenciamento de setup](../../.ai/commands/manage-ai-tool-setup.md)
- [Agents](../../.ai/agents/README.md)
- [Perfis de execução](../../.ai/agents/execution-profiles.md)
- [Automação dos setups](../../_automation/ai/tool-setup/README.md)
