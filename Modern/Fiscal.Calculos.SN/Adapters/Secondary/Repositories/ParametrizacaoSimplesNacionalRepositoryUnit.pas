unit ParametrizacaoSimplesNacionalRepositoryUnit;

// Java: sem classe correspondente; adaptador de producao da Port A

interface

uses
  SysUtils,
  IDataBaseConnectionUnit,
  ParametrizacaoSimplesNacionalUnit,
  IParametrizacaoSimplesNacionalRepositoryUnit,
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  StringNullableUnit,
  BooleanNullableUnit,
  VocabularioRegimeSimplesEnumUnit,
  CodigoRegimeApuracaoSimplesEnumUnit,
  DestinoValorSimplesNullableUnit,
  TipoReceitaBrutaSimplesUnit,
  RegimeApuracaoSimplesUnit,
  EnquadramentoRegimeSimplesUnit,
  TipoDfeCalculoSimplesUnit,
  AtividadeSimplesNacionalUnit,
  TipoDfeAtividadeSimplesNacionalUnit,
  TransicaoAliquotaCompraGovSimplesUnit;

type
  EParametrizacaoSimplesNacionalCarga = class(Exception);

  ParametrizacaoSimplesNacionalRepository = class(TInterfacedObject,
    IParametrizacaoSimplesNacionalRepository)
  private
    FConnection: IDatabaseConnection;
    function LerVersaoCarga: Integer;
    function LerTiposReceita: TipoReceitaBrutaSimplesArray;
    function LerRegimes: RegimeApuracaoSimplesArray;
    function LerEnquadramentos: EnquadramentoRegimeSimplesArray;
    function LerTiposDfeCalculo: TipoDfeCalculoSimplesArray;
    function LerAtividades: AtividadeSimplesNacionalArray;
    function LerTiposDfeAtividade: TipoDfeAtividadeSimplesNacionalArray;
    function LerTransicoes: TransicaoAliquotaCompraGovSimplesArray;
  public
    constructor Create(const ADatabaseConnection: IDatabaseConnection);
    function Carregar: ParametrizacaoSimplesNacional;
    class function VersaoDeValor(AValor: Double; AEncontrado: Boolean): Integer;
    class procedure ValidarVersaoCarga(AVersao: Integer);
    class procedure ExigirVersaoEstavel(AAntes, ADepois: Integer);
    class function ConverterVocabulario(const ATexto: StringNullable;
      out AInformado: Boolean): VocabularioRegimeSimplesEnum;
    class function ConverterVocabularioObrigatorio(
      const ATexto: string): VocabularioRegimeSimplesEnum;
    class function ConverterCodigoRegime(
      const ATexto: string): CodigoRegimeApuracaoSimplesEnum;
    class function ConverterDestino(
      const ATexto: StringNullable): DestinoValorSimplesNullable;
    class function ConverterFlagNulavel(
      const AValor: IntegerNullable): BooleanNullable;
    class function ConverterFlag(AValor: Integer): Boolean;
  end;

implementation

uses
  QueryResultUnit,
  ParameterValueUnit,
  DecimalCalculoUnit,
  DestinoValorSimplesEnumUnit;

const
  CHAVE_VERSAO_CARGA = 'rtc_versao_calculadora';

constructor ParametrizacaoSimplesNacionalRepository.Create(
  const ADatabaseConnection: IDatabaseConnection);
begin
  inherited Create;
  FConnection := ADatabaseConnection;
end;

function ParametrizacaoSimplesNacionalRepository.Carregar:
  ParametrizacaoSimplesNacional;
var
  VersaoAntes, VersaoDepois: Integer;
  TiposReceita: TipoReceitaBrutaSimplesArray;
  Regimes: RegimeApuracaoSimplesArray;
  Enquadramentos: EnquadramentoRegimeSimplesArray;
  TiposDfeCalculo: TipoDfeCalculoSimplesArray;
  Atividades: AtividadeSimplesNacionalArray;
  TiposDfeAtividade: TipoDfeAtividadeSimplesNacionalArray;
  Transicoes: TransicaoAliquotaCompraGovSimplesArray;
begin
  VersaoAntes := LerVersaoCarga;
  ValidarVersaoCarga(VersaoAntes);

  TiposReceita := LerTiposReceita;
  Regimes := LerRegimes;
  Enquadramentos := LerEnquadramentos;
  TiposDfeCalculo := LerTiposDfeCalculo;
  Atividades := LerAtividades;
  TiposDfeAtividade := LerTiposDfeAtividade;
  Transicoes := LerTransicoes;

  VersaoDepois := LerVersaoCarga;
  ExigirVersaoEstavel(VersaoAntes, VersaoDepois);

  Result := ParametrizacaoSimplesNacional.Create(VersaoAntes, TiposReceita,
    Regimes, Enquadramentos, TiposDfeCalculo, Atividades, TiposDfeAtividade,
    Transicoes);
end;

function ParametrizacaoSimplesNacionalRepository.LerVersaoCarga: Integer;
var
  Consulta: QueryResult;
begin
  Consulta := FConnection.CreateQuery(
    'SELECT VALUE1_F FROM CONFIG_SISTEMA WHERE CHAVE = :CHAVE AND COD_EMPRESA = 0',
    ParametersBuilder.Create(1).ByName('CHAVE', CHAVE_VERSAO_CARGA).Build());
  try
    if Consulta.IsEmpty then
      Result := VersaoDeValor(0, False)
    else
      Result := VersaoDeValor(Consulta.FieldAsDouble('VALUE1_F'), True);
  finally
    Consulta.Free;
  end;
end;

function ParametrizacaoSimplesNacionalRepository.LerTiposReceita:
  TipoReceitaBrutaSimplesArray;
var
  Consulta: QueryResult;
  Total: Integer;
  Vocabulario: VocabularioRegimeSimplesEnum;
  Informado: Boolean;
  Fim: DateNullable;
begin
  SetLength(Result, 0);
  Total := 0;
  Consulta := FConnection.CreateQuery(
    'SELECT TRBS_CD, TRBS_VOCABULARIO_REGIME, TRBS_DESCRICAO, ' +
    'TRBS_IN_COMPOE_RECEITA, TRBS_FATOR_RECEITA, ' +
    'TRBS_IN_PENDENTE_SUSPENSO, TRBS_IN_EXIGE_ALIQUOTA, ' +
    'TRBS_IN_VEDADO_NAO_TRIBUTAVEL, TRBS_IN_IS_COMPOE_RECEITA, ' +
    'TRBS_INICIO_VIGENCIA, TRBS_FIM_VIGENCIA ' +
    'FROM RTC_TIPO_RECEITA_BRUTA_SN ORDER BY TRBS_ID');
  try
    while not Consulta.Eof do
    begin
      if Total >= Length(Result) then
        SetLength(Result, Length(Result) + 10);

      Fim := Consulta.FieldAsDateNullable('TRBS_FIM_VIGENCIA');
      if not Fim.IsNull then
        Fim := DateNullable.Create(Trunc(Fim.Value));
      Vocabulario := ConverterVocabulario(
        Consulta.FieldAsStringNullable('TRBS_VOCABULARIO_REGIME'), Informado);

      Result[Total] := TipoReceitaBrutaSimples.Create(
        Consulta.FieldAsInteger('TRBS_CD'),
        Vocabulario,
        Informado,
        Consulta.FieldAsString('TRBS_DESCRICAO'),
        ConverterFlag(Consulta.FieldAsInteger('TRBS_IN_COMPOE_RECEITA')),
        DecimalCalculo.DeCurrency(Consulta.FieldAsCurrency('TRBS_FATOR_RECEITA')),
        ConverterFlag(Consulta.FieldAsInteger('TRBS_IN_PENDENTE_SUSPENSO')),
        ConverterFlag(Consulta.FieldAsInteger('TRBS_IN_EXIGE_ALIQUOTA')),
        ConverterFlag(Consulta.FieldAsInteger('TRBS_IN_VEDADO_NAO_TRIBUTAVEL')),
        ConverterFlag(Consulta.FieldAsInteger('TRBS_IN_IS_COMPOE_RECEITA')),
        Trunc(Consulta.FieldAsDateTime('TRBS_INICIO_VIGENCIA')),
        Fim);

      Inc(Total);
      Consulta.Next;
    end;

    SetLength(Result, Total);
  finally
    Consulta.Free;
  end;
end;

function ParametrizacaoSimplesNacionalRepository.LerRegimes:
  RegimeApuracaoSimplesArray;
var
  Consulta: QueryResult;
  Total: Integer;
  Fim: DateNullable;
begin
  SetLength(Result, 0);
  Total := 0;
  Consulta := FConnection.CreateQuery(
    'SELECT RASN_ID, RASN_CD, RASN_IN_CALCULA_TRIBUTOS, RASN_IN_GERA_IBS, ' +
    'RASN_DESTINO_DEVIDO, RASN_DESTINO_PENDENTE_SUSPENSO, ' +
    'RASN_INICIO_VIGENCIA, RASN_FIM_VIGENCIA ' +
    'FROM RTC_REGIME_APURACAO_SN ORDER BY RASN_ID');
  try
    while not Consulta.Eof do
    begin
      if Total >= Length(Result) then
        SetLength(Result, Length(Result) + 10);

      Fim := Consulta.FieldAsDateNullable('RASN_FIM_VIGENCIA');
      if not Fim.IsNull then
        Fim := DateNullable.Create(Trunc(Fim.Value));

      Result[Total] := RegimeApuracaoSimples.Create(
        Consulta.FieldAsInteger('RASN_ID'),
        ConverterCodigoRegime(Consulta.FieldAsString('RASN_CD')),
        ConverterFlag(Consulta.FieldAsInteger('RASN_IN_CALCULA_TRIBUTOS')),
        ConverterFlagNulavel(Consulta.FieldAsIntNullable('RASN_IN_GERA_IBS')),
        ConverterDestino(Consulta.FieldAsStringNullable('RASN_DESTINO_DEVIDO')),
        ConverterDestino(
          Consulta.FieldAsStringNullable('RASN_DESTINO_PENDENTE_SUSPENSO')),
        Trunc(Consulta.FieldAsDateTime('RASN_INICIO_VIGENCIA')),
        Fim);

      Inc(Total);
      Consulta.Next;
    end;

    SetLength(Result, Total);
  finally
    Consulta.Free;
  end;
end;

function ParametrizacaoSimplesNacionalRepository.LerEnquadramentos:
  EnquadramentoRegimeSimplesArray;
var
  Consulta: QueryResult;
  Total: Integer;
  Fim: DateNullable;
begin
  SetLength(Result, 0);
  Total := 0;
  Consulta := FConnection.CreateQuery(
    'SELECT ERSN_ID, ERSN_VOCABULARIO_REGIME, ERSN_CRT, ' +
    'ERSN_TPREGIMEIBSCBS, ERSN_OPSIMPNAC, ERSN_REGAPIBSCBSSN, ' +
    'ERSN_RASN_ID, ERSN_INICIO_VIGENCIA, ERSN_FIM_VIGENCIA ' +
    'FROM RTC_ENQUADRAMENTO_REGIME_SN ORDER BY ERSN_ID');
  try
    while not Consulta.Eof do
    begin
      if Total >= Length(Result) then
        SetLength(Result, Length(Result) + 10);

      Fim := Consulta.FieldAsDateNullable('ERSN_FIM_VIGENCIA');
      if not Fim.IsNull then
        Fim := DateNullable.Create(Trunc(Fim.Value));

      Result[Total] := EnquadramentoRegimeSimples.Create(
        Consulta.FieldAsInteger('ERSN_ID'),
        ConverterVocabularioObrigatorio(
          Consulta.FieldAsString('ERSN_VOCABULARIO_REGIME')),
        Consulta.FieldAsIntNullable('ERSN_CRT'),
        Consulta.FieldAsIntNullable('ERSN_TPREGIMEIBSCBS'),
        Consulta.FieldAsIntNullable('ERSN_OPSIMPNAC'),
        Consulta.FieldAsIntNullable('ERSN_REGAPIBSCBSSN'),
        Consulta.FieldAsInteger('ERSN_RASN_ID'),
        Trunc(Consulta.FieldAsDateTime('ERSN_INICIO_VIGENCIA')),
        Fim);

      Inc(Total);
      Consulta.Next;
    end;

    SetLength(Result, Total);
  finally
    Consulta.Free;
  end;
end;

function ParametrizacaoSimplesNacionalRepository.LerTiposDfeCalculo:
  TipoDfeCalculoSimplesArray;
var
  Consulta: QueryResult;
  Total: Integer;
  Fim: DateNullable;
begin
  SetLength(Result, 0);
  Total := 0;
  Consulta := FConnection.CreateQuery(
    'SELECT TDCS_TPDF_ID, TDCS_VOCABULARIO_REGIME, ' +
    'TDCS_CASAS_ALIQUOTA_CALCULO, TDCS_MAXIMO_ITENS, TDCS_IN_ADMITE_IS, ' +
    'TDCS_INICIO_VIGENCIA, TDCS_FIM_VIGENCIA ' +
    'FROM RTC_TIPO_DFE_CALCULO_SN ORDER BY TDCS_ID');
  try
    while not Consulta.Eof do
    begin
      if Total >= Length(Result) then
        SetLength(Result, Length(Result) + 10);

      Fim := Consulta.FieldAsDateNullable('TDCS_FIM_VIGENCIA');
      if not Fim.IsNull then
        Fim := DateNullable.Create(Trunc(Fim.Value));

      Result[Total] := TipoDfeCalculoSimples.Create(
        Consulta.FieldAsInteger('TDCS_TPDF_ID'),
        ConverterVocabularioObrigatorio(
          Consulta.FieldAsString('TDCS_VOCABULARIO_REGIME')),
        Consulta.FieldAsIntNullable('TDCS_CASAS_ALIQUOTA_CALCULO'),
        Consulta.FieldAsIntNullable('TDCS_MAXIMO_ITENS'),
        ConverterFlag(Consulta.FieldAsInteger('TDCS_IN_ADMITE_IS')),
        Trunc(Consulta.FieldAsDateTime('TDCS_INICIO_VIGENCIA')),
        Fim);

      Inc(Total);
      Consulta.Next;
    end;

    SetLength(Result, Total);
  finally
    Consulta.Free;
  end;
end;

function ParametrizacaoSimplesNacionalRepository.LerAtividades:
  AtividadeSimplesNacionalArray;
var
  Consulta: QueryResult;
  Total: Integer;
  Fim: DateNullable;
begin
  SetLength(Result, 0);
  Total := 0;
  Consulta := FConnection.CreateQuery(
    'SELECT ATSN_ID, ATSN_CATIVSN, ATSN_DESCRICAO, ' +
    'ATSN_ANEXO_SEM_FATOR_R, ATSN_ANEXO_COM_FATOR_R, ' +
    'ATSN_IN_NAO_TRIBUTAVEL, ATSN_INICIO_VIGENCIA, ATSN_FIM_VIGENCIA ' +
    'FROM RTC_ATIVIDADE_SIMPLES_NACIONAL ORDER BY ATSN_ID');
  try
    while not Consulta.Eof do
    begin
      if Total >= Length(Result) then
        SetLength(Result, Length(Result) + 10);

      Fim := Consulta.FieldAsDateNullable('ATSN_FIM_VIGENCIA');
      if not Fim.IsNull then
        Fim := DateNullable.Create(Trunc(Fim.Value));

      Result[Total] := AtividadeSimplesNacional.Create(
        Consulta.FieldAsInteger('ATSN_ID'),
        Consulta.FieldAsStringNullable('ATSN_CATIVSN'),
        Consulta.FieldAsString('ATSN_DESCRICAO'),
        Consulta.FieldAsStringNullable('ATSN_ANEXO_SEM_FATOR_R'),
        Consulta.FieldAsStringNullable('ATSN_ANEXO_COM_FATOR_R'),
        ConverterFlag(Consulta.FieldAsInteger('ATSN_IN_NAO_TRIBUTAVEL')),
        Trunc(Consulta.FieldAsDateTime('ATSN_INICIO_VIGENCIA')),
        Fim);

      Inc(Total);
      Consulta.Next;
    end;

    SetLength(Result, Total);
  finally
    Consulta.Free;
  end;
end;

function ParametrizacaoSimplesNacionalRepository.LerTiposDfeAtividade:
  TipoDfeAtividadeSimplesNacionalArray;
var
  Consulta: QueryResult;
  Total: Integer;
  Fim: DateNullable;
begin
  SetLength(Result, 0);
  Total := 0;
  Consulta := FConnection.CreateQuery(
    'SELECT TDAS_ATSN_ID, TDAS_TPDF_ID, TDAS_INICIO_VIGENCIA, ' +
    'TDAS_FIM_VIGENCIA FROM RTC_TIPO_DFE_ATIVIDADE_SN ORDER BY TDAS_ID');
  try
    while not Consulta.Eof do
    begin
      if Total >= Length(Result) then
        SetLength(Result, Length(Result) + 10);

      Fim := Consulta.FieldAsDateNullable('TDAS_FIM_VIGENCIA');
      if not Fim.IsNull then
        Fim := DateNullable.Create(Trunc(Fim.Value));

      Result[Total] := TipoDfeAtividadeSimplesNacional.Create(
        Consulta.FieldAsInteger('TDAS_ATSN_ID'),
        Consulta.FieldAsInteger('TDAS_TPDF_ID'),
        Trunc(Consulta.FieldAsDateTime('TDAS_INICIO_VIGENCIA')),
        Fim);

      Inc(Total);
      Consulta.Next;
    end;

    SetLength(Result, Total);
  finally
    Consulta.Free;
  end;
end;

function ParametrizacaoSimplesNacionalRepository.LerTransicoes:
  TransicaoAliquotaCompraGovSimplesArray;
var
  Consulta: QueryResult;
  Total: Integer;
  Fim: DateNullable;
begin
  SetLength(Result, 0);
  Total := 0;
  Consulta := FConnection.CreateQuery(
    'SELECT TACG_FATOR, TACG_INICIO_VIGENCIA, TACG_FIM_VIGENCIA ' +
    'FROM RTC_TRANSICAO_ALIQ_CMPR_GOV_SN ORDER BY TACG_ID');
  try
    while not Consulta.Eof do
    begin
      if Total >= Length(Result) then
        SetLength(Result, Length(Result) + 10);

      Fim := Consulta.FieldAsDateNullable('TACG_FIM_VIGENCIA');
      if not Fim.IsNull then
        Fim := DateNullable.Create(Trunc(Fim.Value));

      Result[Total] := TransicaoAliquotaCompraGovSimples.Create(
        DecimalCalculo.DeCurrency(Consulta.FieldAsCurrency('TACG_FATOR')),
        Trunc(Consulta.FieldAsDateTime('TACG_INICIO_VIGENCIA')),
        Fim);

      Inc(Total);
      Consulta.Next;
    end;

    SetLength(Result, Total);
  finally
    Consulta.Free;
  end;
end;

class function ParametrizacaoSimplesNacionalRepository.VersaoDeValor(
  AValor: Double; AEncontrado: Boolean): Integer;
begin
  if not AEncontrado then
  begin
    Result := 0;
    Exit;
  end;

  if Abs(AValor - Round(AValor)) > 0.000001 then
    raise EParametrizacaoSimplesNacionalCarga.Create(
      'Versao da carga da calculadora nao inteira no ERP.');
  Result := Round(AValor);
end;

class procedure ParametrizacaoSimplesNacionalRepository.ValidarVersaoCarga(
  AVersao: Integer);
begin
  if AVersao = VERSAO_CARGA_SIMPLES_SUPORTADA then
    Exit;

  if AVersao = 0 then
    raise EParametrizacaoSimplesNacionalCarga.Create(
      'Versao da calculadora ausente no ERP.');

  raise EParametrizacaoSimplesNacionalCarga.CreateFmt(
    'Versao %d da calculadora diferente da suportada %d.',
    [AVersao, VERSAO_CARGA_SIMPLES_SUPORTADA]);
end;

class procedure ParametrizacaoSimplesNacionalRepository.ExigirVersaoEstavel(
  AAntes, ADepois: Integer);
begin
  if AAntes <> ADepois then
    raise EParametrizacaoSimplesNacionalCarga.Create(
      'Versao da carga da calculadora alterada durante a leitura.');
end;

class function ParametrizacaoSimplesNacionalRepository.ConverterVocabulario(
  const ATexto: StringNullable;
  out AInformado: Boolean): VocabularioRegimeSimplesEnum;
begin
  AInformado := ATexto.HasValue;
  if not AInformado then
  begin
    Result := vrsCrt;
    Exit;
  end;

  if ATexto.Value = 'CRT' then
    Result := vrsCrt
  else if ATexto.Value = 'NFSE' then
    Result := vrsOpSimpNac
  else
    raise EParametrizacaoSimplesNacionalCarga.CreateFmt(
      'Vocabulario de regime desconhecido na carga: %s.', [ATexto.Value]);
end;

class function ParametrizacaoSimplesNacionalRepository.
  ConverterVocabularioObrigatorio(
  const ATexto: string): VocabularioRegimeSimplesEnum;
var
  Informado: Boolean;
begin
  Result := ConverterVocabulario(StringNullable.Create(ATexto), Informado);
end;

class function ParametrizacaoSimplesNacionalRepository.ConverterCodigoRegime(
  const ATexto: string): CodigoRegimeApuracaoSimplesEnum;
begin
  if ATexto = 'SN_PLENO' then
    Result := craSnPleno
  else if ATexto = 'SN_SUBLIMITE' then
    Result := craSnSublimite
  else if ATexto = 'PENDENTE' then
    Result := craPendente
  else if ATexto = 'PENDENTE_SUBLIMITE' then
    Result := craPendenteSublimite
  else if ATexto = 'SOMENTE_RECEITA' then
    Result := craSomenteReceita
  else
    raise EParametrizacaoSimplesNacionalCarga.CreateFmt(
      'Codigo de regime desconhecido em RASN_CD: %s.', [ATexto]);
end;

class function ParametrizacaoSimplesNacionalRepository.ConverterDestino(
  const ATexto: StringNullable): DestinoValorSimplesNullable;
begin
  if not ATexto.HasValue then
  begin
    Result := DestinoValorSimplesNullable.Nulo;
    Exit;
  end;

  if ATexto.Value = 'DEVIDO' then
    Result := DestinoValorSimplesNullable.Create(dvsDevido)
  else if ATexto.Value = 'PENDENTE_SUSPENSO' then
    Result := DestinoValorSimplesNullable.Create(dvsPendenteSuspenso)
  else if ATexto.Value = 'ZERO' then
    Result := DestinoValorSimplesNullable.Create(dvsZero)
  else
    raise EParametrizacaoSimplesNacionalCarga.CreateFmt(
      'Destino de valor desconhecido em RASN_DESTINO_*: %s.', [ATexto.Value]);
end;

class function ParametrizacaoSimplesNacionalRepository.ConverterFlagNulavel(
  const AValor: IntegerNullable): BooleanNullable;
begin
  if AValor.IsNull then
    Result := BooleanNullable.NullInstance
  else
    Result := BooleanNullable.Create(ConverterFlag(AValor.Value));
end;

class function ParametrizacaoSimplesNacionalRepository.ConverterFlag(
  AValor: Integer): Boolean;
begin
  if AValor = 0 then
    Result := False
  else if AValor = 1 then
    Result := True
  else
    raise EParametrizacaoSimplesNacionalCarga.CreateFmt(
      'Flag invalida na carga do Simples Nacional: %d.', [AValor]);
end;

end.