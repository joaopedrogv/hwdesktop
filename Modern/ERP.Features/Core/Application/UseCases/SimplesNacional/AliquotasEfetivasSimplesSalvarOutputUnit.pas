unit AliquotasEfetivasSimplesSalvarOutputUnit;

interface

uses
  TipoComunsUnit,
  ValidationEntityOutputUnit,
  AliquotasEfetivasSimplesEtdUnit;

type
  AliquotasEfetivasSimplesSalvarOutput = class
  private
    FValidation: ValidationEntityOutput;
    FAliquotas: AliquotasEfetivasSimplesEtd;
    FAvisos: TArrayString;
  public
    constructor Create(const AValidation: ValidationEntityOutput); overload;
    constructor Create(const AValidation: ValidationEntityOutput;
      AAliquotas: AliquotasEfetivasSimplesEtd; const AAvisos: TArrayString); overload;
    destructor Destroy; override;

    property Validation: ValidationEntityOutput read FValidation;
    property Aliquotas: AliquotasEfetivasSimplesEtd read FAliquotas;
    property Avisos: TArrayString read FAvisos;
  end;

implementation

{ AliquotasEfetivasSimplesSalvarOutput }

constructor AliquotasEfetivasSimplesSalvarOutput.Create(const AValidation: ValidationEntityOutput);
begin
  FValidation := AValidation;
  FAliquotas := nil;
  SetLength(FAvisos, 0);
end;

constructor AliquotasEfetivasSimplesSalvarOutput.Create(const AValidation: ValidationEntityOutput;
  AAliquotas: AliquotasEfetivasSimplesEtd; const AAvisos: TArrayString);
begin
  FValidation := AValidation;
  FAliquotas := AAliquotas;
  FAvisos := AAvisos;
end;

destructor AliquotasEfetivasSimplesSalvarOutput.Destroy;
begin
  FAliquotas.Free();
  inherited;
end;

end.
