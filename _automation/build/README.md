# Comandos independentes de compilação e implantação

Requerem PowerShell 7.5+. Abra `..\menu.bat` e escolha **Build / Deploy** ou execute cada PS1 diretamente. Não carregue estes arquivos por dot-sourcing: eles são pontos de entrada e encerram com código `0` (conclusão/cancelamento/simulação) ou `1` (falha).

| Comando | Comportamento |
| --- | --- |
| `build-all.ps1` | Compila o catálogo completo; faz limpeza geral antes, como o BAT atual. |
| `build-select.ps1` | Compila os pacotes escolhidos, sem limpeza geral; usa a ordem do catálogo. |
| `build-reestrutura.ps1` | Usa `reestrutura-params.txt`; mantém a limpeza geral atual antes de compilar. |
| `clean.ps1` | Remove DCUs do primeiro nível de `dcu` e os DCPs/BPLs do catálogo geral. |
| `deploy-all.ps1` | Copia as BPLs disponíveis do catálogo para o destino indicado ou configurado. |
| `build-and-deploy.ps1` | Executa compilação completa e publica somente após seu sucesso. |
| `build-next.ps1` | Compila a DLL do Next em Delphi Rio/Win32. |
| `deploy-next.ps1` | Copia apenas a DLL do Next para o destino indicado ou configurado. |
| `build-nfe-dx.ps1` | Compila `hw.nfe.dx.dll` em Delphi Rio/Win32 com a revisão do ACBr selecionada. |
| `deploy-nfe-dx.ps1` | Publica a DLL fiscal no destino configurado. |
| `build-mirror.ps1` | Compila `MirrorPacote` em Delphi Rio/Win32 para conferir o Modern. |
| `build-unit.ps1` | Compila um `.pas` com Delphi 2006 ou Rio a partir da linha de comando ou de uma task. |

## Parâmetros opcionais para testes por linha de comando

Exemplos a partir da raiz do repositório:

```powershell
.\_automation\build\build-all.ps1 -WhatIf
.\_automation\build\build-select.ps1 -List
.\_automation\build\build-select.ps1 -Packages pkModern,pkAtivos -WhatIf
.\_automation\build\build-reestrutura.ps1 -WhatIf
.\_automation\build\clean.ps1 -WhatIf
.\_automation\build\deploy-all.ps1 -WhatIf
.\_automation\build\build-and-deploy.ps1 -WhatIf
```

`-WhatIf` continua disponível somente como parâmetro opcional do PowerShell; não há modo de visualização no menu nem pergunta para escolher modos. O parâmetro não compila, não remove arquivos, não executa a configuração BAT e não acessa/cria o destino de publicação. A seleção simulada exige `-Packages` para não abrir a janela gráfica.

## Execução real

```powershell
.\_automation\build\build-all.ps1 -NoClean
.\_automation\build\build-select.ps1
.\_automation\build\build-select.ps1 -Packages pkModern,pkAtivos
.\_automation\build\build-reestrutura.ps1 -NoClean
.\_automation\build\deploy-all.ps1 -Destination '\\servidor\distribuicao\versao\software'
```

- `-ProjectRoot` é opcional e identifica explicitamente outro checkout. Sem ele, a raiz é calculada pela localização do módulo; o diretório atual do terminal não determina o projeto.
- `-NoClean` preserva as saídas antes de `build-all`, `build-reestrutura` e `build-and-deploy`.
- `-NonInteractive` nos comandos de compilação fecha a entrada do núcleo BAT, evitando suas pausas/perguntas de erro. Em `build-select`, exige `-Packages`; em `build-and-deploy`, permite uma chamada automatizada sem a confirmação S/N. No uso normal, a confirmação do fluxo combinado e as interações do núcleo são preservadas.
- Para uso via `pwsh -File`, passe vários nomes como um único argumento separado por vírgulas, por exemplo `-Packages 'pkModern,pkAtivos'`.
- `-Confirm` permite solicitar a confirmação padrão do PowerShell nas operações; na combinação, compilação e publicação são etapas distintas.

## Compilar e publicar Next

Execute o comando abaixo na raiz do clone para compilar `hw.next.dll` em Delphi Rio/Win32. O padrão pela linha de comando é Debug.

| Configuração | DLL | DCUs |
| --- | --- | --- |
| Debug | `bpl/hw.next.dll` | `Next/Projects/output/dcu-rio/` |
| Release | `bpl/hw.next.dll` | `Next/Projects/output/dcu-rio-release/` |

Cada compilação atualiza a DLL do clone com a configuração escolhida.

```powershell
.\_automation\build\build-next.ps1
.\_automation\build\build-next.ps1 -Configuration Release
```

Use `-DelphiBin` para indicar outra instalação do Delphi Rio e `SPRING4D_ROOT` para indicar outra pasta do Spring4D já compilado para Rio/Win32. O build usa a biblioteca padrão do Rio para evitar o limite de tamanho do comando do compilador. A compilação deixa o ERP disponível para validação manual com a DLL gerada.

O projeto `Next/Projects/hw.next.dproj` declara as dependências do ACBr NFe: a biblioteca compilada em `D:\Hw\pac\acbrnfe_dx\Lib\Delphi\LibD26\Win32\Debug` entra no caminho de unidades e a pasta de recursos `D:\Hw\pac\acbrnfe_dx\Fontes\ACBrDFe\ACBrNFe` entra no caminho de recursos. Em uma estação sem essas pastas, a compilação ou o carregamento da DLL falha; instale o ACBr nesses caminhos ou ajuste o `.dproj`.

Em **Build / Deploy → Next DLL**, use **Compilar Debug**, **Compilar Release** ou **Publicar**. A publicação usa a DLL de `bpl/hw.next.dll`. A publicação usa o mesmo destino configurado para **Publicar BPLs** e copia apenas `hw.next.dll`. Pela linha de comando, `deploy-next.ps1` também aceita `-Destination` e `-WhatIf`.

## Compilar hw.nfe.dx.dll

Copie `config/build.exemplo.psd1` para `config/build.local.psd1`. Ajuste
`ACBrRoot` e `ACBrDcuPath` de cada perfil à instalação local. Um caminho
relativo em `ACBrDcuPath` é resolvido a partir da raiz do ACBr. Os demais
caminhos relativos usam a pasta do arquivo de configuração.

Em **Build / Deploy → ACBr DFe DLL**, **Compilar Debug** e **Compilar Release**
usam `DefaultProfile`. Pela linha de comando, informe o perfil para cada build.

```powershell
.\_automation\build\build-nfe-dx.ps1 -Profile anterior
.\_automation\build\build-nfe-dx.ps1 -Profile nt009
```

O padrão é Release/Win32. Use `-Configuration Debug` para Debug,
`-DelphiBin` para outra instalação do Rio ou `-ConfigPath` para outro
arquivo de configuração. Por padrão, a DLL é gerada diretamente em
`bpl/hw.nfe.dx.dll` para testar no ERP do clone. Cada compilação atualiza
essa DLL com o perfil e a configuração escolhidos. Os DCUs ficam em
`HWNFeDX/output/<perfil>/<configuração>/dcu/`.
Para mudar o diretório da DLL, configure `OutputDirectory` em
`build.local.psd1`. Esse caminho, quando relativo, usa a raiz do clone.

**Publicar** copia apenas `hw.nfe.dx.dll` da saída configurada para o mesmo
destino de publicação usado pelo Next e pelas BPLs.
`deploy-nfe-dx.ps1` também aceita `-Destination`, `-ConfigPath` e `-WhatIf`.

## Compilar MirrorPacote

**Build / Deploy → Compilar MirrorPacote** compila `Modern/package/MirrorPacote.dproj`
em Rio/Win32, por padrão em Debug. O script usa `DefaultProfile`, os DCUs do
ACBr e `AdditionalUnitPaths` de `build.local.psd1`. Obtém os outros caminhos
da biblioteca Win32 da IDE ou de `MirrorUnitPaths` nessa configuração.
A saída padrão é `exe` em `bpl/` e `dcu` em `Modern/package/Win32/<configuração>/`.

```powershell
.\_automation\build\build-mirror.ps1 -Configuration Release
```

Use `-Profile` para outra revisão de dependências, `-OutRoot` para outra pasta
de saída e `-WhatIf` para conferir o destino antes de compilar.

## Compilar a unit ativa

No VS Code, salve a unit e escolha **Compilar unit ativa - Delphi 2006**,
**Compilar unit ativa - Next (Rio)** ou **Compilar unit ativa - ACBr DFe
(Rio)**. As tasks Rio passam o `.dproj`. A task Delphi 2006 atende os
pacotes que usam o diretório `dcu` na raiz.

```powershell
.\_automation\build\build-unit.ps1 -UnitFile $arquivoPas -Compiler Rio -ProjectFile .\Next\Projects\hw.next.dproj
```

O script busca as dependências pelos DCUs disponíveis. No Delphi 2006,
também carrega os DCPs de `pkUtils`, `enterHw` e `QR5RunD2006` disponíveis
em `dcp` ou na biblioteca do Delphi. Grava o DCU da unit ativa no diretório
do build correspondente. Em Rio, usa Debug por padrão.
Para ACBr DFe, também usa o perfil padrão da configuração local de build.
O Delphi ainda pode recompilar um fonte que ele encontre pelo caminho
absoluto gravado em um DCU. Se o compilador reportar uma dependência ausente
ou incompatível, execute o build completo correspondente. Use `-UnitPath`
para indicar outros diretórios com DCUs e `-IncludePath` para includes.

## Compatibilidade com a implementação existente

Os pontos de entrada de Pacotes DPK compartilham `..\core\Build.Automation.psm1`. A compilação de cada pacote ainda utiliza **`..\core\build-package.bat`**, preservando `SQL_RES`, manifesto, CRC e preparação de recursos. Mantenha esse BAT e o diretório `config` ao retirar futuramente os lançadores antigos da raiz. O núcleo necessita de `config\config-paths.bat` com os valores já usados no ambiente.

O formato de `package-list.txt` e `reestrutura-params.txt` permanece igual. Os caminhos do catálogo são resolvidos contra `_automation`, mantendo sua interpretação atual. As verificações de entrada falham antes da limpeza se não encontrarem a configuração, o núcleo ou um DPK esperado.

O destino padrão fica em **`config/deploy.psd1`**, na chave `Destination`, inicialmente com o valor da automação antiga. Atualize esse arquivo para mudar o padrão ou use **`-Destination`** para uma execução específica. A publicação mostra origem e destino sem acrescentar uma pergunta no menu. Os scripts e o módulo não fixam o caminho de rede. A cópia continua substituindo arquivos existentes. Como no script atual, BPLs ausentes são contadas e avisadas; são as falhas de cópia que produzem erro. Essa etapa não publica dependências no Nextcloud.

O núcleo BAT exige que os argumentos não contenham aspas, `%`, `!`, quebras de linha ou metacaracteres de comando; os novos chamadores recusam esses valores. Caminhos com espaços são suportados. Essa limitação pode ser removida numa futura substituição do núcleo.

Compilação completa/reestruturação usa um único processo CMD para chamar o núcleo na ordem do catálogo, com um arquivo temporário removido ao final. Os caminhos são enviados por variáveis de ambiente do processo para preservar espaços e caracteres Unicode. A seleção mantém suas mensagens e o resultado por pacote. A limpeza mostra cada `[DCP]`/`[BPL]` removido na ordem do catálogo; os DCUs continuam restritos ao primeiro nível. A publicação mostra cada cópia e o resumo; o fluxo combinado conserva etapas, horários, confirmação e mensagens de falha. Os títulos da compilação geral usam a cor normal; as cores do build selecionado seguem o PS1 original.

## Menu

O menu principal chama os mesmos PS1 em processos PowerShell separados e mantém a seleção vazia ao voltar. Não pergunta se deve limpar, não solicita destino e não oferece V/E/cancelar. São aplicados os padrões dos originais e a configuração de destino. A seleção de pacotes continua usando a janela gráfica existente. Uma falha retorna ao menu após a mensagem, sem encadear outra operação automaticamente. A pausa final fica no retorno ao menu, mantendo a saída visível.

## Verificação isolada

```powershell
.\_automation\tests\verify.ps1 -Group Build
```

Esse grupo do arquivo único de testes usa um projeto temporário, um compilador BAT simulado e cópia local. Não usa Delphi, a configuração real, os binários do ERP ou a rede. Testa seleção/ordem, encaminhamento `SQL_RES`, simulação, escopo da limpeza, cópia, interrupção em falha e preservação das mensagens principais de cada operação. Sem `-Group`, o mesmo arquivo executa todos os testes das automações. A compilação real e a publicação no ambiente da empresa continuam pendentes de avaliação do responsável.
