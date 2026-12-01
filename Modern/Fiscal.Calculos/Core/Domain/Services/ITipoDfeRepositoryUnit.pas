// Java: source/src/main/java/br/gov/serpro/rtc/domain/repository/TipoDfeRepository.java
unit ITipoDfeRepositoryUnit;

interface

uses
  TipoComunsUnit,
  CacheableRepositoryUnit,
  TipoDfeEtdUnit;

type
  ITipoDfeRepository = class(CacheableRepository)
  public
    function BuscarPorTipo(Tipo: Integer; Data: TDate): TipoDfeEtd; virtual; abstract;
    function BuscarPorId(Id: Integer): TipoDfeEtd; virtual; abstract;
  end;

implementation

end.