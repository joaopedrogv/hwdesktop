unit SalvarAliquotasEfetivasSimplesUseCaseUnit;

interface

uses
  TipoComunsUnit,
  IDataBaseConnectionUnit,
  ISessionContextUnit,
  IAliquotasEfetivasSimplesRepositoryUnit,
  IRegimesSimplesRepositoryUnit,
  AliquotasEfetivasSimplesEtdUnit,
  AliquotasEfetivasSimplesSalvarOutputUnit;

type
  ISalvarAliquotasEfetivasSimplesUseCase = interface
    ['{56E96C86-89A8-487B-A586-3D88C1ABB3BA}']
    function Executar(AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesSalvarOutput;
  end;

  SalvarAliquotasEfetivasSimplesUseCase = class(TInterfacedObject, ISalvarAliquotasEfetivasSimplesUseCase)
  private
    FConnection: IDataBaseConnection;
    FSession: ISessionContext;
    FAliquotasRepo: IAliquotasEfetivasSimplesRepository;
    FRegimesRepo: IRegimesSimplesRepository;
    function CalcularAvisos(AEmpresaId: Integer; const AEmpresaTexto: string;
      const AAliquotas: AliquotasEfetivasSimplesEtd): TArrayString;
  public
    constructor Create(AConnection: IDataBaseConnection; ASession: ISessionContext;
      AAliquotasRepo: IAliquotasEfetivasSimplesRepository; ARegimesRepo: IRegimesSimplesRepository);

    function Executar(AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesSalvarOutput;
  end;

implementation

uses
  SysUtils,
  DateUtils,
  ITransactionUnit,
  IEntityValidatorUnit,
  RegimeSimplesServiceUnit,
  RegimeSimplesEtdUnit,
  RegimeSimplesTypesUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesValidacaoFactoryUnit;

function TemAlgumIbs(const AAliquotas: AliquotasEfetivasSimplesEtd): Boolean;
begin
  Result := AAliquotas.AnexoI.PIBS.HasValue or AAliquotas.AnexoII.PIBS.HasValue or
    AAliquotas.AnexoIII.PIBS.HasValue or AAliquotas.AnexoIIISemRedistribuicao.PIBS.HasValue or
    AAliquotas.AnexoIV.PIBS.HasValue or AAliquotas.AnexoIVSemRedistribuicao.PIBS.HasValue or
    AAliquotas.AnexoV.PIBS.HasValue or AAliquotas.AnexoVSemRedistribuicao.PIBS.HasValue;
end;

procedure AdicionarAviso(var AAvisos: TArrayString; const AMensagem: string);
begin
  SetLength(AAvisos, Length(AAvisos) + 1);
  AAvisos[High(AAvisos)] := AMensagem;
end;

procedure PeriodoEmDatas(const APeriodo: string; out APrimeiroDia, AUltimoDia: TDate);
var
  ano: Integer;
  mes: Integer;
  primeiroDia: TDate;
begin
  ano := StrToInt(Copy(APeriodo, 1, 4));
  mes := StrToInt(Copy(APeriodo, 5, 2));
  primeiroDia := EncodeDate(ano, mes, 1);
  APrimeiroDia := primeiroDia;
  AUltimoDia := EncodeDate(ano, mes, DaysInMonth(primeiroDia));
end;

{ SalvarAliquotasEfetivasSimplesUseCase }

constructor SalvarAliquotasEfetivasSimplesUseCase.Create(AConnection: IDataBaseConnection;
  ASession: ISessionContext; AAliquotasRepo: IAliquotasEfetivasSimplesRepository;
  ARegimesRepo: IRegimesSimplesRepository);
begin
  FConnection := AConnection;
  FSession := ASession;
  FAliquotasRepo := AAliquotasRepo;
  FRegimesRepo := ARegimesRepo;
end;

function SalvarAliquotasEfetivasSimplesUseCase.CalcularAvisos(AEmpresaId: Integer;
  const AEmpresaTexto: string; const AAliquotas: AliquotasEfetivasSimplesEtd): TArrayString;
var
  regimes: RegimeSimplesEtdList;
  primeiroDia: TDate;
  ultimoDia: TDate;
  noPrimeiroDia: ResultadoRegimeSimples;
  noUltimoDia: ResultadoRegimeSimples;
  periodoExibicao: string;
begin
  SetLength(Result, 0);
  periodoExibicao := PeriodoSimplesExibicao(AAliquotas.Periodo);
  regimes := FRegimesRepo.ListarPorEmpresa(AEmpresaId);
  try
    PeriodoEmDatas(AAliquotas.Periodo, primeiroDia, ultimoDia);
    noPrimeiroDia := RegimeSimplesService.Resolver(AEmpresaId, AEmpresaTexto, regimes, primeiroDia);
    noUltimoDia := RegimeSimplesService.Resolver(AEmpresaId, AEmpresaTexto, regimes, ultimoDia);
  finally
    regimes.Free();
  end;

  if TemAlgumIbs(AAliquotas) and
     (((noPrimeiroDia.Situacao = srsHabilitado) and (noPrimeiroDia.Regime = rasCbsNoDASIbsRegular)) or
      ((noUltimoDia.Situacao = srsHabilitado) and (noUltimoDia.Regime = rasCbsNoDASIbsRegular))) then
    AdicionarAviso(Result, 'Empresa ' + AEmpresaTexto + ': ' + AvisoIbsComRegimeRegular(periodoExibicao));

  if (noPrimeiroDia.Situacao = srsHabilitado) and (noPrimeiroDia.Regime = rasAmbosRegulares) and
     (noUltimoDia.Situacao = srsHabilitado) and (noUltimoDia.Regime = rasAmbosRegulares) then
    AdicionarAviso(Result, 'Empresa ' + AEmpresaTexto + ': ' + AvisoRegimeRegularNoMes(periodoExibicao));
end;

function SalvarAliquotasEfetivasSimplesUseCase.Executar(
  AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesSalvarOutput;
var
  empresaId: Integer;
  empresaTexto: string;
  validator: IEntityValidator;
  existente: AliquotasEfetivasSimplesEtd;
  atual: AliquotasEfetivasSimplesEtd;
  avisos: TArrayString;
  salvo: AliquotasEfetivasSimplesEtd;
  transacao: ITransaction;
begin
  empresaId := FSession.EmpresaId;
  empresaTexto := RegimeSimplesService.TextoEmpresa(empresaId, FSession.EmpresaNome);
  AAliquotas.CodEmpresa := empresaId;

  validator := AliquotasEfetivasSimplesValidacaoFactory.Build(AAliquotas);

  if not validator.IsValid() then
  begin
    Result := AliquotasEfetivasSimplesSalvarOutput.Create(validator.Result());
    Exit;
  end;

  Result := nil;
  salvo := nil;
  transacao := FConnection.BeginTransaction();
  try
    try
      if AAliquotas.Id = '' then
      begin
        existente := FAliquotasRepo.ObterPorPeriodo(empresaId, AAliquotas.Periodo);
        try
          if existente <> nil then
          begin
            transacao.Rollback();
            validator.Add('Periodo', 'Já existe linha para ' + PeriodoSimplesExibicao(AAliquotas.Periodo) +
              '; abra-a para alterar.');
            Result := AliquotasEfetivasSimplesSalvarOutput.Create(validator.Result());
            Exit;
          end;
        finally
          existente.Free();
        end;
      end
      else
      begin
        atual := FAliquotasRepo.ObterPorId(AAliquotas.Id, empresaId);
        try
          if atual = nil then
          begin
            transacao.Rollback();
            validator.Add('Periodo', 'A linha de alíquotas não foi encontrada. ' +
              'Atualize a consulta e tente novamente.');
            Result := AliquotasEfetivasSimplesSalvarOutput.Create(validator.Result());
            Exit;
          end;

          if atual.Periodo <> AAliquotas.Periodo then
          begin
            transacao.Rollback();
            validator.Add('Periodo', 'O período de uma linha de alíquotas não pode ser alterado. ' +
              'Exclua a linha e cadastre o período correto.');
            Result := AliquotasEfetivasSimplesSalvarOutput.Create(validator.Result());
            Exit;
          end;
        finally
          atual.Free();
        end;
      end;

      avisos := CalcularAvisos(empresaId, empresaTexto, AAliquotas);

      if AAliquotas.Id = '' then
        salvo := FAliquotasRepo.Inserir(AAliquotas)
      else
        salvo := FAliquotasRepo.Atualizar(AAliquotas);

      Result := AliquotasEfetivasSimplesSalvarOutput.Create(validator.Result(), salvo, avisos);
      salvo := nil;
      transacao.Commit();
    except
      FreeAndNil(Result);
      transacao.Rollback();
      raise;
    end;
  finally
    FreeAndNil(salvo);
    transacao.FreeTransaction();
  end;
end;

end.
