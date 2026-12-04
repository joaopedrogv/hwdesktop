unit BcdNullableUnit;

interface

uses
  FmtBcd,
  TipoComunsUnit;

type
  BcdNullable = record
  private
    FValue: TBcd;
    FInstance: RecordInstance;
    function GetValue: TBcd;
    function GetIsNull: Boolean;
    function GetHasValue: Boolean;
  public
    class function NullInstance(): BcdNullable; static;
    class function Create(const Value: TBcd; ASetNull: Boolean = False): BcdNullable; static;

    procedure SetValue(const NewValue: TBcd);
    procedure SetNull();
    function IsEqualTo(const Other: BcdNullable): Boolean;

    // Sem valor, devolve zero; consulte IsNull ou HasValue antes de usar o resultado.
    property Value: TBcd read GetValue;
    property IsNull: Boolean read GetIsNull;
    property HasValue: Boolean read GetHasValue;
  end;

implementation

uses
  BcdServiceUnit,
  SysUtils;

class function BcdNullable.Create(const Value: TBcd; ASetNull: Boolean): BcdNullable;
begin
  if ASetNull then
    Result := NullInstance()
  else
  begin
    if not BcdService.IsValid(Value) then
      raise Exception.Create('Invalid BCD value');

    Result.FValue := Value;
    Result.FInstance := riNotNull;
  end;
end;

function BcdNullable.GetHasValue: Boolean;
begin
  Result := not GetIsNull();
end;

function BcdNullable.GetIsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

function BcdNullable.GetValue: TBcd;
begin
  if FInstance = riNotNull then
    Result := FValue
  else
    Result := IntegerToBcd(0);
end;

function BcdNullable.IsEqualTo(const Other: BcdNullable): Boolean;
begin
  if Self.IsNull or Other.IsNull then
    Result := Self.IsNull and Other.IsNull
  else
    Result := BcdService.Compare(FValue, Other.FValue) = 0;
end;

class function BcdNullable.NullInstance: BcdNullable;
begin
  Result.FValue := IntegerToBcd(0);
  Result.FInstance := riNull;
end;

procedure BcdNullable.SetNull;
begin
  FValue := IntegerToBcd(0);
  FInstance := riNull;
end;

procedure BcdNullable.SetValue(const NewValue: TBcd);
begin
  if not BcdService.IsValid(NewValue) then
    raise Exception.Create('Invalid BCD value');

  FValue := NewValue;
  FInstance := riNotNull;
end;

end.
