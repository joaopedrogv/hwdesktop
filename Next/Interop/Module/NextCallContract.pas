unit NextCallContract;

interface

uses
  System.SysUtils, HwNextCallFormat;

type
  ENextCallFailure = class(Exception);

  // O callback vale apenas durante a Execute corrente: a operacao nao pode guarda-lo nem reter o contexto do Legado.
  INextCallCallback = interface
    ['{EDC42DC6-D89C-4BB8-A03E-12BDD2379FCE}']
    function Invoke(const AParams: INextCallParams): INextCallResponse;
  end;

  INextCall = interface
    ['{2B683DA9-3BEC-4994-83B6-DA0D9E77FE35}']
    function GetOperationId: string;
    function AcceptsVersion(const AVersion: Integer): Boolean;
    procedure Execute(const AVersion: Integer; const AParams: INextCallParams;
      const AReply: INextCallResponse; const ACallback: INextCallCallback);
  end;

  TNextCallBase = class(TInterfacedObject, INextCall)
  protected
    function OperationId: string; virtual; abstract;
    function AcceptsVersion(const AVersion: Integer): Boolean; virtual; abstract;
    procedure Run(const AParams: INextCallParams; const AReply: INextCallResponse;
      const ACallback: INextCallCallback); virtual; abstract;
  public
    function GetOperationId: string;
    procedure Execute(const AVersion: Integer; const AParams: INextCallParams;
      const AReply: INextCallResponse; const ACallback: INextCallCallback);
  end;

implementation

function TNextCallBase.GetOperationId: string;
begin
  Result := OperationId;
end;

procedure TNextCallBase.Execute(const AVersion: Integer;
  const AParams: INextCallParams; const AReply: INextCallResponse;
  const ACallback: INextCallCallback);
begin
  if not AcceptsVersion(AVersion) then
    raise ENextCallFailure.CreateFmt('Versao %d nao suportada pela operacao %s.',
      [AVersion, OperationId]);
  Run(AParams, AReply, ACallback);
end;

end.
