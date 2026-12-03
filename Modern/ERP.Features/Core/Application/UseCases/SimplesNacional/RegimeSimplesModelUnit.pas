unit RegimeSimplesModelUnit;

interface

uses
  RegimeSimplesTypesUnit,
  RegimeSimplesEtdUnit;

type
  RegimeSimplesModel = class
  private
    FVigencia: RegimeSimplesEtd;
    FEstado: EstadoVigenciaSimples;
  public
    constructor Create(AVigencia: RegimeSimplesEtd; AEstado: EstadoVigenciaSimples);
    destructor Destroy; override;

    property Vigencia: RegimeSimplesEtd read FVigencia;
    property Estado: EstadoVigenciaSimples read FEstado;
  end;

implementation

{ RegimeSimplesModel }

constructor RegimeSimplesModel.Create(AVigencia: RegimeSimplesEtd; AEstado: EstadoVigenciaSimples);
begin
  FVigencia := AVigencia;
  FEstado := AEstado;
end;

destructor RegimeSimplesModel.Destroy;
begin
  FVigencia.Free();
  inherited;
end;

end.
