# ✅ Checklist de Documentação — Pull Request

Copie esta lista para a descrição do seu PR e marque cada item antes de solicitar revisão. Veja o padrão completo em [`docs/PADRAO-DOCUMENTACAO.md`](../PADRAO-DOCUMENTACAO.md).

## Arquivos

- [ ] `api/v1/programa-datasul.p` criado/atualizado na mesma pasta da versão, usando o nome do programa correspondente no Datasul (ex.: `cd0401h.p`).
- [ ] `api/v1/nome-api.i` criado/atualizado junto ao endpoint e ao handler.
- [ ] `api/v1/nome-api.docs.md` criado/atualizado a partir do [template](./nome-api.docs.md).
- [ ] `api/v1/nome-api.openapi.yaml` criado/atualizado a partir do [template](./nome-api.openapi.yaml).
- [ ] `api/v1/nome-api.postman.json` criado/atualizado, com exemplo de resposta real salvo em cada request.
- [ ] Endpoint, include e artefatos de documentação usam kebab-case e o nome do recurso na URL; o handler usa o nome do programa Datasul.
- [ ] Se a API interage com uma única tabela, o endpoint usa o nome da tabela Datasul, com `_` convertido para `-`.

## Conteúdo

- [ ] Todos os endpoints implementados no `.p` (verifique cada `ut-api-action.i`) estão descritos no `.docs.md` e no `.openapi.yaml`.
- [ ] Tabela de parâmetros completa (path + query) para cada endpoint.
- [ ] Exemplo de corpo de requisição para todo `POST`/`PUT`.
- [ ] Exemplo de resposta de sucesso para todo endpoint.
- [ ] Seção "Possíveis erros" preenchida, incluindo `ErrorNumber`s específicos de negócio (além dos genéricos 400/404/409).
- [ ] Modelo de dados (tabela de campos) reflete o `SERIALIZE-NAME` do `.i`, não o nome de campo Progress.
- [ ] Envelope de erro padrão presente (copiado do template, sem necessidade de reescrever).
- [ ] Changelog com a entrada desta alteração.
- [ ] Release do Datasul em que a API foi validada informada nas informações gerais.
- [ ] Compatibilidade dos campos e estruturas de banco avaliada quando a release de destino difere da release validada.
- [ ] Exemplos usam dados fictícios plausíveis — nenhum dado real de cliente/empresa.

## Consistência

- [ ] `.docs.md` e `.openapi.yaml` descrevem os mesmos endpoints, com os mesmos nomes de campo.
- [ ] `BASE_URL`, `USERNAME` e `PASSWORD` usados como variáveis (nunca valores fixos).
