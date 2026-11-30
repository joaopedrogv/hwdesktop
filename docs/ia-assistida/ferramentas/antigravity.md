# Antigravity

## Integração com o Modern

O Antigravity usa a Rule sempre ativa
`.agents/rules/00-canonical-routing.md` para encaminhar o agente a `AGENTS.md` e
`.ai/`. As Skills em `.agents/skills/` são descobertas nativamente.

## Workflow

Depois de informar a demanda na conversa, iniciar a feature com:

```text
/implement-erp-feature
```

O arquivo `.agents/workflows/implement-erp-feature.md` encaminha para a Command
canônica e preserva seus gates de aprovação.

## Agents

Prepare o setup pelo script comum:

```powershell
./_automation/ai/Sync-AIProfiles.ps1 -Tool Antigravity -Action Plan
./_automation/ai/Sync-AIProfiles.ps1 -Tool Antigravity -Action Apply
```

O setup gera especialistas em `.agents/agents/`. No aplicativo e na CLI com
Custom Agents, confira os perfis em `/agents` e use o agente principal para
orquestrar. A seleção do modelo pertence à sessão. Em uma versão da IDE sem
delegação a especialistas nomeados, siga o protocolo de delegação via Orca ou
o modo manual supervisionado.
[Custom subagents do Antigravity](https://antigravity.google/docs/subagents?tab=cli).

## Referências

- [Rules](https://antigravity.google/docs/ide/rules/)
- [Skills](https://antigravity.google/docs/skills/)
- [Workflows](https://antigravity.google/docs/ide/workflows/)
