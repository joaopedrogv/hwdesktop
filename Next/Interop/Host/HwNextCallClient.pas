// Delphi 2006
unit HwNextCallClient;

interface

uses
  SysUtils, HwNextCallFormat;

type
  ENextCallClientError = class(Exception);

  TNextCallCallbackMethod = function(const AParams: INextCallParams):
    INextCallResponse of object;

  INextCallRequest = interface
    ['{5E6A7B86-E3DA-4434-9D3A-4088378F443A}']
    function ParamAsString(const AKey: WideString;
      const AValue: WideString): INextCallRequest;
    function ParamAsInteger(const AKey: WideString;
      const AValue: Int64): INextCallRequest;
    function ParamAsFloat(const AKey: WideString;
      const AValue: Double): INextCallRequest;
    function ParamAsDateTime(const AKey: WideString;
      const AValue: TDateTime): INextCallRequest;
    function WithCallback(
      const ACallback: TNextCallCallbackMethod): INextCallRequest;
    function Execute: INextCallResponse;
  end;

function ExecuteNextCall(const AOperationId: string;
  const AVersion: Integer): INextCallRequest;

implementation

uses
  HwNextCallApi, HwNextHostUnit;

type
  TNextCallCallbackContext = record
    Method: TMethod;
  end;
  PNextCallCallbackContext = ^TNextCallCallbackContext;

  TNextCallRequest = class(TInterfacedObject, INextCallRequest)
  private
    FOperationId: string;
    FVersion: Integer;
    FParams: INextCallParams;
    FCallback: TNextCallCallbackMethod;
    FCallbackSet: Boolean;
  public
    constructor Create(const AOperationId: string; const AVersion: Integer);
    function ParamAsString(const AKey: WideString;
      const AValue: WideString): INextCallRequest;
    function ParamAsInteger(const AKey: WideString;
      const AValue: Int64): INextCallRequest;
    function ParamAsFloat(const AKey: WideString;
      const AValue: Double): INextCallRequest;
    function ParamAsDateTime(const AKey: WideString;
      const AValue: TDateTime): INextCallRequest;
    function WithCallback(
      const ACallback: TNextCallCallbackMethod): INextCallRequest;
    function Execute: INextCallResponse;
  end;

function NextCallCallbackThunk(AContext: Pointer;
  AParams: PWideChar; AParamsLength: Integer;
  out AResponse: PWideChar; out AResponseLength: Integer): LongBool; stdcall;
var
  Context: PNextCallCallbackContext;
  CallbackMethod: TNextCallCallbackMethod;
  Params: INextCallParams;
  Response: INextCallResponse;
  Wire: WideString;
  MessageText: WideString;
begin
  AResponse := nil;
  AResponseLength := 0;
  Result := False;
  CallbackMethod := nil;
  Params := nil;
  Response := nil;
  Wire := '';
  MessageText := 'O callback do Legado nao produziu resposta.';
  try
    try
      Context := PNextCallCallbackContext(AContext);
      if (Context = nil) or (Context^.Method.Code = nil) then
        raise ENextCallClientError.Create(
          'O contexto do callback da Call nao foi informado.');
      NextCallValidateBuffer(AParams, AParamsLength, 'parametros do callback');
      if AParamsLength > 0 then
        Params := NextCallDecodeParams(
          NextCallWideStringFromBuffer(AParams, AParamsLength))
      else
        Params := NewNextCallParams;
      CallbackMethod := TNextCallCallbackMethod(Context^.Method);
      Response := CallbackMethod(Params);
      if Response = nil then
        raise ENextCallClientError.Create(
          'O callback do Legado nao devolveu resposta.');
      Wire := NextCallEncodeResponse(Response);
    except
      on E: Exception do
      begin
        MessageText := E.Message;
        Wire := '';
      end;
    end;
    if Wire = '' then
      Wire := NextCallEncodeFailure(MessageText);
  except
    Wire := '';
  end;
  Response := nil;
  Params := nil;
  CallbackMethod := nil;
  if Wire = '' then
    Exit;
  Result := NextCallAllocBuffer(Wire, AResponse, AResponseLength);
end;

constructor TNextCallRequest.Create(const AOperationId: string;
  const AVersion: Integer);
begin
  inherited Create;
  FOperationId := AOperationId;
  FVersion := AVersion;
  FParams := NewNextCallParams;
end;

function TNextCallRequest.ParamAsString(const AKey: WideString;
  const AValue: WideString): INextCallRequest;
begin
  FParams.AddAsText(AKey, AValue);
  Result := Self;
end;

function TNextCallRequest.ParamAsInteger(const AKey: WideString;
  const AValue: Int64): INextCallRequest;
begin
  FParams.AddAsInteger(AKey, AValue);
  Result := Self;
end;

function TNextCallRequest.ParamAsFloat(const AKey: WideString;
  const AValue: Double): INextCallRequest;
begin
  FParams.AddAsFloat(AKey, AValue);
  Result := Self;
end;

function TNextCallRequest.ParamAsDateTime(const AKey: WideString;
  const AValue: TDateTime): INextCallRequest;
begin
  FParams.AddAsDateTime(AKey, AValue);
  Result := Self;
end;

function TNextCallRequest.WithCallback(
  const ACallback: TNextCallCallbackMethod): INextCallRequest;
begin
  if FCallbackSet then
    raise ENextCallClientError.Create('O callback da Call ja foi definido.');
  if not Assigned(ACallback) then
    raise ENextCallClientError.Create('O callback da Call nao foi informado.');
  FCallback := ACallback;
  FCallbackSet := True;
  Result := Self;
end;

function TNextCallRequest.Execute: INextCallResponse;
var
  Wire: WideString;
  ReplyWire: WideString;
  HostError: string;
  Context: TNextCallCallbackContext;
  Callback: THwNextCallCallback;
  CallbackContext: Pointer;
  Executed: Boolean;
begin
  Wire := NextCallEncodeParams(FParams);
  Callback := nil;
  CallbackContext := nil;
  if FCallbackSet then
  begin
    Context.Method := TMethod(FCallback);
    Callback := NextCallCallbackThunk;
    CallbackContext := @Context;
  end;
  ReplyWire := '';
  HostError := '';
  Executed := ExecuteNextCallRaw(FOperationId, FVersion, Wire, Callback,
    CallbackContext, ReplyWire, HostError);
  if not Executed then
  begin
    Result := NewNextCallResponse(False);
    if HostError <> '' then
      Result.Fail(WideString(HostError))
    else
      Result.Fail('Falha de transporte na Call para hw.next.dll.');
    Exit;
  end;
  try
    Result := NextCallDecodeResponse(ReplyWire);
  except
    on E: Exception do
    begin
      Result := NewNextCallResponse(False);
      Result.Fail('Resposta invalida da DLL hw.next.dll: ' + WideString(E.Message));
    end;
  end;
end;

function ExecuteNextCall(const AOperationId: string;
  const AVersion: Integer): INextCallRequest;
begin
  Result := TNextCallRequest.Create(AOperationId, AVersion);
end;

end.
