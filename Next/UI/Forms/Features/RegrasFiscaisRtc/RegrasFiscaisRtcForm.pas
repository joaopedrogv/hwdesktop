unit RegrasFiscaisRtcForm;

interface

uses
  Winapi.Windows, System.SysUtils, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, ConsultaBaseForm,
  PresenterConsultaBase, NextDatasetDefinition, FilterCriterion, LocalPreferences,
  RegrasFiscaisRtcView, RegrasFiscaisRtcPresenter, RegrasFiscaisRtcQueryDefinition,
  RegraFiscalIbsCbsEtdUnit, RegraFiscalIsEtdUnit, TipoTributoFiscalEnumUnit, EditorCadastro,
  Vcl.Menus, System.ImageList, Vcl.ImgList, Data.DB, DataGridFrame, Vcl.Buttons, FilterFrame,
  Vcl.ExtCtrls, Vcl.ComCtrls, System.Classes;

type
  TfrmRegrasFiscaisRtc = class(TfrmConsultaBase, IRegrasFiscaisRtcView)
    chkLixeira: TCheckBox;
    procedure btnNovoAcoesClick(Sender: TObject);
    procedure btnAlterarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure dbgDadosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    // A grade trata os proprios atalhos; o formulario encadeia o tratador anterior para preserva-los.
    FGridKeyDownAnterior: TKeyEvent;
    function TituloAlteracao(ATributo: TipoTributoFiscalEnum;
      const ACClassTrib, ADescricao: string): string;
  public
    function SelecionarTributo(out ATributo: TipoTributoFiscalEnum): Boolean;
    function AbrirEdicao(const ARegra: RegraFiscalIbsCbsEtd): Boolean;
    function AbrirEdicaoIs(const ARegra: RegraFiscalIsEtd): Boolean;
    function AbrirInclusao(const AChave, ATitulo: string): Boolean;
    procedure ConfigurarTela(const ADefinition: INextDatasetDefinition<TRegraFiscalRtcSelecionada>;
      const APresenter: TRegrasFiscaisRtcPresenter; const APreferences: ILocalPreferences;
      const ACriarEditor: TCriarEditorCadastroComandos);
  end;

implementation

{$R *.dfm}

uses
  ChaveEditorTributo, SelecaoTributoFiscalForm, RegraFiscalIbsCbsCadastroFrame,
  RegraFiscalIsCadastroFrame;

procedure TfrmRegrasFiscaisRtc.ConfigurarTela(
  const ADefinition: INextDatasetDefinition<TRegraFiscalRtcSelecionada>;
  const APresenter: TRegrasFiscaisRtcPresenter; const APreferences: ILocalPreferences;
  const ACriarEditor: TCriarEditorCadastroComandos);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador de Regras Fiscais da RTC não foi informado.');
  if ADefinition = nil then
    raise Exception.Create('A definição da consulta não foi informada.');

  // As validacoes precisam acontecer antes da posse. a sequencia preserva o resultado esperado
  Attach(ADefinition, 'Regras Fiscais da RTC');
  AssociarCriteriosAdicionais(
    function: TFilterCriteria
    begin
      Result := TRegrasFiscaisRtcQueryDefinition.CriterioAdicional(chkLixeira.Checked);
    end);
  ConfigurarCriacaoEditorAba(ACriarEditor);
  ConfigureFilters(ADefinition.FiltersDef, APreferences, ADefinition.DatasetId);
  AssociarPresenter(APresenter);

  RegistrarAcao(btnNovoAcoes);
  RegistrarAcao(btnAlterar, True);
  RegistrarAcao(btnExcluir, True);
  btnExcluir.Hint := 'Enviar para a lixeira';
  btnNovoAcoes.OnClick := btnNovoAcoesClick;
  btnAlterar.OnClick := btnAlterarClick;
  btnExcluir.OnClick := btnExcluirClick;

  KeyPreview := True;
  OnKeyDown := FormKeyDown;
  FGridKeyDownAnterior := fraGrid.dbgDados.OnKeyDown;
  fraGrid.dbgDados.OnKeyDown := dbgDadosKeyDown;
end;

procedure TfrmRegrasFiscaisRtc.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_INSERT) and btnNovoAcoes.Enabled then
  begin
    Key := 0;
    btnNovoAcoes.Click;
  end;
end;

procedure TfrmRegrasFiscaisRtc.dbgDadosKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Assigned(FGridKeyDownAnterior) then
    FGridKeyDownAnterior(Sender, Key, Shift);

  if (Key = VK_RETURN) and btnAlterar.Enabled then
  begin
    Key := 0;
    btnAlterar.Click;
  end;
end;

function TfrmRegrasFiscaisRtc.SelecionarTributo(out ATributo: TipoTributoFiscalEnum): Boolean;
var
  Dialogo: TfrmSelecaoTributoFiscal;
begin
  Result := False;

  Dialogo := TfrmSelecaoTributoFiscal.Create(nil);
  try
    Dialogo.Configurar([tfIBSCBS, tfIS]);
    if Dialogo.ShowModal <> mrOk then
      Exit;

    ATributo := Dialogo.TributoSelecionado;
    Result := True;
  finally
    Dialogo.Free;
  end;
end;

function TfrmRegrasFiscaisRtc.TituloAlteracao(ATributo: TipoTributoFiscalEnum;
  const ACClassTrib, ADescricao: string): string;
begin
  Result := 'Alterar - ' + TipoTributoFiscalEnumDisplay[ATributo] + ' - ' +
    Trim(ACClassTrib) + ' - ' + Trim(ADescricao);
end;

function TfrmRegrasFiscaisRtc.AbrirEdicao(const ARegra: RegraFiscalIbsCbsEtd): Boolean;
var
  Chave: string;
  FalhaCarga: string;
begin
  Result := False;
  if (ARegra = nil) or (Trim(ARegra.Id) = '') then
    Exit;

  Chave := ChaveRegistroTributo(tfIBSCBS, ARegra.Id);

  FalhaCarga := '';
  Result := AbrirAbaPreparada(Chave, TituloAlteracao(tfIBSCBS, ARegra.CClassTrib, ARegra.Descricao),
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmRegraFiscalIbsCbsCadastroFrame(AEditor).PrepararAlteracao(ARegra);
      if not Result then
        FalhaCarga := TfrmRegraFiscalIbsCbsCadastroFrame(AEditor).FalhaCarga;
    end);

  if Result then
    Exit;

  if FalhaCarga = '' then
  begin
    ShowError('Não foi possível iniciar a alteração da regra fiscal.');
    Exit;
  end;

  ShowWarning('Não foi possível carregar os seletores e as empresas para a alteração: ' + FalhaCarga + '.');
end;

function TfrmRegrasFiscaisRtc.AbrirEdicaoIs(const ARegra: RegraFiscalIsEtd): Boolean;
var
  Chave: string;
  FalhaCarga: string;
begin
  Result := False;
  if (ARegra = nil) or (Trim(ARegra.Id) = '') then
    Exit;

  Chave := ChaveRegistroTributo(tfIS, ARegra.Id);

  FalhaCarga := '';
  Result := AbrirAbaPreparada(Chave, TituloAlteracao(tfIS, ARegra.CClassTrib, ARegra.Descricao),
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmRegraFiscalIsCadastroFrame(AEditor).PrepararAlteracao(ARegra);
      if not Result then
        FalhaCarga := TfrmRegraFiscalIsCadastroFrame(AEditor).FalhaCarga;
    end);

  if Result then
    Exit;

  if FalhaCarga = '' then
  begin
    ShowError('Não foi possível iniciar a alteração da regra fiscal.');
    Exit;
  end;

  ShowWarning('Não foi possível carregar os seletores e as empresas para a alteração: ' + FalhaCarga + '.');
end;

function TfrmRegrasFiscaisRtc.AbrirInclusao(const AChave, ATitulo: string): Boolean;
var
  Tributo: TipoTributoFiscalEnum;
  Id: string;
  FalhaCarga: string;
begin
  // A chave invalida interrompe antes de criar a aba; nenhum editor e aberto.
  LerChaveEditor(AChave, Tributo, Id);

  FalhaCarga := '';
  Result := AbrirAbaPreparada(AChave, ATitulo,
    function(AEditor: TWinControl): Boolean
    begin
      if Tributo = tfIS then
      begin
        Result := TfrmRegraFiscalIsCadastroFrame(AEditor).PrepararInclusao;
        if not Result then
          FalhaCarga := TfrmRegraFiscalIsCadastroFrame(AEditor).FalhaCarga;
      end
      else
      begin
        Result := TfrmRegraFiscalIbsCbsCadastroFrame(AEditor).PrepararInclusao;
        if not Result then
          FalhaCarga := TfrmRegraFiscalIbsCbsCadastroFrame(AEditor).FalhaCarga;
      end;
    end);

  if Result then
    Exit;

  if FalhaCarga = '' then
  begin
    ShowError('Não foi possível iniciar a inclusão da regra fiscal.');
    Exit;
  end;

  ShowWarning('Não foi possível carregar os seletores e as empresas para a inclusão: ' + FalhaCarga + '.');
end;

procedure TfrmRegrasFiscaisRtc.btnNovoAcoesClick(Sender: TObject);
begin
  TRegrasFiscaisRtcPresenter(PresenterConsulta).SolicitarInclusao;
end;

procedure TfrmRegrasFiscaisRtc.btnAlterarClick(Sender: TObject);
begin
  TRegrasFiscaisRtcPresenter(PresenterConsulta).SolicitarEdicao;
end;

procedure TfrmRegrasFiscaisRtc.btnExcluirClick(Sender: TObject);
begin
  if not TRegrasFiscaisRtcPresenter(PresenterConsulta).EnviarParaLixeira then
    Exit;

  try
    RefreshResult();
  except
    btnPesquisar.Click;
  end;
end;

end.
