unit RegrasFiscaisRtcQueryDefinition;

interface

uses
  IDataSetReaderUnit, DatasetResultOperations, FilterCriterion, NextDatasetDefinition,
  NextQueryDefinition, DatasetColumnDefinition, ColumnLayoutPreferences, TipoTributoFiscalEnumUnit;

type
  // Identificacao da regra escolhida na grade, copiada por valor: nenhum objeto precisa ser liberado pela tela ou pelo
  // apresentador. O tributo vem do proprio registro e escolhe o editor da alteracao.
  TRegraFiscalRtcSelecionada = record
    Id: string;
    Descricao: string;
    CClassTrib: string;
    Tributo: TipoTributoFiscalEnum;
  end;

  // Definicao de leitura das Regras Fiscais da RTC, unificando as duas familias de tributo. A tabela nao possui
  // empresa: o unico predicado fixo e o estado do registro, informado pela tela em cada pesquisa.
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

// O texto do tributo vem do array de exibicao; nenhum valor de usuario entra na montagem do SQL.
function TipoTributoDisplaySql(ATributo: TipoTributoFiscalEnum): string;
begin
  Result := QuotedStr(TipoTributoFiscalEnumDisplay[ATributo]);
end;

// Os ramos projetam as mesmas colunas, na mesma ordem e com o mesmo tipo. O ramo IS nao possui diferimento e projeta
// os percentuais nulos. Os campos internos ID, TRIBUTO e ATIVO alimentam a linha corrente, o filtro e o criterio.
function RegrasFiscaisSql: string;
begin
  Result := 'select ID, DESCRICAO, CCLASSTRIB,' + sLineBreak +
    '       DATA_INI_VIGENCIA, DATA_FIM_VIGENCIA, DATA_CADASTRO, DATA_ALTERACAO,' + sLineBreak +
    '       PDIFCBS, PDIFIBSUF, PDIFIBSMUN, TIPO_TRIBUTO, TRIBUTO, ATIVO' + sLineBreak +
    'from (' + sLineBreak +
    '  select r.ID ID, r.DESCRICAO DESCRICAO, r.CCLASSTRIB CCLASSTRIB,' + sLineBreak +
    '         r.DATA_INI_VIGENCIA DATA_INI_VIGENCIA, r.DATA_FIM_VIGENCIA DATA_FIM_VIGENCIA,' + sLineBreak +
    '         r.DATA_CADASTRO DATA_CADASTRO, r.DATA_ALTERACAO DATA_ALTERACAO,' + sLineBreak +
    '         r.PDIFCBS PDIFCBS, r.PDIFIBSUF PDIFIBSUF, r.PDIFIBSMUN PDIFIBSMUN,' + sLineBreak +
    '         ' + TipoTributoDisplaySql(tfIBSCBS) + ' TIPO_TRIBUTO,' + sLineBreak +
    '         ' + IntToStr(Ord(tfIBSCBS)) + ' TRIBUTO, r.ATIVO ATIVO' + sLineBreak +
    '  from REGRAS_FISCAIS_IBSCBS r' + sLineBreak +
    '  union all' + sLineBreak +
    '  select r.ID, r.DESCRICAO, r.CCLASSTRIB,' + sLineBreak +
    '         r.DATA_INI_VIGENCIA, r.DATA_FIM_VIGENCIA, r.DATA_CADASTRO, r.DATA_ALTERACAO,' + sLineBreak +
    '         cast(null as numeric(7,4)), cast(null as numeric(7,4)), cast(null as numeric(7,4)),' + sLineBreak +
    '         ' + TipoTributoDisplaySql(tfIS) + ',' + sLineBreak +
    '         ' + IntToStr(Ord(tfIS)) + ', r.ATIVO' + sLineBreak +
    '  from REGRAS_FISCAIS_IS r' + sLineBreak +
    ') r' + sLineBreak +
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
      PercentDisplayFormat),
    // O usuario identifica o tributo pelo texto; o codigo permanece filtravel e oculto na grade.
    QueryColumn('TIPO_TRIBUTO', 'Tributo', fftString, 130, qcaDefault, gcbConfigurableVisible, '', False),
    QueryColumn('TRIBUTO', 'Código Tributo', fftInteger, 110, qcaDefault, gcbConfigurableHidden, '', True, [foEquals])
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
  // vazio ainda e valor valido; o tributo vem do literal da consulta.
  Consulta := QueryResult.Create(DataSet, '', False);
  try
    ASelected.Id := Consulta.FieldAsString('ID');
    ASelected.Descricao := Consulta.FieldAsString('DESCRICAO');
    ASelected.CClassTrib := Consulta.FieldAsString('CCLASSTRIB');
    ASelected.Tributo := TipoTributoFiscalEnum(Consulta.FieldAsInteger('TRIBUTO'));
    Result := True;
  finally
    Consulta.Free;
  end;
end;

end.
