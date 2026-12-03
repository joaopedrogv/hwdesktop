unit RegimesSimplesNacionalForm;

interface

uses
  System.SysUtils, Vcl.Controls, Vcl.Forms, ConsultaBaseForm, PresenterConsultaBase,
  RegimesSimplesNacionalPresenter, RegimesSimplesNacionalView, NextDatasetDefinition, LocalPreferences,
  RegimesSimplesNacionalCadastroFrame, RegimeSimplesEtdUnit, RegimeSimplesTypesUnit, EditorCadastro,
  System.ImageList, Vcl.ImgList, Data.DB, DataGridFrame, Vcl.Buttons, FilterFrame, Vcl.ExtCtrls,
  Vcl.ComCtrls, System.Classes, Vcl.Menus, Vcl.StdCtrls;

type
  TfrmRegimesSimplesNacional = class(TfrmConsultaBase, IRegimesSimplesNacionalView)
    procedure btnNovoAcoesClick(Sender: TObject);
    procedure btnAlterarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
  public
    function AbrirEdicao(const AVigencia: RegimeSimplesEtd; AEstado: EstadoVigenciaSimples): Boolean;
    function AbrirInclusao: Boolean;
    procedure ConfigurarTela(const ADefinition: INextDatasetDefinitionBase;
      const APresenter: TRegimesSimplesNacionalPresenter; const APreferences: ILocalPreferences;
      const ACriarEditor: TCriarEditorCadastroComandos);
  end;

implementation

{$R *.dfm}

procedure TfrmRegimesSimplesNacional.ConfigurarTela(const ADefinition: INextDatasetDefinitionBase;
  const APresenter: TRegimesSimplesNacionalPresenter; const APreferences: ILocalPreferences;
  const ACriarEditor: TCriarEditorCadastroComandos);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador de Regimes do Simples Nacional não foi informado.');
  if ADefinition = nil then
    raise Exception.Create('A definição da consulta não foi informada.');

  // A definição, a fábrica do editor e os filtros precisam existir antes da posse do apresentador.
  Attach(ADefinition, 'Regimes IBS/CBS do Simples Nacional');
  ConfigurarCriacaoEditorAba(ACriarEditor);
  ConfigureFilters(ADefinition.FiltersDef, APreferences, ADefinition.DatasetId);

  RegistrarAcao(btnNovoAcoes);
  RegistrarAcao(btnAlterar, True);
  RegistrarAcao(btnExcluir, True);

  AssociarPresenter(APresenter);
end;

procedure TfrmRegimesSimplesNacional.btnNovoAcoesClick(Sender: TObject);
begin
  TRegimesSimplesNacionalPresenter(PresenterConsulta).SolicitarInclusao;
end;

procedure TfrmRegimesSimplesNacional.btnAlterarClick(Sender: TObject);
begin
  TRegimesSimplesNacionalPresenter(PresenterConsulta).SolicitarEdicao;
end;

procedure TfrmRegimesSimplesNacional.btnExcluirClick(Sender: TObject);
begin
  if not TRegimesSimplesNacionalPresenter(PresenterConsulta).SolicitarExclusao then
    Exit;

  try
    RefreshResult();
  except
    btnPesquisar.Click;
  end;
end;

function TfrmRegimesSimplesNacional.AbrirInclusao: Boolean;
begin
  Result := AbrirAbaPreparada(ChaveAbaInclusao, 'Inclusão',
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmRegimesSimplesNacionalCadastroFrame(AEditor).PrepararInclusao;
    end);

  if not Result then
    ShowError('Não foi possível iniciar a inclusão da vigência de regime.');
end;

function TfrmRegimesSimplesNacional.AbrirEdicao(const AVigencia: RegimeSimplesEtd;
  AEstado: EstadoVigenciaSimples): Boolean;
var
  Id: string;
begin
  Result := False;
  Id := Trim(AVigencia.Id);
  if Id = '' then
    Exit;

  Result := AbrirAbaPreparada(Id, 'Alterar - ' + FormatDateTime('dd/mm/yyyy', AVigencia.InicioVigencia),
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmRegimesSimplesNacionalCadastroFrame(AEditor).PrepararAlteracao(AVigencia, AEstado);
    end);

  if not Result then
    ShowError('Não foi possível iniciar a alteração da vigência de regime.');
end;

end.
