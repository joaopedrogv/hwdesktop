unit GruposFiscaisForm;

interface

uses
  System.SysUtils,
  Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, ConsultaBaseForm, PresenterConsultaBase,
  GruposFiscaisPresenter, GruposFiscaisView, NextDatasetDefinition,
  LocalPreferences,
  GrupoFiscalCadastroFrame, GrupoFiscalEtdUnit, EditorCadastro, System.ImageList, Vcl.ImgList, Data.DB,
  DataGridFrame, Vcl.Buttons, FilterFrame, Vcl.ExtCtrls, Vcl.ComCtrls, System.Classes;

type
  TfrmGruposFiscais = class(TfrmConsultaBase, IGruposFiscaisView)
    chkLixeira: TCheckBox;
    procedure btnNovoAcoesClick(Sender: TObject);
    procedure btnAlterarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
  public
    function AbrirEdicao(const AGrupo: GrupoFiscalEtd): Boolean;
    function AbrirInclusao: Boolean;
    // Opcao lida pela definicao em cada pesquisa: vale para a proxima busca e nao altera o resultado ja apresentado.
    function IsLixeiraSearch: Boolean;
    procedure ConfigurarTela(const ADefinition: INextDatasetDefinitionBase;
      const APresenter: TGruposFiscaisPresenter; const APreferences: ILocalPreferences;
      const ACriarEditor: TCriarEditorCadastroComandos);
  end;

implementation

{$R *.dfm}

procedure TfrmGruposFiscais.ConfigurarTela(const ADefinition: INextDatasetDefinitionBase;
  const APresenter: TGruposFiscaisPresenter; const APreferences: ILocalPreferences;
  const ACriarEditor: TCriarEditorCadastroComandos);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador de Grupos Fiscais nao foi informado.');
  if ADefinition = nil then
    raise Exception.Create('A definicao da consulta nao foi informada.');

  // As validacoes precisam acontecer antes da posse. a sequencia preserva o resultado esperado
  Attach(ADefinition, 'Grupos Fiscais');
  ConfigurarCriacaoEditorAba(ACriarEditor);
  ConfigureFilters(ADefinition.FiltersDef, APreferences, ADefinition.DatasetId);
  AssociarPresenter(APresenter);

  RegistrarAcao(btnNovoAcoes);
  RegistrarAcao(btnAlterar, True);
  RegistrarAcao(btnExcluir, True);
end;

procedure TfrmGruposFiscais.btnAlterarClick(Sender: TObject);
begin
  TGruposFiscaisPresenter(PresenterConsulta).SolicitarEdicao;
end;

procedure TfrmGruposFiscais.btnExcluirClick(Sender: TObject);
begin
  if not TGruposFiscaisPresenter(PresenterConsulta).EnviarParaLixeira then
    Exit;

  try
    RefreshResult();
  except
    btnPesquisar.Click;
  end;
end;

procedure TfrmGruposFiscais.btnNovoAcoesClick(Sender: TObject);
begin
  TGruposFiscaisPresenter(PresenterConsulta).SolicitarInclusao;
end;

function TfrmGruposFiscais.AbrirEdicao(const AGrupo: GrupoFiscalEtd): Boolean;
var
  Id: string;
  PreparacaoFalhou: Boolean;
begin
  Result := False;
  Id := Trim(AGrupo.Id);
  if Id = '' then
    Exit;

  PreparacaoFalhou := False;
  Result := AbrirAbaPreparada(Id, 'Alterar - ' + AGrupo.Descricao,
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmGrupoFiscalCadastroFrame(AEditor).PrepararAlteracao(AGrupo);
      if not Result then
        PreparacaoFalhou := True;
    end);

  if Result then
    Exit;

  if PreparacaoFalhou then
    ShowWarning('Não foi possível carregar as empresas para a alteração.')
  else
    ShowError('Não foi possível iniciar a alteração do grupo fiscal.');
end;

function TfrmGruposFiscais.AbrirInclusao: Boolean;
var
  PreparacaoFalhou: Boolean;
begin
  PreparacaoFalhou := False;
  Result := AbrirAbaPreparada(ChaveAbaInclusao, 'Inclusão',
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmGrupoFiscalCadastroFrame(AEditor).PrepararInclusao;
      if not Result then
        PreparacaoFalhou := True;
    end);

  if Result then
    Exit;

  if PreparacaoFalhou then
    ShowWarning('Não foi possível carregar as empresas para a inclusão.')
  else
    ShowError('Não foi possível iniciar a inclusão do grupo fiscal.');
end;

function TfrmGruposFiscais.IsLixeiraSearch: Boolean;
begin
  Result := chkLixeira.Checked;
end;

end.
