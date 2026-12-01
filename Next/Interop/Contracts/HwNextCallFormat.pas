// Delphi 2006
unit HwNextCallFormat;

interface

uses
  {$IFDEF VER180}
  Windows, ActiveX, SysUtils, Classes, HwNextCallApi
  {$ELSE}
  Winapi.Windows, Winapi.ActiveX, System.SysUtils, System.Classes, HwNextCallApi
  {$ENDIF};

const
  HW_NEXT_CALL_PARAMS_HEADER = 'HWNEXTCALL/1;';
  HW_NEXT_CALL_REPLY_HEADER  = 'HWNEXTREPLY/1;';

type
  ENextCallFormatError = class(Exception);

  TNextCallValueType = (ncvText, ncvInt64, ncvFloat, ncvDateTime);
  TNextCallReplyKind = (ncrNone, ncrScalar, ncrPairs);

  INextCallParams = interface
    ['{4C356DA8-8751-436B-B906-4C0772EFA8EF}']
    function HasKey(const AKey: WideString): Boolean;
    function AsString(const AKey: WideString): WideString;
    function AsInteger(const AKey: WideString): Int64;
    function AsFloat(const AKey: WideString): Double;
    function AsDateTime(const AKey: WideString): TDateTime;
    procedure AddAsText(const AKey: WideString; const AValue: WideString);
    procedure AddAsInteger(const AKey: WideString; const AValue: Int64);
    procedure AddAsFloat(const AKey: WideString; const AValue: Double);
    procedure AddAsDateTime(const AKey: WideString; const AValue: TDateTime);
  end;

  INextCallResponse = interface
    ['{A0BF1B88-070F-4895-914B-6891C335D4B8}']
    function GetSuccess: Boolean;
    function GetError: WideString;
    function GetKind: TNextCallReplyKind;
    property Success: Boolean read GetSuccess;
    property Error: WideString read GetError;
    property Kind: TNextCallReplyKind read GetKind;
    function AsString: WideString; overload;
    function AsInteger: Int64; overload;
    function AsFloat: Double; overload;
    function AsDateTime: TDateTime; overload;
    function AsString(const AKey: WideString): WideString; overload;
    function AsInteger(const AKey: WideString): Int64; overload;
    function AsFloat(const AKey: WideString): Double; overload;
    function AsDateTime(const AKey: WideString): TDateTime; overload;
    procedure SetSuccess(const AValue: Boolean);
    procedure Fail(const AMessage: WideString);
    procedure SetScalarAsText(const AValue: WideString);
    procedure SetScalarAsInteger(const AValue: Int64);
    procedure SetScalarAsFloat(const AValue: Double);
    procedure SetScalarAsDateTime(const AValue: TDateTime);
    procedure AddAsText(const AKey: WideString; const AValue: WideString);
    procedure AddAsInteger(const AKey: WideString; const AValue: Int64);
    procedure AddAsFloat(const AKey: WideString; const AValue: Double);
    procedure AddAsDateTime(const AKey: WideString; const AValue: TDateTime);
    procedure SetParams(const AParams: INextCallParams);
  end;

function NewNextCallParams: INextCallParams;
function NewNextCallResponse(const ASuccess: Boolean = True): INextCallResponse;
function NextCallEncodeParams(const AParams: INextCallParams): WideString;
function NextCallDecodeParams(const APayload: WideString): INextCallParams;
function NextCallEncodeResponse(const AResponse: INextCallResponse): WideString;
function NextCallDecodeResponse(const APayload: WideString): INextCallResponse;
function NextCallEncodeFailure(const AMessage: WideString): WideString;

procedure NextCallValidateBuffer(ABuffer: PWideChar; ALength: Integer;
  const AContext: WideString);
function NextCallAllocBuffer(const AWire: WideString; out ABuffer: PWideChar;
  out ALength: Integer): Boolean;
procedure NextCallFreeBuffer(var ABuffer: PWideChar);

function NextCallWideStringFromBuffer(ABuffer: PWideChar;
  ALength: Integer): WideString;

implementation

const
  NextCallMSecsPerSecond = 1000;
  NextCallMSecsPerMinute = 60 * NextCallMSecsPerSecond;
  NextCallMSecsPerHour   = 60 * NextCallMSecsPerMinute;
  NextCallMSecsPerDay    = 24 * NextCallMSecsPerHour;
  NextCallValueTypeChars: array [TNextCallValueType] of WideChar =
    ('S', 'I', 'F', 'D');

type
  TNextCallValue = class
  private
    FKey: WideString;
    FValueType: TNextCallValueType;
    FText: WideString;
    FInt64: Int64;
    FFloat: Double;
    FDateTime: TDateTime;
    constructor Create(const AKey: WideString; AValueType: TNextCallValueType;
      const AText: WideString; const AInt64Value: Int64;
      const AFloatValue: Double; const ADateTimeValue: TDateTime);
  public
    property Key: WideString read FKey;
    property ValueType: TNextCallValueType read FValueType;
    property Text: WideString read FText;
    property Int64Value: Int64 read FInt64;
    property FloatValue: Double read FFloat;
    property DateTimeValue: TDateTime read FDateTime;
  end;

  TNextCallPairs = class
  private
    FItems: TList;
    function IndexOfKey(const AKey: WideString): Integer;
    procedure ValidateKey(const AKey: WideString);
  public
    constructor Create;
    destructor Destroy; override;
    procedure AddAsText(const AKey: WideString; const AValue: WideString);
    procedure AddAsInteger(const AKey: WideString; const AValue: Int64);
    procedure AddAsFloat(const AKey: WideString; const AValue: Double);
    procedure AddAsDateTime(const AKey: WideString; const AValue: TDateTime);
    function HasKey(const AKey: WideString): Boolean;
    function ValueByKey(const AKey: WideString): TNextCallValue;
    function Count: Integer;
    function Item(AIndex: Integer): TNextCallValue;
    procedure Assign(ASource: TNextCallPairs);
  end;

  TNextCallReply = class
  private
    FKind: TNextCallReplyKind;
    FScalar: TNextCallValue;
    FValues: TNextCallPairs;
    function GetValues: TNextCallPairs;
    procedure SetScalarValue(AValueType: TNextCallValueType;
      const AText: WideString; const AInt64Value: Int64;
      const AFloatValue: Double; const ADateTimeValue: TDateTime);
  public
    Success: Boolean;
    Error: WideString;
    constructor Create;
    destructor Destroy; override;
    procedure SetScalarAsText(const AValue: WideString);
    procedure SetScalarAsInteger(const AValue: Int64);
    procedure SetScalarAsFloat(const AValue: Double);
    procedure SetScalarAsDateTime(const AValue: TDateTime);
    procedure SetPairs(const ASource: TNextCallPairs);
    property Kind: TNextCallReplyKind read FKind;
    property Scalar: TNextCallValue read FScalar;
    property Values: TNextCallPairs read GetValues;
  end;


function IsKeyChar(const AChar: WideChar): Boolean;
begin
  Result := ((AChar >= 'A') and (AChar <= 'Z')) or
    ((AChar >= 'a') and (AChar <= 'z')) or
    ((AChar >= '0') and (AChar <= '9')) or
    (AChar = '_') or (AChar = '.') or (AChar = '-');
end;

function IsValidKey(const AKey: WideString): Boolean;
var
  I: Integer;
begin
  if AKey = '' then
  begin
    Result := False;
    Exit;
  end;
  for I := 1 to Length(AKey) do
    if not IsKeyChar(AKey[I]) then
    begin
      Result := False;
      Exit;
    end;
  Result := True;
end;

function IsReservedReplyKey(const AKey: WideString): Boolean;
begin
  Result := (AKey = 'ok') or (AKey = 'error') or (AKey = 'shape') or
    (AKey = 'value');
end;

function ValueTypeOfChar(const ATypeChar: WideChar): TNextCallValueType;
begin
  case ATypeChar of
    'S': Result := ncvText;
    'I': Result := ncvInt64;
    'F': Result := ncvFloat;
    'D': Result := ncvDateTime;
  else
    raise ENextCallFormatError.Create('Tipo de valor inválido no envelope.');
  end;
end;

function ValueTypeName(AValueType: TNextCallValueType): string;
begin
  case AValueType of
    ncvText: Result := 'S';
    ncvInt64: Result := 'I';
    ncvFloat: Result := 'F';
    ncvDateTime: Result := 'D';
  else
    Result := '?';
  end;
end;

function ReplyKindName(AKind: TNextCallReplyKind): string;
begin
  case AKind of
    ncrNone: Result := 'none';
    ncrScalar: Result := 'scalar';
    ncrPairs: Result := 'pairs';
  else
    Result := '?';
  end;
end;

procedure CheckPayloadSize(const APayload: WideString);
begin
  if Length(APayload) > HW_NEXT_CALL_MAX_PAYLOAD_CHARS then
    raise ENextCallFormatError.Create('Envelope acima do limite de tamanho.');
end;

procedure CheckValueSize(const AValue: WideString);
begin
  if Length(AValue) > HW_NEXT_CALL_MAX_VALUE_CHARS then
    raise ENextCallFormatError.Create('Valor acima do limite permitido.');
end;

function CanonicalFormatSettings: TFormatSettings;
begin
  {$IFDEF VER180}
  GetLocaleFormatSettings(GetThreadLocale, Result);
  {$ELSE}
  Result := TFormatSettings.Create;
  {$ENDIF}
  Result.DecimalSeparator := '.';
  Result.ThousandSeparator := #0;
end;

function CanonicalFloat(const AValue: Double): WideString;
var
  FormatSettingsLocal: TFormatSettings;
  Text: string;
begin
  if AValue <> AValue then
    raise ENextCallFormatError.Create('Valor Double inválido: NaN não é suportado.');
  FormatSettingsLocal := CanonicalFormatSettings;
  Text := FloatToStrF(AValue, ffGeneral, 17, 0, FormatSettingsLocal);
  if Pos('INF', UpperCase(Text)) > 0 then
    raise ENextCallFormatError.Create('Valor Double inválido: infinito não é suportado.');
  Result := WideString(Text);
end;

function ParseCanonicalFloat(const AText: WideString): Double;
var
  FormatSettingsLocal: TFormatSettings;
  Text: string;
begin
  Text := string(AText);
  FormatSettingsLocal := CanonicalFormatSettings;
  try
    Result := StrToFloat(Text, FormatSettingsLocal);
  except
    on E: EConvertError do
      raise ENextCallFormatError.CreateFmt('Valor Double inválido: "%s".',
        [string(AText)]);
    on E: EOverflow do
      raise ENextCallFormatError.CreateFmt('Valor Double inválido: "%s".',
        [string(AText)]);
  end;
  if (Result <> Result) or (Result > 1.7976931348623157E308) or
     (Result < -1.7976931348623157E308) then
    raise ENextCallFormatError.CreateFmt('Valor Double inválido: "%s".',
      [string(AText)]);
  if Text <> string(CanonicalFloat(Result)) then
    raise ENextCallFormatError.CreateFmt('Valor Double não canônico: "%s".',
      [string(AText)]);
end;

function PaddedDigits(const AValue: Integer; const ACount: Integer): string;
begin
  Result := IntToStr(AValue);
  while Length(Result) < ACount do
    Result := '0' + Result;
end;

function CanonicalDateTime(const AValue: TDateTime): WideString;
var
  DatePart: Int64;
  Mili: Int64;
  Year, Month, Day: Word;
  Hour, Minute, Second: Integer;
begin
  DatePart := Trunc(AValue);
  Mili := Trunc(Abs(Frac(AValue)) * NextCallMSecsPerDay + 0.5);
  if Mili >= NextCallMSecsPerDay then
  begin
    Inc(DatePart);
    Mili := 0;
  end;
  if (DatePart < -693593) or (DatePart > 2958465) or
     ((DatePart = -693593) and (Mili > 0)) then
    raise ENextCallFormatError.Create('Data fora da faixa permitida.');
  // FormatDateTime sobre o serial completo recua a fracao negativa em um dia; a data sai
  // de DecodeDate sobre o dia inteiro e a hora e montada a partir de Mili.
  DecodeDate(EncodeDate(1899, 12, 30) + DatePart, Year, Month, Day);
  Hour := Integer(Mili div NextCallMSecsPerHour);
  Minute := Integer((Mili div NextCallMSecsPerMinute) mod 60);
  Second := Integer((Mili div NextCallMSecsPerSecond) mod 60);
  Mili := Mili mod NextCallMSecsPerSecond;
  Result := WideString(PaddedDigits(Year, 4) + '-' + PaddedDigits(Month, 2) +
    '-' + PaddedDigits(Day, 2) + ' ' + PaddedDigits(Hour, 2) + ':' +
    PaddedDigits(Minute, 2) + ':' + PaddedDigits(Second, 2) + '.' +
    PaddedDigits(Integer(Mili), 3));
end;

function ParseDigits(const AText: WideString; const AStart,
  ACount: Integer): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := AStart to AStart + ACount - 1 do
  begin
    if (AText[I] < '0') or (AText[I] > '9') then
      raise ENextCallFormatError.Create('Data inválida: esperados dígitos.');
    Result := Result * 10 + Ord(AText[I]) - Ord('0');
  end;
end;

function ParseCanonicalDateTime(const AText: WideString): TDateTime;
var
  Year, Month, Day, Hour, Minute, Second, Milliseconds: Word;
  ParsedDate, ParsedTime: TDateTime;
  DateSerial: Int64;
begin
  if Length(AText) <> 23 then
    raise ENextCallFormatError.CreateFmt('Data inválida: "%s".', [string(AText)]);
  if (AText[5] <> '-') or (AText[8] <> '-') or (AText[11] <> ' ') or
     (AText[14] <> ':') or (AText[17] <> ':') or (AText[20] <> '.') then
    raise ENextCallFormatError.CreateFmt('Data inválida: "%s".', [string(AText)]);
  Year := Word(ParseDigits(AText, 1, 4));
  Month := Word(ParseDigits(AText, 6, 2));
  Day := Word(ParseDigits(AText, 9, 2));
  Hour := Word(ParseDigits(AText, 12, 2));
  Minute := Word(ParseDigits(AText, 15, 2));
  Second := Word(ParseDigits(AText, 18, 2));
  Milliseconds := Word(ParseDigits(AText, 21, 3));
  if not TryEncodeDate(Year, Month, Day, ParsedDate) then
    raise ENextCallFormatError.CreateFmt('Data inválida: "%s".', [string(AText)]);
  if not TryEncodeTime(Hour, Minute, Second, Milliseconds, ParsedTime) then
    raise ENextCallFormatError.CreateFmt('Data inválida: "%s".', [string(AText)]);
  DateSerial := Trunc(ParsedDate - EncodeDate(1899, 12, 30));
  if (DateSerial < -693593) or (DateSerial > 2958465) or
     ((DateSerial = -693593) and (ParsedTime > 0)) then
    raise ENextCallFormatError.Create('Data fora da faixa permitida.');
  if DateSerial < 0 then
    Result := DateSerial - ParsedTime
  else
    Result := DateSerial + ParsedTime;
end;

function ParseCanonicalInt64(const AText: WideString): Int64;
begin
  if not TryStrToInt64(string(AText), Result) then
    raise ENextCallFormatError.CreateFmt('Valor Int64 inválido: "%s".',
      [string(AText)]);
end;

procedure ReadRecord(const APayload: WideString; var APosition: Integer;
  out AKey: WideString; out AValueType: TNextCallValueType;
  out AValue: WideString);
var
  TypeChar: WideChar;
  LengthText: WideString;
  ValueLength: Integer;
  I: Integer;
begin
  if APosition > Length(APayload) then
    raise ENextCallFormatError.Create('Registro ausente no envelope.');
  AKey := '';
  while APosition <= Length(APayload) do
  begin
    if APayload[APosition] = ':' then
      Break;
    if not IsKeyChar(APayload[APosition]) then
      raise ENextCallFormatError.Create('Chave inválida no envelope.');
    AKey := AKey + APayload[APosition];
    Inc(APosition);
  end;
  if AKey = '' then
    raise ENextCallFormatError.Create('Chave ausente no envelope.');
  if APosition > Length(APayload) then
    raise ENextCallFormatError.Create('Registro incompleto no envelope.');
  Inc(APosition);
  if APosition > Length(APayload) then
    raise ENextCallFormatError.Create('Tipo ausente no envelope.');
  TypeChar := APayload[APosition];
  Inc(APosition);
  if APosition > Length(APayload) then
    raise ENextCallFormatError.Create('Registro incompleto no envelope.');
  if APayload[APosition] <> ':' then
    raise ENextCallFormatError.Create('Registro incompleto no envelope.');
  Inc(APosition);
  LengthText := '';
  while APosition <= Length(APayload) do
  begin
    if APayload[APosition] = ':' then
      Break;
    if (APayload[APosition] < '0') or (APayload[APosition] > '9') then
      raise ENextCallFormatError.Create('Comprimento inválido no envelope.');
    LengthText := LengthText + APayload[APosition];
    Inc(APosition);
  end;
  if LengthText = '' then
    raise ENextCallFormatError.Create('Comprimento ausente no envelope.');
  if APosition > Length(APayload) then
    raise ENextCallFormatError.Create('Registro incompleto no envelope.');
  Inc(APosition);
  ValueLength := 0;
  for I := 1 to Length(LengthText) do
  begin
    if ValueLength > (HW_NEXT_CALL_MAX_VALUE_CHARS div 10) then
      raise ENextCallFormatError.Create('Valor acima do limite permitido.');
    ValueLength := ValueLength * 10 + Ord(LengthText[I]) - Ord('0');
  end;
  if ValueLength > HW_NEXT_CALL_MAX_VALUE_CHARS then
    raise ENextCallFormatError.Create('Valor acima do limite permitido.');
  if APosition + ValueLength - 1 > Length(APayload) then
    raise ENextCallFormatError.Create('Comprimento maior que o conteúdo do envelope.');
  AValue := Copy(APayload, APosition, ValueLength);
  Inc(APosition, ValueLength);
  if APosition > Length(APayload) then
    raise ENextCallFormatError.Create('Separador ";" ausente no envelope.');
  if APayload[APosition] <> ';' then
    raise ENextCallFormatError.Create('Separador ";" ausente no envelope.');
  Inc(APosition);
  AValueType := ValueTypeOfChar(TypeChar);
end;

function RecordForValue(const AKey: WideString;
  const AValue: TNextCallValue): WideString;
var
  Payload: WideString;
begin
  case AValue.ValueType of
    ncvText: Payload := AValue.Text;
    ncvInt64: Payload := WideString(IntToStr(AValue.Int64Value));
    ncvFloat: Payload := CanonicalFloat(AValue.FloatValue);
    ncvDateTime: Payload := CanonicalDateTime(AValue.DateTimeValue);
  else
    raise ENextCallFormatError.Create('Tipo de valor inválido no envelope.');
  end;
  CheckValueSize(Payload);
  Result := AKey + ':' + NextCallValueTypeChars[AValue.ValueType] + ':' +
    WideString(IntToStr(Length(Payload))) + ':' + Payload + ';';
end;

constructor TNextCallValue.Create(const AKey: WideString;
  AValueType: TNextCallValueType; const AText: WideString;
  const AInt64Value: Int64; const AFloatValue: Double;
  const ADateTimeValue: TDateTime);
begin
  FKey := AKey;
  FValueType := AValueType;
  FText := AText;
  FInt64 := AInt64Value;
  FFloat := AFloatValue;
  FDateTime := ADateTimeValue;
end;

constructor TNextCallPairs.Create;
begin
  FItems := TList.Create;
end;

destructor TNextCallPairs.Destroy;
var
  I: Integer;
begin
  for I := 0 to FItems.Count - 1 do
    TNextCallValue(FItems[I]).Free;
  FItems.Free;
  inherited;
end;

function TNextCallPairs.IndexOfKey(const AKey: WideString): Integer;
var
  I: Integer;
begin
  for I := 0 to FItems.Count - 1 do
    if TNextCallValue(FItems[I]).Key = AKey then
    begin
      Result := I;
      Exit;
    end;
  Result := -1;
end;

procedure TNextCallPairs.ValidateKey(const AKey: WideString);
begin
  if not IsValidKey(AKey) then
    raise ENextCallFormatError.CreateFmt('Chave inválida: "%s".',
      [string(AKey)]);
end;

procedure TNextCallPairs.AddAsText(const AKey: WideString;
  const AValue: WideString);
begin
  ValidateKey(AKey);
  if HasKey(AKey) then
    raise ENextCallFormatError.CreateFmt('Chave "%s" duplicada.',
      [string(AKey)]);
  CheckValueSize(AValue);
  FItems.Add(TNextCallValue.Create(AKey, ncvText, AValue, 0, 0, 0));
end;

procedure TNextCallPairs.AddAsInteger(const AKey: WideString;
  const AValue: Int64);
begin
  ValidateKey(AKey);
  if HasKey(AKey) then
    raise ENextCallFormatError.CreateFmt('Chave "%s" duplicada.',
      [string(AKey)]);
  FItems.Add(TNextCallValue.Create(AKey, ncvInt64, '', AValue, 0, 0));
end;

procedure TNextCallPairs.AddAsFloat(const AKey: WideString;
  const AValue: Double);
begin
  ValidateKey(AKey);
  if HasKey(AKey) then
    raise ENextCallFormatError.CreateFmt('Chave "%s" duplicada.',
      [string(AKey)]);
  FItems.Add(TNextCallValue.Create(AKey, ncvFloat, '', 0, AValue, 0));
end;

procedure TNextCallPairs.AddAsDateTime(const AKey: WideString;
  const AValue: TDateTime);
begin
  ValidateKey(AKey);
  if HasKey(AKey) then
    raise ENextCallFormatError.CreateFmt('Chave "%s" duplicada.',
      [string(AKey)]);
  FItems.Add(TNextCallValue.Create(AKey, ncvDateTime, '', 0, 0, AValue));
end;

function TNextCallPairs.HasKey(const AKey: WideString): Boolean;
begin
  Result := IndexOfKey(AKey) >= 0;
end;

function TNextCallPairs.ValueByKey(const AKey: WideString): TNextCallValue;
var
  Index: Integer;
begin
  Index := IndexOfKey(AKey);
  if Index < 0 then
    raise ENextCallFormatError.CreateFmt('Chave "%s" ausente.',
      [string(AKey)]);
  Result := TNextCallValue(FItems[Index]);
end;

function TNextCallPairs.Count: Integer;
begin
  Result := FItems.Count;
end;

function TNextCallPairs.Item(AIndex: Integer): TNextCallValue;
begin
  Result := TNextCallValue(FItems[AIndex]);
end;

procedure TNextCallPairs.Assign(ASource: TNextCallPairs);
var
  I: Integer;
  SourceValue: TNextCallValue;
begin
  if ASource = Self then
    Exit;
  for I := 0 to FItems.Count - 1 do
    TNextCallValue(FItems[I]).Free;
  FItems.Clear;
  if ASource = nil then
    Exit;
  for I := 0 to ASource.Count - 1 do
  begin
    SourceValue := ASource.Item(I);
    FItems.Add(TNextCallValue.Create(SourceValue.Key, SourceValue.ValueType,
      SourceValue.Text, SourceValue.Int64Value, SourceValue.FloatValue,
      SourceValue.DateTimeValue));
  end;
end;

constructor TNextCallReply.Create;
begin
  FKind := ncrNone;
  FValues := TNextCallPairs.Create;
end;

destructor TNextCallReply.Destroy;
begin
  FScalar.Free;
  FValues.Free;
  inherited;
end;

function TNextCallReply.GetValues: TNextCallPairs;
begin
  Result := FValues;
end;

procedure TNextCallReply.SetScalarValue(AValueType: TNextCallValueType;
  const AText: WideString; const AInt64Value: Int64;
  const AFloatValue: Double; const ADateTimeValue: TDateTime);
begin
  if (FKind = ncrPairs) or (FValues.Count > 0) then
    raise ENextCallFormatError.Create('A resposta não pode misturar valor escalar e pares.');
  FreeAndNil(FScalar);
  FScalar := TNextCallValue.Create('', AValueType, AText, AInt64Value,
    AFloatValue, ADateTimeValue);
  FKind := ncrScalar;
end;

procedure TNextCallReply.SetScalarAsText(const AValue: WideString);
begin
  SetScalarValue(ncvText, AValue, 0, 0, 0);
end;

procedure TNextCallReply.SetScalarAsInteger(const AValue: Int64);
begin
  SetScalarValue(ncvInt64, '', AValue, 0, 0);
end;

procedure TNextCallReply.SetScalarAsFloat(const AValue: Double);
begin
  SetScalarValue(ncvFloat, '', 0, AValue, 0);
end;

procedure TNextCallReply.SetScalarAsDateTime(const AValue: TDateTime);
begin
  SetScalarValue(ncvDateTime, '', 0, 0, AValue);
end;

procedure TNextCallReply.SetPairs(const ASource: TNextCallPairs);
begin
  if FKind = ncrScalar then
    raise ENextCallFormatError.Create('A resposta não pode misturar valor escalar e pares.');
  FKind := ncrPairs;
  FValues.Assign(ASource);
end;

function NextCallEncodePairs(APairs: TNextCallPairs): WideString;
var
  I: Integer;
begin
  Result := HW_NEXT_CALL_PARAMS_HEADER;
  if APairs <> nil then
    for I := 0 to APairs.Count - 1 do
      Result := Result + RecordForValue(APairs.Item(I).Key, APairs.Item(I));
  CheckPayloadSize(Result);
end;

function NextCallDecodePairs(const APayload: WideString): TNextCallPairs;
var
  Position: Integer;
  Key: WideString;
  ValueType: TNextCallValueType;
  Value: WideString;
begin
  CheckPayloadSize(APayload);
  if Copy(APayload, 1, Length(HW_NEXT_CALL_PARAMS_HEADER)) <>
     HW_NEXT_CALL_PARAMS_HEADER then
    raise ENextCallFormatError.Create('Cabeçalho de parâmetros inválido.');
  Result := TNextCallPairs.Create;
  try
    Position := Length(HW_NEXT_CALL_PARAMS_HEADER) + 1;
    while Position <= Length(APayload) do
    begin
      ReadRecord(APayload, Position, Key, ValueType, Value);
      if Result.HasKey(Key) then
        raise ENextCallFormatError.CreateFmt('Chave "%s" duplicada no envelope.',
          [string(Key)]);
      case ValueType of
        ncvText: Result.AddAsText(Key, Value);
        ncvInt64: Result.AddAsInteger(Key, ParseCanonicalInt64(Value));
        ncvFloat: Result.AddAsFloat(Key, ParseCanonicalFloat(Value));
        ncvDateTime: Result.AddAsDateTime(Key, ParseCanonicalDateTime(Value));
      end;
    end;
  except
    Result.Free;
    raise;
  end;
end;

function NextCallEncodeReply(AReply: TNextCallReply): WideString;
var
  I: Integer;
  Value: TNextCallValue;
begin
  if AReply = nil then
    raise ENextCallFormatError.Create('Resposta ausente.');
  if (AReply.Kind <> ncrPairs) and (AReply.Values.Count > 0) then
    raise ENextCallFormatError.Create(
      'A resposta possui pares fora do formato por pares.');
  CheckValueSize(AReply.Error);
  Result := HW_NEXT_CALL_REPLY_HEADER;
  if AReply.Success then
    Result := Result + 'ok:S:1:1;'
  else
    Result := Result + 'ok:S:1:0;';
  Result := Result + 'error:S:' + WideString(IntToStr(Length(AReply.Error))) +
    ':' + AReply.Error + ';';
  case AReply.Kind of
    ncrNone:
      Result := Result + 'shape:S:4:none;';
    ncrScalar:
      begin
        if AReply.Scalar = nil then
          raise ENextCallFormatError.Create('Valor escalar ausente na resposta.');
        Result := Result + 'shape:S:6:scalar;' +
          RecordForValue('value', AReply.Scalar);
      end;
    ncrPairs:
      begin
        Result := Result + 'shape:S:5:pairs;';
        for I := 0 to AReply.Values.Count - 1 do
        begin
          Value := AReply.Values.Item(I);
          if IsReservedReplyKey(Value.Key) then
            raise ENextCallFormatError.CreateFmt(
              'Chave reservada "%s" não permitida nos pares da resposta.',
              [string(Value.Key)]);
          Result := Result + RecordForValue(Value.Key, Value);
        end;
      end;
  end;
  CheckPayloadSize(Result);
end;

function NextCallDecodeReply(const APayload: WideString): TNextCallReply;
var
  Position: Integer;
  Key: WideString;
  ValueType: TNextCallValueType;
  Value: WideString;
  Shape: WideString;
  Pairs: TNextCallPairs;
begin
  CheckPayloadSize(APayload);
  if Copy(APayload, 1, Length(HW_NEXT_CALL_REPLY_HEADER)) <>
     HW_NEXT_CALL_REPLY_HEADER then
    raise ENextCallFormatError.Create('Cabeçalho de resposta inválido.');
  Result := TNextCallReply.Create;
  try
    Position := Length(HW_NEXT_CALL_REPLY_HEADER) + 1;
    ReadRecord(APayload, Position, Key, ValueType, Value);
    if (Key <> 'ok') or (ValueType <> ncvText) or
       ((Value <> '0') and (Value <> '1')) then
      raise ENextCallFormatError.Create('Registro "ok" inválido na resposta.');
    Result.Success := Value = '1';
    ReadRecord(APayload, Position, Key, ValueType, Value);
    if (Key <> 'error') or (ValueType <> ncvText) then
      raise ENextCallFormatError.Create('Registro "error" inválido na resposta.');
    Result.Error := Value;
    ReadRecord(APayload, Position, Key, ValueType, Value);
    if (Key <> 'shape') or (ValueType <> ncvText) then
      raise ENextCallFormatError.Create('Registro "shape" inválido na resposta.');
    Shape := Value;
    if Shape = 'none' then
    begin
      if Position <= Length(APayload) then
        raise ENextCallFormatError.Create('Conteúdo extra após a resposta.');
    end
    else if Shape = 'scalar' then
    begin
      ReadRecord(APayload, Position, Key, ValueType, Value);
      if Key <> 'value' then
        raise ENextCallFormatError.Create('Registro "value" inválido na resposta.');
      case ValueType of
        ncvText: Result.SetScalarAsText(Value);
        ncvInt64: Result.SetScalarAsInteger(ParseCanonicalInt64(Value));
        ncvFloat: Result.SetScalarAsFloat(ParseCanonicalFloat(Value));
        ncvDateTime: Result.SetScalarAsDateTime(ParseCanonicalDateTime(Value));
      end;
      if Position <= Length(APayload) then
        raise ENextCallFormatError.Create('Conteúdo extra após a resposta.');
    end
    else if Shape = 'pairs' then
    begin
      Pairs := TNextCallPairs.Create;
      try
        while Position <= Length(APayload) do
        begin
          ReadRecord(APayload, Position, Key, ValueType, Value);
          if IsReservedReplyKey(Key) then
            raise ENextCallFormatError.CreateFmt(
              'Chave reservada "%s" não permitida nos pares da resposta.',
              [string(Key)]);
          if Pairs.HasKey(Key) then
            raise ENextCallFormatError.CreateFmt('Chave "%s" duplicada no envelope.',
              [string(Key)]);
          case ValueType of
            ncvText: Pairs.AddAsText(Key, Value);
            ncvInt64: Pairs.AddAsInteger(Key, ParseCanonicalInt64(Value));
            ncvFloat: Pairs.AddAsFloat(Key, ParseCanonicalFloat(Value));
            ncvDateTime: Pairs.AddAsDateTime(Key, ParseCanonicalDateTime(Value));
          end;
        end;
        Result.SetPairs(Pairs);
      finally
        Pairs.Free;
      end;
    end
    else
      raise ENextCallFormatError.Create('Forma de resposta inválida.');
  except
    Result.Free;
    raise;
  end;
end;

type
  INextCallParamsModel = interface
    ['{EC443337-7199-4B79-B5FB-36E7EC54A755}']
    function GetWirePairs: TNextCallPairs;
  end;

  INextCallResponseModel = interface
    ['{7BA09240-76E7-4E83-AFFD-6F8BDBF9C325}']
    function GetWireReply: TNextCallReply;
  end;

  TNextCallParams = class(TInterfacedObject, INextCallParams,
    INextCallParamsModel)
  private
    FPairs: TNextCallPairs;
    function TypedValue(const AKey: WideString;
      AExpected: TNextCallValueType): TNextCallValue;
  public
    constructor Create(APairs: TNextCallPairs);
    destructor Destroy; override;
    function GetWirePairs: TNextCallPairs;
    function HasKey(const AKey: WideString): Boolean;
    function AsString(const AKey: WideString): WideString;
    function AsInteger(const AKey: WideString): Int64;
    function AsFloat(const AKey: WideString): Double;
    function AsDateTime(const AKey: WideString): TDateTime;
    procedure AddAsText(const AKey: WideString; const AValue: WideString);
    procedure AddAsInteger(const AKey: WideString; const AValue: Int64);
    procedure AddAsFloat(const AKey: WideString; const AValue: Double);
    procedure AddAsDateTime(const AKey: WideString; const AValue: TDateTime);
  end;

  TNextCallResponse = class(TInterfacedObject, INextCallResponse,
    INextCallResponseModel)
  private
    FReply: TNextCallReply;
    function ScalarValue(AExpected: TNextCallValueType): TNextCallValue;
    function KeyedValue(const AKey: WideString;
      AExpected: TNextCallValueType): TNextCallValue;
    procedure EnsurePairs;
  public
    constructor Create(const ASuccess: Boolean; AReplies: TNextCallReply);
    destructor Destroy; override;
    function GetWireReply: TNextCallReply;
    function GetSuccess: Boolean;
    function GetError: WideString;
    function GetKind: TNextCallReplyKind;
    function AsString: WideString; overload;
    function AsInteger: Int64; overload;
    function AsFloat: Double; overload;
    function AsDateTime: TDateTime; overload;
    function AsString(const AKey: WideString): WideString; overload;
    function AsInteger(const AKey: WideString): Int64; overload;
    function AsFloat(const AKey: WideString): Double; overload;
    function AsDateTime(const AKey: WideString): TDateTime; overload;
    procedure SetSuccess(const AValue: Boolean);
    procedure Fail(const AMessage: WideString);
    procedure SetScalarAsText(const AValue: WideString);
    procedure SetScalarAsInteger(const AValue: Int64);
    procedure SetScalarAsFloat(const AValue: Double);
    procedure SetScalarAsDateTime(const AValue: TDateTime);
    procedure AddAsText(const AKey: WideString; const AValue: WideString);
    procedure AddAsInteger(const AKey: WideString; const AValue: Int64);
    procedure AddAsFloat(const AKey: WideString; const AValue: Double);
    procedure AddAsDateTime(const AKey: WideString; const AValue: TDateTime);
    procedure SetParams(const AParams: INextCallParams);
  end;

function ParamsWire(const AParams: INextCallParams): TNextCallPairs;
var
  Model: INextCallParamsModel;
begin
  if AParams = nil then
    raise ENextCallFormatError.Create('Parâmetros da Call ausentes.');
  if not Supports(AParams, INextCallParamsModel, Model) then
    raise ENextCallFormatError.Create('Parâmetros da Call de origem desconhecida.');
  Result := Model.GetWirePairs;
end;

function ResponseWire(const AResponse: INextCallResponse): TNextCallReply;
var
  Model: INextCallResponseModel;
begin
  if AResponse = nil then
    raise ENextCallFormatError.Create('Resposta da Call ausente.');
  if not Supports(AResponse, INextCallResponseModel, Model) then
    raise ENextCallFormatError.Create('Resposta da Call de origem desconhecida.');
  Result := Model.GetWireReply;
end;

constructor TNextCallParams.Create(APairs: TNextCallPairs);
begin
  inherited Create;
  if APairs <> nil then
    FPairs := APairs
  else
    FPairs := TNextCallPairs.Create;
end;

destructor TNextCallParams.Destroy;
begin
  FPairs.Free;
  inherited;
end;

function TNextCallParams.GetWirePairs: TNextCallPairs;
begin
  Result := FPairs;
end;

function TNextCallParams.TypedValue(const AKey: WideString;
  AExpected: TNextCallValueType): TNextCallValue;
begin
  if not FPairs.HasKey(AKey) then
    raise ENextCallFormatError.CreateFmt('Chave "%s" ausente nos parâmetros.',
      [string(AKey)]);
  Result := FPairs.ValueByKey(AKey);
  if Result.ValueType <> AExpected then
    raise ENextCallFormatError.CreateFmt('Chave "%s" tem tipo %s; esperado %s.',
      [string(AKey), ValueTypeName(Result.ValueType),
       ValueTypeName(AExpected)]);
end;

function TNextCallParams.HasKey(const AKey: WideString): Boolean;
begin
  Result := FPairs.HasKey(AKey);
end;

function TNextCallParams.AsString(const AKey: WideString): WideString;
begin
  Result := TypedValue(AKey, ncvText).Text;
end;

function TNextCallParams.AsInteger(const AKey: WideString): Int64;
begin
  Result := TypedValue(AKey, ncvInt64).Int64Value;
end;

function TNextCallParams.AsFloat(const AKey: WideString): Double;
begin
  Result := TypedValue(AKey, ncvFloat).FloatValue;
end;

function TNextCallParams.AsDateTime(const AKey: WideString): TDateTime;
begin
  Result := TypedValue(AKey, ncvDateTime).DateTimeValue;
end;

procedure TNextCallParams.AddAsText(const AKey: WideString;
  const AValue: WideString);
begin
  FPairs.AddAsText(AKey, AValue);
end;

procedure TNextCallParams.AddAsInteger(const AKey: WideString;
  const AValue: Int64);
begin
  FPairs.AddAsInteger(AKey, AValue);
end;

procedure TNextCallParams.AddAsFloat(const AKey: WideString;
  const AValue: Double);
begin
  FPairs.AddAsFloat(AKey, AValue);
end;

procedure TNextCallParams.AddAsDateTime(const AKey: WideString;
  const AValue: TDateTime);
begin
  FPairs.AddAsDateTime(AKey, AValue);
end;

constructor TNextCallResponse.Create(const ASuccess: Boolean;
  AReplies: TNextCallReply);
begin
  inherited Create;
  if AReplies <> nil then
    FReply := AReplies
  else
  begin
    FReply := TNextCallReply.Create;
    FReply.Success := ASuccess;
  end;
end;

destructor TNextCallResponse.Destroy;
begin
  FReply.Free;
  inherited;
end;

function TNextCallResponse.GetWireReply: TNextCallReply;
begin
  Result := FReply;
end;

function TNextCallResponse.GetSuccess: Boolean;
begin
  Result := FReply.Success;
end;

function TNextCallResponse.GetError: WideString;
begin
  Result := FReply.Error;
end;

function TNextCallResponse.GetKind: TNextCallReplyKind;
begin
  Result := FReply.Kind;
end;

function TNextCallResponse.ScalarValue(
  AExpected: TNextCallValueType): TNextCallValue;
begin
  if FReply.Kind <> ncrScalar then
    raise ENextCallFormatError.CreateFmt(
      'A resposta tem forma %s; esperado scalar.', [ReplyKindName(FReply.Kind)]);
  if FReply.Scalar = nil then
    raise ENextCallFormatError.Create('A resposta escalar não possui valor.');
  Result := FReply.Scalar;
  if Result.ValueType <> AExpected then
    raise ENextCallFormatError.CreateFmt(
      'O valor escalar tem tipo %s; esperado %s.',
      [ValueTypeName(Result.ValueType), ValueTypeName(AExpected)]);
end;

function TNextCallResponse.KeyedValue(const AKey: WideString;
  AExpected: TNextCallValueType): TNextCallValue;
begin
  if FReply.Kind <> ncrPairs then
    raise ENextCallFormatError.CreateFmt(
      'A resposta tem forma %s; esperado pairs.', [ReplyKindName(FReply.Kind)]);
  if not FReply.Values.HasKey(AKey) then
    raise ENextCallFormatError.CreateFmt('Chave "%s" ausente na resposta.',
      [string(AKey)]);
  Result := FReply.Values.ValueByKey(AKey);
  if Result.ValueType <> AExpected then
    raise ENextCallFormatError.CreateFmt('Chave "%s" tem tipo %s; esperado %s.',
      [string(AKey), ValueTypeName(Result.ValueType),
       ValueTypeName(AExpected)]);
end;

function TNextCallResponse.AsString: WideString;
begin
  Result := ScalarValue(ncvText).Text;
end;

function TNextCallResponse.AsInteger: Int64;
begin
  Result := ScalarValue(ncvInt64).Int64Value;
end;

function TNextCallResponse.AsFloat: Double;
begin
  Result := ScalarValue(ncvFloat).FloatValue;
end;

function TNextCallResponse.AsDateTime: TDateTime;
begin
  Result := ScalarValue(ncvDateTime).DateTimeValue;
end;

function TNextCallResponse.AsString(const AKey: WideString): WideString;
begin
  Result := KeyedValue(AKey, ncvText).Text;
end;

function TNextCallResponse.AsInteger(const AKey: WideString): Int64;
begin
  Result := KeyedValue(AKey, ncvInt64).Int64Value;
end;

function TNextCallResponse.AsFloat(const AKey: WideString): Double;
begin
  Result := KeyedValue(AKey, ncvFloat).FloatValue;
end;

function TNextCallResponse.AsDateTime(const AKey: WideString): TDateTime;
begin
  Result := KeyedValue(AKey, ncvDateTime).DateTimeValue;
end;

procedure TNextCallResponse.SetSuccess(const AValue: Boolean);
begin
  FReply.Success := AValue;
end;

procedure TNextCallResponse.Fail(const AMessage: WideString);
begin
  FReply.Success := False;
  FReply.Error := AMessage;
end;

procedure TNextCallResponse.SetScalarAsText(const AValue: WideString);
begin
  FReply.SetScalarAsText(AValue);
end;

procedure TNextCallResponse.SetScalarAsInteger(const AValue: Int64);
begin
  FReply.SetScalarAsInteger(AValue);
end;

procedure TNextCallResponse.SetScalarAsFloat(const AValue: Double);
begin
  FReply.SetScalarAsFloat(AValue);
end;

procedure TNextCallResponse.SetScalarAsDateTime(const AValue: TDateTime);
begin
  FReply.SetScalarAsDateTime(AValue);
end;

procedure TNextCallResponse.EnsurePairs;
begin
  if FReply.Kind = ncrScalar then
    raise ENextCallFormatError.Create('A resposta não pode misturar valor escalar e pares.');
  if FReply.Kind = ncrNone then
    FReply.SetPairs(nil);
end;

procedure TNextCallResponse.AddAsText(const AKey: WideString;
  const AValue: WideString);
begin
  EnsurePairs;
  FReply.Values.AddAsText(AKey, AValue);
end;

procedure TNextCallResponse.AddAsInteger(const AKey: WideString;
  const AValue: Int64);
begin
  EnsurePairs;
  FReply.Values.AddAsInteger(AKey, AValue);
end;

procedure TNextCallResponse.AddAsFloat(const AKey: WideString;
  const AValue: Double);
begin
  EnsurePairs;
  FReply.Values.AddAsFloat(AKey, AValue);
end;

procedure TNextCallResponse.AddAsDateTime(const AKey: WideString;
  const AValue: TDateTime);
begin
  EnsurePairs;
  FReply.Values.AddAsDateTime(AKey, AValue);
end;

procedure TNextCallResponse.SetParams(const AParams: INextCallParams);
begin
  FReply.SetPairs(ParamsWire(AParams));
end;

function NewNextCallParams: INextCallParams;
begin
  Result := TNextCallParams.Create(nil);
end;

function NewNextCallResponse(const ASuccess: Boolean): INextCallResponse;
begin
  Result := TNextCallResponse.Create(ASuccess, nil);
end;

function NextCallEncodeParams(const AParams: INextCallParams): WideString;
begin
  Result := NextCallEncodePairs(ParamsWire(AParams));
end;

function NextCallDecodeParams(const APayload: WideString): INextCallParams;
begin
  Result := TNextCallParams.Create(NextCallDecodePairs(APayload));
end;

function NextCallEncodeResponse(const AResponse: INextCallResponse): WideString;
begin
  Result := NextCallEncodeReply(ResponseWire(AResponse));
end;

function NextCallDecodeResponse(const APayload: WideString): INextCallResponse;
begin
  Result := TNextCallResponse.Create(False, NextCallDecodeReply(APayload));
end;

function NextCallEncodeFailure(const AMessage: WideString): WideString;
var
  Reply: TNextCallReply;
begin
  Reply := TNextCallReply.Create;
  try
    Reply.Success := False;
    Reply.Error := Copy(AMessage, 1, HW_NEXT_CALL_MAX_VALUE_CHARS);
    Result := NextCallEncodeReply(Reply);
  finally
    Reply.Free;
  end;
end;

procedure NextCallValidateBuffer(ABuffer: PWideChar; ALength: Integer;
  const AContext: WideString);
begin
  if ALength < 0 then
    raise ENextCallFormatError.CreateFmt('Comprimento inválido para %s.',
      [string(AContext)]);
  if ALength > HW_NEXT_CALL_MAX_PAYLOAD_CHARS then
    raise ENextCallFormatError.CreateFmt('Comprimento acima do limite para %s.',
      [string(AContext)]);
  if (ALength > 0) and (ABuffer = nil) then
    raise ENextCallFormatError.CreateFmt('Buffer ausente para %s.',
      [string(AContext)]);
end;

function NextCallAllocBuffer(const AWire: WideString; out ABuffer: PWideChar;
  out ALength: Integer): Boolean;
var
  Count: Integer;
begin
  ABuffer := nil;
  ALength := 0;
  Count := Length(AWire);
  ABuffer := PWideChar(CoTaskMemAlloc((Count + 1) * SizeOf(WideChar)));
  if ABuffer = nil then
  begin
    Result := False;
    Exit;
  end;
  if Count > 0 then
    Move(AWire[1], ABuffer^, Count * SizeOf(WideChar));
  ABuffer[Count] := #0;
  ALength := Count;
  Result := True;
end;

procedure NextCallFreeBuffer(var ABuffer: PWideChar);
begin
  if ABuffer <> nil then
  begin
    CoTaskMemFree(ABuffer);
    ABuffer := nil;
  end;
end;

function NextCallWideStringFromBuffer(ABuffer: PWideChar;
  ALength: Integer): WideString;
begin
  if (ABuffer = nil) or (ALength <= 0) then
  begin
    Result := '';
    Exit;
  end;
  SetLength(Result, ALength);
  Move(ABuffer^, Result[1], ALength * SizeOf(WideChar));
end;

end.
