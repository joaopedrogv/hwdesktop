unit ExcluirAliquotasEfetivasSimplesUseCaseUnit;

interface

uses
  IDataBaseConnectionUnit,
  ISessionContextUnit,
  IAliquotasEfetivasSimplesRepositoryUnit;

type
  IExcluirAliquotasEfetivasSimplesUseCase = interface
    ['{A0812871-3480-4676-973D-C8E3F25BD49C}']
    procedure Executar(const AId: string);
  end;

  ExcluirAliquotasEfetivasSimplesUseCase = class(TInterfacedObject, IExcluirAliquotasEfetivasSimplesUseCase)
  private
    FConnection: IDataBaseConnection;
    FSession: ISessionContext;
    FAliquotasRepo: IAliquotasEfetivasSimplesRepository;
  public
    constructor Create(AConnection: IDataBaseConnection; ASession: ISessionContext;
      AAliquotasRepo: IAliquotasEfetivasSimplesRepository);

    procedure Executar(const AId: string);
  end;

implementation

uses
  ITransactionUnit,
  EValidacaoNegocioUnit,
  AliquotasSimplesTypesUnit,
  AliquotasEfetivasSimplesEtdUnit,
  RegimeSimplesServiceUnit;

{ ExcluirAliquotasEfetivasSimplesUseCase }

constructor ExcluirAliquotasEfetivasSimplesUseCase.Create(AConnection: IDataBaseConnection;
  ASession: ISessionContext; AAliquotasRepo: IAliquotasEfetivasSimplesRepository);
begin
  FConnection := AConnection;
  FSession := ASession;
  FAliquotasRepo := AAliquotasRepo;
end;

procedure ExcluirAliquotasEfetivasSimplesUseCase.Executar(const AId: string);
var
  empresaId: Integer;
  empresaTexto: string;
  aliquotas: AliquotasEfetivasSimplesEtd;
  transacao: ITransaction;
begin
  empresaId := FSession.EmpresaId;
  empresaTexto := RegimeSimplesService.TextoEmpresa(empresaId, FSession.EmpresaNome);
  aliquotas := nil;

  transacao := FConnection.BeginTransaction();
  try
    try
      aliquotas := FAliquotasRepo.ObterPorId(AId, empresaId);

      if aliquotas = nil then
        raise EValidacaoNegocio.Create('Empresa ' + empresaTexto +
          ': a linha de alíquotas não foi encontrada.');

      if not FAliquotasRepo.Excluir(AId, empresaId) then
        raise EValidacaoNegocio.Create('Empresa ' + empresaTexto + ': a linha de alíquotas do período ' +
          PeriodoSimplesExibicao(aliquotas.Periodo) + ' foi alterada por outra estação. ' +
          'Consulte o cadastro novamente.');

      transacao.Commit();
    except
      transacao.Rollback();
      raise;
    end;
  finally
    aliquotas.Free();
    transacao.FreeTransaction();
  end;
end;

end.
