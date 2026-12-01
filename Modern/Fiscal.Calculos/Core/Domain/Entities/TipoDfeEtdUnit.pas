unit TipoDfeEtdUnit;

interface

uses
  SysUtils,
  TipoComunsUnit,
  DateAndTimeNullableUnit,
  IntegerNullableUnit;

type
  TipoDfeEtd = record
  private
    FInstance: RecordInstance;
    FId: Integer;
    FTipo: IntegerNullable;
    FSigla: string;
    FDescricao: string;
    FInicioVigencia: TDate;
    FFimVigencia: DateNullable;
    FPermiteNcmZero: Boolean;
    FPossuiTratamento: Boolean;
    function GetAceitaImpostoSeletivo: Boolean;
  public
    class function NullInstance(): TipoDfeEtd; static;

    class function CreateEtd(
      AId: Integer;
      const ATipo: IntegerNullable;
      const ASigla: string;
      const ADescricao: string;
      AInicioVigencia: TDate;
      const AFimVigencia: DateNullable;
      APermiteNcmZero: Boolean = False;
      APossuiTratamento: Boolean = False
    ): TipoDfeEtd; static;

    function IsNull(): Boolean;

    property Id: Integer read FId;
    property Tipo: IntegerNullable read FTipo;
    property Sigla: string read FSigla;
    property Descricao: string read FDescricao;
    property InicioVigencia: TDate read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
    property PermiteNcmZero: Boolean read FPermiteNcmZero;
    property PossuiTratamento: Boolean read FPossuiTratamento;
    property AceitaImpostoSeletivo: Boolean read GetAceitaImpostoSeletivo;
  end;

  TiposDfeEtd = array of TipoDfeEtd;

implementation

{ TipoDfeEtd }

class function TipoDfeEtd.CreateEtd(
  AId: Integer;
  const ATipo: IntegerNullable;
  const ASigla: string;
  const ADescricao: string;
  AInicioVigencia: TDate;
  const AFimVigencia: DateNullable;
  APermiteNcmZero: Boolean;
  APossuiTratamento: Boolean
): TipoDfeEtd;
begin
  Result.FInstance := riNotNull;
  Result.FId := AId;
  Result.FTipo := ATipo;
  Result.FSigla := ASigla;
  Result.FDescricao := ADescricao;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
  Result.FPermiteNcmZero := APermiteNcmZero;
  Result.FPossuiTratamento := APossuiTratamento;
end;

function TipoDfeEtd.GetAceitaImpostoSeletivo: Boolean;
var
  SiglaNormalizada: string;
  I: Integer;
begin
  // A sigla persistida pode vir como 'NF-e'; a comparacao usa a forma normalizada.
  SiglaNormalizada := '';
  for I := 1 to Length(FSigla) do
    case FSigla[I] of
      ' ', '-', '_', #9, #10, #13: ;
    else
      SiglaNormalizada := SiglaNormalizada + UpCase(FSigla[I]);
    end;

  Result := (SiglaNormalizada = 'NFE') or (SiglaNormalizada = 'NFCE');
end;

function TipoDfeEtd.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function TipoDfeEtd.NullInstance: TipoDfeEtd;
begin
  Result.FInstance := riNull;
end;

end.