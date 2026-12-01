unit AvaliadorAplicabilidadeFiscalUnit;

interface

uses
  SysUtils,
  TipoComunsUnit,
  DFeTypesUnit,
  OperacaoFiscalCondicaoEtdUnit;

const
  MASCARA_DOMINIO_TIPO_EMISSAO = 3;   // codigos 1 e 2
  MASCARA_DOMINIO_NATUREZA = 3;       // codigos 1 e 2
  MASCARA_DOMINIO_ORGAO = 127;        // codigos 0 a 6

type
  TFatosCondicao = record
    TipoEmissao: TipoEmissaoOcorrencia;
    NaturezaEmissao: NaturezaEmissaoOcorrencia;
    TipoOrgaoPublico: TipoEnteGovEnum;
  end;

  // Hipotese de aplicabilidade representada por mascaras de bits; a ordem dos
  // candidatos devolvidos pelo repositorio nao participa da decisao.
  THipotese = record
    MascaraTipoEmissao: Integer;
    MascaraNatureza: Integer;
    MascaraOrgao: Integer;
  end;

  THipoteseArray = array of THipotese;

  TEstadoAvaliacao = (
    eacNaoAplicavel,
    eacAplicavel,
    eacPendente,
    eacConfiguracaoInvalida
  );

function MascaraDoCodigo(const Atributo: OperacaoFiscalCondicaoAtributo;
  Codigo: Integer): Integer;
function MascaraDaCondicao(const Condicao: OperacaoFiscalCondicaoEtd): Integer;
procedure MascarasDasCondicoes(const Condicoes: OperacaoFiscalCondicaoEtdArray;
  out Hipotese: THipotese);
function MascaraContida(AMascara, BMascara: Integer): Boolean;
function HipoteseContida(const A, B: THipotese): Boolean;
function HipoteseEstritamenteMaisRestritiva(const A, B: THipotese): Boolean;
function HipoteseIntersecaoNaoVazia(const A, B: THipotese): Boolean;
function HipoteseMaiorQue(const A, B: THipotese): Boolean;

function AvaliarCondicoes(const Condicoes: OperacaoFiscalCondicaoEtdArray;
  const Fatos: TFatosCondicao; out Mensagem: string): TEstadoAvaliacao;
function HipotesesMinimas(const AHipoteses: THipoteseArray): TArrayInteger;
function AtributosDesconhecidos(
  const Fatos: TFatosCondicao): OperacaoFiscalCondicaoAtributoArray;
function IdentificacaoVinculo(const OperacaoInterna, GrupoFiscal, RegraFiscal: string;
  InicioVigencia: TDate; const VinculoId: string): string;

implementation

{ Mascaras e relacoes entre hipoteses }

function MascaraDoCodigo(const Atributo: OperacaoFiscalCondicaoAtributo;
  Codigo: Integer): Integer;
begin
  Result := 0;
  if not OperacaoFiscalCondicoes.CodigoValido(Atributo, Codigo) then
    Exit;

  case Atributo of
    ocaTipoEmissao, ocaNaturezaEmissao:
      Result := 1 shl (Codigo - 1);
    ocaTipoOrgaoPublico:
      Result := 1 shl Codigo;
  end;
end;

function MascaraDaCondicao(const Condicao: OperacaoFiscalCondicaoEtd): Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to High(Condicao.Valores) do
    Result := Result or MascaraDoCodigo(Condicao.Atributo, Condicao.Valores[i]);
end;

procedure MascarasDasCondicoes(const Condicoes: OperacaoFiscalCondicaoEtdArray;
  out Hipotese: THipotese);
var
  i: Integer;
begin
  Hipotese.MascaraTipoEmissao := MASCARA_DOMINIO_TIPO_EMISSAO;
  Hipotese.MascaraNatureza := MASCARA_DOMINIO_NATUREZA;
  Hipotese.MascaraOrgao := MASCARA_DOMINIO_ORGAO;

  for i := 0 to High(Condicoes) do
    case Condicoes[i].Atributo of
      ocaTipoEmissao:
        Hipotese.MascaraTipoEmissao := MascaraDaCondicao(Condicoes[i]);
      ocaNaturezaEmissao:
        Hipotese.MascaraNatureza := MascaraDaCondicao(Condicoes[i]);
      ocaTipoOrgaoPublico:
        Hipotese.MascaraOrgao := MascaraDaCondicao(Condicoes[i]);
    end;
end;

function MascaraContida(AMascara, BMascara: Integer): Boolean;
begin
  Result := (AMascara and BMascara) = AMascara;
end;

function HipoteseContida(const A, B: THipotese): Boolean;
begin
  Result :=
    MascaraContida(A.MascaraTipoEmissao, B.MascaraTipoEmissao) and
    MascaraContida(A.MascaraNatureza, B.MascaraNatureza) and
    MascaraContida(A.MascaraOrgao, B.MascaraOrgao);
end;

function HipoteseEstritamenteMaisRestritiva(const A, B: THipotese): Boolean;
begin
  Result := HipoteseContida(A, B) and not HipoteseContida(B, A);
end;

function HipoteseIntersecaoNaoVazia(const A, B: THipotese): Boolean;
begin
  Result :=
    ((A.MascaraTipoEmissao and B.MascaraTipoEmissao) <> 0) and
    ((A.MascaraNatureza and B.MascaraNatureza) <> 0) and
    ((A.MascaraOrgao and B.MascaraOrgao) <> 0);
end;

function HipoteseMaiorQue(const A, B: THipotese): Boolean;
begin
  if A.MascaraTipoEmissao <> B.MascaraTipoEmissao then
    Result := A.MascaraTipoEmissao > B.MascaraTipoEmissao
  else if A.MascaraNatureza <> B.MascaraNatureza then
    Result := A.MascaraNatureza > B.MascaraNatureza
  else
    Result := A.MascaraOrgao > B.MascaraOrgao;
end;

{ Avaliacao de condicoes }

function AvaliarCondicoes(const Condicoes: OperacaoFiscalCondicaoEtdArray;
  const Fatos: TFatosCondicao; out Mensagem: string): TEstadoAvaliacao;
var
  erros: TArrayString;
  i: Integer;
  possuiPendencia, possuiFalso: Boolean;
  codigoFato: Integer;
begin
  Mensagem := '';

  if not OperacaoFiscalCondicoes.Validar(Condicoes, erros) then
  begin
    Result := eacConfiguracaoInvalida;
    if Length(erros) > 0 then
      Mensagem := erros[0]
    else
      Mensagem := 'Condicoes invalidas.';
    Exit;
  end;

  possuiPendencia := False;
  possuiFalso := False;

  for i := 0 to High(Condicoes) do
    case Condicoes[i].Atributo of
      ocaTipoEmissao:
        if not Fatos.TipoEmissao.IsConhecido then
          possuiPendencia := True
        else if not OperacaoFiscalCondicoes.Contem(
          Condicoes[i],
          OperacaoFiscalCondicoes.TipoEmissaoParaCodigo(
            Fatos.TipoEmissao.Valor)) then
          possuiFalso := True;
      ocaNaturezaEmissao:
        if not Fatos.NaturezaEmissao.IsConhecido then
          possuiPendencia := True
        else if not OperacaoFiscalCondicoes.Contem(
          Condicoes[i],
          OperacaoFiscalCondicoes.NaturezaParaCodigo(
            Fatos.NaturezaEmissao.Valor)) then
          possuiFalso := True;
      ocaTipoOrgaoPublico:
        begin
          codigoFato := OperacaoFiscalCondicoes.TipoEnteGovParaCodigo(
            Fatos.TipoOrgaoPublico);
          if not OperacaoFiscalCondicoes.Contem(Condicoes[i], codigoFato) then
            possuiFalso := True;
        end;
    end;

  // Uma condicao comprovadamente falsa descarta o vinculo mesmo que outro
  // atributo esteja desconhecido.
  if possuiFalso then
    Result := eacNaoAplicavel
  else if possuiPendencia then
    Result := eacPendente
  else
    Result := eacAplicavel;
end;

function HipotesesMinimas(const AHipoteses: THipoteseArray): TArrayInteger;
var
  i, j: Integer;
  dominada: Boolean;
begin
  SetLength(Result, 0);

  // Minimas: nenhuma outra hipotese e estritamente mais restritiva.
  for i := 0 to High(AHipoteses) do
  begin
    dominada := False;
    for j := 0 to High(AHipoteses) do
      if (i <> j) and HipoteseEstritamenteMaisRestritiva(AHipoteses[j], AHipoteses[i]) then
      begin
        dominada := True;
        Break;
      end;

    if not dominada then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := i;
    end;
  end;
end;

function AtributosDesconhecidos(
  const Fatos: TFatosCondicao): OperacaoFiscalCondicaoAtributoArray;
var
  n: Integer;
begin
  SetLength(Result, 0);

  if not Fatos.TipoEmissao.IsConhecido then
  begin
    n := Length(Result);
    SetLength(Result, n + 1);
    Result[n] := ocaTipoEmissao;
  end;

  if not Fatos.NaturezaEmissao.IsConhecido then
  begin
    n := Length(Result);
    SetLength(Result, n + 1);
    Result[n] := ocaNaturezaEmissao;
  end;
end;

function IdentificacaoVinculo(const OperacaoInterna, GrupoFiscal, RegraFiscal: string;
  InicioVigencia: TDate; const VinculoId: string): string;
var
  operacaoInternaTexto: string;
  grupoFiscalTexto: string;
  regraFiscalTexto: string;
begin
  operacaoInternaTexto := OperacaoInterna;
  if Trim(operacaoInternaTexto) = '' then
    operacaoInternaTexto := 'Operação Interna não identificada';

  grupoFiscalTexto := GrupoFiscal;
  if Trim(grupoFiscalTexto) = '' then
    grupoFiscalTexto := 'Nenhum';

  regraFiscalTexto := RegraFiscal;
  if Trim(regraFiscalTexto) = '' then
    regraFiscalTexto := 'Regra Fiscal não identificada';

  Result := Format('%s / %s / %s / Vigência a partir de %s',
    [operacaoInternaTexto, grupoFiscalTexto, regraFiscalTexto,
     FormatDateTime('dd/mm/yyyy', InicioVigencia)]);

  // Um rascunho ainda nao persistido nao possui Id; o prefixo o distingue dos
  // vinculos carregados do repositorio.
  if Trim(VinculoId) = '' then
    Result := 'Nova configuração: ' + Result;
end;

end.
