unit ResolverRegraFiscalIsUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  IResolverRegraFiscalIsServiceUnit,
  ResolverRegraFiscalIsTypesUnit;

type
  IResolverRegraFiscalIsUseCase = class(BaseUseCase)
  public
    function Executar(const Input: ResolverRegraFiscalIsInput): ResolverRegraFiscalIsResult; virtual; abstract;
    function Analisar(const Input: ResolverRegraFiscalIsInput): ResolverRegraFiscalIsAnalise; virtual; abstract;
  end;

  ResolverRegraFiscalIsUseCase = class(IResolverRegraFiscalIsUseCase)
  private
    FResolvedorRegras: IResolverRegraFiscalIsService;
  public
    constructor Create(ResolvedorRegras: IResolverRegraFiscalIsService);

    function Executar(const Input: ResolverRegraFiscalIsInput): ResolverRegraFiscalIsResult; override;
    function Analisar(const Input: ResolverRegraFiscalIsInput): ResolverRegraFiscalIsAnalise; override;
  end;

implementation

{ ResolverRegraFiscalIsUseCase }

constructor ResolverRegraFiscalIsUseCase.Create(
  ResolvedorRegras: IResolverRegraFiscalIsService
);
begin
  FResolvedorRegras := ResolvedorRegras;
end;

function ResolverRegraFiscalIsUseCase.Executar(
  const Input: ResolverRegraFiscalIsInput): ResolverRegraFiscalIsResult;
begin
  Result := FResolvedorRegras.Executar(Input);
end;

function ResolverRegraFiscalIsUseCase.Analisar(
  const Input: ResolverRegraFiscalIsInput): ResolverRegraFiscalIsAnalise;
begin
  Result := FResolvedorRegras.Analisar(Input);
end;

end.
