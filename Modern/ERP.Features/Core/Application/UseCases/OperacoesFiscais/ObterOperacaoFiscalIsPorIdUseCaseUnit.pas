unit ObterOperacaoFiscalIsPorIdUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  IOperacoesFiscaisIsRepositoryUnit,
  OperacaoFiscalIsEtdUnit;

type
  ObterOperacaoFiscalIsPorIdUseCase = class(BaseUseCase)
  private
    FOperacoesFiscaisIsRepo: IOperacoesFiscaisIsRepository;
  public
    constructor Create(const OperacoesFiscaisIsRepo: IOperacoesFiscaisIsRepository);

    function Executar(const Id: string): OperacaoFiscalIsEtd;
  end;

implementation

{ ObterOperacaoFiscalIsPorIdUseCase }

constructor ObterOperacaoFiscalIsPorIdUseCase.Create(const OperacoesFiscaisIsRepo: IOperacoesFiscaisIsRepository);
begin
  FOperacoesFiscaisIsRepo := OperacoesFiscaisIsRepo;
end;

function ObterOperacaoFiscalIsPorIdUseCase.Executar(const Id: string): OperacaoFiscalIsEtd;
begin
  Result := FOperacoesFiscaisIsRepo.GetById(Id);
end;

end.
