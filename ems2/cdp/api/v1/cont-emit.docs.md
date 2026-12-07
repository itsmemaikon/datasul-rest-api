# API Contatos do Emitente

![Módulo](https://img.shields.io/badge/m%C3%B3dulo-EMS2%2FCDP-blue)
![Status](https://img.shields.io/badge/status-Est%C3%A1vel-brightgreen)
![Versão](https://img.shields.io/badge/vers%C3%A3o-v1-lightgrey)
![Release Datasul](https://img.shields.io/badge/release%20Datasul-12.1.2307.17-orange)

> [!IMPORTANT]
> **Release validada: TOTVS Datasul 12.1.2307.17.** O uso desta API em uma release anterior ou posterior requer a validação das tabelas, dos campos e das demais estruturas de banco utilizadas pela implementação.

## 📋 Descrição

A API **Contatos do Emitente** disponibiliza serviços para consulta e manutenção dos contatos vinculados aos emitentes do módulo **EMS2/CDP** do TOTVS Datasul.

Por meio desta API é possível:

- Consultar contatos com paginação e filtros.
- Consultar um contato pelo identificador interno.
- Cadastrar um contato para um emitente.
- Alterar os dados de um contato existente.
- Excluir um contato.

---

## ℹ️ Informações gerais

| Item | Valor |
|---|---|
| Módulo Datasul | EMS2/CDP |
| Camada | EMS2 |
| Versão da API | v1 |
| Release do Datasul validada | **12.1.2307.17** |
| Autor / Mantenedor | Maikon Lopes |
| Tabela principal | `cont-emit` |
| Arquivo endpoint | `api/v1/cont-emit.p` |
| Arquivo handler | `api/v1/cd0401b.p` |
| Arquivo de estruturas | `api/v1/cont-emit.i` |

> **Compatibilidade:** esta API foi validada no TOTVS Datasul **12.1.2307.17**. Para utilizá-la em uma release anterior ou posterior, verifique especialmente a existência e a compatibilidade da tabela `cont-emit`, de seus campos e dos programas chamados pela implementação.

---

## 🌐 Endpoint base

```text
{{BASE_URL}}cdp/v1/cont-emit
```

---

## 🔐 Autenticação

Esta API utiliza **HTTP Basic Auth**.

| Variável Postman | Descrição |
|---|---|
| `{{USERNAME}}` | Usuário Datasul |
| `{{PASSWORD}}` | Senha do usuário |

---

## 📑 Sumário de endpoints

| Método | Caminho | Descrição |
|---|---|---|
| `GET` | `/cont-emit` | Consulta contatos (lista paginada) |
| `GET` | `/cont-emit/{id}` | Consulta um contato pelo identificador |
| `POST` | `/cont-emit` | Cadastra um contato |
| `PUT` | `/cont-emit/{id}` | Atualiza um contato |
| `DELETE` | `/cont-emit/{id}` | Exclui um contato |

---

# Endpoints

## GET `/cont-emit`

### Consulta contatos do emitente

Retorna uma lista paginada de contatos cadastrados na tabela `cont-emit`.

### Parâmetros

| Parâmetro | Local | Tipo | Obrigatório | Descrição |
|---|---|---|---|---|
| page | query | Integer | Não | Página atual da consulta |
| pageSize | query | Integer | Não | Quantidade de registros por página |
| emitente | query | Integer | Não | Código do emitente |
| sequencia | query | Integer | Não | Sequência do contato no emitente |
| nome | query | String | Não | Nome do contato |
| cargo | query | String | Não | Cargo do contato |
| area | query | String | Não | Área do contato |
| cgc | query | String | Não | CPF/CNPJ associado ao contato |
| search | query | String | Não | Pesquisa textual em emitente, nome, cargo, área e CGC |
| quickSearch | query | String | Não | Alternativa ao parâmetro `search` |

### Exemplo de requisição

```http
GET {{BASE_URL}}cdp/v1/cont-emit?page=1&pageSize=20&emitente=2769
```

### Resposta

**HTTP 200**

```json
{
    "total": 1,
    "hasNext": false,
    "items": [
        {
            "emitente": 2769,
            "sequencia": 10,
            "nome": "Pessoa de Contato",
            "cargo": "Recepcionista",
            "area": "Recepção",
            "cgc": "00000000012",
            "telefone": "47 3400-0000",
            "ramalTelefone": "0000",
            "telefax": "47 3400-0001",
            "ramalTelefax": "0001",
            "email": "contato@example.com.br",
            "observacao": "Contato cadastrado pela API",
            "codAplicacao": 1,
            "desAplicacao": "Contato",
            "id": 9840261
        }
    ]
}
```

### Possíveis erros

| HTTP Status | ErrorNumber | Situação |
|---|---|---|
| 400 | - | Parâmetro de filtro inválido |
| 500 | - | Erro interno durante a consulta |

---

## GET `/cont-emit/{id}`

### Consulta contato por identificador

Retorna um contato por seu RECID interno.

### Parâmetros

| Parâmetro | Local | Tipo | Obrigatório | Descrição |
|---|---|---|---|---|
| id | path | Integer | Sim | Identificador interno do contato |

### Exemplo de requisição

```http
GET {{BASE_URL}}cdp/v1/cont-emit/9840261
```

### Resposta

**HTTP 200**

```json
{
    "emitente": 2769,
    "sequencia": 10,
    "nome": "Pessoa de Contato",
    "cargo": "Recepcionista",
    "area": "Recepção",
    "cgc": "00000000012",
    "telefone": "47 3400-0000",
    "ramalTelefone": "0000",
    "telefax": "47 3400-0001",
    "ramalTelefax": "0001",
    "email": "contato@example.com.br",
    "observacao": "Contato cadastrado pela API",
    "codAplicacao": 1,
    "desAplicacao": "Contato",
    "id": 9840261
}
```

### Possíveis erros

| HTTP Status | ErrorNumber | Situação |
|---|---|---|
| 404 | 2 | Contato não encontrado para o identificador informado |

---

## POST `/cont-emit`

### Cadastra um contato

Cadastra um contato para o emitente informado. A sequência é calculada automaticamente pela API, em intervalos de 10.

### Corpo da requisição

```json
{
    "emitente": 2769,
    "nome": "Pessoa de Contato",
    "area": "Recepção",
    "cargo": "Recepcionista",
    "telefone": "47 3400-0000",
    "ramalTelefone": "0000",
    "telefax": "47 3400-0001",
    "ramalTelefax": "0001",
    "email": "contato@example.com.br",
    "cgc": "00000000012",
    "codAplicacao": 1,
    "observacao": "Contato cadastrado pela API"
}
```

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| emitente | Integer | Sim | Código do emitente ao qual o contato será vinculado |
| nome | String | Sim | Nome do contato |
| cargo | String | Não | Cargo do contato |
| area | String | Não | Área do contato |
| cgc | String | Não | CPF/CNPJ associado ao contato |
| telefone | String | Não | Telefone do contato |
| ramalTelefone | String | Não | Ramal do telefone |
| telefax | String | Não | Número do telefax |
| ramalTelefax | String | Não | Ramal do telefax |
| email | String | Não | E-mail do contato |
| observacao | String | Não | Observações sobre o contato |
| codAplicacao | Integer | Não | Código de aplicação do contato no Datasul |

### Exemplo de requisição

```http
POST {{BASE_URL}}cdp/v1/cont-emit
```

### Resposta

**HTTP 201**

```json
{
    "emitente": 2769,
    "sequencia": 10,
    "nome": "Pessoa de Contato",
    "cargo": "Recepcionista",
    "area": "Recepção",
    "cgc": "00000000012",
    "telefone": "47 3400-0000",
    "ramalTelefone": "0000",
    "telefax": "47 3400-0001",
    "ramalTelefax": "0001",
    "email": "contato@example.com.br",
    "observacao": "Contato cadastrado pela API",
    "codAplicacao": 1,
    "desAplicacao": "Contato",
    "id": 9840261
}
```

### Possíveis erros

| HTTP Status | ErrorNumber | Situação |
|---|---|---|
| 404 | 2 | Emitente não encontrado para o código informado |
| 400 | 16443 | Já existe contato com o mesmo nome para o emitente |
| 400 | 17006 | Já existe outro contato com aplicação “Destinatário XML NFE” |
| 409 | 1 | Já existe contato para a chave informada |

---

## PUT `/cont-emit/{id}`

### Atualiza um contato

Atualiza os dados editáveis de um contato. O emitente e a sequência do registro original são preservados.

### Parâmetros

| Parâmetro | Local | Tipo | Obrigatório | Descrição |
|---|---|---|---|---|
| id | path | Integer | Sim | Identificador interno do contato |

### Corpo da requisição

Utiliza os mesmos campos editáveis do `POST`, exceto `emitente`.

```json
{
    "nome": "Pessoa de Contato",
    "area": "Atendimento",
    "cargo": "Analista",
    "telefone": "47 3400-0002",
    "ramalTelefone": "0002",
    "telefax": "47 3400-0001",
    "ramalTelefax": "0001",
    "email": "contato@example.com.br",
    "cgc": "00000000012",
    "codAplicacao": 1,
    "observacao": "Contato atualizado pela API"
}
```

| Campo | Tipo | Obrigatório | Descrição |
|---|---|---|---|
| nome | String | Não | Nome do contato |
| cargo | String | Não | Cargo do contato |
| area | String | Não | Área do contato |
| cgc | String | Não | CPF/CNPJ associado ao contato |
| telefone | String | Não | Telefone do contato |
| ramalTelefone | String | Não | Ramal do telefone |
| telefax | String | Não | Número do telefax |
| ramalTelefax | String | Não | Ramal do telefax |
| email | String | Não | E-mail do contato |
| observacao | String | Não | Observações sobre o contato |
| codAplicacao | Integer | Não | Código de aplicação do contato no Datasul |

### Exemplo de requisição

```http
PUT {{BASE_URL}}cdp/v1/cont-emit/9840261
```

### Resposta

**HTTP 200**

```json
{
    "emitente": 2769,
    "sequencia": 10,
    "nome": "Pessoa de Contato",
    "cargo": "Analista",
    "area": "Atendimento",
    "cgc": "00000000012",
    "telefone": "47 3400-0002",
    "ramalTelefone": "0002",
    "telefax": "47 3400-0001",
    "ramalTelefax": "0001",
    "email": "contato@example.com.br",
    "observacao": "Contato atualizado pela API",
    "codAplicacao": 1,
    "desAplicacao": "Contato",
    "id": 9840261
}
```

### Possíveis erros

| HTTP Status | ErrorNumber | Situação |
|---|---|---|
| 404 | 2 | Contato ou emitente não encontrado |
| 400 | 16443 | Já existe contato com o mesmo nome para o emitente |
| 400 | 17006 | Já existe outro contato com aplicação “Destinatário XML NFE” |

---

## DELETE `/cont-emit/{id}`

### Exclui um contato

Exclui o contato correspondente ao identificador informado.

### Parâmetros

| Parâmetro | Local | Tipo | Obrigatório | Descrição |
|---|---|---|---|---|
| id | path | Integer | Sim | Identificador interno do contato |

### Exemplo de requisição

```http
DELETE {{BASE_URL}}cdp/v1/cont-emit/9840261
```

### Resposta

**HTTP 204** — registro excluído com sucesso, sem corpo de resposta.

### Possíveis erros

| HTTP Status | ErrorNumber | Situação |
|---|---|---|
| 404 | 2 | Contato não encontrado para o identificador informado |

---

# 📦 Modelo de dados

| Campo | Tipo | Descrição |
|---|---|---|
| id | Integer | RECID interno do contato |
| emitente | Integer | Código do emitente |
| sequencia | Integer | Sequência do contato, gerada automaticamente |
| nome | String | Nome do contato |
| cargo | String | Cargo do contato |
| area | String | Área do contato |
| cgc | String | CPF/CNPJ associado ao contato |
| telefone | String | Telefone |
| ramalTelefone | String | Ramal do telefone |
| telefax | String | Telefax |
| ramalTelefax | String | Ramal do telefax |
| email | String | E-mail |
| observacao | String | Observações |
| codAplicacao | Integer | Código de aplicação do contato |
| desAplicacao | String | Descrição da aplicação |

---

# ⚠️ Envelope de erro padrão

```json
{
    "rowErrors": [
        {
            "errorNumber": 2,
            "errorType": "EMS",
            "errorSubType": "ERROR",
            "errorDescription": "Não encontrado(a) Contatos do Emitente para chave informada.",
            "errorHelp": "Não foi encontrada ocorrência para a chave informada."
        }
    ]
}
```

# ⚠️ Códigos de retorno

| Código HTTP | Descrição |
|---|---|
| 200 | Consulta ou alteração realizada com sucesso |
| 201 | Contato criado com sucesso |
| 204 | Contato excluído com sucesso |
| 400 | Requisição ou regra de negócio inválida |
| 404 | Contato ou emitente não encontrado |
| 409 | Registro já existente |
| 500 | Erro interno do servidor |

---

# 📌 Observações

- Todos os endpoints utilizam autenticação Basic Auth.
- O nome do endpoint segue diretamente o nome da tabela Datasul `cont-emit`.
- A sequência é atribuída automaticamente em incrementos de 10, até o limite considerado pela implementação.
- Não é permitido cadastrar mais de um contato com o mesmo nome para o mesmo emitente.
- Não é permitido cadastrar mais de um contato com a aplicação “Destinatário XML NFE” para o mesmo emitente.
- O campo `id` corresponde ao RECID interno e não deve ser tratado como chave de negócio estável entre ambientes.

---

# 🕓 Changelog

| Data | Versão | Descrição |
|---|---|---|
| 2026-12-07 | v1 | Inclusão da documentação funcional e da especificação OpenAPI; validação registrada no TOTVS Datasul 12.1.2307.17. |
