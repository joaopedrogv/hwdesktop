unit AtividadeSimplesNacionalUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/atividadesimples/entity/AtividadeSimplesNacional.java

interface

uses
  DateAndTimeNullableUnit;

type
  AtividadeSimplesNacional = record
  private
    FId: Integer;
    FCodigo: string;
    FDescricao: string;
    FAnexos: string;
    FDependeFatorR: Boolean;
    FNaoTributavel: Boolean;
    FInicioVigencia: TDateTime;
    FFimVigencia: DateNullable;
  public
    class function Create(AId: Integer; const ACodigo, ADescricao,
      AAnexos: string; ADependeFatorR, ANaoTributavel: Boolean;
      AInicioVigencia: TDateTime;
      const AFimVigencia: DateNullable): AtividadeSimplesNacional; static;
    property Id: Integer read FId;
    // Java: cAtivSN
    property Codigo: string read FCodigo;
    property Descricao: string read FDescricao;
    // Java: anexoSemFatorR (vazio = linha sem anexo)
    property Anexos: string read FAnexos;
    // Java: anexoComFatorR informado
    property DependeFatorR: Boolean read FDependeFatorR;
    property NaoTributavel: Boolean read FNaoTributavel;
    property InicioVigencia: TDateTime read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  AtividadeSimplesNacionalArray = array of AtividadeSimplesNacional;

implementation

class function AtividadeSimplesNacional.Create(AId: Integer;
  const ACodigo, ADescricao, AAnexos: string;
  ADependeFatorR, ANaoTributavel: Boolean; AInicioVigencia: TDateTime;
  const AFimVigencia: DateNullable): AtividadeSimplesNacional;
begin
  Result.FId := AId;
  Result.FCodigo := ACodigo;
  Result.FDescricao := ADescricao;
  Result.FAnexos := AAnexos;
  Result.FDependeFatorR := ADependeFatorR;
  Result.FNaoTributavel := ANaoTributavel;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

end.
