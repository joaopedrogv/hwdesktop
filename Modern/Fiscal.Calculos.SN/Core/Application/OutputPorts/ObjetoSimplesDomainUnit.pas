unit ObjetoSimplesDomainUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/model/output/ObjetoSimplesDomain.java

interface

uses
  EstadoItemSimplesEnumUnit,
  MotivoEstadoSimplesDomainUnit,
  TributosSimplesDomainUnit,
  ErroDetalheUnit;

type
  ObjetoSimplesDomain = record
  private
    FNObj: Integer;
    FEstado: EstadoItemSimplesEnum;
    FMotivo: MotivoEstadoSimplesDomain;
    FTribCalc: TributosSimplesDomain;
    FErros: ErroDetalheArray;
  public
    class function Create(ANObj: Integer; AEstado: EstadoItemSimplesEnum;
      const AMotivo: MotivoEstadoSimplesDomain;
      const ATribCalc: TributosSimplesDomain;
      const AErros: ErroDetalheArray): ObjetoSimplesDomain; static;
    property NObj: Integer read FNObj;
    // Java: estadoItem
    property Estado: EstadoItemSimplesEnum read FEstado;
    // Java: motivoEstado
    property Motivo: MotivoEstadoSimplesDomain read FMotivo;
    // Java: tribCalc
    property TribCalc: TributosSimplesDomain read FTribCalc;
    property Erros: ErroDetalheArray read FErros;
  end;

  ObjetoSimplesDomainArray = array of ObjetoSimplesDomain;

implementation

class function ObjetoSimplesDomain.Create(ANObj: Integer;
  AEstado: EstadoItemSimplesEnum; const AMotivo: MotivoEstadoSimplesDomain;
  const ATribCalc: TributosSimplesDomain;
  const AErros: ErroDetalheArray): ObjetoSimplesDomain;
begin
  Result.FNObj := ANObj;
  Result.FEstado := AEstado;
  Result.FMotivo := AMotivo;
  Result.FTribCalc := ATribCalc;
  Result.FErros := AErros;
end;

end.
