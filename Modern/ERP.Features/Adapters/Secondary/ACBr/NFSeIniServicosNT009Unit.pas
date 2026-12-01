// Delphi Rio
unit NFSeIniServicosNT009Unit;

interface

uses
  SysUtils,
  IConfigReaderAndWriterUnit,
  IMarcoFiscalVigenciaResolverUnit,
  INFSeIniServicosNT009Unit,
  FileConfigUnit;

type
  EIniServicosNFSe = class(Exception);

  TAcaoIniServicos = (aiNenhuma, aiRegenerar, aiAjustarProVersaoNT, aiExcluir);

  NFSeIniServicosNT009 = class(TInterfacedObject, INFSeIniServicosNT009)
  private
    FResolver: IMarcoFiscalVigenciaResolver;
    procedure ExcluirArquivo(const ArquivoIni: string);
    procedure RegenerarArquivo(const ArquivoIni, NomeRecurso: string;
      const Arquivo: FileConfig);
    procedure AjustarVersao(const Arquivo: FileConfig);
  public
    constructor Create(Resolver: IMarcoFiscalVigenciaResolver);

    function NT009VigenteEmProducao(const DataExecucao: TDate): Boolean;
    procedure Reconciliar(const ArquivoIni, NomeRecurso: string);

    class function Decidir(Vigente, Existe: Boolean;
      const Config: IConfigReader): TAcaoIniServicos;
  end;

implementation

uses
  Classes, Windows,
  IniConfigReaderAndWriterUnit,
  MarcoFiscalTypesUnit,
  MarcoFiscalConstantsUnit;

const
  SECAO_PADRAO_NACIONAL = 'PadraoNacional';
  CHAVE_PRO_VERSAO_NT   = 'ProVersaoNT';
  SECAO_MARCADOR        = 'HWDesktop';
  CHAVE_MARCADOR        = 'GravadoPeloERP';
  VERSAO_NT009          = '009.1.01';

  MENSAGEM_ATUALIZAR =
    'Não foi possível atualizar o arquivo "%s" necessário para a NFS-e Nacional (NT 009). ' +
    'Verifique se a pasta do sistema permite gravação e se o arquivo não está em uso. Detalhe: %s';

constructor NFSeIniServicosNT009.Create(Resolver: IMarcoFiscalVigenciaResolver);
begin
  inherited Create();
  FResolver := Resolver;
end;

function NFSeIniServicosNT009.NT009VigenteEmProducao(const DataExecucao: TDate): Boolean;
begin
  Result := FResolver.EstaAtiva(ChaveMarcoFiscal.Create(CHAVE_NFSE_NT009_CINDOP),
    AmbienteExecucao.Producao, DataExecucao);
end;

class function NFSeIniServicosNT009.Decidir(Vigente, Existe: Boolean;
  const Config: IConfigReader): TAcaoIniServicos;
var
  ProVersaoNT: string;
begin
  if not Vigente then
  begin
    if Existe then
      Result := aiExcluir
    else
      Result := aiNenhuma;
    Exit;
  end;

  if not Existe then
  begin
    Result := aiRegenerar;
    Exit;
  end;

  if Config.ReadString(SECAO_MARCADOR, CHAVE_MARCADOR) <> '1' then
  begin
    Result := aiRegenerar;
    Exit;
  end;

  ProVersaoNT := Config.ReadString(SECAO_PADRAO_NACIONAL, CHAVE_PRO_VERSAO_NT);
  if ProVersaoNT = '' then
    Result := aiRegenerar
  else if ProVersaoNT <> VERSAO_NT009 then
    Result := aiAjustarProVersaoNT
  else
    Result := aiNenhuma;
end;

procedure NFSeIniServicosNT009.Reconciliar(const ArquivoIni, NomeRecurso: string);
var
  Arquivo: FileConfig;
  Leitor: IConfigReader;
  Vigente: Boolean;
  Existe: Boolean;
  Acao: TAcaoIniServicos;
begin
  Vigente := NT009VigenteEmProducao(Date);
  Existe := FileExists(ArquivoIni);
  Arquivo := FileConfig.Create(ExtractFilePath(ArquivoIni), ExtractFileName(ArquivoIni));

  try
    Leitor := nil;
    if Vigente and Existe then
      Leitor := IniConfigReaderAndWriter.CreateForFile(Arquivo);

    Acao := Decidir(Vigente, Existe, Leitor);
    Leitor := nil;

    case Acao of
      aiExcluir:
        ExcluirArquivo(ArquivoIni);
      aiRegenerar:
        RegenerarArquivo(ArquivoIni, NomeRecurso, Arquivo);
      aiAjustarProVersaoNT:
        AjustarVersao(Arquivo);
    end;
  except
    on E: EInOutError do
      raise EIniServicosNFSe.CreateFmt(MENSAGEM_ATUALIZAR, [ArquivoIni, E.Message]);
    on E: EStreamError do
      raise EIniServicosNFSe.CreateFmt(MENSAGEM_ATUALIZAR, [ArquivoIni, E.Message]);
    on E: EResNotFound do
      raise EIniServicosNFSe.CreateFmt(MENSAGEM_ATUALIZAR, [ArquivoIni, E.Message]);
  end;
end;

procedure NFSeIniServicosNT009.ExcluirArquivo(const ArquivoIni: string);
var
  UltimoErro: Integer;
begin
  if SysUtils.DeleteFile(ArquivoIni) then
    Exit;

  UltimoErro := GetLastError();
  if not FileExists(ArquivoIni) then
    Exit;

  raise EIniServicosNFSe.CreateFmt(
    'Não foi possível excluir o arquivo "%s", que não deve existir antes da vigência da NT 009 da NFS-e ' +
    'Nacional. Verifique as permissões da pasta do sistema e se o arquivo não está em uso. Detalhe: %s',
    [ArquivoIni, SysErrorMessage(UltimoErro)]
  );
end;

procedure NFSeIniServicosNT009.RegenerarArquivo(const ArquivoIni, NomeRecurso: string;
  const Arquivo: FileConfig);
var
  Recurso: TResourceStream;
  Config: IniConfigReaderAndWriter;
begin
  Recurso := TResourceStream.Create(HInstance, NomeRecurso, RT_RCDATA);
  try
    Recurso.SaveToFile(ArquivoIni);
  finally
    Recurso.Free();
  end;

  Config := IniConfigReaderAndWriter.CreateForFile(Arquivo);
  try
    Config.WriteString(SECAO_MARCADOR, CHAVE_MARCADOR, '1');
    Config.WriteString(SECAO_PADRAO_NACIONAL, CHAVE_PRO_VERSAO_NT, VERSAO_NT009);
    Config.UpdateFile();
  finally
    Config.Free();
  end;
end;

procedure NFSeIniServicosNT009.AjustarVersao(const Arquivo: FileConfig);
var
  Config: IniConfigReaderAndWriter;
begin
  Config := IniConfigReaderAndWriter.CreateForFile(Arquivo);
  try
    Config.WriteString(SECAO_PADRAO_NACIONAL, CHAVE_PRO_VERSAO_NT, VERSAO_NT009);
    Config.UpdateFile();
  finally
    Config.Free();
  end;
end;

end.
