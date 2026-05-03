# ViaCEP Explorer

<p align="center">
  <img alt="Delphi" src="https://img.shields.io/badge/Delphi-11%20Alexandria-E62431?style=for-the-badge&logo=delphi&logoColor=white">
  <img alt="VCL" src="https://img.shields.io/badge/UI-VCL-2563EB?style=for-the-badge">
  <img alt="Firebird" src="https://img.shields.io/badge/Firebird-4%20Embedded-F97316?style=for-the-badge">
  <img alt="Tests" src="https://img.shields.io/badge/Tests-DUnitX%20%2B%20Delphi%20Mocks-16A34A?style=for-the-badge">
</p>

<p align="center">
  Aplicacao desktop VCL em Delphi 11 Alexandria para consulta de CEPs, historico local, exportacao CSV e fallback automatico entre ViaCEP e BrasilAPI.
</p>

---

## Visao Geral

O **ViaCEP Explorer** foi criado como projeto de referencia Delphi com arquitetura em camadas, injecao de dependencia com Spring4D, concorrencia com PPL, persistencia local em Firebird 4 Embedded e testes automatizados.

Principais recursos:

- Consulta CEPs em background sem travar a interface.
- Cancela automaticamente consultas anteriores ao iniciar uma nova.
- Usa ViaCEP como gateway primario e BrasilAPI como fallback.
- Mapeia JSON com RTTI e atributos customizados.
- Persiste historico em Firebird 4 Embedded com FireDAC.
- Insere registros em lote com Array DML.
- Pesquisa historico por cidade usando `CONTAINING`.
- Exporta historico para CSV com progresso e cancelamento.
- Inclui testes unitarios e testes de integracao.

## Stack

| Area | Tecnologia |
|---|---|
| Linguagem | Delphi 11 Alexandria |
| UI | VCL |
| DI | Spring4D 2.0 |
| Concorrencia | PPL, `TTask`, `ITask`, `TThread.Queue` |
| Banco local | Firebird 4 Embedded |
| Data access | FireDAC |
| HTTP | REST Client Library |
| JSON | `System.JSON` + RTTI |
| Testes | DUnitX + Delphi Mocks |

## Arquitetura

```mermaid
flowchart TB
  UI[Presentation<br/>Forms VCL] --> APP[Application<br/>Use cases e servicos]
  APP --> DOMAIN[Domain<br/>Entidades, interfaces e validadores]
  INFRA[Infrastructure<br/>HTTP, JSON, FireDAC] --> DOMAIN
  COMP[Composition Root<br/>Spring4D Registration] --> UI
  COMP --> APP
  COMP --> INFRA
  INFRA --> VIA[ViaCEP API]
  INFRA --> BRA[BrasilAPI]
  INFRA --> DB[(Firebird Embedded<br/>viacep.fdb)]
```

### Regra de dependencias

```text
presentation   -> application -> domain
infrastructure -> domain
composition    -> todas as camadas
```

## Estrutura

```text
ViaCEPExplorer/
|-- src/
|   |-- domain/
|   |-- application/
|   |-- infrastructure/
|   |-- presentation/
|   `-- composition/
|-- tests/
|-- ViaCEPExplorer.dpr
|-- ViaCEPExplorer.dproj
|-- ViaCEPExplorer.Tests.dproj
|-- ViaCEPExplorer.IntegrationTests.dproj
`-- README.md
```

## Dependencias

### Obrigatorias

1. **Delphi 11 Alexandria**
   - Projeto VCL desktop.
   - FireDAC, REST Client Library e DUnitX precisam estar disponiveis na instalacao.

2. **Spring4D 2.0**
   - Necessario para o container de injecao de dependencia.
   - Adicione ao Library Path do Delphi:

   ```text
   $(SPRING4D)\Source\Base
   $(SPRING4D)\Source\Core
   $(SPRING4D)\Source\Extensions
   ```

3. **Firebird 4.0 Embedded**
   - Necessario para criar e acessar `viacep.fdb`.
   - Copie para a pasta do executavel:

   ```text
   fbclient.dll
   firebird.conf
   firebird.msg
   plugins/
   intl/
   ```

### Para testes

4. **DUnitX**
   - Incluido no Delphi.
   - Usado pelos projetos `ViaCEPExplorer.Tests.dproj` e `ViaCEPExplorer.IntegrationTests.dproj`.

5. **Delphi Mocks**
   - Necessario para os testes com mocks.
   - Pode ser instalado via GetIt ou pelo repositorio da VSoft Technologies.

## Como Instalar

### 1. Abrir o projeto

Abra no Delphi:

```text
ViaCEPExplorer.dproj
```

### 2. Configurar Spring4D

No Delphi, acesse:

```text
Tools > Options > Language > Delphi > Library
```

Adicione os caminhos:

```text
$(SPRING4D)\Source\Base
$(SPRING4D)\Source\Core
$(SPRING4D)\Source\Extensions
```

Se preferir, configure `SPRING4D` como variavel de ambiente apontando para a pasta raiz do Spring4D.

### 3. Configurar Firebird Embedded

Compile o projeto uma vez para gerar a pasta de saida e copie os arquivos do Firebird Embedded para o mesmo diretorio do `.exe`.

Exemplo:

```text
Win32\Debug\
|-- ViaCEPExplorer.exe
|-- fbclient.dll
|-- firebird.conf
|-- firebird.msg
|-- plugins/
`-- intl/
```

Na primeira execucao, o banco sera criado automaticamente:

```text
viacep.fdb
```

### 4. Conferir Search Paths

Projeto principal:

```text
src\domain
src\application
src\infrastructure
src\presentation
src\composition
```

Testes unitarios:

```text
tests
src\domain
src\application
src\infrastructure
src\composition
```

Testes de integracao:

```text
tests
src\domain
src\infrastructure
```

## Como Executar

1. Abra `ViaCEPExplorer.dproj`.
2. Selecione `Win32` e `Debug`.
3. Pressione `F9`.
4. Digite um CEP valido.
5. Clique em **Buscar** ou pressione `Enter`.

Fluxo esperado:

```mermaid
sequenceDiagram
  actor User as Usuario
  participant Form as TFormMain
  participant UseCase as TConsultaCEPUseCase
  participant Gateway as TCepFallbackGateway
  participant Repo as THistoricoRepository
  participant DB as Firebird

  User->>Form: Digita CEP e busca
  Form->>UseCase: Executar
  UseCase->>UseCase: Cancela task anterior
  UseCase->>Gateway: BuscarEndereco
  Gateway->>Gateway: ViaCEP ou BrasilAPI
  UseCase->>Repo: Salvar
  Repo->>DB: INSERT HISTORICO
  UseCase->>Form: TThread.Queue OnSucesso
```

## Testes

### Unitarios

Abra e execute:

```text
ViaCEPExplorer.Tests.dproj
```

Cobertura prevista:

- Validacao de CEP.
- Mapper JSON com ViaCEP e BrasilAPI.
- Contratos de consulta.
- Contratos de repositorio.
- Exportacao CSV.

### Integracao

Abra e execute:

```text
ViaCEPExplorer.IntegrationTests.dproj
```

Requisitos:

- Firebird 4 Embedded disponivel.
- `fbclient.dll` acessivel pelo executavel de testes.

## Funcionalidades por Camada

| Camada | Responsabilidade |
|---|---|
| `domain` | Entidades, interfaces, atributos RTTI e validadores |
| `application` | Casos de uso, cancelamento, progresso e exportacao |
| `infrastructure` | HTTP gateways, fallback, mapper JSON e repositorio FireDAC |
| `presentation` | Forms VCL e callbacks para UI |
| `composition` | Registro de dependencias no Spring4D |

## Banco de Dados

Tabela criada automaticamente:

```sql
CREATE TABLE IF NOT EXISTS HISTORICO (
  ID INTEGER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
  CEP VARCHAR(9) CHARACTER SET UTF8 NOT NULL,
  LOGRADOURO VARCHAR(120) CHARACTER SET UTF8,
  COMPLEMENTO VARCHAR(120) CHARACTER SET UTF8,
  BAIRRO VARCHAR(120) CHARACTER SET UTF8,
  LOCALIDADE VARCHAR(120) CHARACTER SET UTF8,
  UF VARCHAR(2) CHARACTER SET UTF8,
  IBGE VARCHAR(20) CHARACTER SET UTF8,
  DDD VARCHAR(4) CHARACTER SET UTF8,
  DATA_CONSULTA TIMESTAMP NOT NULL
);
```

## APIs

| API | Uso |
|---|---|
| ViaCEP | Gateway primario |
| BrasilAPI | Fallback automatico |

O mapper usa atributos para suportar chaves diferentes:

```pascal
[JsonKey('logradouro')]
[JsonKeyAlt('street')]
Logradouro: string;
```

## Checklist de Ambiente

- [ ] Delphi 11 Alexandria instalado.
- [ ] Spring4D configurado no Library Path.
- [ ] Delphi Mocks instalado para testes.
- [ ] Firebird 4 Embedded copiado para a pasta do executavel.
- [ ] Projeto principal compila.
- [ ] Testes unitarios executam.
- [ ] Testes de integracao encontram `fbclient.dll`.

## Status do Projeto

| Item | Status |
|---|---|
| Aplicacao VCL | Implementada |
| Arquitetura em camadas | Implementada |
| DI com Spring4D | Implementada |
| ViaCEP + BrasilAPI fallback | Implementado |
| Firebird Embedded | Implementado |
| Exportacao CSV | Implementada |
| Testes unitarios | Estruturados |
| Testes de integracao | Estruturados |

---

<p align="center">
  Desenvolvido como projeto Delphi de referencia para arquitetura limpa, DI, concorrencia, RTTI e persistencia local.
</p>
