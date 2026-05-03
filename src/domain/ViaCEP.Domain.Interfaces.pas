unit ViaCEP.Domain.Interfaces;

interface

uses
  System.SysUtils,
  ViaCEP.Domain.Entities;

type
  IValidator<T> = interface
    ['{F52BB2C3-A938-47A7-8A4F-7EDFB9F1469A}']
    function Validate(const AValue: T): Boolean;
    function GetLastError: string;
  end;

  ICepGateway = interface
    ['{A775848C-76A5-48E7-A9BF-48DD68B3B991}']
    function BuscarEndereco(const ACep: string; out AEndereco: TEndereco): Boolean;
    function GetLastLog: string;
  end;

  IHistoricoRepository = interface
    ['{8F7399E9-5B67-4D51-820C-568424C0776B}']
    procedure Salvar(const AConsulta: TCepConsulta);
    procedure SalvarLote(const AConsultas: TArray<TCepConsulta>);
    function Listar: TArray<TCepConsulta>;
    function PesquisarPorCidade(const ACidade: string): TArray<TCepConsulta>;
  end;

  IConsultaCEPUseCase = interface
    ['{5327B752-74F4-43E0-9E33-B12F4056AF3B}']
    procedure Executar(
      const ACep: string;
      const AOnSucesso: TProc<TEndereco>;
      const AOnErro: TProc<string>;
      const AOnLog: TProc<string>);
    procedure Cancelar;
  end;

{$M+}
  TCsvExportFactory = reference to function(
    const ACaminhoDestino: string): TObject;
{$M-}

implementation

end.
