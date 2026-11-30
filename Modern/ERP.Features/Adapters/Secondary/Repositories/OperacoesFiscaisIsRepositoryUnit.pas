unit OperacoesFiscaisIsRepositoryUnit;

interface

uses
  IOperacoesFiscaisIsRepositoryUnit,
  BaseRepositoryUnit,
  TipoComunsUnit,
  OperacaoFiscalIsEtdUnit;

type
  OperacoesFiscaisIsRepository = class(IOperacoesFiscaisIsRepository)
  public
    function Post(Input: OperacaoFiscalIsEtd): OperacaoFiscalIsEtd; override;
    function Put(Input: OperacaoFiscalIsEtd): OperacaoFiscalIsEtd; override;
    function GetById(const Id: string): OperacaoFiscalIsEtd; override;
    function GetByOpInternaGrupoFiscal(
      const OpInternaId, GrupoFiscalId: string;
      EmpresaId: Integer;
      Data: TDate
    ): OperacaoFiscalIsEtdList; override;
  end;

implementation

uses
  SysUtils,
  StatusRegistroEnumUnit,
  ParameterValueUnit, QueryResultUnit,
  IDataBaseConnectionUnit,
  StringServiceUnit,
  Classes, Contnrs, ArrayServiceUnit,
  OperacaoFiscalIbsCbsCondicaoEtdUnit;

type
  CondicaoPersistida = record
    OpFiscaisId: string;
    Atributo: Integer;
    Valor: Integer;
  end;

  CondicaoPersistidaArray = array of CondicaoPersistida;

function MontarFiltroIn(const AIds: TArrayString;
  const AParams: IParametersBuilder): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to High(AIds) do
  begin
    if I > 0 then
      Result := Result + ', ';
    Result := Result + ':P' + IntToStr(I);
    AParams.ByName('P' + IntToStr(I), AIds[I]);
  end;
end;

function LoadCondicoesPersistidas(
  const AConnection: IDataBaseConnection;
  const AIds: TArrayString
): CondicaoPersistidaArray;
var
  Q: QueryResult;
  Params: IParametersBuilder;
  Filtro: string;
  Count: Integer;
begin
  SetLength(Result, 0);

  if Length(AIds) = 0 then
    Exit;

  Params := ParametersBuilder.Create(Length(AIds));
  Filtro := MontarFiltroIn(AIds, Params);

  Q := AConnection.CreateQuery(
    'SELECT OP_FISCAIS_ID, ATRIBUTO, VALOR ' +
    ' FROM OP_FISCAIS_IS_COND ' +
    ' WHERE OP_FISCAIS_ID IN (' + Filtro + ') ' +
    ' ORDER BY OP_FISCAIS_ID, ATRIBUTO, VALOR',
    Params.Build()
  );
  try
    Count := 0;
    while not Q.Eof do
    begin
      SetLength(Result, Count + 1);
      Result[Count].OpFiscaisId := Q.FieldAsString('OP_FISCAIS_ID');
      Result[Count].Atributo := Q.FieldAsInteger('ATRIBUTO');
      Result[Count].Valor := Q.FieldAsInteger('VALOR');
      Inc(Count);
      Q.Next();
    end;
  finally
    Q.Free();
  end;
end;

function CondicoesDoVinculo(
  const ARows: CondicaoPersistidaArray;
  const AOpFiscaisId: string
): OperacaoFiscalIbsCbsCondicaoEtdArray;
var
  I, Count, AtributoAtual: Integer;
  Valores: TArrayInteger;
  TemAtributo: Boolean;
begin
  SetLength(Result, 0);
  SetLength(Valores, 0);
  Count := 0;
  AtributoAtual := 0;
  TemAtributo := False;

  for I := 0 to High(ARows) do
  begin
    if ARows[I].OpFiscaisId <> AOpFiscaisId then
      Continue;

    if TemAtributo and (ARows[I].Atributo <> AtributoAtual) then
    begin
      SetLength(Result, Count + 1);
      Result[Count] := OperacaoFiscalIbsCbsCondicaoEtd.Create(
        OperacaoFiscalIbsCbsCondicoes.CodigoParaAtributo(AtributoAtual),
        Valores
      );
      Inc(Count);
      SetLength(Valores, 0);
    end;

    AtributoAtual := ARows[I].Atributo;
    TemAtributo := True;
    SetLength(Valores, Length(Valores) + 1);
    Valores[High(Valores)] := ARows[I].Valor;
  end;

  if TemAtributo then
  begin
    SetLength(Result, Count + 1);
    Result[Count] := OperacaoFiscalIbsCbsCondicaoEtd.Create(
      OperacaoFiscalIbsCbsCondicoes.CodigoParaAtributo(AtributoAtual),
      Valores
    );
  end;
end;

procedure InserirCondicoes(
  const AConnection: IDataBaseConnection;
  const AOpFiscaisId: string;
  const ACondicoes: OperacaoFiscalIbsCbsCondicaoEtdArray
);
var
  I, J: Integer;
begin
  for I := 0 to High(ACondicoes) do
    for J := 0 to High(ACondicoes[I].Valores) do
      AConnection.ExecuteCommand(
        'INSERT INTO OP_FISCAIS_IS_COND (OP_FISCAIS_ID, ATRIBUTO, VALOR) ' +
        ' VALUES (:OP_FISCAIS_ID, :ATRIBUTO, :VALOR)',
        ParametersBuilder.Create(3)
          .ByName('OP_FISCAIS_ID', AOpFiscaisId)
          .ByName('ATRIBUTO', OperacaoFiscalIbsCbsCondicoes.AtributoParaCodigo(
            ACondicoes[I].Atributo))
          .ByName('VALOR', ACondicoes[I].Valores[J])
          .Build()
      );
end;

procedure SubstituirCondicoes(
  const AConnection: IDataBaseConnection;
  const AOpFiscaisId: string;
  const ACondicoes: OperacaoFiscalIbsCbsCondicaoEtdArray
);
begin
  AConnection.ExecuteCommand(
    'DELETE FROM OP_FISCAIS_IS_COND ' +
    ' WHERE OP_FISCAIS_ID = :OP_FISCAIS_ID',
    ParametersBuilder.Create(1).ByName('OP_FISCAIS_ID', AOpFiscaisId).Build()
  );

  InserirCondicoes(AConnection, AOpFiscaisId, ACondicoes);
end;

function CreateItemFromQuery(Q: QueryResult; const E: TArrayInteger): OperacaoFiscalIsEtd;
begin
  Result := OperacaoFiscalIsEtd.Create(
    Q.FieldAsString('ID'),
    Q.FieldAsString('OP_INTERNA_ID'),
    Q.FieldAsString('REGRA_FISCAL_ID'),
    Q.FieldAsStringNullable('GRUPO_FISCAL_ID'),
    Q.FieldAsDate('DATA_INI_VIGENCIA'),
    Q.FieldAsDateNullable('DATA_FIM_VIGENCIA'),
    Q.FieldAsDateTime('DATA_CADASTRO'),
    Q.FieldAsDateTime('DATA_ALTERACAO'),
    StatusRegistroEnum( Q.FieldAsInteger('ATIVO') ),
    E
  );

  Result.OperacaoInternaDescricao := Q.FieldAsString('OP_DESCRICAO');
  Result.GrupoFiscalDescricao := Q.FieldAsString('GRUPO_DESCRICAO');
  Result.RegraFiscalDescricao := Q.FieldAsString('REGRA_DESCRICAO');
end;

function EmpresasDoAgregado(Q: QueryResult): TArrayInteger;
var
  Count: Integer;
begin
  SetLength(Result, 0);
  Count := 0;

  while not Q.DataSet.Eof do
  begin
    if not Q.FieldIsNull('COD_EMPRESA') then
    begin
      SetLength(Result, Count + 1);
      Result[Count] := Q.FieldAsInteger('COD_EMPRESA');
      Inc(Count);
    end;
    Q.DataSet.Next();
  end;
end;

{ OperacoesFiscaisIsRepository }

function OperacoesFiscaisIsRepository.GetById(const Id: string): OperacaoFiscalIsEtd;
var
  Q: QueryResult;
  Ids: TArrayString;
  SemEmpresas: TArrayInteger;
  Item: OperacaoFiscalIsEtd;
begin
  Result := nil;
  Item := nil;

  Q := FConnection.CreateQuery(
    'SELECT o.ID, o.OP_INTERNA_ID, o.REGRA_FISCAL_ID, o.GRUPO_FISCAL_ID, ' +
    ' o.DATA_INI_VIGENCIA, o.DATA_FIM_VIGENCIA, o.DATA_CADASTRO, o.DATA_ALTERACAO, o.ATIVO, ' +
    ' e.COD_EMPRESA, ' +
    ' op.DESCRICAO as OP_DESCRICAO, g.DESCRICAO as GRUPO_DESCRICAO, ' +
    ' r.DESCRICAO as REGRA_DESCRICAO ' +
    ' FROM OP_FISCAIS_IS o ' +
    ' INNER JOIN OP_INTERNAS op ON op.ID = o.OP_INTERNA_ID ' +
    ' LEFT JOIN GRUPOS_FISCAIS g ON g.ID = o.GRUPO_FISCAL_ID ' +
    ' INNER JOIN REGRAS_FISCAIS_IS r ON r.ID = o.REGRA_FISCAL_ID ' +
    ' LEFT JOIN OP_FISCAIS_IS_EMP e ON e.OP_FISCAIS_ID = o.ID ' +
    ' WHERE o.ID = :ID ' +
    ' ORDER BY e.COD_EMPRESA',
    ParametersBuilder.Create(1).ByName('ID', Id).Build()
  );
  try
    if not Q.IsEmpty then
    begin
      SetLength(SemEmpresas, 0);
      Item := CreateItemFromQuery( Q, SemEmpresas );
      try
        Item.EmpresasId := EmpresasDoAgregado(Q);
      except
        Item.Free;
        raise;
      end;
    end;
  finally
    Q.Free();
  end;

  if Item = nil then
    Exit;

  try
    SetLength(Ids, 1);
    Ids[0] := Item.Id;
    Item.Condicoes := CondicoesDoVinculo(
      LoadCondicoesPersistidas(FConnection, Ids), Item.Id);
    Result := Item;
  except
    Item.Free;
    raise;
  end;
end;

function OperacoesFiscaisIsRepository.GetByOpInternaGrupoFiscal(
  const OpInternaId, GrupoFiscalId: string; EmpresaId: Integer;
  Data: TDate): OperacaoFiscalIsEtdList;
var
  Q: QueryResult;
  Ids: TArrayString;
  Lista: OperacaoFiscalIsEtdList;
  CondicoesPersistidas: CondicaoPersistidaArray;
  I: Integer;
begin
  Result := nil;
  Lista := OperacaoFiscalIsEtdList.Create();

  try
    if Trim(OpInternaId) <> '' then
    begin
      Q := FConnection.CreateQuery(
        'SELECT o.ID, o.OP_INTERNA_ID, o.REGRA_FISCAL_ID, o.GRUPO_FISCAL_ID, ' +
        ' o.DATA_INI_VIGENCIA, o.DATA_FIM_VIGENCIA, o.DATA_CADASTRO, o.DATA_ALTERACAO, o.ATIVO, ' +
        ' e.COD_EMPRESA, ' +
        ' op.DESCRICAO as OP_DESCRICAO, g.DESCRICAO as GRUPO_DESCRICAO, ' +
        ' r.DESCRICAO as REGRA_DESCRICAO ' +
        ' FROM OP_FISCAIS_IS o ' +
        ' INNER JOIN OP_INTERNAS op ON op.ID = o.OP_INTERNA_ID ' +
        ' LEFT JOIN GRUPOS_FISCAIS g ON g.ID = o.GRUPO_FISCAL_ID ' +
        ' INNER JOIN REGRAS_FISCAIS_IS r ON r.ID = o.REGRA_FISCAL_ID ' +
        ' INNER JOIN OP_FISCAIS_IS_EMP e ON e.OP_FISCAIS_ID = o.ID ' +
        ' WHERE o.OP_INTERNA_ID = :OP_INTERNA_ID ' +
        ' AND o.ATIVO = :ATIVO ' +
        ' AND (o.GRUPO_FISCAL_ID = :GRUPO_FISCAL_ID OR o.GRUPO_FISCAL_ID IS NULL) ' +
        ' AND e.COD_EMPRESA = :COD_EMPRESA ' +
        ' AND :DATA BETWEEN o.DATA_INI_VIGENCIA AND COALESCE(o.DATA_FIM_VIGENCIA, :DATA)',
        ParametersBuilder.Create(5)
          .ByName('OP_INTERNA_ID', Trim(OpInternaId))
          .ByName('ATIVO', Ord(saAtivo))
          .ByName('GRUPO_FISCAL_ID', Trim(GrupoFiscalId))
          .ByName('COD_EMPRESA', EmpresaId)
          .ByName('DATA', Data)
          .Build()
      );
      try
        if not Q.IsEmpty then
        begin
          SetLength(Ids, 0);

          while not Q.Eof do
          begin
            Lista.Add( CreateItemFromQuery( Q, ArrayService.MakeArrayInt(EmpresaId)));

            SetLength(Ids, Length(Ids) + 1);
            Ids[High(Ids)] := OperacaoFiscalIsEtd(Lista[Lista.Count - 1]).Id;

            Q.Next();
          end;

          CondicoesPersistidas := LoadCondicoesPersistidas(FConnection, Ids);

          for I := 0 to Lista.Count - 1 do
            OperacaoFiscalIsEtd(Lista[I]).Condicoes := CondicoesDoVinculo(
              CondicoesPersistidas, OperacaoFiscalIsEtd(Lista[I]).Id);
        end;

      finally
        Q.Free();
      end;
    end;

    Result := Lista;

  except
    Lista.Free;
    raise;
  end;
end;

function OperacoesFiscaisIsRepository.Post(Input: OperacaoFiscalIsEtd): OperacaoFiscalIsEtd;
var
  Params: ParametersValues;
  registroId: string;
begin
  registroId := GenerateNewUUID();

  Params := ParametersBuilder.Create(7)
      .ByName('ID', registroId )
      .ByName('OP_INTERNA_ID', Input.OperacaoInternaId )
      .ByName('REGRA_FISCAL_ID', Input.RegraFiscalId )
      .ByName('GRUPO_FISCAL_ID', Input.GrupoFiscalId )
      .ByName('DATA_INI_VIGENCIA', Input.InicioVigencia )
      .ByName('DATA_FIM_VIGENCIA', Input.FimVigencia )
      .ByName('ATIVO', Ord(Input.Ativo) )
      .Build();

  // A transacao pertence ao caso de uso; a gravacao e a releitura usam a conexao recebida.
  FConnection.ExecuteCommand(
    'INSERT INTO OP_FISCAIS_IS ' +
    ' (ID, OP_INTERNA_ID, REGRA_FISCAL_ID, GRUPO_FISCAL_ID, ' +
    '    DATA_INI_VIGENCIA, DATA_FIM_VIGENCIA, ATIVO) ' +
    ' VALUES ' +
    '(:ID, :OP_INTERNA_ID, :REGRA_FISCAL_ID, :GRUPO_FISCAL_ID, ' +
    '    :DATA_INI_VIGENCIA, :DATA_FIM_VIGENCIA, :ATIVO)',
    Params
  );

  if Length(Input.EmpresasId) > 0 then
    FConnection.ExecuteCommand(
      Format(
        'INSERT INTO OP_FISCAIS_IS_EMP ' +
        '  (OP_FISCAIS_ID, COD_EMPRESA) ' +
        'SELECT CAST(:P_0 AS CHAR(36)), E.COD_EMPRESA FROM EMPRESA E ' +
        'WHERE E.COD_EMPRESA IN (%s) ', [ StringService.Join(',', ArrayService.IntArrayToStringArray(Input.EmpresasId)) ]
      ),
      ParametersBuilder.Create(1).Add( registroId ).Build()
    );

  InserirCondicoes(FConnection, registroId, Input.Condicoes);

  Result := GetById( registroId );
end;

function OperacoesFiscaisIsRepository.Put(Input: OperacaoFiscalIsEtd): OperacaoFiscalIsEtd;
var
  Params: ParametersValues;
begin
  Params := ParametersBuilder.Create(7)
      .ByName('ID', Input.Id )
      .ByName('OP_INTERNA_ID', Input.OperacaoInternaId )
      .ByName('REGRA_FISCAL_ID', Input.RegraFiscalId )
      .ByName('GRUPO_FISCAL_ID', Input.GrupoFiscalId )
      .ByName('DATA_INI_VIGENCIA', Input.InicioVigencia )
      .ByName('DATA_FIM_VIGENCIA', Input.FimVigencia )
      .ByName('ATIVO', Ord(Input.Ativo) )
      .Build();

  // A transacao pertence ao caso de uso; a gravacao e a releitura usam a conexao recebida.
  FConnection.ExecuteCommand(
    'UPDATE OP_FISCAIS_IS ' +
    ' SET OP_INTERNA_ID = :OP_INTERNA_ID, REGRA_FISCAL_ID = :REGRA_FISCAL_ID, ' +
    ' GRUPO_FISCAL_ID = :GRUPO_FISCAL_ID, ' +
    ' DATA_INI_VIGENCIA = :DATA_INI_VIGENCIA, DATA_FIM_VIGENCIA = :DATA_FIM_VIGENCIA, ' +
    ' ATIVO = :ATIVO, DATA_ALTERACAO = CURRENT_TIMESTAMP ' +
    'WHERE ID = :ID',
    Params
  );

  if Length(Input.EmpresasId) = 0 then
    FConnection.ExecuteCommand(
      'DELETE FROM OP_FISCAIS_IS_EMP ' +
      'WHERE OP_FISCAIS_ID = :ID ',
      ParametersBuilder.Create(1).Add( Input.Id ).Build()
    )
  else
  begin
    FConnection.ExecuteCommand(
      Format(
        'DELETE FROM OP_FISCAIS_IS_EMP ' +
        'WHERE OP_FISCAIS_ID = :ID ' +
        'AND COD_EMPRESA NOT IN (%s)', [ StringService.Join(',', ArrayService.IntArrayToStringArray(Input.EmpresasId)) ]
      ),
      ParametersBuilder.Create(1).Add( Input.Id ).Build()
    );
    FConnection.ExecuteCommand(
      Format(
        'INSERT INTO OP_FISCAIS_IS_EMP ' +
        '  (OP_FISCAIS_ID, COD_EMPRESA) ' +
        'SELECT CAST(:ID AS CHAR(36)), E.COD_EMPRESA FROM EMPRESA E ' +
        '  LEFT JOIN OP_FISCAIS_IS_EMP R ON ' +
        '    R.COD_EMPRESA = E.COD_EMPRESA AND' +
        '    R.OP_FISCAIS_ID = :ID ' +
        'WHERE E.COD_EMPRESA IN (%s) ' +
        'AND R.OP_FISCAIS_ID IS NULL ', [ StringService.Join(',', ArrayService.IntArrayToStringArray(Input.EmpresasId)) ]
      ),
      ParametersBuilder.Create(1).ByName('ID', Input.Id ).Build()
    );
  end;

  SubstituirCondicoes(FConnection, Input.Id, Input.Condicoes);

  Result := GetById( Input.Id );
end;

end.
