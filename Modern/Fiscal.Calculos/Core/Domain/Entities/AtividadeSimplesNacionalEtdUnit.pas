unit AtividadeSimplesNacionalEtdUnit;

// Fonte: ATIVIDADE_SIMPLES_NACIONAL

interface

uses
  SysUtils,
  TipoComunsUnit,
  StringNullableUnit,
  DateAndTimeNullableUnit;

type
  AtividadeSimplesNacionalEtd = record
  private
    FInstance: RecordInstance;
    FId: Integer;
    FOrdem: Integer;
    FDescricao: string;
    FAnexoSemFatorR: StringNullable;
    FAnexoComFatorR: StringNullable;
    FRotulo: string;
    FRotuloCurto: string;
    FCAtivSN: StringNullable;
    FInNaoTributavel: Boolean;
    FInicioVigencia: TDate;
    FFimVigencia: DateNullable;
    FInIssNoSimples: Boolean;
    FInAdmiteBeneficioMunicipal: Boolean;
  public
    class function NullInstance(): AtividadeSimplesNacionalEtd; static;

    class function CreateEtd(
      AId: Integer;
      AOrdem: Integer;
      const ADescricao: string;
      const AAnexoSemFatorR: StringNullable;
      const AAnexoComFatorR: StringNullable;
      const ARotulo: string;
      const ARotuloCurto: string;
      const ACAtivSN: StringNullable;
      AInNaoTributavel: Boolean;
      AInicioVigencia: TDate;
      const AFimVigencia: DateNullable;
      AInIssNoSimples: Boolean;
      AInAdmiteBeneficioMunicipal: Boolean
    ): AtividadeSimplesNacionalEtd; static;

    function IsNull(): Boolean;

    property Id: Integer read FId;
    property Ordem: Integer read FOrdem;
    property Descricao: string read FDescricao;
    property AnexoSemFatorR: StringNullable read FAnexoSemFatorR;
    property AnexoComFatorR: StringNullable read FAnexoComFatorR;
    property Rotulo: string read FRotulo;
    property RotuloCurto: string read FRotuloCurto;
    property CAtivSN: StringNullable read FCAtivSN;
    property InNaoTributavel: Boolean read FInNaoTributavel;
    property InicioVigencia: TDate read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
    property InIssNoSimples: Boolean read FInIssNoSimples;
    property InAdmiteBeneficioMunicipal: Boolean read FInAdmiteBeneficioMunicipal;
  end;

  AtividadesSimplesNacionalEtd = array of AtividadeSimplesNacionalEtd;

implementation

{ AtividadeSimplesNacionalEtd }

class function AtividadeSimplesNacionalEtd.CreateEtd(
  AId: Integer;
  AOrdem: Integer;
  const ADescricao: string;
  const AAnexoSemFatorR: StringNullable;
  const AAnexoComFatorR: StringNullable;
  const ARotulo: string;
  const ARotuloCurto: string;
  const ACAtivSN: StringNullable;
  AInNaoTributavel: Boolean;
  AInicioVigencia: TDate;
  const AFimVigencia: DateNullable;
  AInIssNoSimples: Boolean;
  AInAdmiteBeneficioMunicipal: Boolean
): AtividadeSimplesNacionalEtd;
begin
  Result.FInstance := riNotNull;
  Result.FId := AId;
  Result.FOrdem := AOrdem;
  Result.FDescricao := ADescricao;
  Result.FAnexoSemFatorR := AAnexoSemFatorR;
  Result.FAnexoComFatorR := AAnexoComFatorR;
  Result.FRotulo := ARotulo;
  Result.FRotuloCurto := ARotuloCurto;
  Result.FCAtivSN := ACAtivSN;
  Result.FInNaoTributavel := AInNaoTributavel;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
  Result.FInIssNoSimples := AInIssNoSimples;
  Result.FInAdmiteBeneficioMunicipal := AInAdmiteBeneficioMunicipal;
end;

function AtividadeSimplesNacionalEtd.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function AtividadeSimplesNacionalEtd.NullInstance: AtividadeSimplesNacionalEtd;
begin
  Result.FInstance := riNull;
end;

end.
