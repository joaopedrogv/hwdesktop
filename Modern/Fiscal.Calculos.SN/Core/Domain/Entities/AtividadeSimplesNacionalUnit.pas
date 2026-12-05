unit AtividadeSimplesNacionalUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/atividadesimples/entity/AtividadeSimplesNacional.java

interface

uses
  DateAndTimeNullableUnit,
  StringNullableUnit;

type
  AtividadeSimplesNacional = record
  private
    FId: Integer;
    FCodigo: StringNullable;
    FDescricao: string;
    FAnexoSemFatorR: StringNullable;
    FAnexoComFatorR: StringNullable;
    FNaoTributavel: Boolean;
    FInicioVigencia: TDateTime;
    FFimVigencia: DateNullable;
  public
    class function Create(AId: Integer; const ACodigo: StringNullable;
      const ADescricao: string;
      const AAnexoSemFatorR, AAnexoComFatorR: StringNullable;
      ANaoTributavel: Boolean; AInicioVigencia: TDateTime;
      const AFimVigencia: DateNullable): AtividadeSimplesNacional; static;
    property Id: Integer read FId;
    // Java: cAtivSN
    property Codigo: StringNullable read FCodigo;
    property Descricao: string read FDescricao;
    // Java: anexoSemFatorR
    property AnexoSemFatorR: StringNullable read FAnexoSemFatorR;
    // Java: anexoComFatorR
    property AnexoComFatorR: StringNullable read FAnexoComFatorR;
    property NaoTributavel: Boolean read FNaoTributavel;
    property InicioVigencia: TDateTime read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  AtividadeSimplesNacionalArray = array of AtividadeSimplesNacional;

implementation

class function AtividadeSimplesNacional.Create(AId: Integer;
  const ACodigo: StringNullable; const ADescricao: string;
  const AAnexoSemFatorR, AAnexoComFatorR: StringNullable;
  ANaoTributavel: Boolean; AInicioVigencia: TDateTime;
  const AFimVigencia: DateNullable): AtividadeSimplesNacional;
begin
  Result.FId := AId;
  Result.FCodigo := ACodigo;
  Result.FDescricao := ADescricao;
  Result.FAnexoSemFatorR := AAnexoSemFatorR;
  Result.FAnexoComFatorR := AAnexoComFatorR;
  Result.FNaoTributavel := ANaoTributavel;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

end.
