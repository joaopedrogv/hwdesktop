unit RegraFiscalIbsCbsCadastroFrame;

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.StdCtrls, Vcl.Mask, Vcl.Buttons,
  Vcl.Graphics, CadastroEditorFrame, EditorCadastro, RegraFiscalIbsCbsCadastroView,
  RegraFiscalIbsCbsCadastroPresenter, RegraFiscalIbsCbsEtdUnit, hw_edits_dx,
  ClassificacaoTributariaSelecaoFrame, RegraFiscalSelecaoFrame, EmpresaChecklistFrame,
  ValidationPanelFrame, CurrencyNullableUnit, StringNullableUnit, DateAndTimeNullableUnit,
  DateTimeServiceUnit;

type
  TfrmRegraFiscalIbsCbsCadastroFrame = class(TfrmCadastroEditor, IRegraFiscalIbsCbsCadastroView)
    lblClassificacao: TLabel;
    fraClassificacao: TfrmClassificacaoTributariaSelecaoFrame;
    lblDescricao: TLabel;
    edDescricao: TEdit;
    lblRegraFiscalTribRegular: TLabel;
    fraRegraFiscal: TfrmRegraFiscalSelecaoFrame;
    btUnlockRegraTribRegular: TSpeedButton;
    lblRegraFiscalTribRegProblem: TLabel;
    lblPDifCbs: TLabel;
    edPDifCbs: TEditHw;
    lblPDifIbsUf: TLabel;
    edPDifIbsUf: TEditHw;
    lblPDifIbsMun: TLabel;
    edPDifIbsMun: TEditHw;
    lblInicioVigencia: TLabel;
    edInicioVigencia: TMaskEdit;
    lblFimVigencia: TLabel;
    edFimVigencia: TMaskEdit;
    ckFimVigencia: TCheckBox;
    lblEmpresas: TLabel;
    fraEmpresas: TfrmEmpresaChecklistFrame;
    procedure ckFimVigenciaClick(Sender: TObject);
    procedure fraClassificacaoSelecaoAlterada(Sender: TObject);
    procedure fraClassificacaoSaiu(Sender: TObject);
    procedure fraRegraFiscalSelecaoAlterada(Sender: TObject);
    procedure btUnlockRegraTribRegularClick(Sender: TObject);
    procedure lblRegraFiscalTribRegProblemClick(Sender: TObject);
  private
    // A alteracao recebe uma copia independente do registro carregado; o frame libera o rascunho ao ser destruido,
    // junto com a aba.
    FRascunho: RegraFiscalIbsCbsEtd;
    // Motivo da ultima carga que falhou; cada preparacao reinicia o valor.
    FFalhaCarga: string;
    function GetPresenter: TRegraFiscalIbsCbsCadastroPresenter;
    // Nao valida nem grava: normalizacao e validacao pertencem ao dominio, a gravacao ao apresentador.
    function AplicarCamposAoRascunho: Boolean;
    // Nao libera o rascunho, que pertence ao ciclo da aba.
    procedure LimparCampos;
    procedure LimparValidacao;
    function CopiarRegra(const ARegra: RegraFiscalIbsCbsEtd): RegraFiscalIbsCbsEtd;
    procedure PreencherCampos;
    property Presenter: TRegraFiscalIbsCbsCadastroPresenter read GetPresenter;
  public
    constructor Create(AOwner: TComponent; const AHost: IEditorCadastroHost); override;
    destructor Destroy; override;
    // A composicao entrega o apresentador ao frame, que passa a libera-lo.
    procedure ConfigurarPresenter(APresenter: TRegraFiscalIbsCbsCadastroPresenter);
    function PrepararInclusao: Boolean;
    // A entidade recebida nao e assumida: o frame guarda um clone com empresas independentes.
    function PrepararAlteracao(const ARegra: RegraFiscalIbsCbsEtd): Boolean;
    // Motivo da ultima falha de preparacao; o apresentador o inclui no aviso unico da aba descartada.
    function FalhaCarga: string;
    function HasPendingChanges: Boolean; override;
    function TryFocus: Boolean; override;
    procedure AplicarEstadoTributacaoRegular(const AEstado: TRegraFiscalIbsCbsEstadoTributacaoRegular);
    procedure OcultarProblemaTributacaoRegular;
  protected
    function Salvar: Boolean; override;
  end;

implementation

{$R *.dfm}

const
  // Identificacao das cargas que interrompem a preparacao da aba.
  FalhaClassificacao = 'Classificação';
  FalhaRegraFiscal = 'Regra Fiscal';
  FalhaEmpresas = 'Empresas';
  ProblemaExigeNaoInformada =
    'Classificação Exige Tributação Regular e Regra Fiscal não informada. Clique aqu para liberar o cadastro';
  ProblemaInformadaIndevidamente =
    'Classificação NÃO Exige Tributação Regular e Regra Fiscal foi informada. Clique aqu para liberar o cadastro';

constructor TfrmRegraFiscalIbsCbsCadastroFrame.Create(AOwner: TComponent; const AHost: IEditorCadastroHost);
begin
  inherited Create(AOwner, AHost);

  fraClassificacao.OnSelecaoAlterada := fraClassificacaoSelecaoAlterada;
  fraClassificacao.OnSaiu := fraClassificacaoSaiu;
  fraRegraFiscal.OnSelecaoAlterada := fraRegraFiscalSelecaoAlterada;
  btUnlockRegraTribRegular.OnClick := btUnlockRegraTribRegularClick;
  lblRegraFiscalTribRegProblem.OnClick := lblRegraFiscalTribRegProblemClick;

  fraValidacao.Bind(edDescricao);
  fraValidacao.Bind('CClassTrib', fraClassificacao.ControleEdicao, '');
  fraValidacao.Bind('RegraFiscalTribRegularId', fraRegraFiscal.ControleEdicao, '');
  fraValidacao.Bind('PDifCbs', edPDifCbs, '');
  fraValidacao.Bind('PDifIbsUf', edPDifIbsUf, '');
  fraValidacao.Bind('PDifIbsMun', edPDifIbsMun, '');
  fraValidacao.Bind('InicioVigencia', edInicioVigencia, '');
  fraValidacao.Bind('FimVigencia', edFimVigencia, '');
end;

destructor TfrmRegraFiscalIbsCbsCadastroFrame.Destroy;
begin
  FreeAndNil(FRascunho);
  inherited;
end;

procedure TfrmRegraFiscalIbsCbsCadastroFrame.ConfigurarPresenter(
  APresenter: TRegraFiscalIbsCbsCadastroPresenter);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador do cadastro de Regra Fiscal IBS/CBS não foi informado.');

  AssociarPresenter(APresenter);
end;

function TfrmRegraFiscalIbsCbsCadastroFrame.GetPresenter: TRegraFiscalIbsCbsCadastroPresenter;
begin
  Result := TRegraFiscalIbsCbsCadastroPresenter(PresenterCadastro);
end;

function TfrmRegraFiscalIbsCbsCadastroFrame.CopiarRegra(
  const ARegra: RegraFiscalIbsCbsEtd): RegraFiscalIbsCbsEtd;
begin
  Result := RegraFiscalIbsCbsEtd(ARegra.Clone());
  try
    Result.EmpresasId := Copy(ARegra.EmpresasId, 0, Length(ARegra.EmpresasId));
  except
    Result.Free;
    raise;
  end;
end;

function TfrmRegraFiscalIbsCbsCadastroFrame.PrepararInclusao: Boolean;
begin
  Result := False;
  FFalhaCarga := '';

  FreeAndNil(FRascunho);
  LimparCampos;

  // Sem as listas carregadas nao ha aba: o apresentador apresenta o motivo registrado aqui e o rascunho so nasce depois
  // de todas as cargas.
  if not fraClassificacao.Carregar('') then
  begin
    FFalhaCarga := FalhaClassificacao;
    Exit;
  end;
  if not fraRegraFiscal.Carregar('') then
  begin
    FFalhaCarga := FalhaRegraFiscal;
    Exit;
  end;
  if not fraEmpresas.CarregarInclusao then
  begin
    FFalhaCarga := FalhaEmpresas;
    Exit;
  end;

  FRascunho := RegraFiscalIbsCbsEtd.Create;
  edInicioVigencia.Text := DateService.ParseLocal(FRascunho.InicioVigencia);
  fraClassificacao.ConfigurarDataReferencia(FRascunho.InicioVigencia);
  Presenter.IniciarTributacaoRegular('', False, '', FRascunho.InicioVigencia);
  Result := True;
end;

function TfrmRegraFiscalIbsCbsCadastroFrame.PrepararAlteracao(
  const ARegra: RegraFiscalIbsCbsEtd): Boolean;
begin
  Result := False;
  if ARegra = nil then
    raise Exception.Create('A regra fiscal da alteração não foi informada.');

  FFalhaCarga := '';

  // A copia e assumida pela aba antes da carga, para que uma falha libere exatamente o rascunho desta preparacao.
  FreeAndNil(FRascunho);
  FRascunho := CopiarRegra(ARegra);

  LimparCampos;

  // Um vinculo ausente devolve False e descarta a preparacao, em vez de apagar o registro em silencio.
  if not fraClassificacao.Carregar(FRascunho.CClassTrib) then
  begin
    FFalhaCarga := FalhaClassificacao;
    FreeAndNil(FRascunho);
    LimparCampos;
    Exit;
  end;
  if not fraRegraFiscal.Carregar(FRascunho.RegraFiscalTribRegularId.ToText('')) then
  begin
    FFalhaCarga := FalhaRegraFiscal;
    FreeAndNil(FRascunho);
    LimparCampos;
    Exit;
  end;
  if not fraEmpresas.CarregarAlteracao(FRascunho.EmpresasId) then
  begin
    FFalhaCarga := FalhaEmpresas;
    FreeAndNil(FRascunho);
    LimparCampos;
    Exit;
  end;

  PreencherCampos;
  fraClassificacao.ConfigurarDataReferencia(FRascunho.InicioVigencia);
  Presenter.IniciarTributacaoRegular(FRascunho.CClassTrib, fraClassificacao.TemSelecao,
    FRascunho.RegraFiscalTribRegularId.ToText(''), FRascunho.InicioVigencia);
  Result := True;
end;

procedure TfrmRegraFiscalIbsCbsCadastroFrame.PreencherCampos;
begin
  edDescricao.Text := FRascunho.Descricao;
  edPDifCbs.UpdateValue(FRascunho.PDifCbs.Value, FRascunho.PDifCbs.IsNull);
  edPDifIbsUf.UpdateValue(FRascunho.PDifIbsUF.Value, FRascunho.PDifIbsUF.IsNull);
  edPDifIbsMun.UpdateValue(FRascunho.PDifIbsMun.Value, FRascunho.PDifIbsMun.IsNull);

  if FRascunho.InicioVigencia > 0 then
    edInicioVigencia.Text := DateService.ParseLocal(FRascunho.InicioVigencia)
  else
    edInicioVigencia.Clear;

  ckFimVigencia.Checked := not FRascunho.FimVigencia.IsNull;
  edFimVigencia.Enabled := ckFimVigencia.Checked;
  if FRascunho.FimVigencia.IsNull then
    edFimVigencia.Clear
  else
    edFimVigencia.Text := DateService.ParseLocal(FRascunho.FimVigencia.Value);
end;

function TfrmRegraFiscalIbsCbsCadastroFrame.Salvar: Boolean;
begin
  Result := False;

  LimparValidacao;
  if not AplicarCamposAoRascunho then
    Exit;

  Result := Presenter.Salvar(FRascunho);
end;

function TfrmRegraFiscalIbsCbsCadastroFrame.AplicarCamposAoRascunho: Boolean;
begin
  Result := FRascunho <> nil;
  if not Result then
    Exit;

  FRascunho.CClassTrib := fraClassificacao.CodigoSelecionado;
  FRascunho.Descricao := Trim(edDescricao.Text);
  FRascunho.PDifCbs := CurrencyNullable.Create(edPDifCbs.AsCurrency, edPDifCbs.IsNull);
  FRascunho.PDifIbsUF := CurrencyNullable.Create(edPDifIbsUf.AsCurrency, edPDifIbsUf.IsNull);
  FRascunho.PDifIbsMun := CurrencyNullable.Create(edPDifIbsMun.AsCurrency, edPDifIbsMun.IsNull);
  FRascunho.InicioVigencia := DateService.FromLocalToDateDef(edInicioVigencia.Text, 0);

  if ckFimVigencia.Checked then
    FRascunho.FimVigencia := DateNullable.Create(DateService.FromLocalToDateDef(edFimVigencia.Text, 0))
  else
    FRascunho.FimVigencia := DateNullable.NullInstance();

  FRascunho.EmpresasId := fraEmpresas.EmpresasSelecionadas;

  if fraRegraFiscal.IdSelecionado = '' then
    FRascunho.RegraFiscalTribRegularId := StringNullable.NullInstance()
  else
    FRascunho.RegraFiscalTribRegularId := StringNullable.CreateOrNull(fraRegraFiscal.IdSelecionado);
end;

procedure TfrmRegraFiscalIbsCbsCadastroFrame.LimparCampos;
begin
  fraClassificacao.Limpar;
  edDescricao.Clear;
  fraRegraFiscal.Limpar;

  edPDifCbs.UpdateValue(Currency(0), True);
  edPDifIbsUf.UpdateValue(Currency(0), True);
  edPDifIbsMun.UpdateValue(Currency(0), True);

  edInicioVigencia.Clear;
  ckFimVigencia.Checked := False;
  edFimVigencia.Enabled := False;
  edFimVigencia.Clear;

  fraEmpresas.Limpar;
  lblRegraFiscalTribRegProblem.Caption := '';
  lblRegraFiscalTribRegProblem.Visible := False;

  LimparValidacao;
end;

procedure TfrmRegraFiscalIbsCbsCadastroFrame.LimparValidacao;
begin
  fraValidacao.Limpar;
end;

function TfrmRegraFiscalIbsCbsCadastroFrame.FalhaCarga: string;
begin
  Result := FFalhaCarga;
end;

function TfrmRegraFiscalIbsCbsCadastroFrame.HasPendingChanges: Boolean;
begin
  Result := FRascunho <> nil;
end;

function TfrmRegraFiscalIbsCbsCadastroFrame.TryFocus: Boolean;
begin
  Result := fraValidacao.FocarPrimeiroErro;
  if Result then
    Exit;

  if fraClassificacao.ControleEdicao.CanFocus then
  begin
    fraClassificacao.ControleEdicao.SetFocus;
    Result := True;
  end;
end;

procedure TfrmRegraFiscalIbsCbsCadastroFrame.AplicarEstadoTributacaoRegular(
  const AEstado: TRegraFiscalIbsCbsEstadoTributacaoRegular);
begin
  fraRegraFiscal.Habilitar(AEstado.SelecaoHabilitada);
  btUnlockRegraTribRegular.Enabled := not AEstado.SelecaoHabilitada;

  if AEstado.SelecaoHabilitada then
    lblRegraFiscalTribRegular.ParentFont := True
  else
  begin
    lblRegraFiscalTribRegular.ParentFont := False;
    lblRegraFiscalTribRegular.Font.Color := clGray;
  end;

  case AEstado.Problema of
    ptrExigeNaoInformada:
      lblRegraFiscalTribRegProblem.Caption := ProblemaExigeNaoInformada;
    ptrInformadaIndevidamente:
      lblRegraFiscalTribRegProblem.Caption := ProblemaInformadaIndevidamente;
  else
    lblRegraFiscalTribRegProblem.Caption := '';
  end;

  lblRegraFiscalTribRegProblem.Visible := lblRegraFiscalTribRegProblem.Caption <> '';
end;

procedure TfrmRegraFiscalIbsCbsCadastroFrame.OcultarProblemaTributacaoRegular;
begin
  lblRegraFiscalTribRegProblem.Caption := '';
  lblRegraFiscalTribRegProblem.Visible := False;
end;

procedure TfrmRegraFiscalIbsCbsCadastroFrame.ckFimVigenciaClick(Sender: TObject);
begin
  // Desmarcado significa fim de vigencia nulo: a mascara nao aceita edicao enquanto a data nao for informada.
  edFimVigencia.Enabled := ckFimVigencia.Checked;
end;

procedure TfrmRegraFiscalIbsCbsCadastroFrame.fraClassificacaoSelecaoAlterada(Sender: TObject);
begin
  if PresenterCadastro = nil then
    Exit;

  Presenter.ClassificacaoAlterada(fraClassificacao.CodigoSelecionado, fraClassificacao.TemSelecao);
end;

procedure TfrmRegraFiscalIbsCbsCadastroFrame.fraClassificacaoSaiu(Sender: TObject);
begin
  if Trim(edDescricao.Text) = '' then
    edDescricao.Text := Copy(UpperCase(fraClassificacao.DescricaoSelecionada), 1, 128);
end;

procedure TfrmRegraFiscalIbsCbsCadastroFrame.fraRegraFiscalSelecaoAlterada(Sender: TObject);
begin
  if PresenterCadastro = nil then
    Exit;

  Presenter.RegraFiscalAlterada(fraRegraFiscal.IdSelecionado);
end;

procedure TfrmRegraFiscalIbsCbsCadastroFrame.btUnlockRegraTribRegularClick(Sender: TObject);
begin
  if PresenterCadastro = nil then
    Exit;

  Presenter.LiberarSelecaoTributacaoRegular(edDescricao.Text);

  if fraRegraFiscal.ControleEdicao.CanFocus then
    fraRegraFiscal.ControleEdicao.SetFocus;
end;

procedure TfrmRegraFiscalIbsCbsCadastroFrame.lblRegraFiscalTribRegProblemClick(Sender: TObject);
begin
  if PresenterCadastro = nil then
    Exit;

  Presenter.LiberarIncompatibilidadeTributacaoRegular(edDescricao.Text);
end;

end.
