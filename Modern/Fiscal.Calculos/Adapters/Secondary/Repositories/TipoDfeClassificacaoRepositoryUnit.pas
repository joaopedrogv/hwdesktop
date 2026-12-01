unit TipoDfeClassificacaoRepositoryUnit;

interface

uses
  ITipoDfeClassificacaoRepositoryUnit,
  CacheableRepositoryUnit,
  TipoDfeClassificacaoEtdUnit,
  TipoDfeEtdUnit,
  ParameterValueUnit,
  TipoComunsUnit;

type
  TipoDfeClassificacaoRepository = class(ITipoDfeClassificacaoRepository)
  private
    function Consultar(ClassificacaoId: Integer; Data: TDate): TipoDfeClassificacaoEtdList;
    function Copiar(const Origem: TipoDfeClassificacaoEtdList): TipoDfeClassificacaoEtdList;
  public
    function Buscar(ClassificacaoId: Integer; Data: TDate): TipoDfeClassificacaoEtdList; override;
  end;

implementation

uses
  SysUtils;

type
  TCacheWrapper = class(RecordWrapper)
    Data: TipoDfeClassificacaoEtdList;
    destructor Destroy; override;
  end;

{ TCacheWrapper }

destructor TCacheWrapper.Destroy;
begin
  Data.Free();
  inherited;
end;

{ TipoDfeClassificacaoRepository }

function TipoDfeClassificacaoRepository.Consultar(
  ClassificacaoId: Integer;
  Data: TDate
): TipoDfeClassificacaoEtdList;
begin
  Result := TipoDfeClassificacaoEtdList.Create();
  try
    with FConnection.CreateQuery(
      'SELECT TDCL.TDCL_ID, TDCL.TDCL_CLTR_ID, TDCL.TDCL_TPDF_ID, ' +
      '       TDCL.TDCL_INICIO_VIGENCIA, TDCL.TDCL_FIM_VIGENCIA, ' +
      '       TD.TPDF_ID, TD.TPDF_TIPO, TD.TPDF_SIGLA, TD.TPDF_DESCRICAO, ' +
      '       TD.TPDF_INICIO_VIGENCIA, TD.TPDF_FIM_VIGENCIA, ' +
      '       TD.TPDF_B_PERMITE_NCM_ZERO, TD.TPDF_B_POSSUI_TRATAMENTO_CALC ' +
      'FROM RTC_TIPO_DFE_CLASSIFICACAO TDCL ' +
      'JOIN RTC_TIPO_DFE TD ON TD.TPDF_ID = TDCL.TDCL_TPDF_ID ' +
      'WHERE TDCL.TDCL_CLTR_ID = :IDCLASSIFICACAOTRIBUTARIA ' +
      'AND :DATA BETWEEN TDCL.TDCL_INICIO_VIGENCIA AND COALESCE(TDCL.TDCL_FIM_VIGENCIA, :DATA) ' +
      'ORDER BY TDCL.TDCL_ID',
      ParametersBuilder.Create(2)
        .ByName('IDCLASSIFICACAOTRIBUTARIA', ClassificacaoId)
        .ByName('DATA', Data)
        .Build()
    ) do
    try
      while not DataSet.Eof do
      begin
        Result.Add(TipoDfeClassificacaoEtd.CreateEtd(
          FieldAsInteger('TDCL_ID'),
          FieldAsInteger('TDCL_CLTR_ID'),
          FieldAsInteger('TDCL_TPDF_ID'),
          FieldAsDate('TDCL_INICIO_VIGENCIA'),
          FieldAsDateNullable('TDCL_FIM_VIGENCIA'),
          TipoDfeEtd.CreateEtd(
            FieldAsInteger('TPDF_ID'),
            FieldAsIntNullable('TPDF_TIPO'),
            FieldAsString('TPDF_SIGLA'),
            FieldAsString('TPDF_DESCRICAO'),
            FieldAsDate('TPDF_INICIO_VIGENCIA'),
            FieldAsDateNullable('TPDF_FIM_VIGENCIA'),
            FieldAsInteger('TPDF_B_PERMITE_NCM_ZERO') <> 0,
            FieldAsInteger('TPDF_B_POSSUI_TRATAMENTO_CALC') <> 0
          )
        ));
        DataSet.Next();
      end;
    finally
      FreeQueryResult();
    end;
  except
    Result.Free();
    raise;
  end;
end;

function TipoDfeClassificacaoRepository.Copiar(
  const Origem: TipoDfeClassificacaoEtdList
): TipoDfeClassificacaoEtdList;
var
  I: Integer;
  Item: TipoDfeClassificacaoEtd;
begin
  Result := TipoDfeClassificacaoEtdList.Create();
  for I := 0 to Origem.Count - 1 do
  begin
    Item := TipoDfeClassificacaoEtd(Origem.Items[I]);
    Result.Add(TipoDfeClassificacaoEtd.CreateEtd(
      Item.Id,
      Item.ClassificacaoTributariaId,
      Item.TipoDfeId,
      Item.InicioVigencia,
      Item.FimVigencia,
      Item.TipoDfe
    ));
  end;
end;

function TipoDfeClassificacaoRepository.Buscar(
  ClassificacaoId: Integer;
  Data: TDate
): TipoDfeClassificacaoEtdList;
var
  CacheKey: string;
  W: TCacheWrapper;
begin
  CacheKey := Format('tipodfeclassificacao_%d_%s', [ClassificacaoId, DateToStr(Data)]);

  if FCacheObjs.TryGetValue(CacheKey, TObject(W)) then
  begin
    Result := Copiar(W.Data);
    Exit;
  end;

  Result := Consultar(ClassificacaoId, Data);

  W := TCacheWrapper.Create;
  W.Data := Copiar(Result);
  FCacheObjs.Add(CacheKey, W);
end;

end.
