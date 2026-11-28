unit PresenterCadastroBase;

interface

uses
  Classes, SysUtils, PresenterAutorizacao;

type
  TPresenterCadastroBase  = class(TPresenterAutorizacao)
  public
    // Quem prepara na abertura da aba sobrescreve; o padrão falha fechado.
    function PrepararInclusao: Boolean; virtual;
    function PrepararAlteracao(const AId: string): Boolean; virtual;
  end;

implementation

function TPresenterCadastroBase.PrepararInclusao: Boolean;
begin
  Result := False;
end;

function TPresenterCadastroBase.PrepararAlteracao(const AId: string): Boolean;
begin
  Result := False;
end;

end.