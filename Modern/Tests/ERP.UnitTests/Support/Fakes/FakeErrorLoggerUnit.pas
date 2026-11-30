unit FakeErrorLoggerUnit;

interface

uses
  Classes,
  IErrorLoggerUnit;

type
  TFakeErrorLogger = class(IErrorLogger)
  private
    FMensagens: TStringList;
  public
    constructor Create;
    destructor Destroy; override;

    procedure LogError(const Value: string); overload; override;
    procedure LogError(const Value: string; const Args: array of const); overload; override;

    function Contem(const ATexto: string): Boolean;
    property Mensagens: TStringList read FMensagens;
  end;

implementation

uses
  SysUtils;

constructor TFakeErrorLogger.Create;
begin
  inherited Create;
  FMensagens := TStringList.Create;
end;

destructor TFakeErrorLogger.Destroy;
begin
  FMensagens.Free;
  inherited;
end;

procedure TFakeErrorLogger.LogError(const Value: string);
begin
  FMensagens.Add(Value);
end;

procedure TFakeErrorLogger.LogError(const Value: string; const Args: array of const);
begin
  FMensagens.Add(Format(Value, Args));
end;

function TFakeErrorLogger.Contem(const ATexto: string): Boolean;
var
  I: Integer;
begin
  Result := False;

  for I := 0 to FMensagens.Count - 1 do
    if Pos(ATexto, FMensagens[I]) > 0 then
      Exit(True);
end;

end.
