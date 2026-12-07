# 🤝 Contribuindo

Obrigado pelo interesse em contribuir com o **Datasul REST API**.

Este projeto tem como objetivo criar uma biblioteca colaborativa de APIs REST para o ERP **TOTVS Datasul**, compartilhando implementações, documentações e boas práticas utilizando **Progress OpenEdge ABL**.

---

# 📌 Antes de contribuir

Antes de enviar uma contribuição, verifique se:

- A alteração está alinhada com o objetivo do projeto.
- Não existem implementações semelhantes já disponíveis.
- A documentação da alteração está atualizada.
- Os exemplos foram testados em um ambiente Datasul.

---

# 🚀 Adicionando uma nova API

Ao adicionar uma nova API ao repositório, mantenha a estrutura padrão utilizada pelo projeto.

Cada endpoint deve possuir os seguintes arquivos:

```text
api/v1/

nome-api.p
programa-datasul.p
nome-api.i
nome-api.docs.md
nome-api.openapi.yaml
nome-api.postman.json
```

Exemplo:
```text
ems2/
└── cdp/
    └── api/
        └── v1/
            ├── cta-emitente.p
            ├── cd0401h.p
            ├── cta-emitente.i
            ├── cta-emitente.docs.md
            ├── cta-emitente.openapi.yaml
            └── cta-emitente.postman.json
```

## Organização dos diretórios

Toda API deve seguir o caminho `<produto>/<módulo>/api/<versão>`:

| Diretório | Regra de nomenclatura |
|---|---|
| `<produto>` | Nome da camada ou do produto do Datasul, como `ems2`, `ems5`, `hcm` ou `fnd`. |
| `<módulo>` | Nome do módulo ao qual o programa pertence dentro do Datasul. |
| `api` | Diretório que agrupa a implementação REST, conforme o padrão de APIs da TOTVS. |
| `<versão>` | Versão da API conforme o padrão de versionamento da TOTVS, como `v1` ou `v2`. |

Por exemplo, `ems2/cdp/api/v1` identifica a versão `v1` de uma API do módulo `CDP`, pertencente à camada/produto `EMS2`.

## Código-fonte

A implementação deve seguir a arquitetura padrão do Datasul:

```text
Endpoint REST
      |
      v
API Handler
      |
      v
Banco de Dados
```

Responsabilidades:

| Arquivo | Responsabilidade |
|---------|------------------|
| `api/v1/nome-api.p` | Tratamento da requisição HTTP, entrada e saída JSON. |
| `api/v1/programa-datasul.p` | Regras de negócio específicas da versão da API. |
| `api/v1/nome-api.i` | Definição das estruturas compartilhadas, como Temp-Tables e ProDataSets. |

O API Handler deve permanecer na mesma pasta versionada do endpoint. Dessa forma, cada versão (`v1`, `v2`, `v3` etc.) pode evoluir suas regras de negócio sem obrigar as demais versões a usar a mesma implementação.

O nome do handler deve ser o nome do programa correspondente no Datasul, e não o nome do recurso REST. Por exemplo, a manutenção de conta corrente usa o programa `CD0401H`; portanto, seu handler deve ser `api/v1/cd0401h.p`, enquanto o endpoint continua sendo `api/v1/cta-emitente.p`.

## Nomenclatura do endpoint

Quando a API interagir diretamente com apenas uma tabela do Datasul, o endpoint deve receber o nome dessa tabela. Exemplos: `emitente`, `cta-emitente`, `cont-emit` e `funcionario`.

Use sempre o hífen (`-`) como separador. Se o nome físico da tabela contiver sublinhado (`_`), converta-o para hífen no endpoint e nos artefatos relacionados. Por exemplo, uma tabela chamada `cta_emitente` deve originar o endpoint `cta-emitente`.

---

# 📖 Documentação

Toda nova API deve seguir o **padrão oficial de documentação** definido em [`docs/PADRAO-DOCUMENTACAO.md`](./docs/PADRAO-DOCUMENTACAO.md). Não crie a documentação do zero: parta dos templates em [`docs/templates`](./docs/templates).

O arquivo `nome-api.docs.md` deve permanecer junto ao endpoint, em `api/v1/`, e conter no mínimo:

- Descrição da API e informações gerais (módulo, versão da API, release do Datasul validada e autor).
- Endpoint base e autenticação.
- Sumário de todos os endpoints disponíveis.
- Para cada endpoint: método HTTP, parâmetros (path/query), corpo da requisição (quando aplicável), exemplo de requisição, exemplo de resposta e possíveis erros.
- Modelo de dados (tabela de campos do contrato JSON).
- Envelope de erro padrão e tabela de códigos de retorno.
- Changelog.

A documentação deve identificar a release exata do Datasul em que a API foi validada. Caso a API seja implantada em uma release anterior ou posterior, confira se todas as tabelas, campos e demais estruturas de banco utilizadas pela implementação existem e são compatíveis com a release de destino.

Antes de abrir o Pull Request, preencha o [checklist de documentação](./docs/templates/CHECKLIST-PR.md).

---

# 📑 OpenAPI

Toda nova API deve ser acompanhada de sua especificação OpenAPI, seguindo o esqueleto em [`docs/templates/nome-api.openapi.yaml`](./docs/templates/nome-api.openapi.yaml).

O arquivo deve permanecer junto ao endpoint:

```text
api/v1/nome-api.openapi.yaml
```

---

# 📬 Postman

Quando aplicável, deve ser adicionada uma collection do Postman contendo exemplos de utilização da API.

O arquivo deve permanecer junto ao endpoint:

```text
api/v1/nome-api.postman.json
```

---

# 🔀 Pull Requests

Ao criar um Pull Request:

- Utilize uma descrição clara sobre a alteração realizada.
- Informe quais APIs ou módulos foram afetados.
- Inclua evidências de testes realizados.
- Atualize a documentação quando necessário.

---

# 🐛 Reportando problemas

Ao encontrar um problema, abra uma Issue contendo:

- Descrição do problema.
- API ou módulo afetado.
- Versão do Datasul utilizada.
- Passos para reproduzir.
- Resultado esperado.
- Resultado obtido.

---

# 📋 Padrões de código

Ao contribuir:

- Preserve a estrutura utilizada pelo Datasul.
- Evite alterações que quebrem compatibilidade com APIs existentes.
- Utilize kebab-case nos artefatos nomeados pelo recurso REST e o nome do programa Datasul no arquivo do handler.
- Mantenha comentários somente quando agregarem contexto relevante.

---

# Licença

Ao contribuir com este projeto, você concorda que sua contribuição será disponibilizada sob a licença definida no arquivo `LICENSE`.
