unit SituacaoIssParAliquotaSimplesNacionalEtdUnit;

// Fonte: SITUACAO_ISS_PAR_ALIQUOTA_SIMPLES_NACIONAL

interface

uses
  SysUtils,
  TipoComunsUnit,
  DateAndTimeNullableUnit;

type
  SituacaoIssParAliquotaSimplesNacionalEtd = record
  private
    FInstance: RecordInstance;
    FId: Integer;
    FCampo: string;
    FValor: Integer;
    FRegra: string;
    FTipoAliquota: string;
    FOrdem: Integer;
    FInicioVigencia: TDate;
    FFimVigencia: DateNullable;
  public
    class function NullInstance(): SituacaoIssParAliquotaSimplesNacionalEtd; static;

    class function CreateEtd(
      AId: Integer;
      const ACampo: string;
      AValor: Integer;
      const ARegra: string;
      const ATipoAliquota: string;
      AOrdem: Integer;
      AInicioVigencia: TDate;
      const AFimVigencia: DateNullable
    ): SituacaoIssParAliquotaSimplesNacionalEtd; static;

    function IsNull(): Boolean;

    property Id: Integer read FId;
    property Campo: string read FCampo;
    property Valor: Integer read FValor;
    property Regra: string read FRegra;
    property TipoAliquota: string read FTipoAliquota;
    property Ordem: Integer read FOrdem;
    property InicioVigencia: TDate read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  SituacoesIssParAliquotaSimplesNacionalEtd = array of SituacaoIssParAliquotaSimplesNacionalEtd;

implementation

{ SituacaoIssParAliquotaSimplesNacionalEtd }

class function SituacaoIssParAliquotaSimplesNacionalEtd.CreateEtd(
  AId: Integer;
  const ACampo: string;
  AValor: Integer;
  const ARegra: string;
  const ATipoAliquota: string;
  AOrdem: Integer;
  AInicioVigencia: TDate;
  const AFimVigencia: DateNullable
): SituacaoIssParAliquotaSimplesNacionalEtd;
begin
  Result.FInstance := riNotNull;
  Result.FId := AId;
  Result.FCampo := ACampo;
  Result.FValor := AValor;
  Result.FRegra := ARegra;
  Result.FTipoAliquota := ATipoAliquota;
  Result.FOrdem := AOrdem;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

function SituacaoIssParAliquotaSimplesNacionalEtd.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function SituacaoIssParAliquotaSimplesNacionalEtd.NullInstance: SituacaoIssParAliquotaSimplesNacionalEtd;
begin
  Result.FInstance := riNull;
end;

end.
