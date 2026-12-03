unit ResolverRegimeSimplesUseCaseUnit;

interface

uses
  TipoComunsUnit,
  IEmpresasRepositoryUnit,
  IRegimesSimplesRepositoryUnit,
  RegimeSimplesTypesUnit;

type
  IResolverRegimeSimplesUseCase = interface
    ['{09495DB0-0302-4F6D-B6B7-B6C872AD8063}']
    function Executar(AEmpresaId: Integer; ADataFiscal: TDate): ResultadoRegimeSimples;
  end;

  ResolverRegimeSimplesUseCase = class(TInterfacedObject, IResolverRegimeSimplesUseCase)
  private
    FRegimesRepo: IRegimesSimplesRepository;
    FEmpresasRepo: IEmpresasRepository;
    function ObterTextoEmpresa(AEmpresaId: Integer): string;
  public
    constructor Create(ARegimesRepo: IRegimesSimplesRepository; AEmpresasRepo: IEmpresasRepository);
    function Executar(AEmpresaId: Integer; ADataFiscal: TDate): ResultadoRegimeSimples;
  end;

implementation

uses
  EmpresaEtdUnit,
  RegimeSimplesEtdUnit,
  RegimeSimplesServiceUnit;

{ ResolverRegimeSimplesUseCase }

constructor ResolverRegimeSimplesUseCase.Create(ARegimesRepo: IRegimesSimplesRepository;
  AEmpresasRepo: IEmpresasRepository);
begin
  FRegimesRepo := ARegimesRepo;
  FEmpresasRepo := AEmpresasRepo;
end;

function ResolverRegimeSimplesUseCase.ObterTextoEmpresa(AEmpresaId: Integer): string;
var
  empresa: EmpresaEtd;
  nome: string;
begin
  nome := '';
  empresa := FEmpresasRepo.GetByKey(AEmpresaId);

  if empresa <> nil then
  try
    nome := empresa.Identificacao;

    if nome = '' then
      nome := empresa.Fantasia;

    if nome = '' then
      nome := empresa.Razao;
  finally
    empresa.Free();
  end;

  Result := RegimeSimplesService.TextoEmpresa(AEmpresaId, nome);
end;

function ResolverRegimeSimplesUseCase.Executar(AEmpresaId: Integer;
  ADataFiscal: TDate): ResultadoRegimeSimples;
var
  vigencias: RegimeSimplesEtdList;
begin
  vigencias := FRegimesRepo.ListarPorEmpresa(AEmpresaId);
  try
    Result := RegimeSimplesService.Resolver(AEmpresaId, ObterTextoEmpresa(AEmpresaId), vigencias, ADataFiscal);
  finally
    vigencias.Free();
  end;
end;

end.
