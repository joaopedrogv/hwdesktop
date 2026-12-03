unit AliquotasEfetivasSimplesRepositoryUnit;

interface

uses
  IAliquotasEfetivasSimplesRepositoryUnit,
  AliquotasEfetivasSimplesEtdUnit;

type
  AliquotasEfetivasSimplesRepository = class(IAliquotasEfetivasSimplesRepository)
  public
    function ObterPorId(const AId: string; AEmpresaId: Integer): AliquotasEfetivasSimplesEtd; override;
    function ObterPorPeriodo(AEmpresaId: Integer; const APeriodo: string): AliquotasEfetivasSimplesEtd;
      override;
    function Inserir(const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd; override;
    function Atualizar(const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd; override;
    function Excluir(const AId: string; AEmpresaId: Integer): Boolean; override;
  end;

implementation

uses
  SysUtils,
  IDataBaseConnectionUnit,
  ParameterValueUnit,
  QueryResultUnit,
  ScalarResultUnit,
  BooleanNullableUnit,
  IntegerNullableUnit,
  AliquotasSimplesTypesUnit;

const
  COLUNAS_ALIQUOTAS =
    'ID, COD_EMPRESA, PERIODO, FATOR_R, ' +
    'ANEXO_I_PCBS, ANEXO_I_PIBS, ANEXO_II_PCBS, ANEXO_II_PIBS, ' +
    'ANEXO_III_PCBS, ANEXO_III_PIBS, ANEXO_III_SR_PCBS, ANEXO_III_SR_PIBS, ' +
    'ANEXO_IV_PCBS, ANEXO_IV_PIBS, ANEXO_IV_SR_PCBS, ANEXO_IV_SR_PIBS, ' +
    'ANEXO_V_PCBS, ANEXO_V_PIBS, ANEXO_V_SR_PCBS, ANEXO_V_SR_PIBS, ' +
    'DATA_CADASTRO, DATA_ALTERACAO';

function FatorRDaConsulta(const AValor: IntegerNullable): BooleanNullable;
begin
  if AValor.IsNull then
    Result := BooleanNullable.NullInstance()
  else
    Result := BooleanNullable.Create(AValor.Value <> 0);
end;

function FatorRParaGravacao(const AValor: BooleanNullable): IntegerNullable;
begin
  if AValor.IsNull then
    Result := IntegerNullable.NullInstance()
  else if AValor.Value then
    Result := IntegerNullable.Create(1)
  else
    Result := IntegerNullable.Create(0);
end;

function CriarDaConsulta(Q: QueryResult): AliquotasEfetivasSimplesEtd;
begin
  Result := AliquotasEfetivasSimplesEtd.Create(
    Q.FieldAsString('ID'),
    Q.FieldAsInteger('COD_EMPRESA'),
    Q.FieldAsString('PERIODO'),
    FatorRDaConsulta(Q.FieldAsIntNullable('FATOR_R')),
    ParAliquotasSimples.Create(Q.FieldAsCurrencyNullable('ANEXO_I_PCBS'),
      Q.FieldAsCurrencyNullable('ANEXO_I_PIBS')),
    ParAliquotasSimples.Create(Q.FieldAsCurrencyNullable('ANEXO_II_PCBS'),
      Q.FieldAsCurrencyNullable('ANEXO_II_PIBS')),
    ParAliquotasSimples.Create(Q.FieldAsCurrencyNullable('ANEXO_III_PCBS'),
      Q.FieldAsCurrencyNullable('ANEXO_III_PIBS')),
    ParAliquotasSimples.Create(Q.FieldAsCurrencyNullable('ANEXO_III_SR_PCBS'),
      Q.FieldAsCurrencyNullable('ANEXO_III_SR_PIBS')),
    ParAliquotasSimples.Create(Q.FieldAsCurrencyNullable('ANEXO_IV_PCBS'),
      Q.FieldAsCurrencyNullable('ANEXO_IV_PIBS')),
    ParAliquotasSimples.Create(Q.FieldAsCurrencyNullable('ANEXO_IV_SR_PCBS'),
      Q.FieldAsCurrencyNullable('ANEXO_IV_SR_PIBS')),
    ParAliquotasSimples.Create(Q.FieldAsCurrencyNullable('ANEXO_V_PCBS'),
      Q.FieldAsCurrencyNullable('ANEXO_V_PIBS')),
    ParAliquotasSimples.Create(Q.FieldAsCurrencyNullable('ANEXO_V_SR_PCBS'),
      Q.FieldAsCurrencyNullable('ANEXO_V_SR_PIBS')),
    Q.FieldAsDateTime('DATA_CADASTRO'),
    Q.FieldAsDateTime('DATA_ALTERACAO')
  );
end;

{ AliquotasEfetivasSimplesRepository }

function AliquotasEfetivasSimplesRepository.ObterPorId(const AId: string;
  AEmpresaId: Integer): AliquotasEfetivasSimplesEtd;
var
  Q: QueryResult;
begin
  Result := nil;

  Q := FConnection.CreateQuery(
    'SELECT ' + COLUNAS_ALIQUOTAS +
    ' FROM ALIQ_EFETIVAS_SIMPLES ' +
    ' WHERE ID = :ID ' +
    '   AND COD_EMPRESA = :COD_EMPRESA',
    ParametersBuilder.Create(2)
      .ByName('ID', AId)
      .ByName('COD_EMPRESA', AEmpresaId)
      .Build()
  );
  try
    if Q.IsEmpty then
      Exit;

    Result := CriarDaConsulta(Q);
  finally
    Q.Free();
  end;
end;

function AliquotasEfetivasSimplesRepository.ObterPorPeriodo(AEmpresaId: Integer;
  const APeriodo: string): AliquotasEfetivasSimplesEtd;
var
  Q: QueryResult;
begin
  Result := nil;

  Q := FConnection.CreateQuery(
    'SELECT ' + COLUNAS_ALIQUOTAS +
    ' FROM ALIQ_EFETIVAS_SIMPLES ' +
    ' WHERE COD_EMPRESA = :COD_EMPRESA ' +
    '   AND PERIODO = :PERIODO',
    ParametersBuilder.Create(2)
      .ByName('COD_EMPRESA', AEmpresaId)
      .ByName('PERIODO', APeriodo)
      .Build()
  );
  try
    if Q.IsEmpty then
      Exit;

    Result := CriarDaConsulta(Q);
  finally
    Q.Free();
  end;
end;

function AliquotasEfetivasSimplesRepository.Inserir(
  const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd;
var
  novoId: string;
begin
  novoId := GenerateNewUUID();

  FConnection.ExecuteCommand(
    'INSERT INTO ALIQ_EFETIVAS_SIMPLES ' +
    ' (ID, COD_EMPRESA, PERIODO, FATOR_R, ' +
    '  ANEXO_I_PCBS, ANEXO_I_PIBS, ANEXO_II_PCBS, ANEXO_II_PIBS, ' +
    '  ANEXO_III_PCBS, ANEXO_III_PIBS, ANEXO_III_SR_PCBS, ANEXO_III_SR_PIBS, ' +
    '  ANEXO_IV_PCBS, ANEXO_IV_PIBS, ANEXO_IV_SR_PCBS, ANEXO_IV_SR_PIBS, ' +
    '  ANEXO_V_PCBS, ANEXO_V_PIBS, ANEXO_V_SR_PCBS, ANEXO_V_SR_PIBS) ' +
    ' VALUES ' +
    ' (:ID, :COD_EMPRESA, :PERIODO, :FATOR_R, ' +
    '  :ANEXO_I_PCBS, :ANEXO_I_PIBS, :ANEXO_II_PCBS, :ANEXO_II_PIBS, ' +
    '  :ANEXO_III_PCBS, :ANEXO_III_PIBS, :ANEXO_III_SR_PCBS, :ANEXO_III_SR_PIBS, ' +
    '  :ANEXO_IV_PCBS, :ANEXO_IV_PIBS, :ANEXO_IV_SR_PCBS, :ANEXO_IV_SR_PIBS, ' +
    '  :ANEXO_V_PCBS, :ANEXO_V_PIBS, :ANEXO_V_SR_PCBS, :ANEXO_V_SR_PIBS)',
    ParametersBuilder.Create(20)
      .ByName('ID', novoId)
      .ByName('COD_EMPRESA', AAliquotas.CodEmpresa)
      .ByName('PERIODO', AAliquotas.Periodo)
      .ByName('FATOR_R', FatorRParaGravacao(AAliquotas.FatorR))
      .ByName('ANEXO_I_PCBS', AAliquotas.AnexoI.PCBS)
      .ByName('ANEXO_I_PIBS', AAliquotas.AnexoI.PIBS)
      .ByName('ANEXO_II_PCBS', AAliquotas.AnexoII.PCBS)
      .ByName('ANEXO_II_PIBS', AAliquotas.AnexoII.PIBS)
      .ByName('ANEXO_III_PCBS', AAliquotas.AnexoIII.PCBS)
      .ByName('ANEXO_III_PIBS', AAliquotas.AnexoIII.PIBS)
      .ByName('ANEXO_III_SR_PCBS', AAliquotas.AnexoIIISemRedistribuicao.PCBS)
      .ByName('ANEXO_III_SR_PIBS', AAliquotas.AnexoIIISemRedistribuicao.PIBS)
      .ByName('ANEXO_IV_PCBS', AAliquotas.AnexoIV.PCBS)
      .ByName('ANEXO_IV_PIBS', AAliquotas.AnexoIV.PIBS)
      .ByName('ANEXO_IV_SR_PCBS', AAliquotas.AnexoIVSemRedistribuicao.PCBS)
      .ByName('ANEXO_IV_SR_PIBS', AAliquotas.AnexoIVSemRedistribuicao.PIBS)
      .ByName('ANEXO_V_PCBS', AAliquotas.AnexoV.PCBS)
      .ByName('ANEXO_V_PIBS', AAliquotas.AnexoV.PIBS)
      .ByName('ANEXO_V_SR_PCBS', AAliquotas.AnexoVSemRedistribuicao.PCBS)
      .ByName('ANEXO_V_SR_PIBS', AAliquotas.AnexoVSemRedistribuicao.PIBS)
      .Build()
  );

  Result := ObterPorId(novoId, AAliquotas.CodEmpresa);

  if Result = nil then
    raise Exception.Create('Linha de alíquotas efetivas do Simples Nacional não encontrada após a inclusão.');
end;

function AliquotasEfetivasSimplesRepository.Atualizar(
  const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd;
begin
  FConnection.ExecuteCommand(
    'UPDATE ALIQ_EFETIVAS_SIMPLES ' +
    ' SET FATOR_R = :FATOR_R, ' +
    '     ANEXO_I_PCBS = :ANEXO_I_PCBS, ANEXO_I_PIBS = :ANEXO_I_PIBS, ' +
    '     ANEXO_II_PCBS = :ANEXO_II_PCBS, ANEXO_II_PIBS = :ANEXO_II_PIBS, ' +
    '     ANEXO_III_PCBS = :ANEXO_III_PCBS, ANEXO_III_PIBS = :ANEXO_III_PIBS, ' +
    '     ANEXO_III_SR_PCBS = :ANEXO_III_SR_PCBS, ANEXO_III_SR_PIBS = :ANEXO_III_SR_PIBS, ' +
    '     ANEXO_IV_PCBS = :ANEXO_IV_PCBS, ANEXO_IV_PIBS = :ANEXO_IV_PIBS, ' +
    '     ANEXO_IV_SR_PCBS = :ANEXO_IV_SR_PCBS, ANEXO_IV_SR_PIBS = :ANEXO_IV_SR_PIBS, ' +
    '     ANEXO_V_PCBS = :ANEXO_V_PCBS, ANEXO_V_PIBS = :ANEXO_V_PIBS, ' +
    '     ANEXO_V_SR_PCBS = :ANEXO_V_SR_PCBS, ANEXO_V_SR_PIBS = :ANEXO_V_SR_PIBS, ' +
    '     DATA_ALTERACAO = CURRENT_TIMESTAMP ' +
    ' WHERE ID = :ID ' +
    '   AND COD_EMPRESA = :COD_EMPRESA',
    ParametersBuilder.Create(19)
      .ByName('FATOR_R', FatorRParaGravacao(AAliquotas.FatorR))
      .ByName('ANEXO_I_PCBS', AAliquotas.AnexoI.PCBS)
      .ByName('ANEXO_I_PIBS', AAliquotas.AnexoI.PIBS)
      .ByName('ANEXO_II_PCBS', AAliquotas.AnexoII.PCBS)
      .ByName('ANEXO_II_PIBS', AAliquotas.AnexoII.PIBS)
      .ByName('ANEXO_III_PCBS', AAliquotas.AnexoIII.PCBS)
      .ByName('ANEXO_III_PIBS', AAliquotas.AnexoIII.PIBS)
      .ByName('ANEXO_III_SR_PCBS', AAliquotas.AnexoIIISemRedistribuicao.PCBS)
      .ByName('ANEXO_III_SR_PIBS', AAliquotas.AnexoIIISemRedistribuicao.PIBS)
      .ByName('ANEXO_IV_PCBS', AAliquotas.AnexoIV.PCBS)
      .ByName('ANEXO_IV_PIBS', AAliquotas.AnexoIV.PIBS)
      .ByName('ANEXO_IV_SR_PCBS', AAliquotas.AnexoIVSemRedistribuicao.PCBS)
      .ByName('ANEXO_IV_SR_PIBS', AAliquotas.AnexoIVSemRedistribuicao.PIBS)
      .ByName('ANEXO_V_PCBS', AAliquotas.AnexoV.PCBS)
      .ByName('ANEXO_V_PIBS', AAliquotas.AnexoV.PIBS)
      .ByName('ANEXO_V_SR_PCBS', AAliquotas.AnexoVSemRedistribuicao.PCBS)
      .ByName('ANEXO_V_SR_PIBS', AAliquotas.AnexoVSemRedistribuicao.PIBS)
      .ByName('ID', AAliquotas.Id)
      .ByName('COD_EMPRESA', AAliquotas.CodEmpresa)
      .Build()
  );

  Result := ObterPorId(AAliquotas.Id, AAliquotas.CodEmpresa);

  if Result = nil then
    raise Exception.Create('Linha de alíquotas efetivas do Simples Nacional não encontrada após a alteração.');
end;

function AliquotasEfetivasSimplesRepository.Excluir(const AId: string;
  AEmpresaId: Integer): Boolean;
var
  LScalar: ScalarResult;
begin
  // O RETURNING do Firebird 2.5 devolve uma linha com ID vazio quando nenhuma linha é afetada.
  LScalar := FConnection.ExecuteScalar(
    'DELETE FROM ALIQ_EFETIVAS_SIMPLES ' +
    ' WHERE ID = :ID ' +
    '   AND COD_EMPRESA = :COD_EMPRESA ' +
    ' RETURNING ID',
    ParametersBuilder.Create(2)
      .ByName('ID', AId)
      .ByName('COD_EMPRESA', AEmpresaId)
      .Build()
  );
  Result := LScalar.AsString <> '';
end;

end.
