unit RegrasFiscaisIsRepositoryUnit;

interface

uses
  IRegrasFiscaisIsRepositoryUnit,
  BaseRepositoryUnit,
  RegraFiscalIsEtdUnit;

type
  RegrasFiscaisIsRepository = class(IRegrasFiscaisIsRepository)
  public
    function Post(Input: RegraFiscalIsEtd): RegraFiscalIsEtd; override;
    function Put(Input: RegraFiscalIsEtd): RegraFiscalIsEtd; override;
    function GetById(const Id: string): RegraFiscalIsEtd; override;
    function ListCurrentAndActives(const CurrentId: string): RegrasFiscaisIsEtd; override;
  end;

implementation

uses
  SysUtils,
  Classes,
  StatusRegistroEnumUnit,
  ParameterValueUnit, TipoComunsUnit, QueryResultUnit,
  IDataBaseConnectionUnit, ArrayServiceUnit, StringServiceUnit;

function CreateItemFromQuery(Q: QueryResult; const E: TArrayInteger): RegraFiscalIsEtd;
begin
  Result := RegraFiscalIsEtd.Create(
    Q.FieldAsString('id'),
    Q.FieldAsString('descricao'),
    Q.FieldAsString('cClassTrib'),
    Q.FieldAsDate('data_ini_vigencia'),
    Q.FieldAsDateNullable('data_fim_vigencia'),
    Q.FieldAsDateTime('data_cadastro'),
    Q.FieldAsDateTime('data_alteracao'),
    StatusRegistroEnum(Q.FieldAsInteger('ativo')),
    E
  );
end;

{ RegrasFiscaisIsRepository }

function RegrasFiscaisIsRepository.GetById(const Id: string): RegraFiscalIsEtd;
var
  EmpresasId, EVazio: TArrayInteger;
  registro: RegraFiscalIsEtd;
  query: QueryResult;
  count: Integer;

  {$REGION 'AddEmpresa'}
  procedure AddEmpresa(Q: QueryResult);
  begin
    if not Q.FieldIsNull('COD_EMPRESA') then
    begin
      if count >= Length(EmpresasId) then
        SetLength(EmpresasId, Length(EmpresasId) * 2);

      EmpresasId[count] := Q.FieldAsInteger('COD_EMPRESA');
      Inc(count);
    end;
  end;
  {$ENDREGION}

begin
  query := FConnection.CreateQuery(
    'select r.ID, r.DESCRICAO, r.CCLASSTRIB, r.DATA_INI_VIGENCIA, r.DATA_FIM_VIGENCIA, ' +
    'r.DATA_CADASTRO, r.DATA_ALTERACAO, r.ATIVO, ' +
    'e.COD_EMPRESA ' +
    'from REGRAS_FISCAIS_IS r ' +
    'left join REGRAS_FISCAIS_IS_EMP e on e.REGRA_FISCAL_ID = r.ID ' +
    'where r.ID = :ID ',
    ParametersBuilder.Create(1)
      .ByName('ID', Id)
      .Build()
  );
  try
    if query.IsEmpty then
    begin
      Result := nil;
      Exit;
    end;

    SetLength(EVazio, 0);
    SetLength(EmpresasId, 10);
    count := 0;
    registro := CreateItemFromQuery( query, EVazio );

    try
      while not query.DataSet.Eof do
      begin
        AddEmpresa( query );
        query.DataSet.Next();
      end;

      SetLength(EmpresasId, count);
      registro.EmpresasId := EmpresasId;
      Result := registro;

    except on E: Exception do
      begin
        registro.Free();
        raise;
      end;
    end;

  finally
    query.Free();
  end;
end;

function RegrasFiscaisIsRepository.ListCurrentAndActives(
  const CurrentId: string): RegrasFiscaisIsEtd;
var
  EmpresasId, EVazio: TArrayInteger;
  registro: RegraFiscalIsEtd;
  query: QueryResult;
  count: Integer;

  {$REGION 'AddEmpresa'}
  procedure AddEmpresa(Q: QueryResult);
  begin
    if not Q.FieldIsNull('COD_EMPRESA') then
    begin
      if count >= Length(EmpresasId) then
        SetLength(EmpresasId, Length(EmpresasId) * 2);

      EmpresasId[count] := Q.FieldAsInteger('COD_EMPRESA');
      Inc(count);
    end;
  end;
  {$ENDREGION}

begin
  Result := RegrasFiscaisIsEtd.Create;
  SetLength(EVazio, 0);

  query := FConnection.CreateQuery(
    'select r.ID, r.DESCRICAO, r.CCLASSTRIB, r.DATA_INI_VIGENCIA, r.DATA_FIM_VIGENCIA, ' +
    'r.DATA_CADASTRO, r.DATA_ALTERACAO, r.ATIVO, ' +
    'e.COD_EMPRESA ' +
    'from REGRAS_FISCAIS_IS r ' +
    'left join REGRAS_FISCAIS_IS_EMP e on e.REGRA_FISCAL_ID = r.ID ' +
    'where r.ID = :CURRENT_ID or r.ATIVO = :ATIVO ' +
    'order by r.DESCRICAO, r.ID, e.COD_EMPRESA ',
    ParametersBuilder.Create(2)
      .ByName('CURRENT_ID', CurrentId)
      .ByName('ATIVO', Ord(saAtivo))
      .Build()
  );
  try
    if query.IsEmpty then
      Exit;

    SetLength(EmpresasId, 10);
    count := 0;
    registro := CreateItemFromQuery( query, EVazio );

    try
      while not query.DataSet.Eof do
      begin
        if query.FieldAreEquals('ID', registro.Id) then
          AddEmpresa( query )
        else
        begin
          SetLength(EmpresasId, count);
          registro.EmpresasId := EmpresasId;
          Result.Add( registro );
          registro := nil;
          count := 0;
          AddEmpresa( query );
          registro := CreateItemFromQuery( query, EVazio );
        end;

        query.DataSet.Next();
      end;

      SetLength(EmpresasId, count);
      registro.EmpresasId := EmpresasId;
      Result.Add( registro );

    except on E: Exception do
      begin
        registro.Free();
        Result.Free();
        raise;
      end;
    end;

  finally
    query.Free();
  end;
end;

function RegrasFiscaisIsRepository.Post(Input: RegraFiscalIsEtd): RegraFiscalIsEtd;
var
  Params: ParametersValues;
  registroId: string;
begin
  registroId := GenerateNewUUID();

  Params := ParametersBuilder.Create(6)
      .ByName('ID', registroId )
      .ByName('DESCRICAO', Input.Descricao )
      .ByName('CCLASSTRIB', Input.CClassTrib )
      .ByName('DATA_INI_VIGENCIA', Input.InicioVigencia )
      .ByName('DATA_FIM_VIGENCIA', Input.FimVigencia )
      .ByName('ATIVO', Ord(Input.Ativo) )
      .Build();

  // A transacao pertence ao caso de uso; a gravacao e a releitura usam a conexao recebida.
  FConnection.ExecuteCommand(
    'INSERT INTO REGRAS_FISCAIS_IS ' +
    '(ID, DESCRICAO, CCLASSTRIB, DATA_INI_VIGENCIA, DATA_FIM_VIGENCIA, ATIVO)' +
    ' VALUES ' +
    '(:ID, :DESCRICAO, :CCLASSTRIB, :DATA_INI_VIGENCIA, :DATA_FIM_VIGENCIA, :ATIVO)',
    Params
  );

  if Length(Input.EmpresasId) > 0 then
    FConnection.ExecuteCommand(
      Format(
        'INSERT INTO REGRAS_FISCAIS_IS_EMP ' +
        '  (REGRA_FISCAL_ID, COD_EMPRESA) ' +
        'SELECT CAST(:P_0 AS CHAR(36)), E.COD_EMPRESA FROM EMPRESA E ' +
        'WHERE E.COD_EMPRESA IN (%s) ', [ StringService.Join(',', ArrayService.IntArrayToStringArray(Input.EmpresasId)) ]
      ),
      ParametersBuilder.Create(1).Add( registroId ).Build()
    );

  Result := GetById( registroId );
end;

function RegrasFiscaisIsRepository.Put(Input: RegraFiscalIsEtd): RegraFiscalIsEtd;
var
  Params: ParametersValues;
begin
  Params := ParametersBuilder.Create(6)
      .ByName('ID', Input.Id )
      .ByName('DESCRICAO', Input.Descricao )
      .ByName('CCLASSTRIB', Input.CClassTrib )
      .ByName('DATA_INI_VIGENCIA', Input.InicioVigencia )
      .ByName('DATA_FIM_VIGENCIA', Input.FimVigencia )
      .ByName('ATIVO', Ord(Input.Ativo) )
      .Build();

  // A transacao pertence ao caso de uso; a gravacao e a releitura usam a conexao recebida.
  FConnection.ExecuteCommand(
    'UPDATE REGRAS_FISCAIS_IS ' +
    ' SET DESCRICAO = :DESCRICAO, CCLASSTRIB = :CCLASSTRIB, ' +
    ' DATA_INI_VIGENCIA = :DATA_INI_VIGENCIA, DATA_FIM_VIGENCIA = :DATA_FIM_VIGENCIA, ' +
    ' ATIVO = :ATIVO, DATA_ALTERACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID = :ID',
    Params
  );

  if Length(Input.EmpresasId) = 0 then
    FConnection.ExecuteCommand(
      'DELETE FROM REGRAS_FISCAIS_IS_EMP ' +
      'WHERE REGRA_FISCAL_ID = :ID ',
      ParametersBuilder.Create(1).Add( Input.Id ).Build()
    )
  else
  begin
    FConnection.ExecuteCommand(
      Format(
        'DELETE FROM REGRAS_FISCAIS_IS_EMP ' +
        'WHERE REGRA_FISCAL_ID = :ID ' +
        'AND COD_EMPRESA NOT IN (%s)', [ StringService.Join(',', ArrayService.IntArrayToStringArray(Input.EmpresasId)) ]
      ),
      ParametersBuilder.Create(1).Add( Input.Id ).Build()
    );
    FConnection.ExecuteCommand(
      Format(
        'INSERT INTO REGRAS_FISCAIS_IS_EMP ' +
        '  (REGRA_FISCAL_ID, COD_EMPRESA) ' +
        'SELECT CAST(:ID AS CHAR(36)), E.COD_EMPRESA FROM EMPRESA E ' +
        '  LEFT JOIN REGRAS_FISCAIS_IS_EMP R ON ' +
        '    R.COD_EMPRESA = E.COD_EMPRESA AND' +
        '    R.REGRA_FISCAL_ID = :ID ' +
        'WHERE E.COD_EMPRESA IN (%s) ' +
        'AND R.REGRA_FISCAL_ID IS NULL ', [ StringService.Join(',', ArrayService.IntArrayToStringArray(Input.EmpresasId)) ]
      ),
      ParametersBuilder.Create(1).ByName('ID', Input.Id ).Build()
    );
  end;

  Result := GetById( Input.Id );
end;

end.
