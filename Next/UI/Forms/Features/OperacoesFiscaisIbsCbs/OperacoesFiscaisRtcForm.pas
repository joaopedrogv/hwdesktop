unit OperacoesFiscaisRtcForm;

interface

uses
  System.SysUtils, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, ConsultaBaseForm,
  PresenterConsultaBase, NextDatasetDefinition, FilterCriterion, LocalPreferences,
  OperacoesFiscaisRtcView, OperacoesFiscaisRtcPresenter,
  OperacoesFiscaisRtcQueryDefinition, OperacaoFiscalIbsCbsEtdUnit, OperacaoFiscalIsEtdUnit,
  TipoTributoFiscalEnumUnit, EditorCadastro, Vcl.Menus, System.ImageList, Vcl.ImgList, Data.DB,
  DataGridFrame, Vcl.Buttons, FilterFrame, Vcl.ExtCtrls, Vcl.ComCtrls, System.Classes;

type
  TfrmOperacoesFiscaisRtc = class(TfrmConsultaBase, IOperacoesFiscaisRtcView)
    chkLixeira: TCheckBox;
    procedure btnNovoAcoesClick(Sender: TObject);
    procedure btnAlterarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
  private
    function TituloAlteracao(ATributo: TipoTributoFiscalEnum; const ADescricao: string): string;
  protected
  public
    function SelecionarTributo(out ATributo: TipoTributoFiscalEnum): Boolean;
    function AbrirEdicao(const AOperacao: OperacaoFiscalIbsCbsEtd): Boolean;
    function AbrirEdicaoIs(const AOperacao: OperacaoFiscalIsEtd): Boolean;
    function AbrirInclusao(const AChave, ATitulo: string): Boolean;
    procedure ConfigurarTela(const ADefinition: INextDatasetDefinition<TOperacaoFiscalSelecionada>;
      const APresenter: TOperacoesFiscaisRtcPresenter; const APreferences: ILocalPreferences;
      const ACriarEditor: TCriarEditorCadastroComandos);
  end;

implementation

{$R *.dfm}

uses
  ChaveEditorTributo, SelecaoTributoFiscalForm, OperacaoFiscalIbsCbsCadastroFrame,
  OperacaoFiscalIsCadastroFrame;

// Acrescenta apenas a descricao existente, sem separador solto no inicio ou no fim.
function DescricaoOperacao(const AOperacaoInterna, ARegraFiscal, AGrupoFiscal: string): string;

  procedure Adicionar(const ATexto: string);
  begin
    if Trim(ATexto) = '' then
      Exit;
    if Result <> '' then
      Result := Result + ' / ';
    Result := Result + Trim(ATexto);
  end;

begin
  Result := '';
  Adicionar(AOperacaoInterna);
  Adicionar(ARegraFiscal);
  Adicionar(AGrupoFiscal);
end;

procedure TfrmOperacoesFiscaisRtc.ConfigurarTela(const ADefinition: INextDatasetDefinition<TOperacaoFiscalSelecionada>;
  const APresenter: TOperacoesFiscaisRtcPresenter; const APreferences: ILocalPreferences;
  const ACriarEditor: TCriarEditorCadastroComandos);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador de Operações Fiscais da RTC não foi informado.');
  if ADefinition = nil then
    raise Exception.Create('A definição da consulta não foi informada.');

  // As validacoes precisam acontecer antes da posse. a sequencia preserva o resultado esperado
  Attach(ADefinition, 'Operações Fiscais da RTC');
  AssociarCriteriosAdicionais(
    function: TFilterCriteria
    begin
      Result := TOperacoesFiscaisRtcQueryDefinition.CriterioAdicional(chkLixeira.Checked);
    end);
  ConfigurarCriacaoEditorAba(ACriarEditor);
  ConfigureFilters(ADefinition.FiltersDef, APreferences, ADefinition.DatasetId);
  AssociarPresenter(APresenter);

  RegistrarAcao(btnNovoAcoes);
  RegistrarAcao(btnAlterar, True);
  RegistrarAcao(btnExcluir, True);
  btnExcluir.Hint  := 'Enviar para a lixeira';
  btnNovoAcoes.OnClick := btnNovoAcoesClick;
  btnAlterar.OnClick := btnAlterarClick;
  btnExcluir.OnClick := btnExcluirClick;
end;

function TfrmOperacoesFiscaisRtc.SelecionarTributo(out ATributo: TipoTributoFiscalEnum): Boolean;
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

function TfrmOperacoesFiscaisRtc.TituloAlteracao(ATributo: TipoTributoFiscalEnum;
  const ADescricao: string): string;
begin
  Result := 'Alterar - ' + TipoTributoFiscalEnumDisplay[ATributo] + ' - ' + ADescricao;
end;

function TfrmOperacoesFiscaisRtc.AbrirEdicao(const AOperacao: OperacaoFiscalIbsCbsEtd): Boolean;
var
  Id: string;
  Descricao: string;
  FalhaCarga: string;
begin
  Result := False;
  Id := Trim(AOperacao.Id);
  if Id = '' then
    Exit;

  Descricao := DescricaoOperacao(AOperacao.OperacaoInternaDescricao, AOperacao.RegraFiscalDescricao,
    AOperacao.GrupoFiscalDescricao);
  // Sem descricao o identificador ainda permite reconhecer a aba aberta.
  if Descricao = '' then
    Descricao := Id;

  FalhaCarga := '';
  Result := AbrirAbaPreparada(ChaveRegistroTributo(tfIBSCBS, Id), TituloAlteracao(tfIBSCBS, Descricao),
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmOperacaoFiscalIbsCbsCadastroFrame(AEditor).PrepararAlteracao(AOperacao);
      if not Result then
        FalhaCarga := TfrmOperacaoFiscalIbsCbsCadastroFrame(AEditor).FalhaCarga;
    end);

  if Result then
    Exit;

  if FalhaCarga = '' then
  begin
    ShowError('Não foi possível iniciar a alteração da operação fiscal.');
    Exit;
  end;

  ShowWarning('Não foi possível carregar os seletores e as empresas para a alteração: ' + FalhaCarga + '.');
end;

function TfrmOperacoesFiscaisRtc.AbrirEdicaoIs(const AOperacao: OperacaoFiscalIsEtd): Boolean;
var
  Id: string;
  Descricao: string;
  FalhaCarga: string;
begin
  Result := False;
  Id := Trim(AOperacao.Id);
  if Id = '' then
    Exit;

  Descricao := DescricaoOperacao(AOperacao.OperacaoInternaDescricao, AOperacao.RegraFiscalDescricao,
    AOperacao.GrupoFiscalDescricao);
  if Descricao = '' then
    Descricao := Id;

  FalhaCarga := '';
  Result := AbrirAbaPreparada(ChaveRegistroTributo(tfIS, Id), TituloAlteracao(tfIS, Descricao),
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmOperacaoFiscalIsCadastroFrame(AEditor).PrepararAlteracao(AOperacao);
      if not Result then
        FalhaCarga := TfrmOperacaoFiscalIsCadastroFrame(AEditor).FalhaCarga;
    end);

  if Result then
    Exit;

  if FalhaCarga = '' then
  begin
    ShowError('Não foi possível iniciar a alteração da operação fiscal.');
    Exit;
  end;

  ShowWarning('Não foi possível carregar os seletores e as empresas para a alteração: ' + FalhaCarga + '.');
end;

function TfrmOperacoesFiscaisRtc.AbrirInclusao(const AChave, ATitulo: string): Boolean;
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
        Result := TfrmOperacaoFiscalIsCadastroFrame(AEditor).PrepararInclusao;
        if not Result then
          FalhaCarga := TfrmOperacaoFiscalIsCadastroFrame(AEditor).FalhaCarga;
      end
      else
      begin
        Result := TfrmOperacaoFiscalIbsCbsCadastroFrame(AEditor).PrepararInclusao;
        if not Result then
          FalhaCarga := TfrmOperacaoFiscalIbsCbsCadastroFrame(AEditor).FalhaCarga;
      end;
    end);

  if Result then
    Exit;

  if FalhaCarga = '' then
  begin
    ShowError('Não foi possível iniciar a inclusão da operação fiscal.');
    Exit;
  end;

  ShowWarning('Não foi possível carregar os seletores e as empresas para a inclusão: ' + FalhaCarga + '.');
end;

procedure TfrmOperacoesFiscaisRtc.btnNovoAcoesClick(Sender: TObject);
begin
  TOperacoesFiscaisRtcPresenter(PresenterConsulta).SolicitarInclusao;
end;

procedure TfrmOperacoesFiscaisRtc.btnAlterarClick(Sender: TObject);
begin
  TOperacoesFiscaisRtcPresenter(PresenterConsulta).SolicitarEdicao;
end;

procedure TfrmOperacoesFiscaisRtc.btnExcluirClick(Sender: TObject);
begin
  if not TOperacoesFiscaisRtcPresenter(PresenterConsulta).EnviarParaLixeira then
    Exit;

  try
    RefreshResult();
  except
    btnPesquisar.Click;
  end;
end;

end.
