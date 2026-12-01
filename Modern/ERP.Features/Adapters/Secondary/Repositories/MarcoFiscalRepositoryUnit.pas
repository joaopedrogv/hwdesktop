unit MarcoFiscalRepositoryUnit;

interface

uses
  IMarcoFiscalRepositoryUnit,
  MarcoFiscalEtdUnit,
  MarcoFiscalTypesUnit;

type
  MarcoFiscalRepository = class(IMarcoFiscalRepository)
  public
    function ObterPorChave(const AChave: string): MarcoFiscalEtd; override;
    function SalvarSeMaisRecente(
      const AMarco: MarcoFiscalEtd): TResultadoSalvarMarcoFiscal; override;
  end;

implementation

uses
  SysUtils,
  TipoComunsUnit,
  ParameterValueUnit,
  QueryResultUnit,
  DateAndTimeNullableUnit,
  SincronizacaoTypesUnit,
  MarcoFiscalConstantsUnit;

const
  SQL_SELECT = 'SELECT CHAVE, VIGENCIA_PRODUCAO, VIGENCIA_HOMOLOGACAO, ' +
    'REL_LOGICO, ATUALIZADO_EM FROM MARCO_FISCAL';

function MarcoFiscalRepository.ObterPorChave(const AChave: string): MarcoFiscalEtd;
var
  Q: QueryResult;
  Relogio: Integer;
begin
  Result := nil;

  Q := FConnection.CreateQuery(
    SQL_SELECT + ' WHERE CHAVE = :CHAVE',
    ParametersBuilder.Create(1)
      .ByName('CHAVE', AChave)
      .Build()
  );
  try
    if Q.IsEmpty then
      Exit;

    Relogio := Q.FieldAsInteger('REL_LOGICO');

    if (Relogio < MARCO_FISCAL_RELOGIO_MIN) or (Relogio > MARCO_FISCAL_RELOGIO_MAX) then
      raise ESincronizacaoEstadoInvalido.Create(
        Format('Marco fiscal %s com relogio logico invalido: %d', [AChave, Relogio]));

    Result := MarcoFiscalEtd.Create(
      Q.FieldAsString('CHAVE'),
      Trunc(Q.FieldAsDateTime('VIGENCIA_PRODUCAO')),
      Trunc(Q.FieldAsDateTime('VIGENCIA_HOMOLOGACAO')),
      SmallInt(Relogio),
      Q.FieldAsDateTimeNullable('ATUALIZADO_EM')
    );
  finally
    Q.Free;
  end;
end;

function MarcoFiscalRepository.SalvarSeMaisRecente(
  const AMarco: MarcoFiscalEtd): TResultadoSalvarMarcoFiscal;
var
  Q: QueryResult;
  Existe: Boolean;
  RelogioLocal, RelogioRecebido: Integer;
  VigenciaProducaoLocal, VigenciaHomologacaoLocal: TDate;
  RelogioAnterior: SmallInt;
  VigenciaProducaoAnterior, VigenciaHomologacaoAnterior: TDate;
  LinhaDaInsercao: Boolean;

  procedure LerLinhaComLock;
  begin
    Q := FConnection.CreateQuery(
      SQL_SELECT + ' WHERE CHAVE = :CHAVE WITH LOCK',
      ParametersBuilder.Create(1)
        .ByName('CHAVE', AMarco.Chave)
        .Build()
    );
    try
      Existe := not Q.IsEmpty;

      if Existe then
      begin
        RelogioLocal := Q.FieldAsInteger('REL_LOGICO');

        if (RelogioLocal < MARCO_FISCAL_RELOGIO_MIN)
          or (RelogioLocal > MARCO_FISCAL_RELOGIO_MAX) then
          raise ESincronizacaoEstadoInvalido.Create(
            Format('Marco fiscal %s com relogio logico invalido: %d',
              [AMarco.Chave, RelogioLocal]));

        VigenciaProducaoLocal := Trunc(Q.FieldAsDateTime('VIGENCIA_PRODUCAO'));
        VigenciaHomologacaoLocal := Trunc(Q.FieldAsDateTime('VIGENCIA_HOMOLOGACAO'));
      end
      else
      begin
        RelogioLocal := 0;
        VigenciaProducaoLocal := 0;
        VigenciaHomologacaoLocal := 0;
      end;
    finally
      Q.Free;
    end;
  end;

  procedure InserirSeAusente;
  begin
    FConnection.ExecuteCommand(
      'INSERT INTO MARCO_FISCAL ' +
      '(CHAVE, VIGENCIA_PRODUCAO, VIGENCIA_HOMOLOGACAO, REL_LOGICO, ATUALIZADO_EM) ' +
      'SELECT :CHAVE, :VIGENCIA_PRODUCAO, :VIGENCIA_HOMOLOGACAO, :REL_LOGICO, :ATUALIZADO_EM ' +
      'FROM RDB$DATABASE ' +
      'WHERE NOT EXISTS (SELECT 1 FROM MARCO_FISCAL M WHERE M.CHAVE = :CHAVE_FILTRO)',
      ParametersBuilder.Create(6)
        .ByName('CHAVE', AMarco.Chave)
        .ByName('VIGENCIA_PRODUCAO', AMarco.VigenciaProducao)
        .ByName('VIGENCIA_HOMOLOGACAO', AMarco.VigenciaHomologacao)
        .ByName('REL_LOGICO', RelogioRecebido)
        .ByName('ATUALIZADO_EM', AMarco.AtualizadoEm)
        .ByName('CHAVE_FILTRO', AMarco.Chave)
        .Build()
    );
  end;

  procedure AtualizarSeMaisRecente;
  begin
    FConnection.ExecuteCommand(
      'UPDATE MARCO_FISCAL ' +
      'SET VIGENCIA_PRODUCAO = :VIGENCIA_PRODUCAO, ' +
      '    VIGENCIA_HOMOLOGACAO = :VIGENCIA_HOMOLOGACAO, ' +
      '    REL_LOGICO = :REL_LOGICO_NOVO, ' +
      '    ATUALIZADO_EM = :ATUALIZADO_EM ' +
      'WHERE CHAVE = :CHAVE ' +
      '  AND REL_LOGICO < :REL_LOGICO_CONDICAO',
      ParametersBuilder.Create(6)
        .ByName('VIGENCIA_PRODUCAO', AMarco.VigenciaProducao)
        .ByName('VIGENCIA_HOMOLOGACAO', AMarco.VigenciaHomologacao)
        .ByName('REL_LOGICO_NOVO', RelogioRecebido)
        .ByName('ATUALIZADO_EM', AMarco.AtualizadoEm)
        .ByName('CHAVE', AMarco.Chave)
        .ByName('REL_LOGICO_CONDICAO', RelogioRecebido)
        .Build()
    );
  end;

  function LinhaCorrespondeAoRecebido: Boolean;
  begin
    Result := Existe
      and (RelogioLocal = RelogioRecebido)
      and (VigenciaProducaoLocal = Trunc(AMarco.VigenciaProducao))
      and (VigenciaHomologacaoLocal = Trunc(AMarco.VigenciaHomologacao));
  end;

begin
  if Trim(AMarco.Chave) = '' then
    raise ESincronizacaoEstadoInvalido.Create('Marco fiscal sem chave.');

  RelogioRecebido := AMarco.RelogioLogico;

  if (RelogioRecebido < MARCO_FISCAL_RELOGIO_MIN)
    or (RelogioRecebido > MARCO_FISCAL_RELOGIO_MAX) then
    raise ESincronizacaoEstadoInvalido.Create(
      Format('Marco fiscal %s com relogio logico invalido: %d',
        [AMarco.Chave, RelogioRecebido]));

  LerLinhaComLock;
  LinhaDaInsercao := False;

  if not Existe then
  begin
    InserirSeAusente;
    LerLinhaComLock;
    LinhaDaInsercao := LinhaCorrespondeAoRecebido;
  end;

  if not Existe then
    raise ESincronizacaoEstadoInvalido.Create(
      'Nao foi possivel confirmar a gravacao do marco fiscal ' + AMarco.Chave + '.');

  if LinhaDaInsercao then
  begin
    Result := TResultadoSalvarMarcoFiscal.Aplicada(
      SmallInt(RelogioRecebido), 0, 0, 0
    );
    Exit;
  end;

  if RelogioLocal < RelogioRecebido then
  begin
    RelogioAnterior := SmallInt(RelogioLocal);
    VigenciaProducaoAnterior := VigenciaProducaoLocal;
    VigenciaHomologacaoAnterior := VigenciaHomologacaoLocal;

    AtualizarSeMaisRecente;
    LerLinhaComLock;

    if (not Existe) or (RelogioLocal <> RelogioRecebido) then
      raise ESincronizacaoEstadoInvalido.Create(
        'Nao foi possivel confirmar a atualizacao do marco fiscal ' + AMarco.Chave + '.');

    Result := TResultadoSalvarMarcoFiscal.Aplicada(
      SmallInt(RelogioRecebido),
      RelogioAnterior,
      VigenciaProducaoAnterior,
      VigenciaHomologacaoAnterior
    );
    Exit;
  end;

  Result := TResultadoSalvarMarcoFiscal.Ignorada(
    SmallInt(RelogioLocal),
    SmallInt(RelogioLocal),
    VigenciaProducaoLocal,
    VigenciaHomologacaoLocal,
    'relogio_menor_ou_igual'
  );
end;

end.
