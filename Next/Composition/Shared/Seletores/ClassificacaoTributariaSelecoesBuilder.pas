unit ClassificacaoTributariaSelecoesBuilder;

interface

uses
  ClassificacaoTributariaSelecaoOption, ListarClassificacoesTributariasUseCaseUnit,
  TipoTributoEnumUnit;

// Cria o carregador do seletor de classificacao tributaria. A carga consulta o codigo atual para preservar um vinculo
// da lista vigente; a lista pertence ao carregador, e liberada ao final de cada chamada e nenhuma entidade chega a tela.
function CriarCarregadorClassificacoes(AListar: ListarClassificacoesTributariasUseCase;
  ATipoTributo: TipoTributoEnum): TCarregarClassificacaoTributariaSelecao;

implementation

uses
  System.SysUtils, System.Classes, System.Contnrs, System.MaskUtils, ClassificacaoTributariaEtdUnit,
  DateAndTimeNullableUnit;

const
  // Identificacao textual da classificacao, como no cadastro legado.
  ClassificacaoMask = '000-000;0;';
  ClassificacaoTextFormat = '%s - %s';

// Se a classificacao nao couber na mascara, usa o codigo gravado, porque o titulo da opcao nao pode interromper a
// carga das demais classificacoes.
function TextoClassificacao(const AClassificacao: ClassificacaoTributariaEtd): string;
var
  Codigo: string;
begin
  try
    Codigo := FormatMaskText(ClassificacaoMask, AClassificacao.Codigo);
  except
    Codigo := AClassificacao.Codigo;
  end;

  Result := Format(ClassificacaoTextFormat, [Codigo, AClassificacao.Descricao]);
end;

// A lista pertence ao carregador; as opcoes copiadas por valor nao mantem entidades para a tela.
function PreencherOpcoes(ALista: ClassificacoesTributariasEtd;
  out AOpcoes: TClassificacaoTributariaSelecaoOptions): Boolean;
var
  I: Integer;
  Classificacao: ClassificacaoTributariaEtd;
begin
  Result := False;
  SetLength(AOpcoes, 0);
  if ALista = nil then
    Exit;

  SetLength(AOpcoes, ALista.Count);
  for I := 0 to ALista.Count - 1 do
  begin
    Classificacao := ClassificacaoTributariaEtd(ALista.Items[I]);
    AOpcoes[I].Codigo := Classificacao.Codigo;
    AOpcoes[I].Texto := TextoClassificacao(Classificacao);
    AOpcoes[I].Descricao := Classificacao.Descricao;
    AOpcoes[I].TemFimVigencia := not Classificacao.FimVigencia.IsNull;
    AOpcoes[I].InicioVigencia := Classificacao.InicioVigencia;
    if AOpcoes[I].TemFimVigencia then
      AOpcoes[I].FimVigencia := Classificacao.FimVigencia.Value
    else
      AOpcoes[I].FimVigencia := 0;
  end;

  Result := True;
end;

function MontarOpcoesClassificacoes(AListar: ListarClassificacoesTributariasUseCase;
  const ACodigoAtual: string; ATipoTributo: TipoTributoEnum;
  out AOpcoes: TClassificacaoTributariaSelecaoOptions): Boolean;
var
  Lista: ClassificacoesTributariasEtd;
begin
  Result := False;
  SetLength(AOpcoes, 0);

  if AListar = nil then
    Exit;

  Lista := nil;
  try
    try
      Lista := AListar.Executar(ACodigoAtual, ATipoTributo);
      Result := PreencherOpcoes(Lista, AOpcoes);
    except
      SetLength(AOpcoes, 0);
    end;
  finally
    Lista.Free;
  end;
end;

function CriarCarregadorClassificacoes(AListar: ListarClassificacoesTributariasUseCase;
  ATipoTributo: TipoTributoEnum): TCarregarClassificacaoTributariaSelecao;
begin
  Result :=
    function(const ACodigoAtual: string;
      out AOpcoes: TClassificacaoTributariaSelecaoOptions): Boolean
    begin
      Result := MontarOpcoesClassificacoes(AListar, ACodigoAtual, ATipoTributo, AOpcoes);
    end;
end;

end.
