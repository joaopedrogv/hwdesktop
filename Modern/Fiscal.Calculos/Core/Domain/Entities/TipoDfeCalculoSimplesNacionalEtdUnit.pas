unit TipoDfeCalculoSimplesNacionalEtdUnit;

// Fonte: TIPO_DFE_CALCULO_SIMPLES_NACIONAL

interface

uses
  SysUtils,
  TipoComunsUnit,
  IntegerNullableUnit,
  DateAndTimeNullableUnit;

type
  TipoDfeCalculoSimplesNacionalEtd = record
  private
    FInstance: RecordInstance;
    FId: Integer;
    FTipoDfeId: Integer;
    FInicioVigencia: TDate;
    FFimVigencia: DateNullable;
    FVocabularioRegime: string;
    FCasasAliquotaCalculo: IntegerNullable;
    FMaximoItens: IntegerNullable;
    FInAdmiteIs: Boolean;
  public
    class function NullInstance(): TipoDfeCalculoSimplesNacionalEtd; static;

    class function CreateEtd(
      AId: Integer;
      ATipoDfeId: Integer;
      AInicioVigencia: TDate;
      const AFimVigencia: DateNullable;
      const AVocabularioRegime: string;
      const ACasasAliquotaCalculo: IntegerNullable;
      const AMaximoItens: IntegerNullable;
      AInAdmiteIs: Boolean
    ): TipoDfeCalculoSimplesNacionalEtd; static;

    function IsNull(): Boolean;

    property Id: Integer read FId;
    property TipoDfeId: Integer read FTipoDfeId;
    property InicioVigencia: TDate read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
    property VocabularioRegime: string read FVocabularioRegime;
    property CasasAliquotaCalculo: IntegerNullable read FCasasAliquotaCalculo;
    property MaximoItens: IntegerNullable read FMaximoItens;
    property InAdmiteIs: Boolean read FInAdmiteIs;
  end;

  TiposDfeCalculoSimplesNacionalEtd = array of TipoDfeCalculoSimplesNacionalEtd;

implementation

{ TipoDfeCalculoSimplesNacionalEtd }

class function TipoDfeCalculoSimplesNacionalEtd.CreateEtd(
  AId: Integer;
  ATipoDfeId: Integer;
  AInicioVigencia: TDate;
  const AFimVigencia: DateNullable;
  const AVocabularioRegime: string;
  const ACasasAliquotaCalculo: IntegerNullable;
  const AMaximoItens: IntegerNullable;
  AInAdmiteIs: Boolean
): TipoDfeCalculoSimplesNacionalEtd;
begin
  Result.FInstance := riNotNull;
  Result.FId := AId;
  Result.FTipoDfeId := ATipoDfeId;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
  Result.FVocabularioRegime := AVocabularioRegime;
  Result.FCasasAliquotaCalculo := ACasasAliquotaCalculo;
  Result.FMaximoItens := AMaximoItens;
  Result.FInAdmiteIs := AInAdmiteIs;
end;

function TipoDfeCalculoSimplesNacionalEtd.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function TipoDfeCalculoSimplesNacionalEtd.NullInstance: TipoDfeCalculoSimplesNacionalEtd;
begin
  Result.FInstance := riNull;
end;

end.
