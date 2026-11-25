unit OperacoesFiscaisIbsCbsForm;

interface

uses
  System.SysUtils, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, ConsultaBaseForm,
  PresenterConsultaBase, NextDatasetDefinition, LocalPreferences,
  OperacoesFiscaisIbsCbsView, OperacoesFiscaisIbsCbsPresenter,
  OperacoesFiscaisIbsCbsQueryDefinition, OperacaoFiscalIbsCbsEtdUnit, EditorCadastro, Vcl.Menus,
  System.ImageList, Vcl.ImgList, Data.DB,
  DataGridFrame, Vcl.Buttons, FilterFrame, Vcl.ExtCtrls, Vcl.ComCtrls, System.Classes;

type
  TfrmOperacoesFiscaisIbsCbs = class(TfrmConsultaBase, IOperacoesFiscaisIbsCbsView)
    chkLixeira: TCheckBox;
    procedure btnNovoAcoesClick(Sender: TObject);
    procedure btnAlterarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
  private
    function TituloAlteracao(const AOperacao: OperacaoFiscalIbsCbsEtd): string;
  protected
  public
    function AbrirEdicao(const AOperacao: OperacaoFiscalIbsCbsEtd): Boolean;
    function AbrirInclusao: Boolean;
    // Opcao lida pela definicao em cada pesquisa: vale para a proxima busca e nao altera o resultado ja apresentado.
    function IsLixeiraSearch: Boolean;
    procedure ConfigurarTela(const ADefinition: INextDatasetDefinition<TOperacaoFiscalSelecionada>;
      const APresenter: TOperacoesFiscaisIbsCbsPresenter; const APreferences: ILocalPreferences;
      const ACriarEditor: TCriarEditorCadastroComandos);
  end;

implementation

{$R *.dfm}

uses
  OperacaoFiscalIbsCbsCadastroFrame;

procedure TfrmOperacoesFiscaisIbsCbs.ConfigurarTela(const ADefinition: INextDatasetDefinition<TOperacaoFiscalSelecionada>;
  const APresenter: TOperacoesFiscaisIbsCbsPresenter; const APreferences: ILocalPreferences;
  const ACriarEditor: TCriarEditorCadastroComandos);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador de Operações Fiscais IBS/CBS não foi informado.');
  if ADefinition = nil then
    raise Exception.Create('A definição da consulta não foi informada.');

  // As validacoes precisam acontecer antes da posse. a sequencia preserva o resultado esperado
  Attach(ADefinition, 'Operações Fiscais IBS/CBS');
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

function TfrmOperacoesFiscaisIbsCbs.TituloAlteracao(const AOperacao: OperacaoFiscalIbsCbsEtd): string;
var
  Descricao: string;

  // Acrescenta apenas a descricao existente, sem separador solto no inicio.
  procedure Adicionar(const ATexto: string);
  begin
    if Trim(ATexto) = '' then
      Exit;
    if Descricao <> '' then
      Descricao := Descricao + ' / ';
    Descricao := Descricao + Trim(ATexto);
  end;

begin
  Descricao := '';
  Adicionar(AOperacao.OperacaoInternaDescricao);
  Adicionar(AOperacao.RegraFiscalDescricao);
  Adicionar(AOperacao.GrupoFiscalDescricao);

  // Sem descricao o identificador ainda permite reconhecer a aba aberta.
  if Descricao = '' then
    Descricao := AOperacao.Id;

  Result := 'Alterar - ' + Descricao;
end;

function TfrmOperacoesFiscaisIbsCbs.AbrirEdicao(const AOperacao: OperacaoFiscalIbsCbsEtd): Boolean;
var
  Id: string;
  FalhaCarga: string;
begin
  Result := False;
  Id := Trim(AOperacao.Id);
  if Id = '' then
    Exit;

  FalhaCarga := '';
  Result := AbrirAbaPreparada(Id, TituloAlteracao(AOperacao),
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

function TfrmOperacoesFiscaisIbsCbs.AbrirInclusao: Boolean;
var
  FalhaCarga: string;
begin
  FalhaCarga := '';
  Result := AbrirAbaPreparada(ChaveAbaInclusao, 'Inclusão',
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmOperacaoFiscalIbsCbsCadastroFrame(AEditor).PrepararInclusao;
      if not Result then
        FalhaCarga := TfrmOperacaoFiscalIbsCbsCadastroFrame(AEditor).FalhaCarga;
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

function TfrmOperacoesFiscaisIbsCbs.IsLixeiraSearch: Boolean;
begin
  Result := chkLixeira.Checked;
end;

procedure TfrmOperacoesFiscaisIbsCbs.btnNovoAcoesClick(Sender: TObject);
begin
  TOperacoesFiscaisIbsCbsPresenter(PresenterConsulta).SolicitarInclusao;
end;

procedure TfrmOperacoesFiscaisIbsCbs.btnAlterarClick(Sender: TObject);
begin
  TOperacoesFiscaisIbsCbsPresenter(PresenterConsulta).SolicitarEdicao;
end;

procedure TfrmOperacoesFiscaisIbsCbs.btnExcluirClick(Sender: TObject);
begin
  if not TOperacoesFiscaisIbsCbsPresenter(PresenterConsulta).EnviarParaLixeira then
    Exit;

  try
    RefreshResult();
  except
    btnPesquisar.Click;
  end;
end;

end.
