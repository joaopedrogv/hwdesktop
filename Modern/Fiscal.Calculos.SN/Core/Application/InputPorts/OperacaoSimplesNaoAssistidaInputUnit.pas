unit OperacaoSimplesNaoAssistidaInputUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/model/input/OperacaoSimplesNaoAssistidaInput.java
// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/model/input/ItemSimplesUnificadoInput.java

interface

uses
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  StringNullableUnit,
  CurrencyNullableUnit,
  AliquotasEfetivasInputUnit;

type
  ItemSimplesUnificadoInput = record
  private
    FNumero: IntegerNullable;
    FCAtivSN: StringNullable;
    FCClassTrib: StringNullable;
    FBaseCalculo: CurrencyNullable;
    FValorImpostoSeletivo: CurrencyNullable;
  public
    class function Create(const ANumero: IntegerNullable;
      const ACAtivSN, ACClassTrib: StringNullable;
      const ABaseCalculo,
      AValorImpostoSeletivo: CurrencyNullable): ItemSimplesUnificadoInput; static;
    property Numero: IntegerNullable read FNumero;
    // Java: cAtivSN
    property CAtivSN: StringNullable read FCAtivSN;
    // Java: cClassTrib
    property CClassTrib: StringNullable read FCClassTrib;
    property BaseCalculo: CurrencyNullable read FBaseCalculo;
    property ValorImpostoSeletivo: CurrencyNullable read FValorImpostoSeletivo;
  end;

  ItemSimplesUnificadoInputArray = array of ItemSimplesUnificadoInput;

  OperacaoSimplesNaoAssistidaInput = record
  private
    FData: DateNullable;
    FTpDoc: IntegerNullable;
    FCrt: IntegerNullable;
    FTpRegimeIbsCbs: IntegerNullable;
    FTpEnteGov: IntegerNullable;
    FAliquotasEfetivas: AliquotasEfetivasInput;
    FItens: ItemSimplesUnificadoInputArray;
  public
    class function Create(const AData: DateNullable;
      const ATpDoc, ACrt, ATpRegimeIbsCbs, ATpEnteGov: IntegerNullable;
      const AAliquotasEfetivas: AliquotasEfetivasInput;
      const AItens: ItemSimplesUnificadoInputArray): OperacaoSimplesNaoAssistidaInput; static;
    // Java: data
    property Data: DateNullable read FData;
    // Java: tpDoc
    property TpDoc: IntegerNullable read FTpDoc;
    // Java: CRT
    property Crt: IntegerNullable read FCrt;
    // Java: tpRegimeIBSCBS
    property TpRegimeIbsCbs: IntegerNullable read FTpRegimeIbsCbs;
    // Java: tpEnteGov
    property TpEnteGov: IntegerNullable read FTpEnteGov;
    // Java: aliquotasEfetivas
    property AliquotasEfetivas: AliquotasEfetivasInput read FAliquotasEfetivas;
    property Itens: ItemSimplesUnificadoInputArray read FItens;
  end;

implementation

class function ItemSimplesUnificadoInput.Create(const ANumero: IntegerNullable;
  const ACAtivSN, ACClassTrib: StringNullable;
  const ABaseCalculo,
  AValorImpostoSeletivo: CurrencyNullable): ItemSimplesUnificadoInput;
begin
  Result.FNumero := ANumero;
  Result.FCAtivSN := ACAtivSN;
  Result.FCClassTrib := ACClassTrib;
  Result.FBaseCalculo := ABaseCalculo;
  Result.FValorImpostoSeletivo := AValorImpostoSeletivo;
end;

class function OperacaoSimplesNaoAssistidaInput.Create(const AData: DateNullable;
  const ATpDoc, ACrt, ATpRegimeIbsCbs, ATpEnteGov: IntegerNullable;
  const AAliquotasEfetivas: AliquotasEfetivasInput;
  const AItens: ItemSimplesUnificadoInputArray): OperacaoSimplesNaoAssistidaInput;
begin
  Result.FData := AData;
  Result.FTpDoc := ATpDoc;
  Result.FCrt := ACrt;
  Result.FTpRegimeIbsCbs := ATpRegimeIbsCbs;
  Result.FTpEnteGov := ATpEnteGov;
  Result.FAliquotasEfetivas := AAliquotasEfetivas;
  Result.FItens := AItens;
end;

end.
