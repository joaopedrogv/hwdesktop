unit ResolverRegraFiscalIsServiceUnit;

interface

uses
  IResolverRegraFiscalIsServiceUnit,
  ResolverRegraFiscalIsTypesUnit,
  OperacaoFiscalIbsCbsCondicaoEtdUnit,
  IOperacoesFiscaisIsRepositoryUnit,
  IRegrasFiscaisIsRepositoryUnit,
  OperacaoFiscalIsEtdUnit,
  RegraFiscalIsEtdUnit;

type
  ResolverRegraFiscalIsService = class(TInterfacedObject, IResolverRegraFiscalIsService)
  private
    FOperacoesFiscaisIsRepo: IOperacoesFiscaisIsRepository;
    FRegrasFiscaisIsRepo: IRegrasFiscaisIsRepository;
  public
    constructor Create(
      OperacoesFiscaisIsRepo: IOperacoesFiscaisIsRepository;
      RegrasFiscaisIsRepo: IRegrasFiscaisIsRepository
    );

    function Executar(const Input: ResolverRegraFiscalIsInput): ResolverRegraFiscalIsResult;
    function Analisar(const Input: ResolverRegraFiscalIsInput): ResolverRegraFiscalIsAnalise;
  end;

implementation

uses
  SysUtils,
  Classes,
  TipoComunsUnit,
  AvaliadorAplicabilidadeFiscalUnit;

type
  TAvaliacaoCandidato = record
    Candidato: OperacaoFiscalIsEtd;
    Estado: TEstadoAvaliacao;
    Mensagem: string;
    Hipotese: THipotese;
  end;

  TAvaliacaoCandidatoArray = array of TAvaliacaoCandidato;

  TCandidatoAnalise = record
    Candidato: OperacaoFiscalIsEtd;
    Regra: RegraFiscalIsEtd;
    Hipotese: THipotese;
  end;

  TCandidatoAnaliseArray = array of TCandidatoAnalise;

  TResolucao = record
    Status: ResolverRegraFiscalIsResultado;
    Regra: RegraFiscalIsEtd;
    Mensagem: string;
    Redundante: Boolean;
    AssinaturaConflito: string;
    AtributosPendentes: OperacaoFiscalIbsCbsCondicaoAtributoArray;
  end;

function ResolucaoVazia: TResolucao;
begin
  Result.Status := rrIsNenhumaRegra;
  Result.Regra := nil;
  Result.Mensagem := '';
  Result.Redundante := False;
  Result.AssinaturaConflito := '';
  SetLength(Result.AtributosPendentes, 0);
end;

function DescricaoAbrangencia(
  const Atributo: OperacaoFiscalIbsCbsCondicaoAtributo): string;
begin
  case Atributo of
    ocaTipoEmissao:
      Result := 'emissão própria e de terceiros';
    ocaNaturezaEmissao:
      Result := 'entrada e saída';
    ocaTipoOrgaoPublico:
      Result := 'todas as opções do catálogo';
  else
    Result := '';
  end;
end;

function DescricaoAbrangenciaFrase(
  const Atributo: OperacaoFiscalIbsCbsCondicaoAtributo): string;
begin
  case Atributo of
    ocaTipoEmissao:
      Result := 'tanto emissão própria quanto de terceiros';
    ocaNaturezaEmissao:
      Result := 'tanto entrada quanto saída';
    ocaTipoOrgaoPublico:
      Result := 'todas as opções do catálogo';
  else
    Result := '';
  end;
end;

function AtributoDeCondicaoConhecido(
  const Atributo: OperacaoFiscalIbsCbsCondicaoAtributo): Boolean;
begin
  Result := (Atributo = ocaTipoEmissao) or (Atributo = ocaNaturezaEmissao) or
    (Atributo = ocaTipoOrgaoPublico);
end;

function DescricaoCondicaoInvalida(
  const Condicoes: OperacaoFiscalIbsCbsCondicaoEtdArray): string;
var
  atributosOcupados: array[1..3] of Boolean;
  i, j: Integer;
  atributo: OperacaoFiscalIbsCbsCondicaoAtributo;
  atributoAfetado: OperacaoFiscalIbsCbsCondicaoAtributo;
begin
  Result := 'de aplicabilidade';
  atributoAfetado := ocaInvalida;

  // Atributo sem suporte nao possui rotulo confiavel para o usuario; nesse
  // caso a mensagem permanece generica.
  for i := 0 to High(Condicoes) do
    if not AtributoDeCondicaoConhecido(Condicoes[i].Atributo) then
      Exit;

  for i := 1 to 3 do
    atributosOcupados[i] := False;

  for i := 0 to High(Condicoes) do
  begin
    atributo := Condicoes[i].Atributo;

    if atributosOcupados[Ord(atributo)] then
    begin
      if atributoAfetado = ocaInvalida then
        atributoAfetado := atributo;
      Continue;
    end;

    atributosOcupados[Ord(atributo)] := True;

    if Length(Condicoes[i].Valores) = 0 then
      if atributoAfetado = ocaInvalida then
        atributoAfetado := atributo;

    for j := 0 to High(Condicoes[i].Valores) do
      if not OperacaoFiscalIbsCbsCondicoes.CodigoValido(
        atributo, Condicoes[i].Valores[j]) then
        if atributoAfetado = ocaInvalida then
          atributoAfetado := atributo;
  end;

  if atributoAfetado <> ocaInvalida then
    Result := OperacaoFiscalIbsCbsCondicoes.DescricaoAtributo(atributoAfetado);
end;

function DescricaoValoresMascara(const Atributo: OperacaoFiscalIbsCbsCondicaoAtributo;
  Mascara: Integer): string;
var
  dominio: TArrayInteger;
  i: Integer;
begin
  Result := '';
  dominio := OperacaoFiscalIbsCbsCondicoes.ValoresDoDominio(Atributo);

  for i := 0 to High(dominio) do
    if (Mascara and MascaraDoCodigo(Atributo, dominio[i])) <> 0 then
    begin
      if Result <> '' then
        Result := Result + ', ';
      Result := Result + OperacaoFiscalIbsCbsCondicoes.DescricaoValor(Atributo, dominio[i]);
    end;

  if Result = '' then
    Result := 'nenhum';
end;

function DescricaoAtributoMascara(const Atributo: OperacaoFiscalIbsCbsCondicaoAtributo;
  Mascara, MascaraCompleta: Integer): string;
begin
  if Mascara = MascaraCompleta then
    Result := OperacaoFiscalIbsCbsCondicoes.DescricaoAtributo(Atributo) + ': qualquer'
  else
    Result := OperacaoFiscalIbsCbsCondicoes.DescricaoAtributo(Atributo) + ': ' +
      DescricaoValoresMascara(Atributo, Mascara);
end;

function DescricaoHipotese(const Hipotese: THipotese): string;
begin
  Result := '[' +
    DescricaoAtributoMascara(ocaTipoEmissao, Hipotese.MascaraTipoEmissao,
      MASCARA_DOMINIO_TIPO_EMISSAO) + '; ' +
    DescricaoAtributoMascara(ocaNaturezaEmissao, Hipotese.MascaraNatureza,
      MASCARA_DOMINIO_NATUREZA) + '; ' +
    DescricaoAtributoMascara(ocaTipoOrgaoPublico, Hipotese.MascaraOrgao,
      MASCARA_DOMINIO_ORGAO) + ']';
end;

{ Resposta efetiva }

function RespostasEquivalentes(const A, B: RegraFiscalIsEtd): Boolean;
begin
  Result := False;
  if (A = nil) or (B = nil) then
    Exit;

  // Mesmo Id e o atalho de identidade.
  if A.Id = B.Id then
  begin
    Result := True;
    Exit;
  end;

  // Para o IS a resposta efetiva e a classificacao: duas regras com o mesmo
  // cClassTrib produzem redundancia, nao conflito.
  Result := A.CClassTrib = B.CClassTrib;
end;

{ Cache de regras }

function ObterRegra(const Id: string;
  const RegrasRepo: IRegrasFiscaisIsRepository;
  Cache: TStringList): RegraFiscalIsEtd;
var
  indice: Integer;
begin
  indice := Cache.IndexOf(Id);
  if indice >= 0 then
  begin
    Result := RegraFiscalIsEtd(Cache.Objects[indice]);
    Exit;
  end;

  Result := RegrasRepo.GetById(Id);
  Cache.AddObject(Id, Result);
end;

procedure LiberarRegras(Cache: TStringList);
var
  i: Integer;
begin
  for i := 0 to Cache.Count - 1 do
    if Cache.Objects[i] <> nil then
      RegraFiscalIsEtd(Cache.Objects[i]).Free;
end;

procedure TransferirRegra(Cache: TStringList; const Regra: RegraFiscalIsEtd);
var
  indice: Integer;
begin
  if Regra = nil then
    Exit;

  for indice := 0 to Cache.Count - 1 do
    if Cache.Objects[indice] = Regra then
    begin
      Cache.Objects[indice] := nil;
      Exit;
    end;
end;

procedure PreencherMensagemPadrao(var Resolucao: TResolucao);
begin
  if Resolucao.Mensagem <> '' then
    Exit;

  case Resolucao.Status of
    rrIsDeterminado:
      Resolucao.Mensagem := 'Regra fiscal determinada.';
    rrIsInformacaoPendente:
      Resolucao.Mensagem := 'Informacao indispensavel pendente para concluir a determinacao.';
    rrIsConflito:
      Resolucao.Mensagem := 'Conflito entre hipoteses aplicaveis com respostas efetivas distintas.';
    rrIsConfiguracaoInvalida:
      Resolucao.Mensagem := 'Configuracao invalida no contexto informado.';
    rrIsNenhumaRegra:
      Resolucao.Mensagem := 'Nenhuma regra fiscal aplicavel para o contexto informado.';
  end;
end;

{ Avaliacao de candidatos }

function AvaliarCandidato(const Candidato: OperacaoFiscalIsEtd;
  const Fatos: TFatosCondicao): TAvaliacaoCandidato;
begin
  Result.Candidato := Candidato;
  MascarasDasCondicoes(Candidato.Condicoes, Result.Hipotese);
  Result.Estado := AvaliarCondicoes(Candidato.Condicoes, Fatos, Result.Mensagem);
end;

function AvaliarLista(const Candidatos: TList;
  const Fatos: TFatosCondicao): TAvaliacaoCandidatoArray;
var
  i: Integer;
begin
  SetLength(Result, Candidatos.Count);
  for i := 0 to Candidatos.Count - 1 do
    Result[i] := AvaliarCandidato(OperacaoFiscalIsEtd(Candidatos[i]), Fatos);
end;

function TemConfiguracaoInvalida(const Avaliacoes: TAvaliacaoCandidatoArray): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to High(Avaliacoes) do
    if Avaliacoes[i].Estado = eacConfiguracaoInvalida then
    begin
      Result := True;
      Exit;
    end;
end;

function MensagemConfiguracaoInvalida(
  const Avaliacoes: TAvaliacaoCandidatoArray): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to High(Avaliacoes) do
    if Avaliacoes[i].Estado = eacConfiguracaoInvalida then
    begin
      Result := Format('Configuracao invalida no vinculo %s: %s',
        [IdentificacaoVinculo(Avaliacoes[i].Candidato.OperacaoInternaDescricao,
           Avaliacoes[i].Candidato.GrupoFiscalDescricao,
           Avaliacoes[i].Candidato.RegraFiscalDescricao,
           Avaliacoes[i].Candidato.InicioVigencia,
           Avaliacoes[i].Candidato.Id),
         Avaliacoes[i].Mensagem]);
      Exit;
    end;
end;

function TemAplicavel(const Avaliacoes: TAvaliacaoCandidatoArray): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to High(Avaliacoes) do
    if Avaliacoes[i].Estado = eacAplicavel then
    begin
      Result := True;
      Exit;
    end;
end;

function TemPendente(const Avaliacoes: TAvaliacaoCandidatoArray): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to High(Avaliacoes) do
    if Avaliacoes[i].Estado = eacPendente then
    begin
      Result := True;
      Exit;
    end;
end;

function MensagemAtributosPendentes(
  const Atributos: OperacaoFiscalIbsCbsCondicaoAtributoArray): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to High(Atributos) do
  begin
    if Result <> '' then
      Result := Result + ', ';
    Result := Result + OperacaoFiscalIbsCbsCondicoes.DescricaoAtributo(Atributos[i]);
  end;

  Result := 'Informacao indispensavel pendente para concluir a determinacao: ' + Result + '.';
end;

{ Hipoteses minimas }

function AssinaturaHipoteses(const Avaliacoes: TAvaliacaoCandidatoArray;
  const Minimas: array of Integer): string;
var
  ordem: array of Integer;
  i, j, atual: Integer;
begin
  SetLength(ordem, Length(Minimas));
  for i := 0 to High(Minimas) do
    ordem[i] := i;

  // Ordenacao canonica para comparar o conjunto de hipoteses entre
  // preenchimentos diferentes dos fatos desconhecidos.
  for i := 1 to High(ordem) do
  begin
    atual := ordem[i];
    j := i - 1;
    while (j >= 0) and HipoteseMaiorQue(
      Avaliacoes[Minimas[ordem[j]]].Hipotese,
      Avaliacoes[Minimas[atual]].Hipotese) do
    begin
      ordem[j + 1] := ordem[j];
      Dec(j);
    end;
    ordem[j + 1] := atual;
  end;

  Result := '';
  for i := 0 to High(ordem) do
    Result := Result + Format('%d,%d,%d;', [
      Avaliacoes[Minimas[ordem[i]]].Hipotese.MascaraTipoEmissao,
      Avaliacoes[Minimas[ordem[i]]].Hipotese.MascaraNatureza,
      Avaliacoes[Minimas[ordem[i]]].Hipotese.MascaraOrgao]);
end;

function MensagemConflito(const Avaliacoes: TAvaliacaoCandidatoArray;
  const Minimas: array of Integer;
  const Regras: array of RegraFiscalIsEtd): string;
var
  ordem: array of Integer;
  i, j, atual: Integer;
begin
  SetLength(ordem, Length(Minimas));
  for i := 0 to High(Minimas) do
    ordem[i] := i;

  for i := 1 to High(ordem) do
  begin
    atual := ordem[i];
    j := i - 1;
    while (j >= 0) and HipoteseMaiorQue(
      Avaliacoes[Minimas[ordem[j]]].Hipotese,
      Avaliacoes[Minimas[atual]].Hipotese) do
    begin
      ordem[j + 1] := ordem[j];
      Dec(j);
    end;
    ordem[j + 1] := atual;
  end;

  Result := 'Conflito entre hipoteses com respostas efetivas distintas: ';
  for i := 0 to High(ordem) do
  begin
    if i > 0 then
      Result := Result + '; ';
    Result := Result + DescricaoHipotese(Avaliacoes[Minimas[ordem[i]]].Hipotese) +
      ' regra ' + Regras[ordem[i]].Id;
  end;
  Result := Result + '.';
end;

function ResolverAplicaveis(const Avaliacoes: TAvaliacaoCandidatoArray;
  const RegrasRepo: IRegrasFiscaisIsRepository;
  Cache: TStringList): TResolucao;
var
  minimas: TArrayInteger;
  relativas: TArrayInteger;
  hipoteses: THipoteseArray;
  indicesCandidatos: TArrayInteger;
  regras: array of RegraFiscalIsEtd;
  i: Integer;
  indiceRegra: Integer;
begin
  Result := ResolucaoVazia;
  Result.Status := rrIsNenhumaRegra;

  SetLength(hipoteses, 0);
  SetLength(indicesCandidatos, 0);
  for i := 0 to High(Avaliacoes) do
    if Avaliacoes[i].Estado = eacAplicavel then
    begin
      SetLength(hipoteses, Length(hipoteses) + 1);
      hipoteses[High(hipoteses)] := Avaliacoes[i].Hipotese;
      SetLength(indicesCandidatos, Length(indicesCandidatos) + 1);
      indicesCandidatos[High(indicesCandidatos)] := i;
    end;

  relativas := HipotesesMinimas(hipoteses);
  if Length(relativas) = 0 then
    Exit;

  SetLength(minimas, Length(relativas));
  for i := 0 to High(relativas) do
    minimas[i] := indicesCandidatos[relativas[i]];

  // A regra e carregada somente para as hipoteses que podem prevalecer.
  SetLength(regras, Length(minimas));
  for i := 0 to High(minimas) do
  begin
    indiceRegra := minimas[i];
    regras[i] := ObterRegra(Avaliacoes[indiceRegra].Candidato.RegraFiscalId,
      RegrasRepo, Cache);
    if regras[i] = nil then
    begin
      Result.Status := rrIsConfiguracaoInvalida;
      Result.Mensagem := Format(
        'Configuracao invalida no vinculo %s: regra fiscal %s nao encontrada.',
        [IdentificacaoVinculo(
           Avaliacoes[indiceRegra].Candidato.OperacaoInternaDescricao,
           Avaliacoes[indiceRegra].Candidato.GrupoFiscalDescricao,
           Avaliacoes[indiceRegra].Candidato.RegraFiscalDescricao,
           Avaliacoes[indiceRegra].Candidato.InicioVigencia,
           Avaliacoes[indiceRegra].Candidato.Id),
         Avaliacoes[indiceRegra].Candidato.RegraFiscalId]);
      Exit;
    end;
  end;

  for i := 1 to High(regras) do
    if not RespostasEquivalentes(regras[0], regras[i]) then
    begin
      Result.Status := rrIsConflito;
      Result.Regra := nil;
      Result.Redundante := False;
      Result.AssinaturaConflito := AssinaturaHipoteses(Avaliacoes, minimas);
      Result.Mensagem := MensagemConflito(Avaliacoes, minimas, regras);
      Exit;
    end;

  Result.Status := rrIsDeterminado;
  Result.Regra := regras[0];
  Result.Redundante := Length(minimas) > 1;
  Result.Mensagem := 'Regra fiscal determinada: ' + regras[0].Id + '.';
  if Result.Redundante then
    Result.Mensagem := Result.Mensagem +
      ' Hipoteses redundantes com a mesma resposta efetiva.';
end;

function AvaliarEscopo(const Candidatos: TList;
  const Fatos: TFatosCondicao;
  const RegrasRepo: IRegrasFiscaisIsRepository;
  Cache: TStringList): TResolucao;
var
  avaliacoes: TAvaliacaoCandidatoArray;
begin
  Result := ResolucaoVazia;
  avaliacoes := AvaliarLista(Candidatos, Fatos);

  if TemConfiguracaoInvalida(avaliacoes) then
  begin
    Result.Status := rrIsConfiguracaoInvalida;
    Result.Mensagem := MensagemConfiguracaoInvalida(avaliacoes);
    Exit;
  end;

  if TemAplicavel(avaliacoes) then
  begin
    Result := ResolverAplicaveis(avaliacoes, RegrasRepo, Cache);
    Exit;
  end;

  if TemPendente(avaliacoes) then
  begin
    Result.Status := rrIsInformacaoPendente;
    Result.AtributosPendentes := AtributosDesconhecidos(Fatos);
    Result.Mensagem := MensagemAtributosPendentes(Result.AtributosPendentes);
  end;
end;

function AvaliarContexto(const Fatos: TFatosCondicao;
  Especificos, Padrao: TList;
  const RegrasRepo: IRegrasFiscaisIsRepository;
  Cache: TStringList): TResolucao;
begin
  // O escopo especifico sempre tem precedencia; o padrao so e alcancado
  // quando o especifico nao possui candidato aplicavel.
  Result := AvaliarEscopo(Especificos, Fatos, RegrasRepo, Cache);
  if Result.Status = rrIsNenhumaRegra then
    Result := AvaliarEscopo(Padrao, Fatos, RegrasRepo, Cache);
end;

function MesmosAtributos(const A, B: OperacaoFiscalIbsCbsCondicaoAtributoArray): Boolean;
var
  i: Integer;
begin
  Result := Length(A) = Length(B);
  if not Result then
    Exit;

  for i := 0 to High(A) do
    if A[i] <> B[i] then
    begin
      Result := False;
      Exit;
    end;
end;

function MesmoResultado(const A, B: TResolucao): Boolean;
begin
  Result := A.Status = B.Status;
  if not Result then
    Exit;

  case A.Status of
    rrIsDeterminado:
      Result := RespostasEquivalentes(A.Regra, B.Regra);
    rrIsConflito:
      Result := A.AssinaturaConflito = B.AssinaturaConflito;
    rrIsInformacaoPendente:
      Result := MesmosAtributos(A.AtributosPendentes, B.AtributosPendentes);
    rrIsConfiguracaoInvalida, rrIsNenhumaRegra:
      Result := True;
  end;
end;

function CriarResultado(const Resolucao: TResolucao;
  Cache: TStringList): ResolverRegraFiscalIsResult;
var
  interna: TResolucao;
  regra: RegraFiscalIsEtd;
begin
  interna := Resolucao;
  PreencherMensagemPadrao(interna);

  regra := nil;
  if interna.Status = rrIsDeterminado then
  begin
    regra := interna.Regra;
    TransferirRegra(Cache, regra);
  end;

  Result := ResolverRegraFiscalIsResult.Create(interna.Status, regra,
    interna.Mensagem, interna.AtributosPendentes, interna.Redundante);
end;

function AtributoRelevanteNaEmissao(const Resultados: array of TResolucao;
  const IndicesEmissao, IndicesNatureza: array of Integer): Boolean;
var
  i, j: Integer;
begin
  Result := False;
  for i := 0 to High(Resultados) do
    for j := 0 to High(Resultados) do
      if (i <> j) and (IndicesNatureza[i] = IndicesNatureza[j]) and
        (IndicesEmissao[i] <> IndicesEmissao[j]) and
        not MesmoResultado(Resultados[i], Resultados[j]) then
      begin
        Result := True;
        Exit;
      end;
end;

function AtributoRelevanteNaNatureza(const Resultados: array of TResolucao;
  const IndicesEmissao, IndicesNatureza: array of Integer): Boolean;
var
  i, j: Integer;
begin
  Result := False;
  for i := 0 to High(Resultados) do
    for j := 0 to High(Resultados) do
      if (i <> j) and (IndicesEmissao[i] = IndicesEmissao[j]) and
        (IndicesNatureza[i] <> IndicesNatureza[j]) and
        not MesmoResultado(Resultados[i], Resultados[j]) then
      begin
        Result := True;
        Exit;
      end;
end;

procedure AdicionarAtributoPendente(
  var Atributos: OperacaoFiscalIbsCbsCondicaoAtributoArray;
  const Atributo: OperacaoFiscalIbsCbsCondicaoAtributo);
var
  n: Integer;
begin
  n := Length(Atributos);
  SetLength(Atributos, n + 1);
  Atributos[n] := Atributo;
end;

function ResolverComFatos(const Input: ResolverRegraFiscalIsInput;
  Especificos, Padrao: TList;
  const RegrasRepo: IRegrasFiscaisIsRepository;
  Cache: TStringList): ResolverRegraFiscalIsResult;
var
  emissoes: array of TipoEmissaoOcorrencia;
  naturezas: array of NaturezaEmissaoOcorrencia;
  resultados: array of TResolucao;
  indicesEmissao: array of Integer;
  indicesNatureza: array of Integer;
  fatos: TFatosCondicao;
  pendentes: OperacaoFiscalIbsCbsCondicaoAtributoArray;
  i, j: Integer;
  todosEquivalentes: Boolean;
  resolucaoInterna: TResolucao;
begin
  if Input.TipoEmissao.IsConhecido then
  begin
    SetLength(emissoes, 1);
    emissoes[0] := Input.TipoEmissao;
  end
  else
  begin
    SetLength(emissoes, 2);
    emissoes[0] := TipoEmissaoOcorrencia.Conhecido(tecPropria);
    emissoes[1] := TipoEmissaoOcorrencia.Conhecido(tecTerceiros);
  end;

  if Input.NaturezaEmissao.IsConhecido then
  begin
    SetLength(naturezas, 1);
    naturezas[0] := Input.NaturezaEmissao;
  end
  else
  begin
    SetLength(naturezas, 2);
    naturezas[0] := NaturezaEmissaoOcorrencia.Conhecido(necEntrada);
    naturezas[1] := NaturezaEmissaoOcorrencia.Conhecido(necSaida);
  end;

  SetLength(resultados, 0);
  SetLength(indicesEmissao, 0);
  SetLength(indicesNatureza, 0);

  for i := 0 to High(emissoes) do
    for j := 0 to High(naturezas) do
    begin
      fatos.TipoEmissao := emissoes[i];
      fatos.NaturezaEmissao := naturezas[j];
      fatos.TipoOrgaoPublico := Input.TipoOrgaoPublico;

      SetLength(resultados, Length(resultados) + 1);
      resultados[High(resultados)] := AvaliarContexto(fatos, Especificos, Padrao,
        RegrasRepo, Cache);

      SetLength(indicesEmissao, Length(indicesEmissao) + 1);
      indicesEmissao[High(indicesEmissao)] := i;
      SetLength(indicesNatureza, Length(indicesNatureza) + 1);
      indicesNatureza[High(indicesNatureza)] := j;
    end;

  if Length(resultados) = 1 then
  begin
    Result := CriarResultado(resultados[0], Cache);
    Exit;
  end;

  // Uma configuracao invalida alcancada em qualquer preenchimento e relevante:
  // nao se coleta informacao para mascarar um defeito de configuracao.
  for i := 0 to High(resultados) do
    if resultados[i].Status = rrIsConfiguracaoInvalida then
    begin
      Result := CriarResultado(resultados[i], Cache);
      Exit;
    end;

  todosEquivalentes := True;
  for i := 1 to High(resultados) do
    if not MesmoResultado(resultados[0], resultados[i]) then
    begin
      todosEquivalentes := False;
      Break;
    end;

  if todosEquivalentes then
  begin
    resolucaoInterna := resultados[0];

    // A pendencia e irrelevante quando todos os preenchimentos levam a mesma
    // resposta efetiva; a redundancia e sinalizada quando escolhem instancias
    // equivalentes distintas.
    for i := 1 to High(resultados) do
    begin
      resolucaoInterna.Redundante := resolucaoInterna.Redundante or
        resultados[i].Redundante;

      if (resolucaoInterna.Status = rrIsDeterminado) and
        (resolucaoInterna.Regra <> nil) and (resultados[i].Regra <> nil) and
        (resolucaoInterna.Regra.Id <> resultados[i].Regra.Id) then
        resolucaoInterna.Redundante := True;
    end;

    Result := CriarResultado(resolucaoInterna, Cache);
    Exit;
  end;

  SetLength(pendentes, 0);

  if Length(emissoes) > 1 then
    if AtributoRelevanteNaEmissao(resultados, indicesEmissao, indicesNatureza) then
      AdicionarAtributoPendente(pendentes, ocaTipoEmissao);

  if Length(naturezas) > 1 then
    if AtributoRelevanteNaNatureza(resultados, indicesEmissao, indicesNatureza) then
      AdicionarAtributoPendente(pendentes, ocaNaturezaEmissao);

  if Length(pendentes) = 0 then
  begin
    if Length(emissoes) > 1 then
      AdicionarAtributoPendente(pendentes, ocaTipoEmissao);
    if Length(naturezas) > 1 then
      AdicionarAtributoPendente(pendentes, ocaNaturezaEmissao);
  end;

  resolucaoInterna := ResolucaoVazia;
  resolucaoInterna.Status := rrIsInformacaoPendente;
  resolucaoInterna.AtributosPendentes := pendentes;
  resolucaoInterna.Mensagem := MensagemAtributosPendentes(pendentes);
  Result := CriarResultado(resolucaoInterna, Cache);
end;

procedure SepararCandidatos(Candidatos: OperacaoFiscalIsEtdList;
  Especificos, Padrao: TList);
var
  i: Integer;
  candidato: OperacaoFiscalIsEtd;
begin
  if not Assigned(Candidatos) then
    Exit;

  for i := 0 to Candidatos.Count - 1 do
  begin
    candidato := OperacaoFiscalIsEtd(Candidatos[i]);

    // O escopo e derivado do dado, nunca da ordem devolvida.
    if candidato.GrupoFiscalId.IsNull or
      (Trim(candidato.GrupoFiscalId.ToText('')) = '') then
      Padrao.Add(candidato)
    else
      Especificos.Add(candidato);
  end;
end;

procedure AnalisarEscopo(const Candidatos: TList;
  const ARascunho: OperacaoFiscalIsEtd;
  Analise: ResolverRegraFiscalIsAnalise;
  const RegrasRepo: IRegrasFiscaisIsRepository;
  Cache: TStringList);
var
  validos: TCandidatoAnaliseArray;
  erros: TArrayString;
  i, j, k: Integer;
  candidato: OperacaoFiscalIsEtd;
  regra: RegraFiscalIsEtd;
begin
  SetLength(validos, 0);

  for i := 0 to Candidatos.Count - 1 do
  begin
    candidato := OperacaoFiscalIsEtd(Candidatos[i]);

    if not OperacaoFiscalIbsCbsCondicoes.Validar(candidato.Condicoes, erros) then
    begin
      // Um unico apontamento por configuracao invalida; os erros de validacao
      // permanecem internos e nao sao despejados ao usuario.
      if DescricaoCondicaoInvalida(candidato.Condicoes) = 'de aplicabilidade' then
        Analise.AdicionarApontamento(ratIsValorInvalido, Format(
          'A configuração "%s" contém uma condição com um valor que o sistema ' +
          'não reconhece. Abra esse cadastro e selecione uma das opções disponíveis.',
          [IdentificacaoVinculo(candidato.OperacaoInternaDescricao,
             candidato.GrupoFiscalDescricao, candidato.RegraFiscalDescricao,
             candidato.InicioVigencia, candidato.Id)]))
      else
        Analise.AdicionarApontamento(ratIsValorInvalido, Format(
          'A condição "%s" da configuração "%s" contém um valor que o sistema ' +
          'não reconhece. Abra esse cadastro e selecione uma das opções disponíveis.',
          [DescricaoCondicaoInvalida(candidato.Condicoes),
           IdentificacaoVinculo(candidato.OperacaoInternaDescricao,
             candidato.GrupoFiscalDescricao, candidato.RegraFiscalDescricao,
             candidato.InicioVigencia, candidato.Id)]));
      Continue;
    end;

    for k := 0 to High(candidato.Condicoes) do
      if OperacaoFiscalIbsCbsCondicoes.EhUniversal(candidato.Condicoes[k]) then
        if candidato = ARascunho then
          Analise.AdicionarApontamento(ratIsObservacaoOpcoes, Format(
            '%s permite %s.',
            [OperacaoFiscalIbsCbsCondicoes.DescricaoAtributo(
               candidato.Condicoes[k].Atributo),
             DescricaoAbrangenciaFrase(candidato.Condicoes[k].Atributo)]))
        else
          Analise.AdicionarApontamento(ratIsObservacaoOpcoes, Format(
            'A configuração "%s" aceita todas as opções de %s (%s).',
            [IdentificacaoVinculo(candidato.OperacaoInternaDescricao,
               candidato.GrupoFiscalDescricao, candidato.RegraFiscalDescricao,
               candidato.InicioVigencia, candidato.Id),
             OperacaoFiscalIbsCbsCondicoes.DescricaoAtributo(
               candidato.Condicoes[k].Atributo),
             DescricaoAbrangencia(candidato.Condicoes[k].Atributo)]));

    regra := ObterRegra(candidato.RegraFiscalId, RegrasRepo, Cache);
    if regra = nil then
    begin
      Analise.AdicionarApontamento(ratIsRegraAusente, Format(
        'A configuração "%s" está associada a uma Regra Fiscal que não foi ' +
        'encontrada. Abra esse cadastro e selecione a regra correspondente.',
        [IdentificacaoVinculo(candidato.OperacaoInternaDescricao,
           candidato.GrupoFiscalDescricao, candidato.RegraFiscalDescricao,
           candidato.InicioVigencia, candidato.Id)]));
      Continue;
    end;

    SetLength(validos, Length(validos) + 1);
    validos[High(validos)].Candidato := candidato;
    validos[High(validos)].Regra := regra;
    MascarasDasCondicoes(candidato.Condicoes, validos[High(validos)].Hipotese);
  end;

  for i := 0 to High(validos) do
    for j := i + 1 to High(validos) do
    begin
      if not HipoteseIntersecaoNaoVazia(validos[i].Hipotese, validos[j].Hipotese) then
        Continue;

      if RespostasEquivalentes(validos[i].Regra, validos[j].Regra) then
        Analise.AdicionarApontamento(ratIsDuplicidade, Format(
          'As configurações "%s" e "%s" podem atender à mesma operação e ' +
          'produzir o mesmo resultado tributário. Confira se ambas são necessárias.',
          [IdentificacaoVinculo(validos[i].Candidato.OperacaoInternaDescricao,
             validos[i].Candidato.GrupoFiscalDescricao,
             validos[i].Candidato.RegraFiscalDescricao,
             validos[i].Candidato.InicioVigencia,
             validos[i].Candidato.Id),
           IdentificacaoVinculo(validos[j].Candidato.OperacaoInternaDescricao,
             validos[j].Candidato.GrupoFiscalDescricao,
             validos[j].Candidato.RegraFiscalDescricao,
             validos[j].Candidato.InicioVigencia,
             validos[j].Candidato.Id)]))
      // Hipotese contida na outra nao sinaliza conflito, por paridade com o IBS/CBS (limitacao conhecida).
      else if (not HipoteseContida(validos[i].Hipotese, validos[j].Hipotese)) and
        (not HipoteseContida(validos[j].Hipotese, validos[i].Hipotese)) then
        Analise.AdicionarApontamento(ratIsConflito, Format(
          'As configurações "%s" e "%s" podem atender à mesma operação, mas ' +
          'indicar resultados tributários diferentes. As regras de preferência ' +
          'podem não resolver essa combinação. Revise as condições e as regras ' +
          'fiscais envolvidas para definir o tratamento desejado.',
          [IdentificacaoVinculo(validos[i].Candidato.OperacaoInternaDescricao,
             validos[i].Candidato.GrupoFiscalDescricao,
             validos[i].Candidato.RegraFiscalDescricao,
             validos[i].Candidato.InicioVigencia,
             validos[i].Candidato.Id),
           IdentificacaoVinculo(validos[j].Candidato.OperacaoInternaDescricao,
             validos[j].Candidato.GrupoFiscalDescricao,
             validos[j].Candidato.RegraFiscalDescricao,
             validos[j].Candidato.InicioVigencia,
             validos[j].Candidato.Id)]));
    end;
end;

{ ResolverRegraFiscalIsService }

constructor ResolverRegraFiscalIsService.Create(
  OperacoesFiscaisIsRepo: IOperacoesFiscaisIsRepository;
  RegrasFiscaisIsRepo: IRegrasFiscaisIsRepository
);
begin
  FOperacoesFiscaisIsRepo := OperacoesFiscaisIsRepo;
  FRegrasFiscaisIsRepo := RegrasFiscaisIsRepo;
end;

function ResolverRegraFiscalIsService.Executar(
  const Input: ResolverRegraFiscalIsInput): ResolverRegraFiscalIsResult;
var
  candidatos: OperacaoFiscalIsEtdList;
  especificos, padrao: TList;
  cache: TStringList;
begin
  // Contrato de entrada: CreateParaAnalise produz apenas placeholders de fato
  // para a analise de configuracao. Consumi-la como determinacao trataria um
  // "desconhecido" de analise como fato real; a marcacao e rejeitada aqui,
  // antes de qualquer consulta ao repositorio.
  if Input.SomenteAnalise then
    raise Exception.Create(
      'ResolverRegraFiscalIsService.Executar: a entrada foi criada por ' +
      'CreateParaAnalise e e restrita a Analisar. A determinacao exige a ' +
      'entrada criada por ResolverRegraFiscalIsInput.Create com os tres ' +
      'fatos da ocorrencia.');

  candidatos := nil;
  especificos := TList.Create;
  padrao := TList.Create;
  cache := TStringList.Create;
  cache.CaseSensitive := True;

  try
    candidatos := FOperacoesFiscaisIsRepo.GetByOpInternaGrupoFiscal(
      Input.OperacaoInternaId,
      Input.GrupoFiscalId,
      Input.EmpresaId,
      Input.Data);

    SepararCandidatos(candidatos, especificos, padrao);
    Result := ResolverComFatos(Input, especificos, padrao,
      FRegrasFiscaisIsRepo, cache);

  finally
    LiberarRegras(cache);
    cache.Free;
    padrao.Free;
    especificos.Free;
    if Assigned(candidatos) then
      candidatos.Free;
  end;
end;

function ResolverRegraFiscalIsService.Analisar(
  const Input: ResolverRegraFiscalIsInput): ResolverRegraFiscalIsAnalise;
var
  candidatos: OperacaoFiscalIsEtdList;
  especificos, padrao: TList;
  cache: TStringList;
  analise: ResolverRegraFiscalIsAnalise;
  rascunho: OperacaoFiscalIsEtd;
  idRascunho: string;
  i: Integer;
begin
  candidatos := nil;
  especificos := TList.Create;
  padrao := TList.Create;
  cache := TStringList.Create;
  cache.CaseSensitive := True;

  try
    candidatos := FOperacoesFiscaisIsRepo.GetByOpInternaGrupoFiscal(
      Input.OperacaoInternaId,
      Input.GrupoFiscalId,
      Input.EmpresaId,
      Input.Data);

    // A analise reflete o estado corrente da tela: o rascunho substitui o
    // vinculo persistido de mesmo Id, sem que a lista passe a possuir o objeto.
    rascunho := Input.CandidatoRascunho;
    if Assigned(rascunho) then
    begin
      idRascunho := Trim(rascunho.Id);
      if (idRascunho <> '') and Assigned(candidatos) then
        for i := candidatos.Count - 1 downto 0 do
          if Trim(OperacaoFiscalIsEtd(candidatos[i]).Id) = idRascunho then
            // A lista possui seus itens; Delete libera o persistido substituido.
            candidatos.Delete(i);
    end;

    SepararCandidatos(candidatos, especificos, padrao);

    if Assigned(rascunho) then
    begin
      // O rascunho pertence ao chamador; as listas de escopo nao possuem itens.
      if rascunho.GrupoFiscalId.IsNull or
        (Trim(rascunho.GrupoFiscalId.ToText('')) = '') then
        padrao.Add(rascunho)
      else
        especificos.Add(rascunho);
    end;

    analise := ResolverRegraFiscalIsAnalise.Create;
    try
      AnalisarEscopo(especificos, Input.CandidatoRascunho, analise,
        FRegrasFiscaisIsRepo, cache);
      AnalisarEscopo(padrao, Input.CandidatoRascunho, analise,
        FRegrasFiscaisIsRepo, cache);
    except
      analise.Free;
      raise;
    end;

    Result := analise;

  finally
    LiberarRegras(cache);
    cache.Free;
    padrao.Free;
    especificos.Free;
    if Assigned(candidatos) then
      candidatos.Free;
  end;
end;

end.
