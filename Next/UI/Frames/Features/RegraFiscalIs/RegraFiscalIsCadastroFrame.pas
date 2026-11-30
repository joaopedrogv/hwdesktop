unit RegraFiscalIsCadastroFrame;

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.StdCtrls, Vcl.Mask, Vcl.Graphics,
  CadastroEditorFrame, EditorCadastro, RegraFiscalIsCadastroView, RegraFiscalIsCadastroPresenter,
  RegraFiscalIsEtdUnit, ClassificacaoTributariaSelecaoFrame, EmpresaChecklistFrame,
  DateAndTimeNullableUnit, DateTimeServiceUnit;

type
  TfrmRegraFiscalIsCadastroFrame = class(TfrmCadastroEditor, IRegraFiscalIsCadastroView)
    lblClassificacao: TLabel;
    fraClassificacao: TfrmClassificacaoTributariaSelecaoFrame;
    lblDescricao: TLabel;
    edDescricao: TEdit;
    lblInicioVigencia: TLabel;
    edInicioVigencia: TMaskEdit;
    lblFimVigencia: TLabel;
    edFimVigencia: TMaskEdit;
    ckFimVigencia: TCheckBox;
    lblEmpresas: TLabel;
    fraEmpresas: TfrmEmpresaChecklistFrame;
    procedure ckFimVigenciaClick(Sender: TObject);
    procedure fraClassificacaoSaiu(Sender: TObject);
  private
    // A alteracao recebe uma copia independente do registro carregado; o frame libera o rascunho ao ser destruido,
    // junto com a aba.
    FRascunho: RegraFiscalIsEtd;
    // Motivo da ultima carga que falhou; cada preparacao reinicia o valor.
    FFalhaCarga: string;
    function GetPresenter: TRegraFiscalIsCadastroPresenter;
    // Nao valida nem grava: normalizacao e validacao pertencem ao dominio, a gravacao ao apresentador.
    function AplicarCamposAoRascunho: Boolean;
    // Nao libera o rascunho, que pertence ao ciclo da aba.
    procedure LimparCampos;
    procedure LimparValidacao;
    function CopiarRegra(const ARegra: RegraFiscalIsEtd): RegraFiscalIsEtd;
    procedure PreencherCampos;
    property Presenter: TRegraFiscalIsCadastroPresenter read GetPresenter;
  public
    constructor Create(AOwner: TComponent; const AHost: IEditorCadastroHost); override;
    destructor Destroy; override;
    // A composicao entrega o apresentador ao frame, que passa a libera-lo.
    procedure ConfigurarPresenter(APresenter: TRegraFiscalIsCadastroPresenter);
    function PrepararInclusao: Boolean;
    // A entidade recebida nao e assumida: o frame guarda um clone com empresas independentes.
    function PrepararAlteracao(const ARegra: RegraFiscalIsEtd): Boolean;
    // Motivo da ultima falha de preparacao; a consulta o inclui no aviso unico da aba descartada.
    function FalhaCarga: string;
    function HasPendingChanges: Boolean; override;
    function TryFocus: Boolean; override;
  protected
    function Salvar: Boolean; override;
  end;

implementation

{$R *.dfm}

const
  // Identificacao das cargas que interrompem a preparacao da aba.
  FalhaClassificacao = 'Classificação';
  FalhaEmpresas = 'Empresas';

constructor TfrmRegraFiscalIsCadastroFrame.Create(AOwner: TComponent; const AHost: IEditorCadastroHost);
begin
  inherited Create(AOwner, AHost);

  fraClassificacao.OnSaiu := fraClassificacaoSaiu;

  fraValidacao.Bind('CClassTrib', fraClassificacao.ControleEdicao, '');
  fraValidacao.Bind(edDescricao);
  fraValidacao.Bind('InicioVigencia', edInicioVigencia, '');
  fraValidacao.Bind('FimVigencia', edFimVigencia, '');
end;

destructor TfrmRegraFiscalIsCadastroFrame.Destroy;
begin
  FreeAndNil(FRascunho);
  inherited;
end;

procedure TfrmRegraFiscalIsCadastroFrame.ConfigurarPresenter(
  APresenter: TRegraFiscalIsCadastroPresenter);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador do cadastro de Regra Fiscal de IS não foi informado.');

  AssociarPresenter(APresenter);
end;

function TfrmRegraFiscalIsCadastroFrame.GetPresenter: TRegraFiscalIsCadastroPresenter;
begin
  Result := TRegraFiscalIsCadastroPresenter(PresenterCadastro);
end;

function TfrmRegraFiscalIsCadastroFrame.CopiarRegra(
  const ARegra: RegraFiscalIsEtd): RegraFiscalIsEtd;
begin
  Result := RegraFiscalIsEtd(ARegra.Clone());
  try
    Result.EmpresasId := Copy(ARegra.EmpresasId, 0, Length(ARegra.EmpresasId));
  except
    Result.Free;
    raise;
  end;
end;

function TfrmRegraFiscalIsCadastroFrame.PrepararInclusao: Boolean;
begin
  Result := False;
  FFalhaCarga := '';

  FreeAndNil(FRascunho);
  LimparCampos;

  // O rascunho nasce antes das cargas porque o inicio de vigencia padrao e a data do catalogo.
  FRascunho := RegraFiscalIsEtd.Create;
  edInicioVigencia.Text := DateService.ParseLocal(FRascunho.InicioVigencia);
  fraClassificacao.ConfigurarDataReferencia(FRascunho.InicioVigencia);

  // Sem as listas carregadas nao ha aba: o rascunho so permanece depois de todas as cargas.
  if not fraClassificacao.Carregar('') then
  begin
    FFalhaCarga := FalhaClassificacao;
    FreeAndNil(FRascunho);
    LimparCampos;
    Exit;
  end;
  if not fraEmpresas.CarregarInclusao then
  begin
    FFalhaCarga := FalhaEmpresas;
    FreeAndNil(FRascunho);
    LimparCampos;
    Exit;
  end;

  Result := True;
end;

function TfrmRegraFiscalIsCadastroFrame.PrepararAlteracao(
  const ARegra: RegraFiscalIsEtd): Boolean;
begin
  Result := False;
  if ARegra = nil then
    raise Exception.Create('A regra fiscal da alteração não foi informada.');

  FFalhaCarga := '';

  // A copia e assumida pela aba antes da carga, para que uma falha libere exatamente o rascunho desta preparacao.
  FreeAndNil(FRascunho);
  FRascunho := CopiarRegra(ARegra);

  LimparCampos;

  fraClassificacao.ConfigurarDataReferencia(FRascunho.InicioVigencia);

  // Um codigo fora do catalogo nao descarta a alteracao; a validacao da classificacao pertence ao dominio.
  if not fraClassificacao.Carregar(FRascunho.CClassTrib) then
  begin
    FFalhaCarga := FalhaClassificacao;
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
  Result := True;
end;

procedure TfrmRegraFiscalIsCadastroFrame.PreencherCampos;
begin
  edDescricao.Text := FRascunho.Descricao;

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

function TfrmRegraFiscalIsCadastroFrame.Salvar: Boolean;
begin
  Result := False;

  LimparValidacao;
  if not AplicarCamposAoRascunho then
    Exit;

  Result := Presenter.Salvar(FRascunho);
end;

function TfrmRegraFiscalIsCadastroFrame.AplicarCamposAoRascunho: Boolean;
begin
  Result := FRascunho <> nil;
  if not Result then
    Exit;

  FRascunho.CClassTrib := fraClassificacao.CodigoSelecionado;
  FRascunho.Descricao := Trim(edDescricao.Text);
  FRascunho.InicioVigencia := DateService.FromLocalToDateDef(edInicioVigencia.Text, 0);

  if ckFimVigencia.Checked then
    FRascunho.FimVigencia := DateNullable.Create(DateService.FromLocalToDateDef(edFimVigencia.Text, 0))
  else
    FRascunho.FimVigencia := DateNullable.NullInstance();

  FRascunho.EmpresasId := fraEmpresas.EmpresasSelecionadas;
end;

procedure TfrmRegraFiscalIsCadastroFrame.LimparCampos;
begin
  fraClassificacao.Limpar;
  edDescricao.Clear;
  edInicioVigencia.Clear;
  ckFimVigencia.Checked := False;
  edFimVigencia.Enabled := False;
  edFimVigencia.Clear;
  fraEmpresas.Limpar;

  LimparValidacao;
end;

procedure TfrmRegraFiscalIsCadastroFrame.LimparValidacao;
begin
  fraValidacao.Limpar;
end;

function TfrmRegraFiscalIsCadastroFrame.FalhaCarga: string;
begin
  Result := FFalhaCarga;
end;

function TfrmRegraFiscalIsCadastroFrame.HasPendingChanges: Boolean;
begin
  Result := FRascunho <> nil;
end;

function TfrmRegraFiscalIsCadastroFrame.TryFocus: Boolean;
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

procedure TfrmRegraFiscalIsCadastroFrame.ckFimVigenciaClick(Sender: TObject);
begin
  // Desmarcado significa fim de vigencia nulo: a mascara nao aceita edicao enquanto a data nao for informada.
  edFimVigencia.Enabled := ckFimVigencia.Checked;
end;

procedure TfrmRegraFiscalIsCadastroFrame.fraClassificacaoSaiu(Sender: TObject);
begin
  if Trim(edDescricao.Text) = '' then
    edDescricao.Text := Copy(UpperCase(fraClassificacao.DescricaoSelecionada), 1, 128);
end;

end.
