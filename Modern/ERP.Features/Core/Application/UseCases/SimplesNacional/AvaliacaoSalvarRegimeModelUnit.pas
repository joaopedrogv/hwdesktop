unit AvaliacaoSalvarRegimeModelUnit;

interface

uses
  ValidationEntityOutputUnit,
  RegimeSimplesTypesUnit;

type
  AvaliacaoSalvarRegimeModel = record
  private
    FValidation: ValidationEntityOutput;
    FImpacto: ImpactoSalvarRegime;
    FAviso: string;
  public
    class function Create(const AValidation: ValidationEntityOutput;
      AImpacto: ImpactoSalvarRegime; const AAviso: string): AvaliacaoSalvarRegimeModel; static;

    property Validation: ValidationEntityOutput read FValidation;
    property Impacto: ImpactoSalvarRegime read FImpacto;
    property Aviso: string read FAviso;
  end;

implementation

{ AvaliacaoSalvarRegimeModel }

class function AvaliacaoSalvarRegimeModel.Create(const AValidation: ValidationEntityOutput;
  AImpacto: ImpactoSalvarRegime; const AAviso: string): AvaliacaoSalvarRegimeModel;
begin
  Result.FValidation := AValidation;
  Result.FImpacto := AImpacto;
  Result.FAviso := AAviso;
end;

end.
