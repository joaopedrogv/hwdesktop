// Java: source/src/main/java/br/gov/serpro/rtc/domain/repository/TipoDfeClassificacaoRepository.java
unit ITipoDfeClassificacaoRepositoryUnit;

interface

uses
  CacheableRepositoryUnit,
  TipoDfeClassificacaoEtdUnit,
  TipoComunsUnit;

type
  ITipoDfeClassificacaoRepository = class(CacheableRepository)
  public
    function Buscar(ClassificacaoId: Integer; Data: TDate): TipoDfeClassificacaoEtdList; virtual; abstract;
  end;

implementation

end.
