unit AliquotasAnexoSimplesUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/aliquotasimples/model/AliquotasAnexoSimples.java

interface

uses
  TipoComunsUnit,
  DecimalCalculoNullableUnit,
  ParAliquotasSimplesUnit;

type
  AliquotasAnexoSimples = record
  private
    FPar: ParAliquotasSimples;
    FSemRedistribuicaoISS: ParAliquotasSimples;
    FTemSemRedistribuicaoISS: Boolean;
    FInstance: RecordInstance;
  public
    class function Create(const APar,
      ASemRedistribuicaoISS: ParAliquotasSimples;
      ATemSemRedistribuicaoISS: Boolean): AliquotasAnexoSimples; static;
    class function NullInstance: AliquotasAnexoSimples; static;
    function IsNull: Boolean;
    property Par: ParAliquotasSimples read FPar;
    // Java: semRedistribuicaoISS (o Java so materializa o par quando algum valor foi informado)
    property SemRedistribuicaoISS: ParAliquotasSimples read FSemRedistribuicaoISS;
    property TemSemRedistribuicaoISS: Boolean read FTemSemRedistribuicaoISS;
  end;

implementation

class function AliquotasAnexoSimples.Create(const APar,
  ASemRedistribuicaoISS: ParAliquotasSimples;
  ATemSemRedistribuicaoISS: Boolean): AliquotasAnexoSimples;
begin
  Result.FPar := APar;
  Result.FSemRedistribuicaoISS := ASemRedistribuicaoISS;
  Result.FTemSemRedistribuicaoISS := ATemSemRedistribuicaoISS;
  Result.FInstance := riNotNull;
end;

class function AliquotasAnexoSimples.NullInstance: AliquotasAnexoSimples;
begin
  Result.FPar := ParAliquotasSimples.Create(DecimalCalculoNullable.Nulo,
    DecimalCalculoNullable.Nulo);
  Result.FSemRedistribuicaoISS := ParAliquotasSimples.Create(
    DecimalCalculoNullable.Nulo, DecimalCalculoNullable.Nulo);
  Result.FTemSemRedistribuicaoISS := False;
  Result.FInstance := riNull;
end;

function AliquotasAnexoSimples.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

end.
