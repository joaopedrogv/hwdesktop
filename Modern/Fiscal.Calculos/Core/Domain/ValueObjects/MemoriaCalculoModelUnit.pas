unit MemoriaCalculoModelUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/model/roc/MemoriaCalculoDomain.java

interface

uses
  TipoComunsUnit,
  StringNullableUnit;

type
  MemoriaCalculoModel = record
  private
    FInstance: RecordInstance;
    FCbs: StringNullable;
    FIbsUF: StringNullable;
    FIbsMun: StringNullable;
  public
    class function NullInstance(): MemoriaCalculoModel; static;
    class function Create(
      const Cbs, IbsUF, IbsMun: StringNullable
    ): MemoriaCalculoModel; static;

    function IsNull(): Boolean;

    property Cbs: StringNullable read FCbs;
    property IbsUF: StringNullable read FIbsUF;
    property IbsMun: StringNullable read FIbsMun;
  end;

implementation

{ MemoriaCalculoModel }

class function MemoriaCalculoModel.Create(
  const Cbs, IbsUF, IbsMun: StringNullable
): MemoriaCalculoModel;
begin
  Result.FInstance := riNotNull;
  Result.FCbs := Cbs;
  Result.FIbsUF := IbsUF;
  Result.FIbsMun := IbsMun;
end;

function MemoriaCalculoModel.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function MemoriaCalculoModel.NullInstance: MemoriaCalculoModel;
begin
  Result.FInstance := riNull;
end;

end.
