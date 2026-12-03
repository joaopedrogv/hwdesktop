unit IClassificacaoTributariaSimplesRepositoryUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/repository/ClassificacaoTributariaSimplesRepository.java
// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/repository/TipoDfeCalculoSimplesRepository.java

interface

uses
  ClassificacaoTributariaSimplesUnit,
  TipoDfeSimplesUnit;

type
  IClassificacaoTributariaSimplesRepository = interface
    ['{B4D8A1C3-5E27-4F90-8A61-7C2D3E9F5B84}']
    // Java: ClassificacaoTributariaSimplesRepository.buscarVigentes
    function BuscarVigentes(const AClassTrib: string;
      AData: TDateTime): ClassificacaoTributariaSimplesArray;
    // Java: ClassificacaoTributariaSimplesRepository.contarVinculosComTpDoc
    function ContarVinculosComTpDoc(AClassificacaoId, ATpDoc: Integer;
      AData: TDateTime): Integer;
    // Java: ClassificacaoTributariaSimplesRepository.contarTratamentosNaoImplementados
    function ContarTratamentosNaoImplementados(const AClassTrib: string;
      AData: TDateTime): Integer;
    // Java: TipoDfeCalculoSimplesRepository (join TIPO_DFE por TPDF_TIPO)
    function BuscarTiposDfeVigentes(ATpDoc: Integer;
      AData: TDateTime): TipoDfeSimplesArray;
  end;

implementation

end.
