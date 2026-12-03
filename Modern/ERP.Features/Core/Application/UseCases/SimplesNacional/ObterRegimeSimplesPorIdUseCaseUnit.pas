unit ObterRegimeSimplesPorIdUseCaseUnit;

interface

uses
  ISessionContextUnit,
  IDataAtualProviderUnit,
  IRegimesSimplesRepositoryUnit,
  RegimeSimplesModelUnit;

type
  IObterRegimeSimplesPorIdUseCase = interface
    ['{8AEA3DD3-EC32-4B40-A250-99887E07A923}']
    function Executar(const AId: string): RegimeSimplesModel;
  end;

  ObterRegimeSimplesPorIdUseCase = class(TInterfacedObject, IObterRegimeSimplesPorIdUseCase)
  private
    FSession: ISessionContext;
    FRegimesRepo: IRegimesSimplesRepository;
    FDataAtual: IDataAtualProvider;
  public
    constructor Create(ASession: ISessionContext; ARegimesRepo: IRegimesSimplesRepository;
      ADataAtual: IDataAtualProvider);
    function Executar(const AId: string): RegimeSimplesModel;
  end;

implementation

uses
  RegimeSimplesEtdUnit,
  RegimeSimplesServiceUnit;

{ ObterRegimeSimplesPorIdUseCase }

constructor ObterRegimeSimplesPorIdUseCase.Create(ASession: ISessionContext;
  ARegimesRepo: IRegimesSimplesRepository; ADataAtual: IDataAtualProvider);
begin
  FSession := ASession;
  FRegimesRepo := ARegimesRepo;
  FDataAtual := ADataAtual;
end;

function ObterRegimeSimplesPorIdUseCase.Executar(const AId: string): RegimeSimplesModel;
var
  vigencia: RegimeSimplesEtd;
begin
  vigencia := FRegimesRepo.ObterPorId(AId, FSession.EmpresaId);

  if vigencia = nil then
    Result := nil
  else
    Result := RegimeSimplesModel.Create(vigencia,
      RegimeSimplesService.ClassificarEstado(vigencia, FDataAtual.Hoje()));
end;

end.
