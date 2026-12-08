unit ValidarTotaisTributacaoSimplesServiceUnit;

interface

uses
  SysUtils,
  Math,
  DoubleNullableUnit,
  ValidacaoOutputUnit;

type
  TotaisTributacaoSimplesItem = record
  private
    FPIbsSN: DoubleNullable;
    FVIbsSN: DoubleNullable;
    FPCbsSN: Double;
    FVCbsSN: Double;
  public
    class function Create(const APIbsSN, AVIbsSN: DoubleNullable;
      APCbsSN, AVCbsSN: Double): TotaisTributacaoSimplesItem; static;
    function GrupoEmitido: Boolean;
    property PIbsSN: DoubleNullable read FPIbsSN;
    property VIbsSN: DoubleNullable read FVIbsSN;
    property PCbsSN: Double read FPCbsSN;
    property VCbsSN: Double read FVCbsSN;
  end;

  TotaisTributacaoSimplesItens = array of TotaisTributacaoSimplesItem;

  TotaisTributacaoSimplesInput = record
  private
    FItens: TotaisTributacaoSimplesItens;
    FVIbsSN: DoubleNullable;
    FVCbsSN: DoubleNullable;
  public
    class function Create(const AItens: TotaisTributacaoSimplesItens;
      const AVIbsSN, AVCbsSN: DoubleNullable): TotaisTributacaoSimplesInput; static;
    property Itens: TotaisTributacaoSimplesItens read FItens;
    property VIbsSN: DoubleNullable read FVIbsSN;
    property VCbsSN: DoubleNullable read FVCbsSN;
  end;

  IValidarTotaisTributacaoSimplesService = interface
    ['{6E0B9D4A-2C47-4A1E-9A83-1F5B6C7D8E90}']
    function Executar(const AInput: TotaisTributacaoSimplesInput): ValidacaoOutput;
  end;

  ValidarTotaisTributacaoSimplesService = class(TInterfacedObject,
    IValidarTotaisTributacaoSimplesService)
  private
    function TotalEmitido(const AVIbsSN, AVCbsSN: DoubleNullable): Boolean;
    function SomarIbs(const AItens: TotaisTributacaoSimplesItens): Double;
    function SomarCbs(const AItens: TotaisTributacaoSimplesItens): Double;
  public
    function Executar(const AInput: TotaisTributacaoSimplesInput): ValidacaoOutput;
  end;

implementation

{ TotaisTributacaoSimplesItem }

class function TotaisTributacaoSimplesItem.Create(const APIbsSN,
  AVIbsSN: DoubleNullable; APCbsSN, AVCbsSN: Double): TotaisTributacaoSimplesItem;
begin
  Result.FPIbsSN := APIbsSN;
  Result.FVIbsSN := AVIbsSN;
  Result.FPCbsSN := APCbsSN;
  Result.FVCbsSN := AVCbsSN;
end;

function TotaisTributacaoSimplesItem.GrupoEmitido: Boolean;
begin
  Result := ((not FPIbsSN.IsNull) and (FPIbsSN.Value > 0)) or
    ((not FVIbsSN.IsNull) and (FVIbsSN.Value > 0)) or
    (FPCbsSN > 0) or (FVCbsSN > 0);
end;

{ TotaisTributacaoSimplesInput }

class function TotaisTributacaoSimplesInput.Create(
  const AItens: TotaisTributacaoSimplesItens;
  const AVIbsSN, AVCbsSN: DoubleNullable): TotaisTributacaoSimplesInput;
begin
  Result.FItens := AItens;
  Result.FVIbsSN := AVIbsSN;
  Result.FVCbsSN := AVCbsSN;
end;

{ ValidarTotaisTributacaoSimplesService }

function ValidarTotaisTributacaoSimplesService.TotalEmitido(
  const AVIbsSN, AVCbsSN: DoubleNullable): Boolean;
begin
  Result := ((not AVIbsSN.IsNull) and (AVIbsSN.Value > 0)) or
    ((not AVCbsSN.IsNull) and (AVCbsSN.Value > 0));
end;

function ValidarTotaisTributacaoSimplesService.SomarIbs(
  const AItens: TotaisTributacaoSimplesItens): Double;
var
  I: Integer;
begin
  Result := 0;
  for I := Low(AItens) to High(AItens) do
    if not AItens[I].VIbsSN.IsNull then
      Result := Result + AItens[I].VIbsSN.Value;
end;

function ValidarTotaisTributacaoSimplesService.SomarCbs(
  const AItens: TotaisTributacaoSimplesItens): Double;
var
  I: Integer;
begin
  Result := 0;
  for I := Low(AItens) to High(AItens) do
    Result := Result + AItens[I].VCbsSN;
end;

function ValidarTotaisTributacaoSimplesService.Executar(
  const AInput: TotaisTributacaoSimplesInput): ValidacaoOutput;
var
  I: Integer;
  TemItemEmitido, TemTotalEmitido: Boolean;
  SomaIbs, SomaCbs: Double;
begin
  Result := ValidacaoOutput.Create;

  TemItemEmitido := False;
  for I := Low(AInput.Itens) to High(AInput.Itens) do
    if AInput.Itens[I].GrupoEmitido then
    begin
      TemItemEmitido := True;
      Break;
    end;

  TemTotalEmitido := TotalEmitido(AInput.VIbsSN, AInput.VCbsSN);

  if TemItemEmitido and not TemTotalEmitido then
  begin
    Result.Add('Rejeição 1275: grupo de totais do IBS e da CBS para o ' +
      'Simples Nacional não informado.');
    Exit;
  end;

  if TemTotalEmitido and not TemItemEmitido then
  begin
    Result.Add('Rejeição 1276: grupo de totais do IBS e da CBS para o ' +
      'Simples Nacional informado indevidamente.');
    Exit;
  end;

  if not TemTotalEmitido then
    Exit;

  SomaIbs := SomarIbs(AInput.Itens);
  if AInput.VIbsSN.IsNull or
    (RoundTo(SomaIbs, -2) <> RoundTo(AInput.VIbsSN.Value, -2)) then
    Result.Add('Rejeição 1277: valor total do IBS para o Simples Nacional ' +
      'difere da soma dos itens.');

  SomaCbs := SomarCbs(AInput.Itens);
  if AInput.VCbsSN.IsNull or
    (RoundTo(SomaCbs, -2) <> RoundTo(AInput.VCbsSN.Value, -2)) then
    Result.Add('Rejeição 1284: valor total da CBS para o Simples Nacional ' +
      'difere da soma dos itens.');
end;

end.
