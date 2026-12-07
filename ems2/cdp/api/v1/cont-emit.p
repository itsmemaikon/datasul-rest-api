/*------------------------------------------------------------------------
    File        : cont-emit.p
    Purpose     : API REST de manuten‡Æo de contatos do emitente

    Syntax      : GET cont-emit
                  GET cont-emit/{id}
                  POST cont-emit + payload
                  PUT cont-emit/{id} + payload
                  DELETE cont-emit/{id}
                  
    Description : API REST de manuten‡Æo de contatos do emitente

    Author(s)   : Maikon Lopes
    Created     : Mon Nov 09 10:30:00 BRT 2026
    Notes       :
  ----------------------------------------------------------------------*/
BLOCK-LEVEL ON ERROR UNDO, THROW.
/* ***************************  Definitions  ************************** */
{utp/ut-api.i}
{utp/ut-api-utils.i}
{fwk/utils/fndApiServices.i}

{include/i-prgvrs.i cont-emit 2.00.00.001}

{utp/ut-api-action.i pi-excluir-conta DELETE /~*/ }
{utp/ut-api-action.i pi-alterar-conta PUT /~*/ }
{utp/ut-api-action.i pi-criar-contato POST /~* }
{utp/ut-api-action.i pi-listar-contatos GET / }
{utp/ut-api-action.i pi-consultar-contato GET /~* }

{utp/ut-api-notfound.i}

/** Definicao de temp-tables usadas no programa **/
{cdp/api/v1/cont-emit.i}
    
/** Definicao de datasets usados no programa **/       

   
/** Variaveis **/
DEFINE NEW GLOBAL SHARED VARIABLE c-seg-usuario AS CHARACTER FORMAT "x(12)" NO-UNDO. 
DEFINE VARIABLE oJsonObject                     AS JsonObject           NO-UNDO.
DEFINE VARIABLE aJsonArray                      AS JsonArray            NO-UNDO.
DEFINE VARIABLE iCount                          AS INTEGER              NO-UNDO.    
DEFINE VARIABLE lHasNext                        AS LOGICAL              NO-UNDO.                   
DEFINE VARIABLE c-id                            AS CHARACTER            NO-UNDO.
DEFINE VARIABLE c-id-lin                        AS CHARACTER            NO-UNDO.
DEFINE VARIABLE h-api-handler                   AS HANDLE               NO-UNDO.

/* **********************  Internal Procedures  *********************** */
PROCEDURE pi-listar-contatos:
/*------------------------------------------------------------------------------
 Purpose: Este endpoint permite retornar uma listagem de contatos de de 
          emitente de acordo com os filtros informados na requisicao.
 Notes:
------------------------------------------------------------------------------*/
    MESSAGE("#### LISTAGEM CONTATO EMITENTE - INICIO ####").

    DEFINE INPUT  PARAMETER oJsonInput      AS JsonObject       NO-UNDO.
    DEFINE OUTPUT PARAMETER oJsonOutput     AS JsonObject       NO-UNDO.
    
    DO ON ERROR UNDO, THROW:  
        RUN pi-json-entrada(INPUT oJsonInput, 1).
        RUN pi-listar-contatos  IN h-api-handler(INPUT-OUTPUT TABLE tt-param,
                                                 OUTPUT TABLE tt-api-contato,
                                                 OUTPUT TABLE RowErrors
                                                  ).
    END.    
    CATCH err AS PROGRESS.Lang.Error: 
        RUN pi-erros(INPUT err). 
    END CATCH.
    FINALLY:    
        /** Delete os handles usados no programa **/
        IF VALID-HANDLE(h-api-handler) THEN
            DELETE OBJECT h-api-handler.  
        
        RUN pi-json-saida(1, OUTPUT oJsonOutput).
    
        MESSAGE("#### LISTAGEM CONTATO EMITENTE - FIM ####").
        RETURN 'OK'.       
    END FINALLY.     
END PROCEDURE.

PROCEDURE pi-consultar-contato:
/*------------------------------------------------------------------------------
 Purpose: Este endpoint permite consultar os dados um contato especifico
          de um emitente de acordo com o recid informado na requisicao.
 Notes:
------------------------------------------------------------------------------*/
    MESSAGE("#### CONSULTA DE CONTATO EMITENTE - INICIO ####").

    DEFINE INPUT  PARAMETER oJsonInput  AS JsonObject           NO-UNDO.
    DEFINE OUTPUT PARAMETER oJsonOutput AS JsonObject           NO-UNDO.
    
    DO ON ERROR UNDO, THROW:  
        RUN pi-json-entrada(INPUT oJsonInput, 2).
        RUN pi-consultar-contato    IN h-api-handler(INPUT c-id,
                                                     OUTPUT TABLE tt-api-contato,                                                   
                                                     OUTPUT TABLE RowErrors
                                                     ).                                                                                                     
    END.    
    CATCH err AS PROGRESS.Lang.Error: 
        RUN pi-erros(INPUT err). 
    END CATCH.
    FINALLY:  
        /** Delete os handles usados no programa **/
        IF VALID-HANDLE(h-api-handler) THEN
            DELETE OBJECT h-api-handler.      
    
        RUN pi-json-saida(2, OUTPUT oJsonOutput).
        
        MESSAGE("#### CONSULTA DE CONTATO EMITENTE - FIM ####").
        RETURN 'OK'.        
    END FINALLY.   
END PROCEDURE.

PROCEDURE pi-criar-contato:
/*------------------------------------------------------------------------------
 Purpose: Este endpoint permite adicionar um novo contato do emitente, 
          de acordo com os dados informados no corpo da requisicao.
 Notes:
------------------------------------------------------------------------------*/
    MESSAGE("#### CRIACAO DE CONTATO EMITENTE - INICIO ####").
         
    DEFINE INPUT  PARAMETER oJsonInput  AS JsonObject           NO-UNDO.
    DEFINE OUTPUT PARAMETER oJsonOutput AS JsonObject           NO-UNDO.
    
    DO ON ERROR UNDO, THROW:  
        RUN pi-json-entrada(INPUT oJsonInput, 3).
        RUN pi-criar-contato IN h-api-handler(INPUT TABLE tt-cont-emit,
                                              OUTPUT TABLE tt-api-contato,                                                   
                                              OUTPUT TABLE RowErrors
                                              ).
    END.
    CATCH err AS PROGRESS.Lang.Error: 
        RUN pi-erros(INPUT err). 
    END CATCH.    
    FINALLY:
        /** Delete os handles usados no programa **/
        IF VALID-HANDLE(h-api-handler) THEN
            DELETE OBJECT h-api-handler.      
    
        RUN pi-json-saida(3, OUTPUT oJsonOutput).
        
        MESSAGE("#### CRIACAO DE CONTATO EMITENTE - FIM ####").
        RETURN 'OK'.       
    END FINALLY.                   
END PROCEDURE.

PROCEDURE pi-alterar-conta:
/*------------------------------------------------------------------------------
 Purpose: Este endpoint permite alterar um contato do emitente, de acordo com 
          o recid da conta e os dados informados no corpo da requisicao.
 Notes:
------------------------------------------------------------------------------*/
    MESSAGE("#### ALTERACAO DE CONTATO EMITENTE - INICIO ####").
         
    DEFINE INPUT  PARAMETER oJsonInput  AS JsonObject           NO-UNDO.
    DEFINE OUTPUT PARAMETER oJsonOutput AS JsonObject           NO-UNDO.
    
    DO ON ERROR UNDO, THROW:  
        RUN pi-json-entrada(INPUT oJsonInput, 4).
        RUN pi-alterar-conta IN h-api-handler(c-id,
                                              INPUT TABLE tt-cont-emit,
                                              OUTPUT TABLE tt-api-contato,                                                   
                                              OUTPUT TABLE RowErrors
                                              ).
    END.
    CATCH err AS PROGRESS.Lang.Error: 
        RUN pi-erros(INPUT err). 
    END CATCH.    
    FINALLY:
        /** Delete os handles usados no programa **/
        IF VALID-HANDLE(h-api-handler) THEN
            DELETE OBJECT h-api-handler.      
    
        RUN pi-json-saida(4, OUTPUT oJsonOutput).
        
        MESSAGE("#### ALTERACAO DE CONTATO EMITENTE - FIM ####").
        RETURN 'OK'.       
    END FINALLY.                   
END PROCEDURE.

PROCEDURE pi-excluir-conta:
/*------------------------------------------------------------------------------
 Purpose: Este endpoint permite excluir um contato do emitente existente,  
          de acordo com o recid informado na requisicao.
 Notes:
------------------------------------------------------------------------------*/
    MESSAGE("#### EXCLUSAO DE CONTATO EMITENTE - INICIO ####").
         
    DEFINE INPUT  PARAMETER oJsonInput  AS JsonObject           NO-UNDO.
    DEFINE OUTPUT PARAMETER oJsonOutput AS JsonObject           NO-UNDO.
    
    DO ON ERROR UNDO, THROW:  
        RUN pi-json-entrada(INPUT oJsonInput, 5).
        RUN pi-excluir-conta IN h-api-handler(c-id,
                                              OUTPUT TABLE RowErrors
                                              ).
    END.
    CATCH err AS PROGRESS.Lang.Error: 
        RUN pi-erros(INPUT err). 
    END CATCH.    
    FINALLY:
        /** Delete os handles usados no programa **/
        IF VALID-HANDLE(h-api-handler) THEN
            DELETE OBJECT h-api-handler.      
    
        RUN pi-json-saida(5, OUTPUT oJsonOutput).
        
        MESSAGE("#### EXCLUSAO DE CONTATO EMITENTE - FIM ####").
        RETURN 'OK'.       
    END FINALLY.                   
END PROCEDURE.

PROCEDURE pi-json-entrada:
/*------------------------------------------------------------------------------
 Purpose: Realiza o parse e tratamento do json de entrada enviado na informado 
          no corpo da requisicao.
 Notes:
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER oJsonInput          AS JsonObject           NO-UNDO.
    DEFINE INPUT  PARAMETER ip-tipo             AS INTEGER              NO-UNDO.

    /** Variaveis com informacos presentes no parametro de INPUT da requisicao **/
    DEFINE VARIABLE oRequestParser              AS JsonAPIRequestParser NO-UNDO.
    DEFINE VARIABLE oHeaders                    AS JsonObject           NO-UNDO.
    DEFINE VARIABLE oBody                       AS JsonObject           NO-UNDO.
    DEFINE VARIABLE aPathParams                 AS JsonArray            NO-UNDO.
    DEFINE VARIABLE oQueryParams                AS JsonObject           NO-UNDO.
                                                                        
    DEFINE VARIABLE iStartRow                   AS INTEGER              NO-UNDO.
    DEFINE VARIABLE iPageSize                   AS INTEGER              NO-UNDO.
    DEFINE VARIABLE cFields                     AS CHARACTER            NO-UNDO.
    DEFINE VARIABLE cExpandables                AS CHARACTER            NO-UNDO.
    DEFINE VARIABLE lcPayload                   AS LONGCHAR             NO-UNDO.  
           
    IF ip-tipo = 1 THEN
        /** Coleta os dados da requisicao efetuada com paginacao **/
        RUN parseInputParameters(INPUT oJsonInput, OUTPUT oHeaders, OUTPUT aPathParams, OUTPUT oQueryParams, OUTPUT iStartRow, OUTPUT iPageSize, OUTPUT cFields, OUTPUT cExpandables, OUTPUT lcPayload).    
    ELSE DO:        
        /** Coleta os dados da requisicao efetuada **/
        oRequestParser  = NEW JsonAPIRequestParser(oJsonInput).
        oHeaders        = oRequestParser:getHeaders().    
        oBody           = oRequestParser:getPayload().
        oQueryParams    = oRequestParser:getQueryParams().
        aPathParams     = oRequestParser:getPathParams().
        lcPayload       = oRequestParser:getPayloadLongChar(). 
    END.
    
    /** Instancia os handles que serao usados no programa **/
    IF NOT VALID-HANDLE(h-api-handler) THEN
        RUN cdp/api/v1/cd0401b.p PERSISTENT SET h-api-handler.      

    IF ip-tipo = 1 THEN DO:                
        CREATE tt-param.    
        /** Passando os parametros passados via Query Params para a temp-table tt-param **/     
        IF oQueryParams:Has("emitente") THEN
            ASSIGN tt-param.cod-emitente = INT(oQueryParams:GetJsonArray("emitente"):GetCharacter(1)).
                   
        IF oQueryParams:Has("sequencia") THEN
            ASSIGN tt-param.sequencia = INT(oQueryParams:GetJsonArray("sequencia"):GetCharacter(1)).
            
        IF oQueryParams:Has("nome") THEN
            ASSIGN tt-param.nome = oQueryParams:GetJsonArray("nome"):GetCharacter(1).
            
        IF oQueryParams:Has("cargo") THEN
            ASSIGN tt-param.cargo = oQueryParams:GetJsonArray("cargo"):GetCharacter(1).                                                             
            
        IF oQueryParams:Has("area") THEN
            ASSIGN tt-param.area = oQueryParams:GetJsonArray("area"):GetCharacter(1).
            
        IF oQueryParams:Has("cgc") THEN
            ASSIGN tt-param.char-2 = oQueryParams:GetJsonArray("cgc"):GetCharacter(1).            
                        
        /** Filtrar registros pelo campo de search **/
        IF oQueryParams:Has("search") THEN        
            ASSIGN tt-param.buscar-texto = oQueryParams:GetJsonArray("search"):GetCharacter(1).        
        IF oQueryParams:Has("quickSearch") THEN        
            ASSIGN tt-param.buscar-texto = oQueryParams:GetJsonArray("quickSearch"):GetCharacter(1).
            
        /** Obtendo a paginacao e o indice primeiro registro atual selecionado **/        
        ASSIGN tt-param.registro-atual = iStartRow
               tt-param.qtd-paginas    = iPageSize.
               
        MESSAGE " #### tt-param.cod-emitente            " tt-param.cod-emitente         SKIP     
                " #### tt-param.sequencia               " tt-param.sequencia            SKIP                              
                " #### tt-param.nome                    " tt-param.nome                 SKIP                              
                " #### tt-param.cargo                   " tt-param.cargo                SKIP                              
                " #### tt-param.area                    " tt-param.area                 SKIP                              
                " #### tt-param.char-2                  " tt-param.char-2               SKIP                              
                " #### tt-param.registro-atual          " tt-param.registro-atual       SKIP                              
                " #### tt-param.qtd-paginas             " tt-param.qtd-paginas          SKIP                              
                " #### tt-param.prox-pagina             " tt-param.prox-pagina          SKIP                              
                " #### tt-param.buscar-texto            " tt-param.buscar-texto         SKIP.                                                                                        
    END.               
        
    IF ip-tipo = 2 
    OR ip-tipo = 4 
    OR ip-tipo = 5
    THEN DO:    
        // Obtem o ID
        c-id = oRequestParser:getPathParams():getCharacter(1) NO-ERROR.
        MESSAGE("#### CONTATO EMITENTE: " + c-id + " ####").        
    END.
    
    IF ip-tipo = 3 
    OR ip-tipo = 4 THEN DO:                              
        /** Criar os registros da temp-table com base body da requisicao **/
        CREATE tt-cont-emit.

        IF oBody:Has("emitente") THEN               
            ASSIGN tt-cont-emit.cod-emitente = oBody:getInteger("emitente").                           
               
        IF oBody:Has("nome") THEN               
            ASSIGN tt-cont-emit.nome = oBody:getCharacter("nome").               
               
        IF oBody:Has("cargo") THEN               
            ASSIGN tt-cont-emit.cargo = oBody:getCharacter("cargo").
            
        IF oBody:Has("area") THEN               
            ASSIGN tt-cont-emit.area = oBody:getCharacter("area").
            
        IF oBody:Has("cgc") THEN               
            ASSIGN tt-cont-emit.char-2 = oBody:getCharacter("cgc").
            
        IF oBody:Has("telefone") THEN               
            ASSIGN tt-cont-emit.telefone = oBody:getCharacter("telefone").
            
        IF oBody:Has("ramalTelefone") THEN               
            ASSIGN tt-cont-emit.ramal = oBody:getCharacter("ramalTelefone").            
            
        IF oBody:Has("telefax") THEN               
            ASSIGN tt-cont-emit.telefax = oBody:getCharacter("telefax").            
            
        IF oBody:Has("ramalTelefax") THEN               
            ASSIGN tt-cont-emit.ramal-fax = oBody:getCharacter("ramalTelefax").            
            
        IF oBody:Has("email") THEN               
            ASSIGN tt-cont-emit.e-mail = oBody:getCharacter("email"). 
            
        IF oBody:Has("observacao") THEN               
            ASSIGN tt-cont-emit.observacao = oBody:getCharacter("observacao").               
            
        IF oBody:Has("codAplicacao") THEN               
            ASSIGN tt-cont-emit.int-1 = oBody:getInteger("codAplicacao").                           
            
        MESSAGE " #### tt-cont-emit.cod-emitente   " tt-cont-emit.cod-emitente SKIP
                " #### tt-cont-emit.nome           " tt-cont-emit.nome SKIP  
                " #### tt-cont-emit.cargo          " tt-cont-emit.cargo SKIP  
                " #### tt-cont-emit.area           " tt-cont-emit.area SKIP   
                " #### tt-cont-emit.char-2         " tt-cont-emit.char-2 SKIP
                " #### tt-cont-emit.telefone       " tt-cont-emit.telefone SKIP              
                " #### tt-cont-emit.ramal          " tt-cont-emit.ramal SKIP              
                " #### tt-cont-emit.telefax        " tt-cont-emit.telefax SKIP              
                " #### tt-cont-emit.ramal-fax      " tt-cont-emit.ramal-fax SKIP              
                " #### tt-cont-emit.e-mail         " tt-cont-emit.e-mail SKIP              
                " #### tt-cont-emit.observacao     " tt-cont-emit.observacao SKIP              
                " #### tt-cont-emit.int-1          " tt-cont-emit.int-1 SKIP.
    END.    
    
    RETURN "OK".    
END PROCEDURE.

PROCEDURE pi-json-saida:
/*------------------------------------------------------------------------------
 Purpose: Realiza o parse e tratamento do json de saida devolvido na requisicao.
 Notes:                                                                  Y3
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER ip-tipo     AS INTEGER              NO-UNDO.
    DEFINE OUTPUT PARAMETER oJsonOutput AS JsonObject           NO-UNDO.
    
    DEFINE VARIABLE oResponse           AS JsonAPIResponse      NO-UNDO.
                           
    /** Retorna o json de retorno para a interface HTML **/
    IF CAN-FIND(FIRST RowErrors NO-LOCK) THEN DO:       
        oResponse = NEW JsonAPIResponse(oJsonObject).
        oResponse:setHasNext(FALSE).
        oResponse:setRowErrors(JsonAPIUtils:convertTempTableToJsonObject(TEMP-TABLE RowErrors:HANDLE):getJsonArray("RowErrors")).        
                        
        IF CAN-FIND(FIRST RowErrors NO-LOCK
                    WHERE RowErrors.ErrorNumber = 2) THEN
            oResponse:setStatus(404).                    
        ELSE IF CAN-FIND(FIRST RowErrors NO-LOCK
                    WHERE RowErrors.ErrorNumber = 1) THEN
            oResponse:setStatus(409).
        ELSE
            oResponse:setStatus(400).                                                     
    END.
    ELSE DO:
        IF ip-tipo = 1 THEN DO: 
            FIND FIRST tt-param.
        
            /** Obtem um jsonArray com base no conteudo da temp-table **/
            aJsonArray  = JsonAPIUtils:convertTempTableToJsonArray(TEMP-TABLE tt-api-contato:HANDLE).
            oResponse   = NEW JsonAPIResponse(aJsonArray).
            oResponse:setHasNext(tt-param.prox-pagina).
            oResponse:setStatus(200).
        END.
        
        IF ip-tipo = 2
        OR ip-tipo = 4 
        THEN DO:
            /** Obtem um JsonObject com base no conteudo do dataset **/
            oJsonObject  = JsonAPIUtils:convertTempTableFirstItemToJsonObject (TEMP-TABLE tt-api-contato:HANDLE).
            oResponse    = NEW JsonAPIResponse(oJsonObject).          
            oResponse:setStatus(200).
        END.
        
       IF ip-tipo = 3
        THEN DO:
            /** Obtem um JsonObject com base no conteudo do dataset **/
            oJsonObject  = JsonAPIUtils:convertTempTableFirstItemToJsonObject (TEMP-TABLE tt-api-contato:HANDLE).
            oResponse    = NEW JsonAPIResponse(oJsonObject).          
            oResponse:setStatus(201).
        END.        
                            
        IF ip-tipo = 5  
        THEN DO:        
            oJsonObject = NEW JSONObject().
            /*oJsonObject:ADD('code', 1).
            oJsonObject:ADD('message', 'Registro exclu¡do com sucesso').
            oJsonObject:ADD('type', 'information').*/
            oResponse   = NEW JsonAPIResponse(oJsonObject).
            oResponse:setStatus(204).        
        END.              
    END.    
    oJsonOutput = oResponse:createJsonResponse().  
            
    /** Delete os handles usados no programa **/
    IF VALID-HANDLE(h-api-handler) THEN
        DELETE OBJECT h-api-handler.              
END PROCEDURE.

PROCEDURE pi-erros:
/*------------------------------------------------------------------------------
 Purpose: Realiza o tratamento de erros e cria a temp-table RowErrors
 Notes:
------------------------------------------------------------------------------*/
    DEFINE INPUT PARAMETER err AS PROGRESS.Lang.Error.

    DO  iCount = 1 TO err:NumMessages:
        CREATE RowErrors.
        ASSIGN RowErrors.ErrorNumber        = err:GetMessageNum(iCount)
               RowErrors.ErrorType          = "EMS"
               RowErrors.ErrorSubType       = "ERROR"                        
               RowErrors.ErrorDescription   = err:GetMessage(iCount).
    END.   
END PROCEDURE.

/**** Tipos de requisicao ****
      1 - Listar contatos
      2 - Consultar um contato especifico
      3 - Criar uma contato
      4 - Alterar um contato 
      5 - Excluir um contato
*****/
