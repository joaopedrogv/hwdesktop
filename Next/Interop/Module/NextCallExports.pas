unit NextCallExports;

interface

implementation

uses
  Winapi.Windows, System.SysUtils, HwNextCallApi, HwNextCallFormat,
  NextCallContract, NextSetup;

type
  TNextCallCallbackChannel = class(TInterfacedObject, INextCallCallback)
  private
    FCallback: THwNextCallCallback;
    FContext: Pointer;
  public
    constructor Create(ACallback: THwNextCallCallback; AContext: Pointer);
    function Invoke(const AParams: INextCallParams): INextCallResponse;
  end;

constructor TNextCallCallbackChannel.Create(ACallback: THwNextCallCallback;
  AContext: Pointer);
begin
  inherited Create;
  FCallback := ACallback;
  FContext := AContext;
end;

function TNextCallCallbackChannel.Invoke(
  const AParams: INextCallParams): INextCallResponse;
var
  ParamsWire, ReplyWire: WideString;
  ResponseBuffer: PWideChar;
  ResponseLength: Integer;
begin
  ParamsWire := NextCallEncodeParams(AParams);
  ResponseBuffer := nil;
  ResponseLength := 0;
  ReplyWire := '';
  try
    if not FCallback(FContext, PWideChar(ParamsWire), Length(ParamsWire),
      ResponseBuffer, ResponseLength) then
      raise ENextCallFailure.Create('O Legado nao respondeu ao callback da Call.');
    NextCallValidateBuffer(ResponseBuffer, ResponseLength,
      'resposta do callback');
    if ResponseLength = 0 then
      raise ENextCallFailure.Create(
        'O Legado devolveu resposta vazia ao callback da Call.');
    ReplyWire := NextCallWideStringFromBuffer(ResponseBuffer, ResponseLength);
  finally
    // Posse transferida: o buffer e liberado mesmo quando a validacao rejeita.
    NextCallFreeBuffer(ResponseBuffer);
  end;
  Result := NextCallDecodeResponse(ReplyWire);
end;

function IsOperationIdChar(const AChar: WideChar): Boolean;
begin
  Result := ((AChar >= 'a') and (AChar <= 'z')) or
    ((AChar >= '0') and (AChar <= '9')) or
    (AChar = '.') or (AChar = '_') or (AChar = '-');
end;

function OperationIdFromBuffer(AOperationId: PWideChar): string;
var
  OperationId: WideString;
  Count: Integer;
begin
  if AOperationId = nil then
    raise ENextCallFailure.Create(
      'O identificador da operacao Next nao foi informado.');
  OperationId := '';
  Count := 0;
  while AOperationId[Count] <> #0 do
  begin
    if Count = HW_NEXT_CALL_ID_MAX_CHARS then
      raise ENextCallFailure.CreateFmt(
        'O identificador da operacao Next deve ter no maximo %d caracteres.',
        [HW_NEXT_CALL_ID_MAX_CHARS]);
    if not IsOperationIdChar(AOperationId[Count]) then
      raise ENextCallFailure.Create(
        'O identificador da operacao Next deve conter apenas letras minusculas, ' +
        'digitos, ponto, hifen e sublinhado.');
    OperationId := OperationId + AOperationId[Count];
    Inc(Count);
  end;
  if OperationId = '' then
    raise ENextCallFailure.Create(
      'O identificador da operacao Next nao pode ser vazio.');
  Result := string(OperationId);
end;

function ExecuteCallWire(AOperationId: PWideChar; AVersion: Integer;
  AParams: PWideChar; AParamsLength: Integer;
  ACallback: THwNextCallCallback; ACallbackContext: Pointer): WideString;
var
  OperationId: string;
  Params: INextCallParams;
  Reply: INextCallResponse;
  Callback: INextCallCallback;
  Operation: INextCall;
begin
  if GetCurrentThreadId <> MainThreadID then
    raise ENextCallFailure.Create(
      'A Call do Legado deve ser executada na thread visual do processo.');

  OperationId := OperationIdFromBuffer(AOperationId);
  NextCallValidateBuffer(AParams, AParamsLength, 'parametros da Call');
  if AParamsLength > 0 then
    Params := NextCallDecodeParams(
      NextCallWideStringFromBuffer(AParams, AParamsLength))
  else
    Params := NewNextCallParams;

  Reply := NewNextCallResponse(False);
  Callback := nil;
  if Assigned(ACallback) then
    Callback := TNextCallCallbackChannel.Create(ACallback, ACallbackContext);
  Operation := NextSetupInstance.ResolveCall(OperationId);
  Operation.Execute(AVersion, Params, Reply, Callback);
  Result := NextCallEncodeResponse(Reply);
end;

function HwNextExecuteCall(AOperationId: PWideChar; AVersion: Integer;
  AParams: PWideChar; AParamsLength: Integer;
  ACallback: THwNextCallCallback; ACallbackContext: Pointer;
  out AResponse: PWideChar; out AResponseLength: Integer): LongBool; stdcall;
var
  Wire: WideString;
  FailureMessage: WideString;
begin
  AResponse := nil;
  AResponseLength := 0;
  Result := False;
  Wire := '';
  FailureMessage := 'A DLL hw.next.dll nao conseguiu produzir a resposta da Call.';
  try
    Wire := ExecuteCallWire(AOperationId, AVersion, AParams, AParamsLength,
      ACallback, ACallbackContext);
  except
    on E: Exception do
    begin
      FailureMessage := E.Message;
      Wire := '';
    end;
  end;
  if Wire = '' then
  begin
    try
      Wire := NextCallEncodeFailure(FailureMessage);
    except
      on E: Exception do
        Wire := '';
    end;
  end;
  if Wire = '' then
    Exit;
  Result := NextCallAllocBuffer(Wire, AResponse, AResponseLength);
end;

exports
  HwNextExecuteCall name 'HwNextExecuteCall';

end.
