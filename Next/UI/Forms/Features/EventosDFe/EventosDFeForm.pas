unit EventosDFeForm;

interface

uses
  System.SysUtils, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, ConsultaBaseForm,
  PresenterConsultaBase, NextDatasetDefinition, FilterCriterion, LocalPreferences, EventosDFeView,
  EventosDFePresenter, EventosDFeQueryDefinition, TipoEventoDFeUnit,
  EventoDFe112150EtdUnit, EventoDFe211130EtdUnit, EditorCadastro, System.ImageList, Vcl.ImgList,
  Data.DB, DataGridFrame, Vcl.Buttons, FilterFrame, Vcl.ExtCtrls, Vcl.ComCtrls, System.Classes, Vcl.Menus;

type
  // Cada inclusão e cada registro alterado ocupam uma aba própria, cujo editor é dono do rascunho e do apresentador do
  // cadastro.
  TfrmEventosDFe = class(TfrmConsultaBase, IEventosDFeView)
    ckLixeira: TCheckBox;
    btnConsultarSituacao: TSpeedButton;
    btnTransmitir: TSpeedButton;
    SpeedButton3: TSpeedButton;
    procedure ckLixeiraClick(Sender: TObject);
    procedure btnConsultarSituacaoClick(Sender: TObject);
    procedure btnTransmitirClick(Sender: TObject);
    procedure btnNovoAcoesClick(Sender: TObject);
    procedure btnAlterarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
  public
    function SelecionarTipoEvento(out ATipo: TipoEventoDFe): Boolean;
    function AbrirInclusao(const AChave, ATitulo: string;
      ATipo: TipoEventoDFe): Boolean;
    function AbrirEdicao112150(const AEvento: EventoDFe112150Etd): Boolean;
    function AbrirEdicao211130(const AEvento: EventoDFe211130Etd): Boolean;
    procedure ConfigurarTela(const ADefinition: INextDatasetDefinition<TEventoDFeSelecionado>;
      const APresenter: TEventosDFePresenter; const APreferences: ILocalPreferences;
      const ACriarEditor: TCriarEditorCadastroComandos);
  end;

implementation

{$R *.dfm}

uses
  EventoDFe112150CadastroFrame, EventoDFe211130CadastroFrame, SelecaoEventoDFeForm;

procedure TfrmEventosDFe.ConfigurarTela(const ADefinition: INextDatasetDefinition<TEventoDFeSelecionado>;
  const APresenter: TEventosDFePresenter; const APreferences: ILocalPreferences;
  const ACriarEditor: TCriarEditorCadastroComandos);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador de Eventos DF-e não foi informado.');
  if ADefinition = nil then
    raise Exception.Create('A definição da consulta não foi informada.');

  // A definição, a fábrica do editor e os filtros precisam existir antes da posse: a primeira abertura de aba já usa a
  // fábrica configurada e o apresentador só passa a pertencer à tela em AssociarPresenter.
  Attach(ADefinition, 'Eventos DFe');
  AssociarCriteriosAdicionais(
    function: TFilterCriteria
    begin
      Result := TEventosDFeQueryDefinition.CriterioAdicional(ckLixeira.Checked);
    end);
  ConfigurarCriacaoEditorAba(ACriarEditor);
  ConfigureFilters(ADefinition.FiltersDef, APreferences, ADefinition.DatasetId);

  RegistrarAcao(btnNovoAcoes);
  RegistrarAcao(btnAlterar, True);
  RegistrarAcao(btnExcluir, True);
  RegistrarAcao(btnTransmitir, True);
  RegistrarAcao(btnConsultarSituacao, True);

  AssociarPresenter(APresenter);
end;

procedure TfrmEventosDFe.ckLixeiraClick(Sender: TObject);
begin
  // A troca de visão vale para uma nova pesquisa; o resultado já apresentado permanece até lá.
  btnPesquisar.Click;
end;

function TfrmEventosDFe.SelecionarTipoEvento(out ATipo: TipoEventoDFe): Boolean;
var
  Modal: TfrmSelecaoEventoDFe;
begin
  Result := False;

  Modal := TfrmSelecaoEventoDFe.Create(Self);
  try
    Modal.Configurar(TipoEventoDFeOpcoes);
    if Modal.ShowModal <> mrOk then
      Exit;

    ATipo := Modal.TipoSelecionado;
    Result := True;
  finally
    Modal.Free;
  end;
end;

procedure TfrmEventosDFe.btnConsultarSituacaoClick(Sender: TObject);
begin
  if not TEventosDFePresenter(PresenterConsulta).SolicitarConsultaSituacao then
    Exit;

  RefreshResult();
end;

procedure TfrmEventosDFe.btnTransmitirClick(Sender: TObject);
begin
  if not TEventosDFePresenter(PresenterConsulta).SolicitarTransmissao then
    Exit;

  RefreshResult();
end;

procedure TfrmEventosDFe.btnNovoAcoesClick(Sender: TObject);
begin
  TEventosDFePresenter(PresenterConsulta).SolicitarInclusao;
end;

procedure TfrmEventosDFe.btnAlterarClick(Sender: TObject);
begin
  TEventosDFePresenter(PresenterConsulta).SolicitarEdicao;
end;

procedure TfrmEventosDFe.btnExcluirClick(Sender: TObject);
begin
  if not TEventosDFePresenter(PresenterConsulta).EnviarParaLixeira then
    Exit;

  try
    RefreshResult();
  except
    btnPesquisar.Click;
  end;
end;

function TfrmEventosDFe.AbrirInclusao(const AChave, ATitulo: string;
  ATipo: TipoEventoDFe): Boolean;
begin
  Result := False;
  if Trim(AChave) = '' then
    Exit;

  Result := AbrirAbaPreparada(AChave, ATitulo,
    function(AEditor: TWinControl): Boolean
    begin
      case ATipo of
        teAtualizacaoPrevisaoEntrega:
          Result := TfrmEventoDFe112150CadastroFrame(AEditor).PrepararInclusao;
        teImobilizacaoItem:
          Result := TfrmEventoDFe211130CadastroFrame(AEditor).PrepararInclusao;
      else
        Result := False;
      end;
    end);

  if Result then
    Exit;

  ShowError('Não foi possível iniciar a inclusão do evento DF-e.');
end;

function TfrmEventosDFe.AbrirEdicao112150(
  const AEvento: EventoDFe112150Etd): Boolean;
var
  Chave: string;
  Titulo: string;
begin
  Result := False;
  if (AEvento = nil) or (Trim(AEvento.Id) = '') then
    Exit;

  Chave := IntToStr(TipoEventoDFeCodigo(AEvento.TipoEvento)) + ':' + AEvento.Id;
  Titulo := 'Alterar - ' + TipoEventoDFeDisplay(AEvento.TipoEvento);

  Result := AbrirAbaPreparada(Chave, Titulo,
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmEventoDFe112150CadastroFrame(AEditor).PrepararAlteracao(AEvento);
    end);

  if Result then
    Exit;

  ShowError('Não foi possível iniciar a alteração do evento DF-e.');
end;

function TfrmEventosDFe.AbrirEdicao211130(
  const AEvento: EventoDFe211130Etd): Boolean;
var
  Chave: string;
  Titulo: string;
begin
  Result := False;
  if (AEvento = nil) or (Trim(AEvento.Id) = '') then
    Exit;

  Chave := IntToStr(TipoEventoDFeCodigo(AEvento.TipoEvento)) + ':' + AEvento.Id;
  Titulo := 'Alterar - ' + TipoEventoDFeDisplay(AEvento.TipoEvento);

  Result := AbrirAbaPreparada(Chave, Titulo,
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmEventoDFe211130CadastroFrame(AEditor).PrepararAlteracao(AEvento);
    end);

  if Result then
    Exit;

  ShowError('Não foi possível iniciar a alteração do evento DF-e.');
end;

end.
