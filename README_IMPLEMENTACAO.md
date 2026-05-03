# Guia de Implementacao — ViaCEP Explorer

<p align="center">
  <img alt="Delphi" src="https://img.shields.io/badge/Delphi-11%20Alexandria-E62431?style=for-the-badge&logo=delphi&logoColor=white">
  <img alt="Architecture" src="https://img.shields.io/badge/Arquitetura-Camadas-2563EB?style=for-the-badge">
  <img alt="Spring4D" src="https://img.shields.io/badge/DI-Spring4D-16A34A?style=for-the-badge">
  <img alt="Firebird" src="https://img.shields.io/badge/Database-Firebird-F97316?style=for-the-badge">
</p>

<p align="center">
  Ordem profissional de implementacao do projeto, com o motivo tecnico de cada etapa e os cuidados para manter baixo acoplamento.
</p>

---

## Objetivo

Este documento explica **como implementar o ViaCEP Explorer do zero**, seguindo uma ordem segura e incremental.

A ideia central e construir de dentro para fora:

```text
domain -> application -> infrastructure -> composition -> presentation -> tests
```

Essa ordem reduz retrabalho, evita acoplamento prematuro com VCL/FireDAC e permite testar as regras principais antes de depender de HTTP, banco ou tela.

## Visao da Ordem

```mermaid
flowchart LR
  A[1. Estrutura] --> B[2. Domain]
  B --> C[3. Application]
  C --> D[4. Infrastructure]
  D --> E[5. Database]
  E --> F[6. Composition Root]
  F --> G[7. Presentation]
  G --> H[8. Logs]
  H --> I[9. Tests]
  I --> J[10. README e Operacao]
```

## 1. Criar a Estrutura do Projeto

**O que implementar**

```text
ViaCEPExplorer/
|-- src/
|   |-- domain/
|   |-- application/
|   |-- infrastructure/
|   |-- presentation/
|   `-- composition/
|-- tests/
|-- database/
|-- ViaCEPExplorer.dpr
`-- ViaCEPExplorer.dproj
```

**Por que fazer primeiro**

A estrutura deixa claro onde cada responsabilidade vive. Isso evita que regras de negocio sejam colocadas dentro de forms VCL ou que detalhes de banco vazem para a camada de aplicacao.

**Resultado esperado**

- Projeto Delphi abre no IDE.
- Pastas de producao, testes e banco separadas.
- Search Path preparado para cada camada.

## 2. Implementar o Domain

**Arquivos**

```text
src/domain/ViaCEP.Domain.Attributes.pas
src/domain/ViaCEP.Domain.Entities.pas
src/domain/ViaCEP.Domain.Interfaces.pas
src/domain/ViaCEP.Domain.Validators.pas
```

**O que implementar**

- `TEndereco`
- `TCepConsulta`
- `IValidator<T>`
- `ICepGateway`
- `IHistoricoRepository`
- `IConsultaCEPUseCase`
- `JsonKeyAttribute`
- `JsonKeyAltAttribute`
- `JsonIgnoreAttribute`
- `TCepValidator`

**Por que esta etapa vem antes**

O dominio define o vocabulário do projeto. Antes de decidir como chamar API, como salvar em Firebird ou como desenhar a tela, o sistema precisa saber o que e um endereco, uma consulta e quais contratos existem.

```mermaid
classDiagram
  class TEndereco {
    CEP
    Logradouro
    Bairro
    Localidade
    UF
    IsEmpty()
    ToDisplay()
  }

  class ICepGateway {
    BuscarEndereco()
    GetLastLog()
  }

  class IHistoricoRepository {
    Salvar()
    SalvarLote()
    Listar()
    PesquisarPorCidade()
  }

  class IConsultaCEPUseCase {
    Executar()
    Cancelar()
  }
```

**Decisao importante**

As interfaces ficam no dominio para que a aplicacao dependa de abstracoes, nao de classes concretas como `THTTPClient`, `TFDConnection` ou `TForm`.

## 3. Implementar a Application

**Arquivos**

```text
src/application/ViaCEP.App.ConsultaCEP.pas
src/application/ViaCEP.App.ExportacaoCSV.pas
```

**O que implementar**

- `TConsultaCEPUseCase`
- `TExportacaoCSVService`
- Cancelamento de consulta anterior.
- Execucao em background com `TTask.Run`.
- Retorno para UI com `TThread.Queue`.
- Exportacao CSV com progresso.

**Por que vem depois do Domain**

A camada de aplicacao orquestra casos de uso. Ela usa contratos do dominio e ainda nao sabe se a API sera ViaCEP, BrasilAPI, mock ou arquivo local.

Fluxo da consulta:

```mermaid
sequenceDiagram
  participant UI as Presentation
  participant UC as Use Case
  participant G as ICepGateway
  participant R as IHistoricoRepository

  UI->>UC: Executar(CEP)
  UC->>UC: Normalizar e validar
  UC->>G: BuscarEndereco
  G-->>UC: TEndereco
  UC->>R: Salvar
  UC-->>UI: OnSucesso / OnErro / OnLog
```

**Decisao importante**

O use case nao deve conhecer `TRESTClient`, `THTTPClient`, `TFDQuery` ou componentes VCL. Isso permite trocar infraestrutura sem alterar a regra de aplicacao.

## 4. Implementar Infrastructure HTTP

**Arquivos**

```text
src/infrastructure/ViaCEP.Infra.HttpGateway.pas
src/infrastructure/ViaCEP.Infra.BrasilApiGateway.pas
src/infrastructure/ViaCEP.Infra.FallbackGateway.pas
src/infrastructure/ViaCEP.Infra.JsonMapper.pas
```

**O que implementar**

- Gateway ViaCEP.
- Gateway BrasilAPI.
- Fallback ViaCEP -> BrasilAPI.
- Mapper JSON com RTTI e atributos.
- Log de integracao com URL, status HTTP e resposta JSON.

**Por que vem depois da Application**

A infraestrutura e detalhe externo. Ela implementa as interfaces que a aplicacao ja espera.

```mermaid
flowchart TB
  UC[TConsultaCEPUseCase] --> I[ICepGateway]
  I --> FB[TCepFallbackGateway]
  FB --> V[TCepHttpGateway<br/>ViaCEP]
  FB --> B[TBrasilApiGateway<br/>BrasilAPI]
  V --> M[TCepJsonMapper]
  B --> M
```

**Decisao importante**

O mapper usa atributos para evitar `if API = ViaCEP` ou `if API = BrasilAPI` espalhados pelo codigo.

Exemplo:

```pascal
[JsonKey('logradouro')]
[JsonKeyAlt('street')]
Logradouro: string;
```

## 5. Criar o Banco Firebird

**Pasta**

```text
database/
```

**Arquivos**

```text
database/create_viacep_firebird.sql
database/check_viacep_firebird.sql
database/list_historico_firebird.sql
database/viacep.fdb
```

**O que implementar**

- Banco `viacep.fdb`.
- Tabela `HISTORICO`.
- Primary key.
- Generator `GEN_HISTORICO_ID`.
- Trigger `BI_HISTORICO`.
- Scripts de verificacao.

**Por que usar script SQL**

O script torna a criacao do banco repetivel. Se o banco for apagado, recriado ou movido, o processo continua documentado e reproduzivel.

Com Firebird 2.5:

```text
GENERATOR + TRIGGER
```

Com Firebird 4:

```text
GENERATED BY DEFAULT AS IDENTITY
```

Neste projeto foi usado o modelo com generator e trigger porque o `isql.exe` encontrado no computador e Firebird 2.5.

**Comando de criacao**

```powershell
& 'C:\Program Files (x86)\Firebird\Firebird_2_5\bin\isql.exe' -i database\create_viacep_firebird.sql
```

**Comando de verificacao**

```powershell
& 'C:\Program Files (x86)\Firebird\Firebird_2_5\bin\isql.exe' -q -i database\list_historico_firebird.sql
```

## 6. Implementar Repository FireDAC

**Arquivo**

```text
src/infrastructure/ViaCEP.Infra.Repository.pas
```

**O que implementar**

- `THistoricoRepository`.
- `Salvar`.
- `SalvarLote`.
- `Listar`.
- `PesquisarPorCidade`.
- Parametros explicitos com `TFDQuery`.
- `AutoCommit` e commit apos insert.

**Por que nao usar SQL direto no Form**

O form deve cuidar da interacao com o usuario. O repositorio concentra detalhes de banco, SQL, parametros, charset e FireDAC.

```mermaid
flowchart LR
  UI[Form] --> UC[Use Case]
  UC --> Repo[IHistoricoRepository]
  Repo --> FD[THistoricoRepository<br/>FireDAC]
  FD --> DB[(viacep.fdb)]
```

**Decisao importante**

O `TFDConnection` e criado na composition root e entregue ao repositorio. Isso evita forms criando conexoes e reduz duplicacao de configuracao.

## 7. Implementar Composition Root

**Arquivo**

```text
src/composition/ViaCEP.Composition.Registration.pas
```

**O que implementar**

- Registro do `ICepGateway`.
- Registro do `IHistoricoRepository`.
- Registro do `IValidator<string>`.
- Registro do `IConsultaCEPUseCase`.
- Criacao da conexao Firebird.

**Por que a composition root existe**

E o unico lugar onde classes concretas sao ligadas a interfaces.

Sem ela, cada form ou service teria que saber como criar gateways, repositorios e validadores.

```mermaid
flowchart TB
  CR[Composition Root] --> I1[ICepGateway]
  CR --> I2[IHistoricoRepository]
  CR --> I3[IValidator string]
  CR --> I4[IConsultaCEPUseCase]
```

**Decisao importante**

Nesta implementacao, alguns registros usam factory explicita para evitar incompatibilidades entre versoes do Spring4D.

## 8. Implementar Presentation VCL

**Arquivos**

```text
src/presentation/ViaCEP.View.Main.pas
src/presentation/ViaCEP.View.Historico.pas
```

**O que implementar**

- Campo de CEP.
- Botao Buscar.
- Botao Historico.
- Resultado da consulta.
- Memo de log de integracao.
- Tela de historico.
- Filtro por cidade.
- Exportacao CSV.
- Demo de insercao em lote.

**Por que vem depois da composition**

A tela nao deve montar dependencias manualmente. Ela resolve o use case pelo container e chama o caso de uso.

```text
Form -> IConsultaCEPUseCase -> ICepGateway / IHistoricoRepository
```

**Decisao importante**

Toda atualizacao de UI vinda de background deve passar por `TThread.Queue`.

## 9. Adicionar Log de Integracao na Tela

**O que registrar**

- Clique no botao Buscar.
- CEP normalizado.
- URL chamada.
- Status HTTP.
- Corpo JSON retornado.
- Inicio do salvamento no Firebird.
- Sucesso ou erro FireDAC.

**Por que isso e importante**

Durante integracao, erros podem acontecer em varias camadas:

- HTTP.
- JSON.
- Mapper RTTI.
- Container DI.
- FireDAC.
- Firebird.

O log em tela mostra onde o fluxo parou sem depender do debugger.

Exemplo de log:

```text
13:40:28.500 Botao Buscar acionado.
13:40:28.501 Iniciando consulta. CEP normalizado: 37545000
ViaCEP request: https://viacep.com.br/ws/37545000/json/
ViaCEP status: 200 OK
ViaCEP response:
{ ... }
13:40:28.973 Salvando historico no Firebird...
13:40:29.010 Historico salvo com sucesso.
```

## 10. Implementar Testes

**Arquivos**

```text
tests/ViaCEP.Tests.Validators.pas
tests/ViaCEP.Tests.JsonMapper.pas
tests/ViaCEP.Tests.ConsultaCEP.pas
tests/ViaCEP.Tests.Repository.pas
tests/ViaCEV.Tests.ExportacaoCSV.pas
tests/ViaCEP.Tests.Infra.FirebirdFixture.pas
tests/ViaCEP.Tests.Integration.Repository.pas
```

**Ordem recomendada**

1. Testar `TCepValidator`.
2. Testar `TCepJsonMapper`.
3. Testar use case com mocks.
4. Testar repository com banco real.
5. Testar exportacao CSV.

**Por que essa ordem**

Comeca com testes rapidos e deterministas. Depois avanca para integracao com Firebird, que depende de ambiente externo.

```mermaid
flowchart LR
  U[Unitarios<br/>rapidos] --> M[Mocks]
  M --> I[Integracao<br/>Firebird real]
```

## 11. Atualizar README e Documentacao

**Arquivos**

```text
README.md
README_IMPLEMENTACAO.md
```

**O que documentar**

- Stack.
- Dependencias.
- Como instalar Spring4D.
- Como criar banco com `isql`.
- Como executar app.
- Como executar testes.
- Como verificar dados no Firebird.
- Fluxos internos.

**Por que documentar no final**

Depois que o projeto roda, a documentacao reflete o estado real. Antes disso, o README tende a ficar teorico e desatualizado.

## Checklist Final

- [ ] Projeto compila no Delphi.
- [ ] Spring4D esta no Search Path.
- [ ] FireDAC encontra `FireDAC.Stan.Async`.
- [ ] Banco `database\viacep.fdb` existe.
- [ ] `HISTORICO` existe no Firebird.
- [ ] Aplicacao mostra resposta JSON em tela.
- [ ] Consulta salva no banco.
- [ ] Historico lista os registros.
- [ ] Script `list_historico_firebird.sql` confirma os registros.

## Fluxo Completo Final

```mermaid
sequenceDiagram
  actor U as Usuario
  participant F as TFormMain
  participant UC as TConsultaCEPUseCase
  participant G as TCepFallbackGateway
  participant API as ViaCEP / BrasilAPI
  participant R as THistoricoRepository
  participant DB as Firebird

  U->>F: Informa CEP e clica Buscar
  F->>UC: Executar
  UC->>UC: Normaliza e valida CEP
  UC->>G: BuscarEndereco
  G->>API: HTTP GET
  API-->>G: JSON
  G-->>UC: TEndereco + log
  UC->>F: Log da resposta
  UC->>R: Salvar consulta
  R->>DB: INSERT HISTORICO
  DB-->>R: Commit
  UC-->>F: Resultado final
```

---

<p align="center">
  Implementacao incremental, rastreavel e preparada para manutencao.
</p>
