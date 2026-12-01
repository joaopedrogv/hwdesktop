unit SelecaoTributoFiscalForm;

interface

uses
  System.Classes, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, TipoTributoFiscalEnumUnit;

type
  // Apenas apresenta as opções recebidas; a escolha pertence ao modal e a permissão ao apresentador.
  TfrmSelecaoTributoFiscal = class(TForm)
    lbTipos: TListBox;
    btnOk: TButton;
    btnCancelar: TButton;
  private
    // O índice do item é convertido pela lista configurada, na ordem do enum.
    FTributos: TArray<TipoTributoFiscalEnum>;
  public
    procedure Configurar(const AOpcoes: TipoTributoFiscalEnumSet);
    function TributoSelecionado: TipoTributoFiscalEnum;
  end;

implementation

{$R *.dfm}

uses
  System.SysUtils;

procedure TfrmSelecaoTributoFiscal.Configurar(const AOpcoes: TipoTributoFiscalEnumSet);
var
  Tributo: TipoTributoFiscalEnum;
  Total: Integer;
begin
  SetLength(FTributos, 0);

  lbTipos.Items.Clear;
  Total := 0;
  for Tributo := Low(TipoTributoFiscalEnum) to High(TipoTributoFiscalEnum) do
    if Tributo in AOpcoes then
    begin
      SetLength(FTributos, Total + 1);
      FTributos[Total] := Tributo;
      lbTipos.Items.Add(TipoTributoFiscalEnumDisplay[Tributo]);
      Inc(Total);
    end;

  if lbTipos.Items.Count > 0 then
    lbTipos.ItemIndex := 0;
end;

function TfrmSelecaoTributoFiscal.TributoSelecionado: TipoTributoFiscalEnum;
begin
  if (lbTipos.ItemIndex < 0) or (lbTipos.ItemIndex > High(FTributos)) then
    raise Exception.Create('O tributo não foi selecionado.');

  Result := FTributos[lbTipos.ItemIndex];
end;

end.
