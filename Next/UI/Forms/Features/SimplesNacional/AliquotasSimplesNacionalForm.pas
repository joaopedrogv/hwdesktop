unit AliquotasSimplesNacionalForm;

interface

uses
  System.SysUtils, Vcl.Controls, Vcl.Forms, ConsultaBaseForm, PresenterConsultaBase,
  AliquotasSimplesNacionalPresenter, AliquotasSimplesNacionalView, NextDatasetDefinition, LocalPreferences,
  AliquotasSimplesNacionalCadastroFrame, AliquotasEfetivasSimplesEtdUnit, AliquotasSimplesTypesUnit,
  EditorCadastro, System.ImageList, Vcl.ImgList, Data.DB, DataGridFrame, Vcl.Buttons, FilterFrame,
  Vcl.ExtCtrls, Vcl.ComCtrls, System.Classes, Vcl.Menus, Vcl.StdCtrls;

type
  TfrmAliquotasSimplesNacional = class(TfrmConsultaBase, IAliquotasSimplesNacionalView)
    procedure btnNovoAcoesClick(Sender: TObject);
    procedure btnAlterarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
  public
    function AbrirEdicao(const AAliquotas: AliquotasEfetivasSimplesEtd): Boolean;
    function AbrirInclusao: Boolean;
    procedure ConfigurarTela(const ADefinition: INextDatasetDefinitionBase;
      const APresenter: TAliquotasSimplesNacionalPresenter; const APreferences: ILocalPreferences;
      const ACriarEditor: TCriarEditorCadastroComandos);
  end;

implementation

{$R *.dfm}

procedure TfrmAliquotasSimplesNacional.ConfigurarTela(const ADefinition: INextDatasetDefinitionBase;
  const APresenter: TAliquotasSimplesNacionalPresenter; const APreferences: ILocalPreferences;
  const ACriarEditor: TCriarEditorCadastroComandos);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador de Alíquotas do Simples Nacional não foi informado.');
  if ADefinition = nil then
    raise Exception.Create('A definição da consulta não foi informada.');

  // A definição, a fábrica do editor e os filtros precisam existir antes da posse do apresentador.
  Attach(ADefinition, 'Alíquotas Efetivas do Simples Nacional');
  ConfigurarCriacaoEditorAba(ACriarEditor);
  ConfigureFilters(ADefinition.FiltersDef, APreferences, ADefinition.DatasetId);

  RegistrarAcao(btnNovoAcoes);
  RegistrarAcao(btnAlterar, True);
  RegistrarAcao(btnExcluir, True);

  AssociarPresenter(APresenter);
end;

procedure TfrmAliquotasSimplesNacional.btnNovoAcoesClick(Sender: TObject);
begin
  TAliquotasSimplesNacionalPresenter(PresenterConsulta).SolicitarInclusao;
end;

procedure TfrmAliquotasSimplesNacional.btnAlterarClick(Sender: TObject);
begin
  TAliquotasSimplesNacionalPresenter(PresenterConsulta).SolicitarEdicao;
end;

procedure TfrmAliquotasSimplesNacional.btnExcluirClick(Sender: TObject);
begin
  if not TAliquotasSimplesNacionalPresenter(PresenterConsulta).SolicitarExclusao then
    Exit;

  try
    RefreshResult();
  except
    btnPesquisar.Click;
  end;
end;

function TfrmAliquotasSimplesNacional.AbrirInclusao: Boolean;
begin
  Result := AbrirAbaPreparada(ChaveAbaInclusao, 'Inclusão',
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmAliquotasSimplesNacionalCadastroFrame(AEditor).PrepararInclusao;
    end);

  if not Result then
    ShowError('Não foi possível iniciar a inclusão da linha de alíquotas.');
end;

function TfrmAliquotasSimplesNacional.AbrirEdicao(const AAliquotas: AliquotasEfetivasSimplesEtd): Boolean;
var
  Id: string;
begin
  Result := False;
  Id := Trim(AAliquotas.Id);
  if Id = '' then
    Exit;

  Result := AbrirAbaPreparada(Id, 'Alterar - ' + PeriodoSimplesExibicao(AAliquotas.Periodo),
    function(AEditor: TWinControl): Boolean
    begin
      Result := TfrmAliquotasSimplesNacionalCadastroFrame(AEditor).PrepararAlteracao(AAliquotas);
    end);

  if not Result then
    ShowError('Não foi possível iniciar a alteração da linha de alíquotas.');
end;

end.
