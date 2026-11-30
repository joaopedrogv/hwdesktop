unit OperacaoFiscalIsCadastroFrame;

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.StdCtrls, Vcl.Mask,
  Vcl.ComCtrls, Vcl.Buttons, CadastroEditorFrame, EditorCadastro, OperacoesFiscaisIsCadastroView,
  OperacoesFiscaisIsCadastroPresenter, DateTimeServiceUnit, StringNullableUnit,
  DateAndTimeNullableUnit, OperacaoFiscalIsEtdUnit, OperacaoFiscalIbsCbsCondicaoEtdUnit,
  SeletorEntidadeFrame, RegraFiscalSelecaoFrame, EmpresaChecklistFrame, ValidationPanelFrame,
  CondicoesOperacaoFiscalIsFrame;

type
  TfrmOperacaoFiscalIsCadastroFrame = class(TfrmCadastroEditor, IOperacoesFiscaisIsCadastroView)
    pcSecoes: TPageControl;
    tsCadastro: TTabSheet;
    lblOperacaoInterna: TLabel;
    fraOperacaoInterna: TfrmSeletorEntidadeFrame;
    lblGrupoFiscal: TLabel;
    fraGrupoFiscal: TfrmSeletorEntidadeFrame;
    lblRegraFiscal: TLabel;
    fraRegraFiscal: TfrmRegraFiscalSelecaoFrame;
    lblInicioVigencia: TLabel;
    edInicioVigencia: TMaskEdit;
    lblFimVigencia: TLabel;
    edFimVigencia: TMaskEdit;
    ckFimVigencia: TCheckBox;
    lblEmpresas: TLabel;
    fraEmpresas: TfrmEmpresaChecklistFrame;
    tsCondicoes: TTabSheet;
    lblEscopo: TLabel;
    fraCondicoes: TfrmCondicoesOperacaoFiscalIsFrame;
    btnVerificarCondicoes: TSpeedButton;
    procedure ckFimVigenciaClick(Sender: TObject);
    procedure btnVerificarCondicoesClick(Sender: TObject);
  private
    // A alteracao recebe uma copia independente do registro carregado; o frame libera o rascunho ao ser destruido,
    // junto com a aba.
    FRascunho: OperacaoFiscalIsEtd;
    // Motivo da ultima carga que falhou; cada preparacao reinicia o valor.
    FFalhaCarga: string;
    function GetPresenter: TOperacoesFiscaisIsCadastroPresenter;
    // Nao valida nem grava: normalizacao e validacao pertencem ao dominio, a gravacao ao apresentador.
    function AplicarCamposAoRascunho: Boolean;
    // Nao libera o rascunho, que pertence ao ciclo da aba.
    procedure LimparCampos;
    procedure LimparValidacao;
    function CopiarCondicoes(
      const ACondicoes: OperacaoFiscalIbsCbsCondicaoEtdArray): OperacaoFiscalIbsCbsCondicaoEtdArray;
    function CopiarOperacao(const AOperacao: OperacaoFiscalIsEtd): OperacaoFiscalIsEtd;
    function CarregarSeletores(const AOperacao: OperacaoFiscalIsEtd): Boolean;
    procedure PreencherVigencias(const AOperacao: OperacaoFiscalIsEtd);
    procedure AtualizarEscopo;
    procedure GrupoFiscalAlterado(Sender: TObject);

    property Presenter: TOperacoesFiscaisIsCadastroPresenter read GetPresenter;
  public
    constructor Create(AOwner: TComponent; const AHost: IEditorCadastroHost); override;
    destructor Destroy; override;
    // A composicao entrega o apresentador ao frame, que passa a libera-lo.
    procedure ConfigurarPresenter(APresenter: TOperacoesFiscaisIsCadastroPresenter);
    function PrepararInclusao: Boolean;
    // A entidade recebida nao e assumida: o frame guarda uma copia propria, com empresas e valores de condicao
    // independentes. Um vinculo que a carga nao devolve interrompe a preparacao, para nao perde-lo em silencio.
    function PrepararAlteracao(const AOperacao: OperacaoFiscalIsEtd): Boolean;
    // Motivo da ultima falha de preparacao; a consulta o inclui no aviso unico da aba descartada.
    function FalhaCarga: string;
    function HasPendingChanges: Boolean; override;
    function TryFocus: Boolean; override;
    procedure ExibirAnaliseCondicoes(const AResumo, ARelatorio: string);
  protected
    function Salvar: Boolean; override;
  end;

implementation

{$R *.dfm}

uses
  AnaliseCondicoesForm;

const
  // Identificacao das cargas que interrompem a preparacao da aba.
  FalhaOperacaoInterna = 'Operação Interna';
  FalhaGrupoFiscal = 'Grupo Fiscal';
  FalhaRegraFiscal = 'Regra Fiscal';
  FalhaEmpresas = 'Empresas';

constructor TfrmOperacaoFiscalIsCadastroFrame.Create(AOwner: TComponent; const AHost: IEditorCadastroHost);
begin
  inherited Create(AOwner, AHost);

  // A base carrega o DFM antes deste trecho, portanto as opcoes das condicoes podem ser montadas aqui.
  fraCondicoes.CarregarOpcoes;

  // O rotulo de escopo acompanha apenas a escolha do usuario: a carga e a limpeza do seletor nao notificam.
  fraGrupoFiscal.OnSelecaoAlterada := GrupoFiscalAlterado;

  fraValidacao.Bind('OperacaoInternaId', fraOperacaoInterna.ControleEdicao, '');
  fraValidacao.Bind('GrupoFiscalId', fraGrupoFiscal.ControleEdicao, '');
  fraValidacao.Bind('RegraFiscalId', fraRegraFiscal.ControleEdicao, '');
  fraValidacao.Bind('InicioVigencia', edInicioVigencia, '');
  fraValidacao.Bind('FimVigencia', edFimVigencia, '');

  // O erro de Condicoes leva o foco ao primeiro checklist, que fica na sub-aba Condicoes.
  fraValidacao.Bind('Condicoes', fraCondicoes.ControleFoco, '');

  pcSecoes.ActivePage := tsCadastro;
end;

destructor TfrmOperacaoFiscalIsCadastroFrame.Destroy;
begin
  FreeAndNil(FRascunho);
  inherited;
end;

procedure TfrmOperacaoFiscalIsCadastroFrame.ConfigurarPresenter(
  APresenter: TOperacoesFiscaisIsCadastroPresenter);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador do cadastro de Operações Fiscais de IS não foi informado.');

  AssociarPresenter(APresenter);
end;

function TfrmOperacaoFiscalIsCadastroFrame.GetPresenter: TOperacoesFiscaisIsCadastroPresenter;
begin
  Result := TOperacoesFiscaisIsCadastroPresenter(PresenterCadastro);
end;

function TfrmOperacaoFiscalIsCadastroFrame.CopiarCondicoes(
  const ACondicoes: OperacaoFiscalIbsCbsCondicaoEtdArray): OperacaoFiscalIbsCbsCondicaoEtdArray;
var
  I: Integer;
begin
  SetLength(Result, Length(ACondicoes));
  for I := 0 to High(ACondicoes) do
    // A aba edita um conjunto proprio: os valores nao compartilham o array de origem.
    Result[I] := OperacaoFiscalIbsCbsCondicaoEtd.Create(
      ACondicoes[I].Atributo, Copy(ACondicoes[I].Valores, 0, Length(ACondicoes[I].Valores)));
end;

function TfrmOperacaoFiscalIsCadastroFrame.CopiarOperacao(
  const AOperacao: OperacaoFiscalIsEtd): OperacaoFiscalIsEtd;
begin
  // A entidade nao possui Clone: a copia usa o construtor completo e substitui os arrays por copias independentes.
  Result := OperacaoFiscalIsEtd.Create(
    AOperacao.Id, AOperacao.OperacaoInternaId, AOperacao.RegraFiscalId,
    AOperacao.GrupoFiscalId, AOperacao.InicioVigencia, AOperacao.FimVigencia,
    AOperacao.DataCadastro, AOperacao.DataAlteracao, AOperacao.Ativo,
    Copy(AOperacao.EmpresasId, 0, Length(AOperacao.EmpresasId)));

  Result.OperacaoInternaDescricao := AOperacao.OperacaoInternaDescricao;
  Result.GrupoFiscalDescricao := AOperacao.GrupoFiscalDescricao;
  Result.RegraFiscalDescricao := AOperacao.RegraFiscalDescricao;
  Result.Condicoes := CopiarCondicoes(AOperacao.Condicoes);
end;

function TfrmOperacaoFiscalIsCadastroFrame.CarregarSeletores(
  const AOperacao: OperacaoFiscalIsEtd): Boolean;
begin
  Result := False;

  if not fraOperacaoInterna.Carregar(AOperacao.OperacaoInternaId) then
  begin
    FFalhaCarga := FalhaOperacaoInterna;
    Exit;
  end;
  // Grupo Fiscal vazio e uma selecao valida e volta para a opcao vazia.
  if not fraGrupoFiscal.Carregar(AOperacao.GrupoFiscalId.ToText('')) then
  begin
    FFalhaCarga := FalhaGrupoFiscal;
    Exit;
  end;
  if not fraRegraFiscal.Carregar(AOperacao.RegraFiscalId) then
  begin
    FFalhaCarga := FalhaRegraFiscal;
    Exit;
  end;

  if not fraEmpresas.CarregarAlteracao(AOperacao.EmpresasId) then
  begin
    FFalhaCarga := FalhaEmpresas;
    Exit;
  end;

  Result := True;
end;

procedure TfrmOperacaoFiscalIsCadastroFrame.PreencherVigencias(
  const AOperacao: OperacaoFiscalIsEtd);
begin
  // O inicio e obrigatorio: uma data zerada permanece em branco e o dominio reporta o campo em vez de a tela inventar
  // um valor.
  if AOperacao.InicioVigencia > 0 then
    edInicioVigencia.Text := DateService.ParseLocal(AOperacao.InicioVigencia)
  else
    edInicioVigencia.Clear;

  // O fim nulo desabilita a mascara: o painel de validacao pula o campo e a marcacao e a unica forma de informar a
  // data.
  ckFimVigencia.Checked := not AOperacao.FimVigencia.IsNull;
  edFimVigencia.Enabled := ckFimVigencia.Checked;
  if AOperacao.FimVigencia.IsNull then
    edFimVigencia.Clear
  else
    edFimVigencia.Text := DateService.ParseLocal(AOperacao.FimVigencia.Value);
end;

procedure TfrmOperacaoFiscalIsCadastroFrame.AtualizarEscopo;
begin
  if fraGrupoFiscal.IdSelecionado = '' then
    lblEscopo.Caption := 'Escopo: Padrão (sem Grupo Fiscal)'
  else
    lblEscopo.Caption := 'Escopo: Grupo Fiscal ' + fraGrupoFiscal.TextoSelecionado;
end;

procedure TfrmOperacaoFiscalIsCadastroFrame.GrupoFiscalAlterado(Sender: TObject);
begin
  AtualizarEscopo;
end;

procedure TfrmOperacaoFiscalIsCadastroFrame.ckFimVigenciaClick(Sender: TObject);
begin
  // Desmarcado significa fim de vigencia nulo: a mascara nao aceita edicao enquanto a data nao for informada.
  edFimVigencia.Enabled := ckFimVigencia.Checked;
end;

function TfrmOperacaoFiscalIsCadastroFrame.PrepararInclusao: Boolean;
begin
  Result := False;
  FFalhaCarga := '';

  FreeAndNil(FRascunho);
  LimparCampos;

  // Sem as listas carregadas nao ha aba: o apresentador apresenta o motivo registrado aqui e o rascunho so nasce depois
  // de todas as cargas.
  if not fraOperacaoInterna.Carregar('') then
  begin
    FFalhaCarga := FalhaOperacaoInterna;
    Exit;
  end;
  if not fraGrupoFiscal.Carregar('') then
  begin
    FFalhaCarga := FalhaGrupoFiscal;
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

  FRascunho := OperacaoFiscalIsEtd.Create;
  edInicioVigencia.Text := DateService.ParseLocal(FRascunho.InicioVigencia);
  Result := True;
end;

function TfrmOperacaoFiscalIsCadastroFrame.PrepararAlteracao(
  const AOperacao: OperacaoFiscalIsEtd): Boolean;
begin
  Result := False;
  if AOperacao = nil then
    raise Exception.Create('A operação fiscal da alteração não foi informada.');

  FFalhaCarga := '';

  // A copia e assumida pela aba antes da carga, para que uma falha libere exatamente o rascunho desta preparacao.
  FreeAndNil(FRascunho);
  FRascunho := CopiarOperacao(AOperacao);

  LimparCampos;

  // Um identificador ausente devolve False e descarta a preparacao, em vez de apagar o vinculo em silencio.
  if not CarregarSeletores(FRascunho) then
  begin
    FreeAndNil(FRascunho);
    LimparCampos;
    Exit;
  end;

  PreencherVigencias(FRascunho);
  fraCondicoes.Preencher(FRascunho.Condicoes);
  AtualizarEscopo;
  Result := True;
end;

function TfrmOperacaoFiscalIsCadastroFrame.Salvar: Boolean;
begin
  Result := False;

  LimparValidacao;
  if not AplicarCamposAoRascunho then
    Exit;

  Result := Presenter.Salvar(FRascunho);
end;

function TfrmOperacaoFiscalIsCadastroFrame.AplicarCamposAoRascunho: Boolean;
begin
  Result := FRascunho <> nil;
  if not Result then
    Exit;

  FRascunho.OperacaoInternaId := fraOperacaoInterna.IdSelecionado;
  FRascunho.RegraFiscalId := fraRegraFiscal.IdSelecionado;

  // A opcao vazia do Grupo Fiscal volta a ser vinculo nulo.
  if fraGrupoFiscal.IdSelecionado = '' then
    FRascunho.GrupoFiscalId := StringNullable.NullInstance()
  else
    FRascunho.GrupoFiscalId := StringNullable.CreateOrNull(fraGrupoFiscal.IdSelecionado);

  // Data incompleta vira zero e o dominio reporta o campo; a tela nao corrige o que foi digitado.
  FRascunho.InicioVigencia := DateService.FromLocalToDateDef(edInicioVigencia.Text, 0);

  if ckFimVigencia.Checked then
    FRascunho.FimVigencia := DateNullable.Create(DateService.FromLocalToDateDef(edFimVigencia.Text, 0))
  else
    FRascunho.FimVigencia := DateNullable.NullInstance();

  FRascunho.EmpresasId := fraEmpresas.EmpresasSelecionadas;
  FRascunho.Condicoes := fraCondicoes.Condicoes;

  FRascunho.OperacaoInternaDescricao := fraOperacaoInterna.TextoSelecionado;
  if fraGrupoFiscal.IdSelecionado = '' then
    FRascunho.GrupoFiscalDescricao := ''
  else
    FRascunho.GrupoFiscalDescricao := fraGrupoFiscal.TextoSelecionado;
  FRascunho.RegraFiscalDescricao := fraRegraFiscal.TextoSelecionado;
end;

procedure TfrmOperacaoFiscalIsCadastroFrame.LimparCampos;
begin
  fraOperacaoInterna.Limpar;
  fraGrupoFiscal.Limpar;
  fraRegraFiscal.Limpar;

  edInicioVigencia.Clear;
  ckFimVigencia.Checked := False;
  edFimVigencia.Enabled := False;
  edFimVigencia.Clear;

  fraEmpresas.Limpar;
  fraCondicoes.Limpar;

  // A limpeza nao notifica o seletor de grupo: o rotulo e atualizado aqui.
  AtualizarEscopo;
  pcSecoes.ActivePage := tsCadastro;
  LimparValidacao;
end;

procedure TfrmOperacaoFiscalIsCadastroFrame.LimparValidacao;
begin
  fraValidacao.Limpar;
end;

function TfrmOperacaoFiscalIsCadastroFrame.FalhaCarga: string;
begin
  Result := FFalhaCarga;
end;

function TfrmOperacaoFiscalIsCadastroFrame.HasPendingChanges: Boolean;
begin
  Result := FRascunho <> nil;
end;

function TfrmOperacaoFiscalIsCadastroFrame.TryFocus: Boolean;
begin
  Result := fraValidacao.FocarPrimeiroErro;
  if Result then
    Exit;

  // Sem erro vinculado, a operacao interna continua sendo o primeiro campo.
  pcSecoes.ActivePage := tsCadastro;
  Result := False;
  if fraOperacaoInterna.ControleEdicao.CanFocus then
  begin
    fraOperacaoInterna.ControleEdicao.SetFocus;
    Result := True;
  end;
end;

procedure TfrmOperacaoFiscalIsCadastroFrame.btnVerificarCondicoesClick(Sender: TObject);
begin
  if not AplicarCamposAoRascunho then
    Exit;
  Presenter.AnalisarCondicoes(FRascunho);
end;

procedure TfrmOperacaoFiscalIsCadastroFrame.ExibirAnaliseCondicoes(const AResumo, ARelatorio: string);
var
  Dialogo: TfrmAnaliseCondicoes;
begin
  Dialogo := TfrmAnaliseCondicoes.Create(nil);
  try
    Dialogo.Configure(AResumo, ARelatorio);
    Dialogo.ShowModal;
  finally
    Dialogo.Free;
  end;
end;

end.
