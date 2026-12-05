unit ParametroCalculoSimplesServiceUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/service/ParametroCalculoSimplesService.java

interface

uses
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  StringNullableUnit,
  DecimalCalculoNullableUnit,
  VocabularioRegimeSimplesEnumUnit,
  TipoReceitaBrutaSimplesUnit,
  RegimeApuracaoSimplesUnit,
  EnquadramentoRegimeSimplesUnit,
  TipoDfeCalculoSimplesUnit,
  AtividadeSimplesNacionalUnit,
  TipoDfeAtividadeSimplesNacionalUnit,
  TipoDfeSimplesUnit,
  TransicaoAliquotaCompraGovSimplesUnit,
  ParametrizacaoSimplesNacionalUnit,
  IClassificacaoTributariaSimplesRepositoryUnit;

type
  ParametroCalculoSimplesService = class(TObject)
  private
    FParametrizacao: ParametrizacaoSimplesNacional;
    FClassificacao: IClassificacaoTributariaSimplesRepository;
  public
    constructor Create(const AParametrizacao: ParametrizacaoSimplesNacional;
      const AClassificacao: IClassificacaoTributariaSimplesRepository);
    // Java: TipoReceitaBrutaSimplesRepository.buscarVigentesPorCodigoEVocabulario
    function TipoReceitaBruta(ACodigo: Integer;
      AVocabulario: VocabularioRegimeSimplesEnum; AData: TDateTime;
      out ATipoReceita: TipoReceitaBrutaSimples): Boolean;
    // Java: EnquadramentoRegimeSimplesRepository.buscarEnquadramentosVigentes
    function Enquadramento(AVocabulario: VocabularioRegimeSimplesEnum;
      const ACrt, ATpRegimeIbsCbs: IntegerNullable; AData: TDateTime;
      out ARegime: RegimeApuracaoSimples): Boolean;
    // Java: RegimeApuracaoSimplesRepository (linha vigente por identificador)
    function Regime(AId: Integer; AData: TDateTime;
      out ARegime: RegimeApuracaoSimples): Boolean;
    // Java: TipoDfeCalculoSimplesRepository.buscarVigentes
    function TipoDfeCalculo(ATpDoc: Integer; AData: TDateTime;
      out ATipoDfeCalculo: TipoDfeCalculoSimples): Boolean;
    // Java: TipoDfeCalculoSimplesRepository.buscarSiglaVigentePorId
    function SiglaTipoDfe(ATpDoc: Integer; AData: TDateTime): StringNullable;
    // Java: TipoDfeCalculoSimplesRepository.contarSemTratamentoCalculadoraVigentes
    function TipoDfeSemTratamento(ATpDoc: Integer; AData: TDateTime): Boolean;
    // Java: AtividadeSimplesCalculoRepository.buscarVigentesPorCAtivSN
    function Atividades(const ACAtivSN: string;
      AData: TDateTime): AtividadeSimplesNacionalArray;
    // Java: AtividadeSimplesCalculoRepository.contarVinculosComTpDoc
    function AtividadeAdmitida(AAtividadeId, ATpDoc: Integer;
      AData: TDateTime): Boolean;
    // Java: ParametroCalculoSimplesService.buscarFatorTransicaoCompraGov
    // Java: TransicaoAliquotaCompraGovSimplesRepository.buscarVigentes
    function FatorTransicao(AData: TDateTime): DecimalCalculoNullable;
  end;

implementation

function Vigente(AInicio: TDateTime; const AFim: DateNullable;
  AData: TDateTime): Boolean;
begin
  Result := (Trunc(AInicio) <= Trunc(AData)) and
    (AFim.IsNull or (Trunc(AData) <= Trunc(AFim.Value)));
end;

constructor ParametroCalculoSimplesService.Create(
  const AParametrizacao: ParametrizacaoSimplesNacional;
  const AClassificacao: IClassificacaoTributariaSimplesRepository);
begin
  inherited Create;
  FParametrizacao := AParametrizacao;
  FClassificacao := AClassificacao;
end;

function ParametroCalculoSimplesService.TipoReceitaBruta(ACodigo: Integer;
  AVocabulario: VocabularioRegimeSimplesEnum; AData: TDateTime;
  out ATipoReceita: TipoReceitaBrutaSimples): Boolean;
var
  Tipos: TipoReceitaBrutaSimplesArray;
  Tipo: TipoReceitaBrutaSimples;
  Melhor: TipoReceitaBrutaSimples;
  Encontrado: Boolean;
  I: Integer;
begin
  Encontrado := False;
  Tipos := FParametrizacao.TiposReceita;
  for I := 0 to High(Tipos) do
  begin
    Tipo := Tipos[I];
    if (Tipo.Codigo <> ACodigo) or
      (not Vigente(Tipo.InicioVigencia, Tipo.FimVigencia, AData)) then
      Continue;
    if Tipo.VocabularioInformado and (Tipo.Vocabulario <> AVocabulario) then
      Continue;
    if not Encontrado then
    begin
      Melhor := Tipo;
      Encontrado := True;
    end
    else if (Tipo.VocabularioInformado and not Melhor.VocabularioInformado) or
      ((Tipo.VocabularioInformado = Melhor.VocabularioInformado) and
        (Tipo.InicioVigencia > Melhor.InicioVigencia)) then
      Melhor := Tipo;
  end;

  Result := Encontrado;
  if Encontrado then
    ATipoReceita := Melhor;
end;

function ParametroCalculoSimplesService.Enquadramento(
  AVocabulario: VocabularioRegimeSimplesEnum;
  const ACrt, ATpRegimeIbsCbs: IntegerNullable; AData: TDateTime;
  out ARegime: RegimeApuracaoSimples): Boolean;
var
  Enquadramentos: EnquadramentoRegimeSimplesArray;
  EnquadramentoAtual: EnquadramentoRegimeSimples;
  Melhor: EnquadramentoRegimeSimples;
  RegimeVigente: RegimeApuracaoSimples;
  Encontrado: Boolean;
  I: Integer;
begin
  Encontrado := False;
  Enquadramentos := FParametrizacao.Enquadramentos;
  for I := 0 to High(Enquadramentos) do
  begin
    EnquadramentoAtual := Enquadramentos[I];
    if (EnquadramentoAtual.Vocabulario <> AVocabulario) or
      (not EnquadramentoAtual.Crt.IsEqualTo(ACrt)) or
      (not EnquadramentoAtual.TpRegimeIbsCbs.IsEqualTo(ATpRegimeIbsCbs)) or
      (not EnquadramentoAtual.OpSimpNac.IsNull) or
      (not EnquadramentoAtual.RegAp.IsNull) or
      (not Vigente(EnquadramentoAtual.InicioVigencia,
        EnquadramentoAtual.FimVigencia, AData)) or
      (not Regime(EnquadramentoAtual.RegimeId, AData, RegimeVigente)) then
      Continue;
    if not Encontrado then
    begin
      Melhor := EnquadramentoAtual;
      ARegime := RegimeVigente;
      Encontrado := True;
    end
    else if EnquadramentoAtual.InicioVigencia > Melhor.InicioVigencia then
    begin
      Melhor := EnquadramentoAtual;
      ARegime := RegimeVigente;
    end;
  end;

  Result := Encontrado;
end;

function ParametroCalculoSimplesService.Regime(AId: Integer;
  AData: TDateTime; out ARegime: RegimeApuracaoSimples): Boolean;
var
  Regimes: RegimeApuracaoSimplesArray;
  RegimeAtual: RegimeApuracaoSimples;
  Encontrado: Boolean;
  I: Integer;
begin
  Encontrado := False;
  Regimes := FParametrizacao.Regimes;
  for I := 0 to High(Regimes) do
  begin
    RegimeAtual := Regimes[I];
    if (RegimeAtual.Id <> AId) or
      (not Vigente(RegimeAtual.InicioVigencia, RegimeAtual.FimVigencia,
        AData)) then
      Continue;
    if not Encontrado then
    begin
      ARegime := RegimeAtual;
      Encontrado := True;
    end
    else if RegimeAtual.InicioVigencia > ARegime.InicioVigencia then
      ARegime := RegimeAtual;
  end;

  Result := Encontrado;
end;

function ParametroCalculoSimplesService.TipoDfeCalculo(ATpDoc: Integer;
  AData: TDateTime;
  out ATipoDfeCalculo: TipoDfeCalculoSimples): Boolean;
var
  TiposDfe: TipoDfeSimplesArray;
  TiposCalculo: TipoDfeCalculoSimplesArray;
  TipoDfe: TipoDfeSimples;
  TipoCalculo: TipoDfeCalculoSimples;
  Encontrado: Boolean;
  I, J: Integer;
begin
  Encontrado := False;
  TiposDfe := FClassificacao.BuscarTiposDfeVigentes(ATpDoc, AData);
  TiposCalculo := FParametrizacao.TiposDfeCalculo;
  for I := 0 to High(TiposDfe) do
  begin
    TipoDfe := TiposDfe[I];
    for J := 0 to High(TiposCalculo) do
    begin
      TipoCalculo := TiposCalculo[J];
      if (TipoCalculo.TipoDfeId <> TipoDfe.Id) or
        (not Vigente(TipoCalculo.InicioVigencia, TipoCalculo.FimVigencia,
          AData)) then
        Continue;
      if not Encontrado then
      begin
        ATipoDfeCalculo := TipoCalculo;
        Encontrado := True;
      end
      else if TipoCalculo.InicioVigencia > ATipoDfeCalculo.InicioVigencia then
        ATipoDfeCalculo := TipoCalculo;
    end;
  end;

  Result := Encontrado;
end;

function ParametroCalculoSimplesService.SiglaTipoDfe(ATpDoc: Integer;
  AData: TDateTime): StringNullable;
var
  TiposDfe: TipoDfeSimplesArray;
begin
  TiposDfe := FClassificacao.BuscarTiposDfeVigentes(ATpDoc, AData);
  if Length(TiposDfe) = 0 then
    Result := StringNullable.NullInstance
  else
    Result := StringNullable.Create(TiposDfe[0].Sigla);
end;

function ParametroCalculoSimplesService.TipoDfeSemTratamento(ATpDoc: Integer;
  AData: TDateTime): Boolean;
var
  TiposDfe: TipoDfeSimplesArray;
  I: Integer;
begin
  Result := False;
  TiposDfe := FClassificacao.BuscarTiposDfeVigentes(ATpDoc, AData);
  for I := 0 to High(TiposDfe) do
    if not TiposDfe[I].PossuiTratamentoCalculadora then
    begin
      Result := True;
      Exit;
    end;
end;

function ParametroCalculoSimplesService.Atividades(const ACAtivSN: string;
  AData: TDateTime): AtividadeSimplesNacionalArray;
var
  AtividadesParametro: AtividadeSimplesNacionalArray;
  Atividade: AtividadeSimplesNacional;
  Posicao, I: Integer;
begin
  SetLength(Result, 0);
  AtividadesParametro := FParametrizacao.Atividades;
  for I := 0 to High(AtividadesParametro) do
  begin
    Atividade := AtividadesParametro[I];
    if Atividade.Codigo.IsNull or (Atividade.Codigo.Value <> ACAtivSN) or
      (not Vigente(Atividade.InicioVigencia, Atividade.FimVigencia, AData)) then
      Continue;
    Posicao := Length(Result);
    SetLength(Result, Posicao + 1);
    while (Posicao > 0) and
      (Result[Posicao - 1].InicioVigencia < Atividade.InicioVigencia) do
    begin
      Result[Posicao] := Result[Posicao - 1];
      Dec(Posicao);
    end;
    Result[Posicao] := Atividade;
  end;
end;

function ParametroCalculoSimplesService.AtividadeAdmitida(
  AAtividadeId, ATpDoc: Integer; AData: TDateTime): Boolean;
var
  TiposDfe: TipoDfeSimplesArray;
  Vinculos: TipoDfeAtividadeSimplesNacionalArray;
  TipoDfe: TipoDfeSimples;
  Vinculo: TipoDfeAtividadeSimplesNacional;
  I, J: Integer;
begin
  Result := False;
  TiposDfe := FClassificacao.BuscarTiposDfeVigentes(ATpDoc, AData);
  Vinculos := FParametrizacao.TiposDfeAtividade;
  for I := 0 to High(TiposDfe) do
  begin
    TipoDfe := TiposDfe[I];
    for J := 0 to High(Vinculos) do
    begin
      Vinculo := Vinculos[J];
      if (Vinculo.AtividadeId = AAtividadeId) and
        (Vinculo.TipoDfeId = TipoDfe.Id) and
        Vigente(Vinculo.InicioVigencia, Vinculo.FimVigencia, AData) then
      begin
        Result := True;
        Exit;
      end;
    end;
  end;
end;

function ParametroCalculoSimplesService.FatorTransicao(
  AData: TDateTime): DecimalCalculoNullable;
var
  Transicoes: TransicaoAliquotaCompraGovSimplesArray;
  Transicao, Melhor: TransicaoAliquotaCompraGovSimples;
  Encontrado: Boolean;
  I: Integer;
begin
  Encontrado := False;
  Transicoes := FParametrizacao.Transicoes;
  for I := 0 to High(Transicoes) do
  begin
    Transicao := Transicoes[I];
    if not Vigente(Transicao.InicioVigencia, Transicao.FimVigencia, AData) then
      Continue;
    if (not Encontrado) or (Transicao.InicioVigencia > Melhor.InicioVigencia) then
    begin
      Melhor := Transicao;
      Encontrado := True;
    end;
  end;

  if Encontrado then
    Result := DecimalCalculoNullable.Create(Melhor.Fator)
  else
    Result := DecimalCalculoNullable.Nulo;
end;

end.
