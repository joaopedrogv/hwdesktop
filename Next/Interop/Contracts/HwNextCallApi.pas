// Delphi 2006
unit HwNextCallApi;

interface

uses
  {$IFDEF VER180}
  Windows
  {$ELSE}
  Winapi.Windows
  {$ENDIF};

const
  HW_NEXT_CALL_ID_MAX_CHARS      = 63;
  HW_NEXT_CALL_MAX_VALUE_CHARS   = 1048576;
  HW_NEXT_CALL_MAX_PAYLOAD_CHARS = 8388608;

type
  THwNextCallCallback = function(AContext: Pointer;
    AParams: PWideChar; AParamsLength: Integer;
    out AResponse: PWideChar; out AResponseLength: Integer): LongBool; stdcall;

  // AParams pertence ao chamador e vale somente durante a chamada; o comprimento em
  // unidades UTF-16 e a autoridade. AResponse e alocado pela DLL com CoTaskMemAlloc e
  // liberado pelo chamador com CoTaskMemFree.
  THwNextExecuteCall = function(AOperationId: PWideChar; AVersion: Integer;
    AParams: PWideChar; AParamsLength: Integer;
    ACallback: THwNextCallCallback; ACallbackContext: Pointer;
    out AResponse: PWideChar; out AResponseLength: Integer): LongBool; stdcall;

implementation

end.
