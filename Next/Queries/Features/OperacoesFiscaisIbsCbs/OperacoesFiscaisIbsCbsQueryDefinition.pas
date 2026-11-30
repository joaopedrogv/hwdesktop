unit OperacoesFiscaisIbsCbsQueryDefinition;

interface

uses
  IDataSetReaderUnit, DatasetResultOperations, FilterCriterion, NextDatasetDefinition,
  NextQueryDefinition, DatasetColumnDefinition, ColumnLayoutPreferences, TipoTributoFiscalEnumUnit;

type
  // Identificacao da operacao escolhida na grade, com as descricoes ja apresentadas; o record e copiado por valor e
  // nenhum objeto precisa ser liberado. O tributo vem do proprio registro e escolhe o editor da alteracao.
  TOperacaoFiscalSelecionada = record
    Id: string;
    OperacaoInternaDescricao: string;
    GrupoFiscalDescricao: string;
    RegraFiscalDescricao: string;
    Tributo: TipoTributoFiscalEnum;
  end;

  // Definicao de leitura das Operacoes Fiscais da RTC, unificando as duas familias de tributo. A tabela nao possui
  // empresa: o unico predicado fixo e o estado do registro, informado pela tela em cada pesquisa.
  TOperacoesFiscaisIbsCbsQueryDefinition = class(TNextQueryDefinition, INextDatasetDefinition<TOperacaoFiscalSelecionada>)
  private
    function BuildColumns: TDatasetColumnDefinitions;
  protected
    procedure Configure(); override;
    function CreateQueryDefinition(const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition; override;
  public
    constructor Create(AReaderFactory: ISqlDataSetReaderFactory; AOperation: IDataSetResultOperations;
      ALayoutPreferences: IColumnLayoutPreferences);
    class function CriterioAdicional(ALixeira: Boolean): TFilterCriteria; static;
    function TryGetSelected(out ASelected: TOperacaoFiscalSelecionada): Boolean;
  end;

implementation

uses
  System.SysUtils, Data.DB, QueryResultUnit, ParameterValueUnit,
  QueryFilterSqlBuilder, GridColumnDefinition, FilterDefinition,
  StatusRegistroEnumUnit;

const
  LayoutDatasetId = 'operacoes.fiscais.ibscbs';
  FilterMarker = '/*FILTROS*/';
  ActiveField = 'ATIVO';
  // Percentuais do diferimento com quatro casas, como no cadastro Modern. Sem a formatacao o proprio campo decidiria as
  // casas apresentadas na grade.
  PercentDisplayFormat = '#,###,##0.0000';
  OrderSql = sLineBreak + 'order by OP_DESCRICAO, R_DESCRICAO, G_DESCRICAO';

// O texto do tributo vem do array de exibicao; nenhum valor de usuario entra na montagem do SQL.
function TipoTributoDisplaySql(ATributo: TipoTributoFiscalEnum): string;
begin
  Result := QuotedStr(TipoTributoFiscalEnumDisplay[ATributo]);
end;

// Os ramos projetam as mesmas colunas, na mesma ordem e com o mesmo tipo. O ramo IS nao possui diferimento e projeta
// os percentuais nulos. O tributo da coluna vem do proprio registro, e nao mais do grupo fiscal. Os aliases externos
// deixam os filtros sem ambiguidade, porque as tabelas de origem possuem coluna de descricao propria.
function OperacoesFiscaisSql: string;
begin
  Result := 'select ID, ATIVO, O_OP_INTERNA_ID, O_REGRA_FISCAL_ID, O_GRUPO_FISCAL_ID,' + sLineBreak +
    '       O_DATA_INI_VIGENCIA, O_DATA_FIM_VIGENCIA, OP_SEQID, OP_DESCRICAO,' + sLineBreak +
    '       G_SEQID, G_DESCRICAO, TIPO_TRIBUTO, R_DESCRICAO, R_CCLASSTRIB,' + sLineBreak +
    '       R_PDIFCBS, R_PDIFIBSUF, R_PDIFIBSMUN,' + sLineBreak +
    '       R_DATA_INI_VIGENCIA, R_DATA_FIM_VIGENCIA, TRIBUTO' + sLineBreak +
    'from (' + sLineBreak +
    '  select o.id ID, o.ativo ATIVO, o.op_interna_id O_OP_INTERNA_ID,' + sLineBreak +
    '         o.regra_fiscal_id O_REGRA_FISCAL_ID,' + sLineBreak +
    '         o.grupo_fiscal_id O_GRUPO_FISCAL_ID,' + sLineBreak +
    '         o.data_ini_vigencia O_DATA_INI_VIGENCIA,' + sLineBreak +
    '         o.data_fim_vigencia O_DATA_FIM_VIGENCIA,' + sLineBreak +
    '         op.seqid OP_SEQID, op.descricao OP_DESCRICAO,' + sLineBreak +
    '         g.seqid G_SEQID, g.descricao G_DESCRICAO,' + sLineBreak +
    '         ' + TipoTributoDisplaySql(tfIBSCBS) + ' TIPO_TRIBUTO,' + sLineBreak +
    '         r.descricao R_DESCRICAO, r.cclasstrib R_CCLASSTRIB,' + sLineBreak +
    '         r.pdifcbs R_PDIFCBS, r.pdifibsuf R_PDIFIBSUF,' + sLineBreak +
    '         r.pdifibsmun R_PDIFIBSMUN,' + sLineBreak +
    '         r.data_ini_vigencia R_DATA_INI_VIGENCIA,' + sLineBreak +
    '         r.data_fim_vigencia R_DATA_FIM_VIGENCIA,' + sLineBreak +
    '         ' + IntToStr(Ord(tfIBSCBS)) + ' TRIBUTO' + sLineBreak +
    '  from op_fiscais_ibscbs o' + sLineBreak +
    '  inner join op_internas op on op.id = o.op_interna_id' + sLineBreak +
    '  inner join regras_fiscais_ibscbs r on r.id = o.regra_fiscal_id' + sLineBreak +
    '  left join grupos_fiscais g on g.id = o.grupo_fiscal_id' + sLineBreak +
    '  union all' + sLineBreak +
    '  select o.id, o.ativo, o.op_interna_id,' + sLineBreak +
    '         o.regra_fiscal_id,' + sLineBreak +
    '         o.grupo_fiscal_id,' + sLineBreak +
    '         o.data_ini_vigencia,' + sLineBreak +
    '         o.data_fim_vigencia,' + sLineBreak +
    '         op.seqid, op.descricao,' + sLineBreak +
    '         g.seqid, g.descricao,' + sLineBreak +
    '         ' + TipoTributoDisplaySql(tfIS) + ',' + sLineBreak +
    '         r.descricao, r.cclasstrib,' + sLineBreak +
    '         cast(null as numeric(7,4)), cast(null as numeric(7,4)),' + sLineBreak +
    '         cast(null as numeric(7,4)),' + sLineBreak +
    '         r.data_ini_vigencia,' + sLineBreak +
    '         r.data_fim_vigencia,' + sLineBreak +
    '         ' + IntToStr(Ord(tfIS)) + sLineBreak +
    '  from op_fiscais_is o' + sLineBreak +
    '  inner join op_internas op on op.id = o.op_interna_id' + sLineBreak +
    '  inner join regras_fiscais_is r on r.id = o.regra_fiscal_id' + sLineBreak +
    '  left join grupos_fiscais g on g.id = o.grupo_fiscal_id' + sLineBreak +
    ') q' + sLineBreak +
    'where 1 = 1 ' + sLineBreak +
    FilterMarker;
end;

constructor TOperacoesFiscaisIbsCbsQueryDefinition.Create(
  AReaderFactory: ISqlDataSetReaderFactory; AOperation: IDataSetResultOperations;
  ALayoutPreferences: IColumnLayoutPreferences);
begin
  inherited Create(AReaderFactory, AOperation, ALayoutPreferences);
end;

function TOperacoesFiscaisIbsCbsQueryDefinition.BuildColumns:
  TDatasetColumnDefinitions;
begin
  // Cada coluna e declarada uma vez, com o tipo do filtro e o comportamento da grade. As colunas sempre visiveis
  // continuam filtraveis.
  Result := QueryColumns([
    QueryColumn('O_DATA_INI_VIGENCIA', 'Inicio Vigencia', fftDateTime, 110),
    QueryColumn('O_DATA_FIM_VIGENCIA', 'Fim Vigencia', fftDateTime, 110),
    QueryColumn('OP_SEQID', 'Cod. Op Interna', fftInteger, 90),
    QueryColumn('OP_DESCRICAO', 'Operação Interna', fftString, 200, qcaDefault, gcbAlwaysVisible),
    QueryColumn('G_SEQID', 'Cod. Grupo Fiscal', fftInteger, 90),
    QueryColumn('G_DESCRICAO', 'Grupo Fiscal', fftString, 180, qcaDefault, gcbAlwaysVisible),
    // O usuario identifica o tributo pelo texto do proprio registro; o codigo permanece filtravel e oculto na grade.
    QueryColumn('TIPO_TRIBUTO', 'Tributo', fftString, 110, qcaDefault, gcbConfigurableVisible, '', False),
    QueryColumn('TRIBUTO', 'Código Tributo', fftInteger, 110, qcaDefault, gcbConfigurableHidden, '', True, [foEquals]),
    QueryColumn('R_DESCRICAO', 'Regra Fiscal', fftString, 180, qcaDefault, gcbAlwaysVisible),
    QueryColumn('R_CCLASSTRIB', 'CClass Trib', fftString, 90, qcaDefault, gcbAlwaysVisible),
    QueryColumn('R_PDIFCBS', 'Perc Diferimento CBS', fftCurrency, 130,
      qcaDefault, gcbConfigurableVisible, PercentDisplayFormat),
    QueryColumn('R_PDIFIBSUF', 'Perc Diferimento IBS UF', fftCurrency, 140,
      qcaDefault, gcbConfigurableVisible, PercentDisplayFormat),
    QueryColumn('R_PDIFIBSMUN', 'Perc Diferimento IBS Municipio', fftCurrency,
      150, qcaDefault, gcbConfigurableVisible, PercentDisplayFormat),
    QueryColumn('R_DATA_INI_VIGENCIA', 'Inicio Vigencia Regra Fiscal', fftDateTime, 140),
    QueryColumn('R_DATA_FIM_VIGENCIA', 'Fim Vigencia Regra Fiscal', fftDateTime, 140)
  ]);
end;

procedure TOperacoesFiscaisIbsCbsQueryDefinition.Configure();
var
  Columns: TDatasetColumnDefinitions;
begin
  FDatasetId := LayoutDatasetId;

  Columns := BuildColumns;
  FColumnsDef := BuildGridColumns(Columns);
  // Os filtros usam os aliases externos da mesma declaracao, na ordem das colunas. O estado do registro nao esta aqui:
  // o checkbox da tela escolhe entre ativos e lixeira em cada pesquisa.
  FFiltersDef := BuildFilterDefinition(Columns, True);
end;

class function TOperacoesFiscaisIbsCbsQueryDefinition.CriterioAdicional(ALixeira: Boolean): TFilterCriteria;
var
  Status: StatusRegistroEnum;
begin
  if ALixeira then
    Status := saLixeira
  else
    Status := saAtivo;

  Result := [CreateCriterion(ActiveField, foEquals, TFilterValue.FromInteger(Ord(Status)))];
end;

function TOperacoesFiscaisIbsCbsQueryDefinition.CreateQueryDefinition(
  const ACriteria: TFilterCriteria): TNextSegmentQueryDefinition;
var
  Filters: TFilterDefinition;
begin
  Filters.Fields := FFiltersDef.Fields + [FilterField(ActiveField, '', fftInteger, [foEquals])];

  // Os criterios da tela viram condicoes parametrizadas; campo, operador ou quantidade de valores fora do contrato
  // interrompem a montagem.
  Result := TQueryFilterSqlBuilder.Build(OperacoesFiscaisSql, FilterMarker, Filters, ACriteria);
  Result.Sql := Result.Sql + OrderSql;
end;

function TOperacoesFiscaisIbsCbsQueryDefinition.TryGetSelected(out ASelected: TOperacaoFiscalSelecionada): Boolean;
var
  DataSet: TDataSet;
  Consulta: QueryResult;
begin
  ASelected := Default(TOperacaoFiscalSelecionada);
  Result := False;

  DataSet := GetDataSet;
  if (DataSet = nil) or (not DataSet.Active) or DataSet.IsEmpty then
    Exit;

  // A grade fornece o dataset: o wrapper apenas le a linha corrente e nao participa da posse. O grupo fiscal vem do
  // left join e o nulo aparece como texto vazio; o Id e a PK da tabela, e vazio ainda e valor valido; o tributo vem do
  // literal da consulta e escolhe o editor.
  Consulta := QueryResult.Create(DataSet, '', False);
  try
    ASelected.Id := Consulta.FieldAsString('ID');
    ASelected.OperacaoInternaDescricao := Consulta.FieldAsString('OP_DESCRICAO');
    ASelected.GrupoFiscalDescricao := Consulta.FieldAsStringNullable('G_DESCRICAO').ToText('');
    ASelected.RegraFiscalDescricao := Consulta.FieldAsString('R_DESCRICAO');
    ASelected.Tributo := TipoTributoFiscalEnum(Consulta.FieldAsInteger('TRIBUTO'));
    Result := True;
  finally
    Consulta.Free;
  end;
end;

end.
