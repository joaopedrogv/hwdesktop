unit OperacoesFiscaisSelecoesBuilder;

interface

uses
  SelecaoEntidadeOption, RegraFiscalSelecaoOption,
  ListarOperacoesInternasUseCaseUnit, ListarGruposFiscaisUseCaseUnit,
  ListarGruposFiscaisIsUseCaseUnit, ListarRegrasFiscaisUseCaseUnit,
  ListarRegrasFiscaisIsUseCaseUnit;

// Cria os carregadores dos seletores do cadastro de Operacoes Fiscais. Cada carga consulta o registro atual, para que um
// vinculo fora da lista vigente continue selecionavel. As listas pertencem ao carregador, sao liberadas ao final de cada
// carga e nenhuma entidade chega a tela.
function CriarCarregadorOperacoesInternas(AListar: ListarOperacoesInternasUseCase): TCarregarSelecaoEntidade;
function CriarCarregadorGruposFiscais(AListar: IListarAtualeTodosGruposFiscaisUseCase): TCarregarSelecaoEntidade;
function CriarCarregadorGruposFiscaisIs(AListar: ListarGruposFiscaisIsUseCase): TCarregarSelecaoEntidade;
function CriarCarregadorRegrasFiscais(AListar: ListarRegrasFiscaisUseCase): TCarregarRegraFiscalSelecao;
function CriarCarregadorRegrasFiscaisIs(AListar: ListarRegrasFiscaisIsUseCase): TCarregarRegraFiscalSelecao;

implementation

uses
  System.SysUtils, System.MaskUtils, OperacaoInternaEtdUnit, GrupoFiscalEtdUnit,
  RegraFiscalIbsCbsEtdUnit, RegraFiscalIsEtdUnit, DateAndTimeNullableUnit, TipoTributoFiscalEnumUnit;

const
  // Identificacao textual da regra fiscal, como no cadastro legado.
  ClassTribMask = '000-000;0;';
  RegraFiscalTextFormat = '%s : %s';

// Identifica a regra fiscal pela classificacao e pela descricao. Se a classificacao nao couber na mascara, usa o texto
// gravado, porque o titulo da opcao nao pode interromper a carga das demais regras.
function TextoRegraFiscal(const ACClassTrib, ADescricao: string): string;
var
  ClassTrib: string;
begin
  try
    ClassTrib := FormatMaskText(ClassTribMask, ACClassTrib);
  except
    ClassTrib := ACClassTrib;
  end;

  Result := Format(RegraFiscalTextFormat, [ClassTrib, ADescricao]);
end;

// O caso de uso ja devolve o registro corrente junto dos ativos; nao ha opcao provisoria.
function MontarOpcoesOperacoesInternas(AListar: ListarOperacoesInternasUseCase; const AIdAtual: string;
  out AOpcoes: TSelecaoEntidadeOptions): Boolean;
var
  Lista: OperacoesInternasEtd;
  I: Integer;
  Operacao: OperacaoInternaEtd;
begin
  Result := False;
  SetLength(AOpcoes, 0);

  if AListar = nil then
    Exit;

  Lista := nil;
  try
    try
      Lista := AListar.Executar(AIdAtual);

      if Lista = nil then
        Exit;

      SetLength(AOpcoes, Lista.Count);
      for I := 0 to Lista.Count - 1 do
      begin
        Operacao := OperacaoInternaEtd(Lista.Items[I]);
        AOpcoes[I].Id := Operacao.Id;
        AOpcoes[I].Texto := Operacao.Descricao;
      end;

      Result := True;
    except
      SetLength(AOpcoes, 0);
    end;
  finally
    Lista.Free;
  end;
end;

// A opcao vazia do campo anulavel pertence ao seletor e nao e criada aqui.
function MontarOpcoesGruposFiscais(AListar: IListarAtualeTodosGruposFiscaisUseCase; const AIdAtual: string;
  out AOpcoes: TSelecaoEntidadeOptions): Boolean;
var
  Lista: GruposFiscaisEtd;
  I: Integer;
  Grupo: GrupoFiscalEtd;
begin
  Result := False;
  SetLength(AOpcoes, 0);

  if AListar = nil then
    Exit;

  Lista := nil;
  try
    try
      Lista := AListar.Executar(AIdAtual, tfIBSCBS);

      if Lista = nil then
        Exit;

      SetLength(AOpcoes, Lista.Count);
      for I := 0 to Lista.Count - 1 do
      begin
        Grupo := GrupoFiscalEtd(Lista.Items[I]);
        AOpcoes[I].Id := Grupo.Id;
        AOpcoes[I].Texto := Grupo.Descricao;
      end;

      Result := True;
    except
      SetLength(AOpcoes, 0);
    end;
  finally
    Lista.Free;
  end;
end;

// A lista IS recebe o tributo no proprio caso de uso; a moldura nao filtra nem reordena as opcoes devolvidas.
function MontarOpcoesGruposFiscaisIs(AListar: ListarGruposFiscaisIsUseCase; const AIdAtual: string;
  out AOpcoes: TSelecaoEntidadeOptions): Boolean;
var
  Lista: GruposFiscaisEtd;
  I: Integer;
  Grupo: GrupoFiscalEtd;
begin
  Result := False;
  SetLength(AOpcoes, 0);

  if AListar = nil then
    Exit;

  Lista := nil;
  try
    try
      Lista := AListar.Executar(AIdAtual);

      if Lista = nil then
        Exit;

      SetLength(AOpcoes, Lista.Count);
      for I := 0 to Lista.Count - 1 do
      begin
        Grupo := GrupoFiscalEtd(Lista.Items[I]);
        AOpcoes[I].Id := Grupo.Id;
        AOpcoes[I].Texto := Grupo.Descricao;
      end;

      Result := True;
    except
      SetLength(AOpcoes, 0);
    end;
  finally
    Lista.Free;
  end;
end;

// Sem fim de vigencia a data permanece zero e nao e apresentada; a classificacao formatada identifica a regra.
function MontarOpcoesRegrasFiscais(AListar: ListarRegrasFiscaisUseCase;
  const AIdAtual: string; out AOpcoes: TRegraFiscalSelecaoOptions): Boolean;
var
  Lista: RegrasFiscaisIbsCbsEtd;
  I: Integer;
  Regra: RegraFiscalIbsCbsEtd;
  Opcao: TRegraFiscalSelecaoOption;
begin
  Result := False;
  SetLength(AOpcoes, 0);

  if AListar = nil then
    Exit;

  Lista := nil;
  try
    try
      Lista := AListar.Executar(AIdAtual);

      if Lista = nil then
        Exit;

      SetLength(AOpcoes, Lista.Count);
      for I := 0 to Lista.Count - 1 do
      begin
        Regra := RegraFiscalIbsCbsEtd(Lista.Items[I]);
        Opcao.Id := Regra.Id;
        Opcao.Texto := TextoRegraFiscal(Regra.CClassTrib, Regra.Descricao);
        Opcao.TemFimVigencia := not Regra.FimVigencia.IsNull;
        Opcao.InicioVigencia := Regra.InicioVigencia;
        if Opcao.TemFimVigencia then
          Opcao.FimVigencia := Regra.FimVigencia.Value
        else
          Opcao.FimVigencia := 0;

        AOpcoes[I] := Opcao;
      end;

      Result := True;
    except
      SetLength(AOpcoes, 0);
    end;
  finally
    Lista.Free;
  end;
end;

// A lista IS mantem o registro atual mesmo fora dos ativos, como o caso de uso que a alimenta.
function MontarOpcoesRegrasFiscaisIs(AListar: ListarRegrasFiscaisIsUseCase;
  const AIdAtual: string; out AOpcoes: TRegraFiscalSelecaoOptions): Boolean;
var
  Lista: RegrasFiscaisIsEtd;
  I: Integer;
  Regra: RegraFiscalIsEtd;
  Opcao: TRegraFiscalSelecaoOption;
begin
  Result := False;
  SetLength(AOpcoes, 0);

  if AListar = nil then
    Exit;

  Lista := nil;
  try
    try
      Lista := AListar.Executar(AIdAtual);

      if Lista = nil then
        Exit;

      SetLength(AOpcoes, Lista.Count);
      for I := 0 to Lista.Count - 1 do
      begin
        Regra := RegraFiscalIsEtd(Lista.Items[I]);
        Opcao.Id := Regra.Id;
        Opcao.Texto := TextoRegraFiscal(Regra.CClassTrib, Regra.Descricao);
        Opcao.TemFimVigencia := not Regra.FimVigencia.IsNull;
        Opcao.InicioVigencia := Regra.InicioVigencia;
        if Opcao.TemFimVigencia then
          Opcao.FimVigencia := Regra.FimVigencia.Value
        else
          Opcao.FimVigencia := 0;

        AOpcoes[I] := Opcao;
      end;

      Result := True;
    except
      SetLength(AOpcoes, 0);
    end;
  finally
    Lista.Free;
  end;
end;

function CriarCarregadorOperacoesInternas(AListar: ListarOperacoesInternasUseCase): TCarregarSelecaoEntidade;
begin
  Result :=
    function(const AIdAtual: string; out AOpcoes: TSelecaoEntidadeOptions): Boolean
    begin
      Result := MontarOpcoesOperacoesInternas(AListar, AIdAtual, AOpcoes);
    end;
end;

function CriarCarregadorGruposFiscais(AListar: IListarAtualeTodosGruposFiscaisUseCase): TCarregarSelecaoEntidade;
begin
  Result :=
    function(const AIdAtual: string; out AOpcoes: TSelecaoEntidadeOptions): Boolean
    begin
      Result := MontarOpcoesGruposFiscais(AListar, AIdAtual, AOpcoes);
    end;
end;

function CriarCarregadorGruposFiscaisIs(AListar: ListarGruposFiscaisIsUseCase): TCarregarSelecaoEntidade;
begin
  Result :=
    function(const AIdAtual: string; out AOpcoes: TSelecaoEntidadeOptions): Boolean
    begin
      Result := MontarOpcoesGruposFiscaisIs(AListar, AIdAtual, AOpcoes);
    end;
end;

function CriarCarregadorRegrasFiscais(AListar: ListarRegrasFiscaisUseCase): TCarregarRegraFiscalSelecao;
begin
  Result :=
    function(const AIdAtual: string; out AOpcoes: TRegraFiscalSelecaoOptions): Boolean
    begin
      Result := MontarOpcoesRegrasFiscais(AListar, AIdAtual, AOpcoes);
    end;
end;

function CriarCarregadorRegrasFiscaisIs(AListar: ListarRegrasFiscaisIsUseCase): TCarregarRegraFiscalSelecao;
begin
  Result :=
    function(const AIdAtual: string; out AOpcoes: TRegraFiscalSelecaoOptions): Boolean
    begin
      Result := MontarOpcoesRegrasFiscaisIs(AListar, AIdAtual, AOpcoes);
    end;
end;

end.
