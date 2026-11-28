unit RegrasFiscaisRtcForm;

interface

uses
  Winapi.Windows, System.SysUtils, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, ConsultaBaseForm,
  PresenterConsultaBase, NextDatasetDefinition, FilterCriterion, LocalPreferences,
  RegrasFiscaisRtcView, RegrasFiscaisRtcPresenter, RegrasFiscaisRtcQueryDefinition,
  RegraFiscalIbsCbsEtdUnit, EditorCadastro, Vcl.Menus, System.ImageList, Vcl.ImgList,
  Data.DB, DataGridFrame, Vcl.Buttons, FilterFrame, Vcl.ExtCtrls, Vcl.ComCtrls,
  System.Classes;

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
    function TituloAlteracao(const ARegra: RegraFiscalIbsCbsEtd): string;
  public
    function AbrirEdicao(const ARegra: RegraFiscalIbsCbsEtd): Boolean;
    function AbrirInclusao: Boolean;
    procedure ConfigurarTela(const ADefinition: INextDatasetDefinition<TRegraFiscalRtcSelecionada>;
      const APresenter: TRegrasFiscaisRtcPresenter; const APreferences: ILocalPreferences;
      const ACriarEditor: TCriarEditorCadastroComandos);
  end;

implementation

{$R *.dfm}

uses
  RegraFiscalIbsCbsCadastroFrame;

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

function TfrmRegrasFiscaisRtc.TituloAlteracao(const ARegra: RegraFiscalIbsCbsEtd): string;
begin
  Result := 'Alterar - ' + Trim(ARegra.CClassTrib) + ' - ' + Trim(ARegra.Descricao);
end;

function TfrmRegrasFiscaisRtc.AbrirEdicao(const ARegra: RegraFiscalIbsCbsEtd): Boolean;
var
  Id: string;
  FalhaCarga: string;
begin
  Result := False;
  Id := Trim(ARegra.Id);
  if Id = '' then
    Exit;

  FalhaCarga := '';
  Result := AbrirAbaPreparada(Id, TituloAlteracao(ARegra),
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

function TfrmRegrasFiscaisRtc.AbrirInclusao: Boolean;
var
  FalhaCarga: string;
begin
  FalhaCarga := '';
  Result := AbrirAbaPreparada(ChaveAbaInclusao, 'Inclusão',
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmRegraFiscalIbsCbsCadastroFrame(AEditor).PrepararInclusao;
      if not Result then
        FalhaCarga := TfrmRegraFiscalIbsCbsCadastroFrame(AEditor).FalhaCarga;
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
