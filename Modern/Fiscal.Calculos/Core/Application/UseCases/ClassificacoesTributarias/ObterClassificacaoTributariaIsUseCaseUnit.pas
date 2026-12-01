unit ObterClassificacaoTributariaIsUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  ClassificacaoTributariaEtdUnit,
  IClassificacaoTributariaRepositoryUnit,
  TipoComunsUnit,
  TipoTributoEnumUnit;

type
  IObterClassificacaoTributariaIsUseCase = class(BaseUseCase)
  public
    function Executar(const CClassTrib: string; Data: TDate): ClassificacaoTributariaEtd; virtual; abstract;
  end;

  ObterClassificacaoTributariaIsUseCase = class(IObterClassificacaoTributariaIsUseCase)
  private
    FClassTribRepo: IClassificacaoTributariaRepository;
  public
    constructor Create(const ClassTribRepo: IClassificacaoTributariaRepository);

    function Executar(const CClassTrib: string; Data: TDate): ClassificacaoTributariaEtd; override;
  end;

implementation

{ ObterClassificacaoTributariaIsUseCase }

constructor ObterClassificacaoTributariaIsUseCase.Create(
  const ClassTribRepo: IClassificacaoTributariaRepository);
begin
  FClassTribRepo := ClassTribRepo;
end;

function ObterClassificacaoTributariaIsUseCase.Executar(const CClassTrib: string;
  Data: TDate): ClassificacaoTributariaEtd;
begin
  Result := FClassTribRepo.ObterClassificacaoPorTributo( CClassTrib, tbtIS, Data );
end;

end.
