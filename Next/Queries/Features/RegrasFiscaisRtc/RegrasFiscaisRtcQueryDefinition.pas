unit RegrasFiscaisRtcQueryDefinition;

interface

uses
  IDataSetReaderUnit, DatasetResultOperations, FilterCriterion, NextDatasetDefinition,
  NextQueryDefinition, DatasetColumnDefinition, ColumnLayoutPreferences;

type
  // Identificacao da regra escolhida na grade, copiada por valor: nenhum objeto precisa ser liberado pela tela ou pelo
  // apresentador.
  TRegraFiscalRtcSelecionada = record
    Id: string;
    Descricao: string;
    CClassTrib: string;
  end;

  // Definicao de leitura das Regras Fiscais da RTC. A tabela nao possui empresa: o unico predicado fixo e o estado do
  // registro, informado pela tela em cada pesquisa.
  TRegrasFiscaisRtcQueryDefinition = class(TNextQueryDefinition, INextDatasetDefinition<TRegraFiscalRtcSelecionada>)
  private
    function BuildColumns: TDatasetColumnDefinitions;
  protected
    procedure Configure(); override;
    function CreateQueryDefinition(const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition; override;
  public
    constructor Create(AReaderFactory: ISqlDataSetReaderFactory; AOperation: IDataSetResultOperations;
      ALayoutPreferences: IColumnLayoutPreferences);
    class function CriterioAdicional(ALixeira: Boolean): TFilterCriteria; static;
    function TryGetSelected(out ASelected: TRegraFiscalRtcSelecionada): Boolean;
  end;

implementation

uses
  System.SysUtils, Data.DB, QueryResultUnit, QueryFilterSqlBuilder, GridColumnDefinition,
  FilterDefinition, StatusRegistroEnumUnit;

const
  LayoutDatasetId = 'regras.fiscais.rtc';
  FilterMarker = '/*FILTROS*/';
  ActiveField = 'ATIVO';
  // Percentuais do diferimento com quatro casas, como no cadastro Modern.
  PercentDisplayFormat = '#,##0.0000';
  OrderSql = sLineBreak + 'order by r.DESCRICAO, r.CCLASSTRIB';

// Os campos internos ID e ATIVO alimentam a linha corrente e o criterio, sem coluna na grade.
function RegrasFiscaisSql: string;
begin
  Result := 'select r.ID, r.DESCRICAO, r.CCLASSTRIB,' + sLineBreak +
    '       r.DATA_INI_VIGENCIA, r.DATA_FIM_VIGENCIA, r.DATA_CADASTRO, r.DATA_ALTERACAO,' + sLineBreak +
    '       r.PDIFCBS, r.PDIFIBSUF, r.PDIFIBSMUN, r.ATIVO' + sLineBreak +
    'from REGRAS_FISCAIS_IBSCBS r' + sLineBreak +
    'where 1 = 1 ' + sLineBreak +
    FilterMarker;
end;

constructor TRegrasFiscaisRtcQueryDefinition.Create(AReaderFactory: ISqlDataSetReaderFactory;
  AOperation: IDataSetResultOperations; ALayoutPreferences: IColumnLayoutPreferences);
begin
  inherited Create(AReaderFactory, AOperation, ALayoutPreferences);
end;

function TRegrasFiscaisRtcQueryDefinition.BuildColumns: TDatasetColumnDefinitions;
begin
  Result := QueryColumns([
    QueryColumn('DESCRICAO', 'Descrição', fftString, 300, qcaDefault, gcbAlwaysVisible),
    QueryColumn('CCLASSTRIB', 'CClass Trib', fftString, 110, qcaDefault, gcbAlwaysVisible),
    QueryColumn('DATA_INI_VIGENCIA', 'Data ini vigência', fftDateTime, 110, qcaDefault, gcbConfigurableVisible),
    QueryColumn('DATA_FIM_VIGENCIA', 'Data fim vigência', fftDateTime, 110, qcaDefault, gcbConfigurableVisible),
    QueryColumn('DATA_CADASTRO', 'Data cadastro', fftDateTime, 130, qcaDefault, gcbConfigurableVisible),
    QueryColumn('DATA_ALTERACAO', 'Data alteração', fftDateTime, 130, qcaDefault, gcbConfigurableVisible),
    QueryColumn('PDIFCBS', '% Diferimento CBS', fftCurrency, 130, qcaDefault, gcbConfigurableVisible,
      PercentDisplayFormat),
    QueryColumn('PDIFIBSUF', '% Diferimento IBS UF', fftCurrency, 140, qcaDefault, gcbConfigurableVisible,
      PercentDisplayFormat),
    QueryColumn('PDIFIBSMUN', '% Diferimento IBS Município', fftCurrency, 150, qcaDefault, gcbConfigurableVisible,
      PercentDisplayFormat)
  ]);
end;

procedure TRegrasFiscaisRtcQueryDefinition.Configure();
var
  Columns: TDatasetColumnDefinitions;
begin
  FDatasetId := LayoutDatasetId;

  Columns := BuildColumns;
  FColumnsDef := BuildGridColumns(Columns);
  // Os filtros usam os mesmos campos da grade, na mesma ordem. O estado do registro nao esta aqui: o checkbox da tela
  // escolhe entre ativos e lixeira em cada pesquisa.
  FFiltersDef := BuildFilterDefinition(Columns, True);
end;

class function TRegrasFiscaisRtcQueryDefinition.CriterioAdicional(ALixeira: Boolean): TFilterCriteria;
var
  Status: StatusRegistroEnum;
begin
  if ALixeira then
    Status := saLixeira
  else
    Status := saAtivo;

  Result := [CreateCriterion(ActiveField, foEquals, TFilterValue.FromInteger(Ord(Status)))];
end;

function TRegrasFiscaisRtcQueryDefinition.CreateQueryDefinition(
  const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition;
var
  Filters: TFilterDefinition;
begin
  Filters.Fields := FFiltersDef.Fields + [FilterField(ActiveField, '', fftInteger, [foEquals])];

  // Os criterios da tela viram condicoes parametrizadas; campo, operador ou quantidade de valores fora do contrato
  // interrompem a montagem.
  Result := TQueryFilterSqlBuilder.Build(RegrasFiscaisSql, FilterMarker, Filters, ACriteria);
  Result.Sql := Result.Sql + OrderSql;
end;

function TRegrasFiscaisRtcQueryDefinition.TryGetSelected(out ASelected: TRegraFiscalRtcSelecionada): Boolean;
var
  DataSet: TDataSet;
  Consulta: QueryResult;
begin
  ASelected := Default(TRegraFiscalRtcSelecionada);
  Result := False;

  DataSet := GetDataSet;
  if (DataSet = nil) or (not DataSet.Active) or DataSet.IsEmpty then
    Exit;

  // A grade fornece o dataset: o wrapper apenas le a linha corrente e nao participa da posse. O Id e a PK da tabela, e
  // vazio ainda e valor valido.
  Consulta := QueryResult.Create(DataSet, '', False);
  try
    ASelected.Id := Consulta.FieldAsString('ID');
    ASelected.Descricao := Consulta.FieldAsString('DESCRICAO');
    ASelected.CClassTrib := Consulta.FieldAsString('CCLASSTRIB');
    Result := True;
  finally
    Consulta.Free;
  end;
end;

end.
