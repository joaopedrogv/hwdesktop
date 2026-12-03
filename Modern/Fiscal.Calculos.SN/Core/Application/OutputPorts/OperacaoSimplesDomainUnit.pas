unit OperacaoSimplesDomainUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/model/output/OperacaoSimplesDomain.java

interface

uses
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  CodigoRegimeApuracaoSimplesEnumUnit;

type
  OperacaoSimplesDomain = record
  private
    FData: DateNullable;
    FTpDoc: IntegerNullable;
    FCrt: IntegerNullable;
    FTpRegimeIbsCbs: IntegerNullable;
    FTpEnteGov: IntegerNullable;
    FRegimeApuracao: CodigoRegimeApuracaoSimplesEnum;
  public
    class function Create(const AData: DateNullable;
      const ATpDoc, ACrt, ATpRegimeIbsCbs, ATpEnteGov: IntegerNullable;
      ARegimeApuracao: CodigoRegimeApuracaoSimplesEnum): OperacaoSimplesDomain; static;
    property Data: DateNullable read FData;
    // Java: tpDoc
    property TpDoc: IntegerNullable read FTpDoc;
    // Java: CRT
    property Crt: IntegerNullable read FCrt;
    // Java: tpRegimeIBSCBS
    property TpRegimeIbsCbs: IntegerNullable read FTpRegimeIbsCbs;
    // Java: tpEnteGov
    property TpEnteGov: IntegerNullable read FTpEnteGov;
    property RegimeApuracao: CodigoRegimeApuracaoSimplesEnum read FRegimeApuracao;
  end;

implementation

class function OperacaoSimplesDomain.Create(const AData: DateNullable;
  const ATpDoc, ACrt, ATpRegimeIbsCbs, ATpEnteGov: IntegerNullable;
  ARegimeApuracao: CodigoRegimeApuracaoSimplesEnum): OperacaoSimplesDomain;
begin
  Result.FData := AData;
  Result.FTpDoc := ATpDoc;
  Result.FCrt := ACrt;
  Result.FTpRegimeIbsCbs := ATpRegimeIbsCbs;
  Result.FTpEnteGov := ATpEnteGov;
  Result.FRegimeApuracao := ARegimeApuracao;
end;

end.
