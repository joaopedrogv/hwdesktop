unit RegraFiscalSelecaoFrame;

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.Buttons,
  Vcl.Graphics, RegraFiscalSelecaoOption, DateTimeServiceUnit, Vcl.ExtCtrls, NextDialogs;

type
  TfrmRegraFiscalSelecaoFrame = class(TFrame)
    cbSelecao: TComboBox;
    lblVigencia: TLabel;
    btDetalhes: TSpeedButton;
    pnVigencia: TPanel;
    pnRegras: TPanel;
    procedure cbSelecaoChange(Sender: TObject);
    procedure btDetalhesClick(Sender: TObject);
  private
    // Opções na mesma ordem dos itens exibidos; a vigência acompanha a seleção.
    FOpcoes: TRegraFiscalSelecaoOptions;
    // Referência gerenciada pela composição: o seletor nunca a libera.
    FCarregar: TCarregarRegraFiscalSelecao;
    // Liga a opção vazia, que representa o vínculo nulo; o padrão preserva o uso em Operações Fiscais.
    FPermiteVazio: Boolean;
    FSilencioso: Boolean;
    FOnSelecaoAlterada: TNotifyEvent;
    FConsultarDetalhes: TConsultarDetalhesRegraFiscal;
    procedure AtualizarVigencia;
    procedure NotificarSelecao;
    function IndiceDoId(const AId: string): Integer;
    function TextoVigencia(const AOpcao: TRegraFiscalSelecaoOption): string;
  public
    procedure ConfigurarCarregamento(const ACarregar: TCarregarRegraFiscalSelecao);
    // Quando ligada, a opção vazia ocupa o primeiro item e Carregar('') a seleciona.
    procedure ConfigurarOpcaoVazia(APermiteVazio: Boolean);
    // Liga o botão de detalhes; sem consulta o botão permanece oculto e a combo ocupa toda a largura.
    procedure ConfigurarDetalhes(const AConsultar: TConsultarDetalhesRegraFiscal);
    // Um identificador fora da carga devolve False e descarta lista e seleção, sem item provisório, para o chamador
    // interromper a preparação em vez de perder o vínculo.
    function Carregar(const AIdAtual: string): Boolean;
    // Identificador do item corrente; '' sem seleção.
    function IdSelecionado: string;
    function TextoSelecionado: string;
    procedure Limpar;
    // Habilita ou desabilita a seleção e ajusta a fonte ao estado.
    procedure Habilitar(const AHabilitado: Boolean);
    // Controle que recebe o foco e o vínculo do painel de validação.
    function ControleEdicao: TWinControl;
    // Notifica apenas a mudança feita pelo usuário; a carga e a limpeza não notificam.
    property OnSelecaoAlterada: TNotifyEvent read FOnSelecaoAlterada write FOnSelecaoAlterada;
  end;

implementation

{$R *.dfm}

procedure TfrmRegraFiscalSelecaoFrame.ConfigurarCarregamento(const ACarregar: TCarregarRegraFiscalSelecao);
begin
  FCarregar := ACarregar;
end;

procedure TfrmRegraFiscalSelecaoFrame.ConfigurarOpcaoVazia(APermiteVazio: Boolean);
begin
  FPermiteVazio := APermiteVazio;
end;

procedure TfrmRegraFiscalSelecaoFrame.ConfigurarDetalhes(const AConsultar: TConsultarDetalhesRegraFiscal);
var
  Largura: Integer;
begin
  FConsultarDetalhes := AConsultar;
  btDetalhes.Visible := Assigned(FConsultarDetalhes);

  Largura := Width;
  if btDetalhes.Visible then
  begin
    btDetalhes.Left := Largura - btDetalhes.Width;
    Dec(Largura, btDetalhes.Width);
  end
  else
    btDetalhes.Left := Largura;

  cbSelecao.Width := Largura;
  lblVigencia.Width := Largura;
end;

function TfrmRegraFiscalSelecaoFrame.Carregar(const AIdAtual: string): Boolean;
var
  Opcoes: TRegraFiscalSelecaoOptions;
  I: Integer;
  Indice: Integer;
begin
  Result := False;

  // A falha não deixa opções parciais nem a seleção da preparação anterior.
  Limpar;
  if not Assigned(FCarregar) then
    Exit;
  if not FCarregar(AIdAtual, Opcoes) then
    Exit;

  FSilencioso := True;
  try
    if FPermiteVazio then
    begin
      SetLength(FOpcoes, Length(Opcoes) + 1);
      FOpcoes[0] := Default(TRegraFiscalSelecaoOption);
      for I := 0 to High(Opcoes) do
        FOpcoes[I + 1] := Opcoes[I];
    end
    else
      FOpcoes := Copy(Opcoes, 0, Length(Opcoes));

    cbSelecao.Items.BeginUpdate;
    try
      for I := 0 to High(FOpcoes) do
        cbSelecao.Items.Add(FOpcoes[I].Texto);
    finally
      cbSelecao.Items.EndUpdate;
    end;

    if AIdAtual = '' then
    begin
      // A opção vazia é uma seleção válida; sem ela, o campo fica sem item até o usuário escolher.
      if FPermiteVazio then
        cbSelecao.ItemIndex := 0;
      AtualizarVigencia;
      Result := True;
      Exit;
    end;

    Indice := IndiceDoId(AIdAtual);
    if Indice < 0 then
    begin
      // O vínculo continua existindo para o chamador: sem item provisório, a preparação falha.
      Limpar;
      Exit;
    end;

    cbSelecao.ItemIndex := Indice;
    AtualizarVigencia;
    Result := True;
  finally
    FSilencioso := False;
  end;
end;

function TfrmRegraFiscalSelecaoFrame.ControleEdicao: TWinControl;
begin
  Result := cbSelecao;
end;

function TfrmRegraFiscalSelecaoFrame.IdSelecionado: string;
begin
  Result := '';
  if (cbSelecao.ItemIndex >= 0) and (cbSelecao.ItemIndex <= High(FOpcoes)) then
    Result := FOpcoes[cbSelecao.ItemIndex].Id;
end;

function TfrmRegraFiscalSelecaoFrame.IndiceDoId(const AId: string): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(FOpcoes) do
    if FOpcoes[I].Id = AId then
      Exit(I);
end;

procedure TfrmRegraFiscalSelecaoFrame.Habilitar(const AHabilitado: Boolean);
begin
  cbSelecao.Enabled := AHabilitado;
  if AHabilitado then
    cbSelecao.ParentFont := True
  else
  begin
    cbSelecao.ParentFont := False;
    cbSelecao.Font.Color := clGray;
  end;
end;

procedure TfrmRegraFiscalSelecaoFrame.Limpar;
var
  Anterior: Boolean;
begin
  // A limpeza não dispara OnSelecaoAlterada, mesmo interrompendo uma seleção.
  Anterior := FSilencioso;
  FSilencioso := True;
  try
    cbSelecao.Items.Clear;
    cbSelecao.ItemIndex := -1;
    SetLength(FOpcoes, 0);
    AtualizarVigencia;
  finally
    FSilencioso := Anterior;
  end;
end;

procedure TfrmRegraFiscalSelecaoFrame.AtualizarVigencia;
begin
  if (cbSelecao.ItemIndex >= 0) and (cbSelecao.ItemIndex <= High(FOpcoes)) then
  begin
    if FOpcoes[cbSelecao.ItemIndex].Id = '' then
    begin
      lblVigencia.Caption := '';
      lblVigencia.Visible := False;
    end
    else
    begin
      lblVigencia.Caption := TextoVigencia(FOpcoes[cbSelecao.ItemIndex]);
      lblVigencia.Visible := True;
    end;
  end
  else
  begin
    lblVigencia.Caption := '';
    lblVigencia.Visible := False;
  end;
end;

procedure TfrmRegraFiscalSelecaoFrame.NotificarSelecao;
begin
  if FSilencioso then
    Exit;

  if Assigned(FOnSelecaoAlterada) then
    FOnSelecaoAlterada(Self);
end;

function TfrmRegraFiscalSelecaoFrame.TextoSelecionado: string;
begin
  Result := cbSelecao.Text;
end;

function TfrmRegraFiscalSelecaoFrame.TextoVigencia(const AOpcao: TRegraFiscalSelecaoOption): string;
begin
  if AOpcao.TemFimVigencia then
    Result := Format('Vigência: De %s até %s',
      [DateService.ParseLocal(AOpcao.InicioVigencia), DateService.ParseLocal(AOpcao.FimVigencia)])
  else
    Result := Format('Início Vigência: %s', [DateService.ParseLocal(AOpcao.InicioVigencia)]);
end;

procedure TfrmRegraFiscalSelecaoFrame.btDetalhesClick(Sender: TObject);
var
  Texto: string;
begin
  if not Assigned(FConsultarDetalhes) then
    Exit;

  if IdSelecionado = '' then
  begin
    TNextDialogs.ShowInformation('Selecione uma regra fiscal para visualizar os detalhes.');
    Exit;
  end;

  try
    Texto := FConsultarDetalhes(IdSelecionado);
    if Texto = '' then
      TNextDialogs.ShowInformation('A regra fiscal não foi encontrada.')
    else
      TNextDialogs.ShowInformation('Detalhes da Regra Fiscal' + sLineBreak + sLineBreak + Texto);
  except
    TNextDialogs.ShowError('Não foi possível obter os detalhes da regra fiscal.');
  end;
end;

procedure TfrmRegraFiscalSelecaoFrame.cbSelecaoChange(Sender: TObject);
begin
  if FSilencioso then
    Exit;

  AtualizarVigencia;
  NotificarSelecao;
end;

end.
