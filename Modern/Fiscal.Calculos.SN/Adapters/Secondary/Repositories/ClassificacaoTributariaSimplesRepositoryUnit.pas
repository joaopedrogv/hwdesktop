unit ClassificacaoTributariaSimplesRepositoryUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/repository/ClassificacaoTributariaSimplesRepository.java
// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/repository/TipoDfeCalculoSimplesRepository.java

interface

uses
  IDataBaseConnectionUnit,
  ClassificacaoTributariaSimplesUnit,
  TipoDfeSimplesUnit,
  IClassificacaoTributariaSimplesRepositoryUnit;

type
  ClassificacaoTributariaSimplesRepository = class(TInterfacedObject,
    IClassificacaoTributariaSimplesRepository)
  private
    FConnection: IDatabaseConnection;
  public
    constructor Create(const ADatabaseConnection: IDatabaseConnection);

    function BuscarVigentes(const AClassTrib: string;
      AData: TDateTime): ClassificacaoTributariaSimplesArray;
    function ContarVinculosComTpDoc(AClassificacaoId, ATpDoc: Integer;
      AData: TDateTime): Integer;
    function ContarTratamentosNaoImplementados(const AClassTrib: string;
      AData: TDateTime): Integer;
    function BuscarTiposDfeVigentes(ATpDoc: Integer;
      AData: TDateTime): TipoDfeSimplesArray;
  end;

implementation

uses
  QueryResultUnit,
  ParameterValueUnit,
  TipoTributoEnumUnit;

const
  // CLTR_CD é CHAR(6): o IBX recusa parâmetro maior em vez de retornar vazio.
  CLASSIFICACAO_TRIBUTARIA_CODIGO_MAXIMO = 6;

constructor ClassificacaoTributariaSimplesRepository.Create(
  const ADatabaseConnection: IDatabaseConnection);
begin
  inherited Create;
  FConnection := ADatabaseConnection;
end;

function ClassificacaoTributariaSimplesRepository.BuscarVigentes(
  const AClassTrib: string;
  AData: TDateTime): ClassificacaoTributariaSimplesArray;
var
  Consulta: QueryResult;
  Data: TDateTime;
  Total: Integer;
begin
  SetLength(Result, 0);
  if Length(AClassTrib) > CLASSIFICACAO_TRIBUTARIA_CODIGO_MAXIMO then
    Exit;

  Data := Trunc(AData);
  Total := 0;

  Consulta := FConnection.CreateQuery(
    'SELECT CT.CLTR_ID, CT.CLTR_CD, CT.CLTR_TPRBSN, ' +
    '       CT.CLTR_INICIO_VIGENCIA, CT.CLTR_FIM_VIGENCIA ' +
    'FROM RTC_CLASSIFICACAO_TRIBUTARIA CT ' +
    'WHERE CT.CLTR_CD = :CODIGO ' +
    'AND :DATA BETWEEN CT.CLTR_INICIO_VIGENCIA AND ' +
    '    COALESCE(CT.CLTR_FIM_VIGENCIA, :DATA) ' +
    'AND CT.CLTR_SITR_ID IN (' +
    '    SELECT TST.TRST_SITR_ID ' +
    '    FROM RTC_TRIBUTO_SITUACAO_TRIBUTARIA TST ' +
    '    WHERE TST.TIPO_TRIBUTO = :TIPO_TRIBUTO) ' +
    'ORDER BY CT.CLTR_INICIO_VIGENCIA DESC',
    ParametersBuilder.Create(3)
      .ByName('CODIGO', AClassTrib)
      .ByName('DATA', Data)
      .ByName('TIPO_TRIBUTO', Ord(tbtCBS))
      .Build()
  );
  try
    while not Consulta.Eof do
    begin
      if Total >= Length(Result) then
        SetLength(Result, Length(Result) + 10);

      Result[Total] := ClassificacaoTributariaSimples.Create(
        Consulta.FieldAsInteger('CLTR_ID'),
        Consulta.FieldAsString('CLTR_CD'),
        Consulta.FieldAsInteger('CLTR_TPRBSN'),
        Consulta.FieldAsDateTime('CLTR_INICIO_VIGENCIA'),
        Consulta.FieldAsDateNullable('CLTR_FIM_VIGENCIA'));

      Inc(Total);
      Consulta.Next;
    end;

    SetLength(Result, Total);
  finally
    Consulta.Free;
  end;
end;

function ClassificacaoTributariaSimplesRepository.ContarVinculosComTpDoc(
  AClassificacaoId, ATpDoc: Integer;
  AData: TDateTime): Integer;
var
  Consulta: QueryResult;
begin
  Consulta := FConnection.CreateQuery(
    'SELECT COUNT(1) AS QTDE ' +
    'FROM RTC_TIPO_DFE_CLASSIFICACAO TDCL ' +
    'JOIN RTC_TIPO_DFE TD ON TD.TPDF_ID = TDCL.TDCL_TPDF_ID ' +
    'JOIN RTC_CLASSIFICACAO_TRIBUTARIA CT ' +
    '  ON CT.CLTR_ID = TDCL.TDCL_CLTR_ID ' +
    'WHERE TDCL.TDCL_CLTR_ID = :CLASSIFICACAO_ID ' +
    'AND TD.TPDF_TIPO = :TPDOC ' +
    'AND CT.CLTR_SITR_ID IN (' +
    '    SELECT TST.TRST_SITR_ID ' +
    '    FROM RTC_TRIBUTO_SITUACAO_TRIBUTARIA TST ' +
    '    WHERE TST.TIPO_TRIBUTO = :TIPO_TRIBUTO) ' +
    'AND :DATA BETWEEN TDCL.TDCL_INICIO_VIGENCIA AND ' +
    '    COALESCE(TDCL.TDCL_FIM_VIGENCIA, :DATA) ' +
    'AND :DATA BETWEEN TD.TPDF_INICIO_VIGENCIA AND ' +
    '    COALESCE(TD.TPDF_FIM_VIGENCIA, :DATA)',
    ParametersBuilder.Create(4)
      .ByName('CLASSIFICACAO_ID', AClassificacaoId)
      .ByName('TPDOC', ATpDoc)
      .ByName('DATA', Trunc(AData))
      .ByName('TIPO_TRIBUTO', Ord(tbtCBS))
      .Build()
  );
  try
    Result := Consulta.FieldAsInteger('QTDE');
  finally
    Consulta.Free;
  end;
end;

function ClassificacaoTributariaSimplesRepository.
  ContarTratamentosNaoImplementados(const AClassTrib: string;
  AData: TDateTime): Integer;
var
  Consulta: QueryResult;
begin
  if Length(AClassTrib) > CLASSIFICACAO_TRIBUTARIA_CODIGO_MAXIMO then
  begin
    Result := 0;
    Exit;
  end;
  Consulta := FConnection.CreateQuery(
    'SELECT COUNT(1) AS QTDE ' +
    'FROM RTC_TRATAMENTO_CLASSIFICACAO TC ' +
    'JOIN RTC_TRATAMENTO_TRIBUTARIO TT ON TT.TRTR_ID = TC.TRCL_TRTR_ID ' +
    'JOIN RTC_CLASSIFICACAO_TRIBUTARIA CT ' +
    '  ON CT.CLTR_ID = TC.TRCL_CLTR_ID ' +
    'WHERE CT.CLTR_CD = :CODIGO ' +
    'AND TT.TRTR_IN_POSSUI_AJUSTE = 1 ' +
    'AND CT.CLTR_SITR_ID IN (' +
    '    SELECT TST.TRST_SITR_ID ' +
    '    FROM RTC_TRIBUTO_SITUACAO_TRIBUTARIA TST ' +
    '    WHERE TST.TIPO_TRIBUTO = :TIPO_TRIBUTO) ' +
    'AND :DATA BETWEEN CT.CLTR_INICIO_VIGENCIA AND ' +
    '    COALESCE(CT.CLTR_FIM_VIGENCIA, :DATA) ' +
    'AND :DATA BETWEEN TC.TRCL_INICIO_VIGENCIA AND ' +
    '    COALESCE(TC.TRCL_FIM_VIGENCIA, :DATA) ' +
    'AND :DATA BETWEEN TT.TRTR_INICIO_VIGENCIA AND ' +
    '    COALESCE(TT.TRTR_FIM_VIGENCIA, :DATA)',
    ParametersBuilder.Create(3)
      .ByName('CODIGO', AClassTrib)
      .ByName('DATA', Trunc(AData))
      .ByName('TIPO_TRIBUTO', Ord(tbtCBS))
      .Build()
  );
  try
    Result := Consulta.FieldAsInteger('QTDE');
  finally
    Consulta.Free;
  end;
end;

function ClassificacaoTributariaSimplesRepository.BuscarTiposDfeVigentes(
  ATpDoc: Integer; AData: TDateTime): TipoDfeSimplesArray;
var
  Consulta: QueryResult;
  Data: TDateTime;
  Total: Integer;
begin
  Data := Trunc(AData);
  Total := 0;
  SetLength(Result, 0);

  Consulta := FConnection.CreateQuery(
    'SELECT TD.TPDF_ID, TD.TPDF_TIPO, TD.TPDF_SIGLA, ' +
    '       TD.TPDF_B_POSSUI_TRATAMENTO_CALC, ' +
    '       TD.TPDF_INICIO_VIGENCIA, TD.TPDF_FIM_VIGENCIA ' +
    'FROM RTC_TIPO_DFE TD ' +
    'WHERE TD.TPDF_TIPO = :TPDOC ' +
    'AND :DATA BETWEEN TD.TPDF_INICIO_VIGENCIA AND ' +
    '    COALESCE(TD.TPDF_FIM_VIGENCIA, :DATA) ' +
    'ORDER BY TD.TPDF_INICIO_VIGENCIA DESC',
    ParametersBuilder.Create(2)
      .ByName('TPDOC', ATpDoc)
      .ByName('DATA', Data)
      .Build()
  );
  try
    while not Consulta.Eof do
    begin
      if Total >= Length(Result) then
        SetLength(Result, Length(Result) + 10);

      Result[Total] := TipoDfeSimples.Create(
        Consulta.FieldAsInteger('TPDF_ID'),
        Consulta.FieldAsInteger('TPDF_TIPO'),
        Consulta.FieldAsString('TPDF_SIGLA'),
        Consulta.FieldAreEquals('TPDF_B_POSSUI_TRATAMENTO_CALC', 1),
        Consulta.FieldAsDateTime('TPDF_INICIO_VIGENCIA'),
        Consulta.FieldAsDateNullable('TPDF_FIM_VIGENCIA'));

      Inc(Total);
      Consulta.Next;
    end;

    SetLength(Result, Total);
  finally
    Consulta.Free;
  end;
end;

end.
