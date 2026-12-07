/**********************************************************************************
**  Programa....: cont-emit.p - Manutencao Contratos de Emitente
**  Data........: 09/11/2026
**  Autor.......: Maikon Lopes
**  Objetivo....: Realiza o consultas e manutencao na tabela cont-emit 
**  Observa‡äes.:     
***********************************************************************************
**  Altera‡äes..:
***********************************************************************************/
/** Includes **/
{utp/ut-glob.i}
{include/i-prgvrs.i cont-emit 2.00.00.001}
{method/dbotterr.i}            /** Definicao temp-table RowErrors **/
{cdp/api/v1/cont-emit.i}

/** Variaveis **/
DEFINE VARIABLE iCount                      AS INTEGER                      NO-UNDO.
DEFINE VARIABLE h-dbo-cont-emit             AS HANDLE                       NO-UNDO.

/** Buffers **/
DEFINE BUFFER b-emitente                    FOR emitente.
DEFINE BUFFER b-cont-emit                   FOR cont-emit.

/**PROCEDURES INTERNAS **/    
PROCEDURE pi-listar-contatos:
/*------------------------------------------------------------------------------
  Purpose:     Retorna uma listagem de registros de contatos de emitente 
               de acordo com os filtros informados.
  Parameters: 
  Notes:       
------------------------------------------------------------------------------*/       
    DEFINE INPUT-OUTPUT  PARAMETER TABLE FOR tt-param.
    DEFINE OUTPUT        PARAMETER TABLE FOR tt-api-contato.
    DEFINE OUTPUT        PARAMETER TABLE FOR RowErrors.

    DEFINE VARIABLE i-contagem          AS INTEGER     NO-UNDO.
    DEFINE VARIABLE c-query             AS CHARACTER   NO-UNDO.
    DEFINE VARIABLE c-matches           AS CHARACTER   NO-UNDO.
        
    DO ON ERROR UNDO, THROW:      
        FIND FIRST tt-param.
       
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
                                         
        /** Montando a query para buscar na tabela **/
        ASSIGN c-query = "FOR EACH cont-emit NO-LOCK WHERE 0 = 0 ".
              
        IF tt-param.cod-emitente > 0 THEN
            ASSIGN c-query = c-query + "AND cont-emit.cod-emitente = '" + string(tt-param.cod-emitente) + "' ".
                                                   
        IF tt-param.sequencia > 0 THEN
            ASSIGN c-query = c-query + "AND cont-emit.sequencia = '" + string(tt-param.sequencia) + "' ".
            
        IF tt-param.nome <> "" THEN
            ASSIGN c-query = c-query + "AND cont-emit.nome = '" + tt-param.nome + "' ".            
            
        IF tt-param.cargo <> "" THEN
            ASSIGN c-query = c-query + "AND cont-emit.cargo = '" + tt-param.cargo + "' ".

        IF tt-param.area <> "" THEN
            ASSIGN c-query = c-query + "AND cont-emit.area = '" + tt-param.area + "' ".            
            
        IF tt-param.char-2 <> "" THEN
            ASSIGN c-query = c-query + "AND cont-emit.char-2 = '" + tt-param.char-2 + "' ".
                                            
        /** Executa a query para buscar as informacoes de acordo com os filtros e paginacao **/
        DEFINE QUERY FINDQuery FOR cont-emit
        SCROLLING.
        
        QUERY FINDQuery:QUERY-PREPARE(c-query).
        QUERY FINDQuery:QUERY-OPEN().
        QUERY FINDQuery:REPOSITION-TO-ROW(tt-param.registro-atual).
        
        EMPTY TEMP-TABLE tt-api-contato.
               
        REPEAT:
            GET NEXT FINDQuery.
            IF QUERY FINDQuery:QUERY-OFF-END THEN LEAVE.                     
            
            IF tt-param.qtd-paginas EQ i-contagem THEN DO:
                ASSIGN tt-param.prox-pagina = TRUE.
                LEAVE.
            END.
            ELSE
                ASSIGN tt-param.prox-pagina = FALSE.
                
            /** Filtrar registros pelo campo de search **/
            IF tt-param.buscar-texto <> "" THEN DO: 
                ASSIGN c-matches = "*" + TRIM(tt-param.buscar-texto) + "*".        
                                             
                IF NOT (string(cont-emit.cod-emitente) MATCHES c-matches 
                    OR  cont-emit.nome                 MATCHES c-matches 
                    OR  cont-emit.cargo                MATCHES c-matches 
                    OR  cont-emit.area                 MATCHES c-matches
                    OR  cont-emit.char-2               MATCHES c-matches                    
                    ) THEN NEXT.
            END.      
                       
            CREATE tt-api-contato.
            BUFFER-COPY cont-emit TO tt-api-contato
                 ASSIGN tt-api-contato.r-recid  = RECID(cont-emit).
            IF cont-emit.int-1 > 0 THEN
                ASSIGN tt-api-contato.des-aplicacao = {ADINC/I01AD043.I 04 cont-emit.int-1}.
            ELSE 
                ASSIGN tt-api-contato.des-aplicacao = "NÆo informado".
                   
                              
            ASSIGN i-contagem = i-contagem + 1.        
        END.
        QUERY FINDQuery:QUERY-CLOSE().
    END.
    CATCH err AS PROGRESS.Lang.Error: 
        RUN pi-erros(INPUT err). 
    END CATCH.
    FINALLY:         
        RETURN "OK".
    END FINALLY.         
END PROCEDURE.

PROCEDURE pi-consultar-contato:
/*------------------------------------------------------------------------------
  Purpose:     Retorna o registro de um contato de emitente de acordo 
               com o recid informado.
  Parameters: 
  Notes:       
------------------------------------------------------------------------------*/ 
    DEFINE INPUT PARAMETER ip-id        AS CHARACTER NO-UNDO.
    DEFINE OUTPUT PARAMETER TABLE FOR tt-api-contato.
    DEFINE OUTPUT PARAMETER TABLE FOR RowErrors. 

    DO ON ERROR UNDO, THROW:      
        FIND FIRST cont-emit NO-LOCK
             WHERE RECID(cont-emit) = INT64(ip-id) NO-ERROR.
        IF AVAIL cont-emit THEN DO:
            CREATE tt-api-contato.
            BUFFER-COPY cont-emit TO tt-api-contato
                 ASSIGN tt-api-contato.r-recid  = RECID(cont-emit).
            IF cont-emit.int-1 > 0 THEN
                ASSIGN tt-api-contato.des-aplicacao = {ADINC/I01AD043.I 04 cont-emit.int-1}.
            ELSE 
                ASSIGN tt-api-contato.des-aplicacao = "NÆo informado".                                                                                                          
        END.
        ELSE DO:
            RUN pi-erros-fnd(INPUT 2,
                             INPUT "Contatos do Emitente",
                             INPUT STRING(tt-cont-emit.cod-emitente)
                             ).         
        END.
    END.        
    CATCH err AS PROGRESS.Lang.Error: 
        RUN pi-erros(INPUT err). 
    END CATCH.
    FINALLY:         
        RETURN "OK".
    END FINALLY.          
END PROCEDURE.

PROCEDURE pi-criar-contato:
/*------------------------------------------------------------------------------
  Purpose:     Adiciona um  registro de contato de emitente de acordo 
               com a temp-table informada.
  Parameters: 
  Notes:       
------------------------------------------------------------------------------*/   
    DEFINE INPUT  PARAMETER TABLE FOR tt-cont-emit.
    DEFINE OUTPUT PARAMETER TABLE FOR tt-api-contato.
    DEFINE OUTPUT PARAMETER TABLE FOR RowErrors.
                  
    DO ON ERROR UNDO, THROW:    
        FIND FIRST tt-cont-emit.
        
        RUN pi-validar(INPUT 1).
        
        IF NOT CAN-FIND(FIRST RowErrors NO-LOCK
                        WHERE RowErrors.ErrorSubType = "ERROR") THEN DO:        
        
            /** Define o numero da sequencia **/        
            FIND LAST b-cont-emit NO-LOCK
                 WHERE b-cont-emit.cod-emitente = tt-cont-emit.cod-emitente AND
                       b-cont-emit.sequencia < 990 NO-ERROR.

            IF AVAIL b-cont-emit THEN
                ASSIGN tt-cont-emit.sequencia = b-cont-emit.sequencia + 10.
            ELSE DO:
                ASSIGN tt-cont-emit.sequencia = 10.
            END.
            
            MESSAGE " #### tt-cont-emit.sequencia      " tt-cont-emit.sequencia.
                        
            /** Instancia os handles que serao usados no programa **/
            IF NOT VALID-HANDLE(h-dbo-cont-emit) THEN
                RUN adbo/boad043na.p PERSISTENT SET h-dbo-cont-emit.               
                   
            RUN openQueryStatic     IN h-dbo-cont-emit(INPUT "Main":U).
            RUN emptyRowErrors      IN h-dbo-cont-emit.    
            RUN newRecord           IN h-dbo-cont-emit.
            RUN setRecord           IN h-dbo-cont-emit (TABLE tt-cont-emit).
            RUN createRecord        IN h-dbo-cont-emit.     
            RUN getRowErrors        IN h-dbo-cont-emit(OUTPUT TABLE RowErrors).           
                
            IF NOT CAN-FIND(FIRST RowErrors NO-LOCK
                            WHERE RowErrors.ErrorSubType = "ERROR") THEN DO:
                                                                                                                                                                                                                            
                /** Transfere o resultado da temp-table da DBO para a temp-table de retorno **/
                FIND FIRST cont-emit NO-LOCK
                    WHERE cont-emit.cod-emitente   = tt-cont-emit.cod-emitente
                      AND cont-emit.sequencia      = tt-cont-emit.sequencia NO-ERROR.
                IF AVAIL cont-emit THEN DO:                         
                    CREATE tt-api-contato.
                    BUFFER-COPY cont-emit TO tt-api-contato
                         ASSIGN tt-api-contato.r-recid = RECID(cont-emit).                         
                    IF cont-emit.int-1 > 0 THEN
                        ASSIGN tt-api-contato.des-aplicacao = {ADINC/I01AD043.I 04 cont-emit.int-1}.
                    ELSE 
                        ASSIGN tt-api-contato.des-aplicacao = "NÆo informado".                                                                
                END.
                ELSE DO:
                    RUN pi-erros-fnd(INPUT 2,
                                     INPUT "Contatos do Emitente",
                                     INPUT STRING(tt-cont-emit.cod-emitente)
                                     ).       
                END.
            END.
        END.
    END.
    CATCH err AS PROGRESS.Lang.Error: 
        RUN pi-erros(INPUT err). 
    END CATCH.
    FINALLY:
        /** Delete os handles usados no programa **/
        IF VALID-HANDLE(h-dbo-cont-emit) THEN
            DELETE OBJECT h-dbo-cont-emit.        
    
        RETURN "OK".
    END FINALLY.           
END PROCEDURE.

PROCEDURE pi-alterar-conta:
/*------------------------------------------------------------------------------
  Purpose:     Altera o registro de contato do emitente de acordo com o recid 
               informado e a temp-table informada.
  Parameters: 
  Notes:       
------------------------------------------------------------------------------*/ 
    DEFINE INPUT  PARAMETER ip-id  AS CHARACTER   NO-UNDO.
    DEFINE INPUT  PARAMETER TABLE FOR tt-cont-emit.
    DEFINE OUTPUT PARAMETER TABLE FOR tt-api-contato.
    DEFINE OUTPUT PARAMETER TABLE FOR RowErrors.     
    
    DO ON ERROR UNDO, THROW:    
        FIND FIRST tt-cont-emit.         
        FIND FIRST cont-emit NO-LOCK
             WHERE RECID(cont-emit) = INT64(ip-id) NO-ERROR.
        IF AVAIL cont-emit THEN DO:
            BUFFER-COPY cont-emit 
                 EXCEPT cont-emit.nome  
                        cont-emit.cargo  
                        cont-emit.area   
                        cont-emit.char-2  
                        cont-emit.telefone
                        cont-emit.ramal
                        cont-emit.telefax
                        cont-emit.ramal-fax
                        cont-emit.e-mail
                        cont-emit.observacao
                        cont-emit.int-1                                                                        
                     TO tt-cont-emit
                 ASSIGN tt-cont-emit.r-rowid  = ROWID(cont-emit).          
                
            RUN pi-validar(INPUT 2).            
                
            IF NOT CAN-FIND(FIRST RowErrors NO-LOCK
                            WHERE RowErrors.ErrorSubType = "ERROR") THEN DO:   
                            
                /** Instancia os handles que serao usados no programa **/
                IF NOT VALID-HANDLE(h-dbo-cont-emit) THEN
                    RUN adbo/boad043na.p PERSISTENT SET h-dbo-cont-emit.               
                       
                RUN openQueryStatic     IN h-dbo-cont-emit(INPUT "Main":U).
                RUN goToKey             IN h-dbo-cont-emit(INPUT tt-cont-emit.cod-emitente,
                                                           INPUT tt-cont-emit.sequencia).                                
                RUN emptyRowErrors      IN h-dbo-cont-emit.    
                RUN setRecord           IN h-dbo-cont-emit (TABLE tt-cont-emit).
                RUN updateRecord        IN h-dbo-cont-emit.     
                RUN getRowErrors        IN h-dbo-cont-emit(OUTPUT TABLE RowErrors).           
                    
                IF NOT CAN-FIND(FIRST RowErrors NO-LOCK
                                WHERE RowErrors.ErrorSubType = "ERROR") THEN DO:
                                                                                                                                                                                                                                
                    /** Transfere o resultado da tabela principal para a temp-table de retorno **/
                    FIND FIRST cont-emit NO-LOCK
                        WHERE cont-emit.cod-emitente   = tt-cont-emit.cod-emitente
                          AND cont-emit.sequencia      = tt-cont-emit.sequencia NO-ERROR.
                    IF AVAIL cont-emit THEN DO:                         
                        CREATE tt-api-contato.
                        BUFFER-COPY cont-emit TO tt-api-contato
                             ASSIGN tt-api-contato.r-recid = RECID(cont-emit).                        
                        IF cont-emit.int-1 > 0 THEN
                            ASSIGN tt-api-contato.des-aplicacao = {ADINC/I01AD043.I 04 cont-emit.int-1}.
                        ELSE 
                            ASSIGN tt-api-contato.des-aplicacao = "NÆo informado".                             
                    END.
                    ELSE DO:                               
                        RUN pi-erros-fnd(INPUT 2,
                                         INPUT "Contatos do Emitente",
                                         INPUT STRING(tt-cont-emit.cod-emitente)
                                         ).                                 
                    END.
                END.                         
            END.                     
        END.
        ELSE DO:
            RUN pi-erros-fnd(INPUT 2,
                             INPUT "Contatos do Emitente",
                             INPUT ""
                             ).                     
        END.
    END.
    CATCH err AS PROGRESS.Lang.Error: 
        RUN pi-erros(INPUT err). 
    END CATCH.
    FINALLY:  
        /** Delete os handles usados no programa **/
        IF VALID-HANDLE(h-dbo-cont-emit) THEN
            DELETE OBJECT h-dbo-cont-emit.        
    
        RETURN "OK".
    END FINALLY.              
END PROCEDURE.

PROCEDURE pi-excluir-conta:
/*------------------------------------------------------------------------------
  Purpose:     Excluir o registro contato do emitente de acordo o recid informado.
  Parameters: 
  Notes:       
------------------------------------------------------------------------------*/ 
    DEFINE INPUT         PARAMETER ip-id        AS CHARACTER   NO-UNDO.
    DEFINE OUTPUT PARAMETER TABLE FOR RowErrors.     
    
    DO ON ERROR UNDO, THROW:     
        FIND FIRST cont-emit NO-LOCK
             WHERE RECID(cont-emit) = INT64(ip-id) NO-ERROR.
        IF AVAIL cont-emit THEN DO:
            CREATE tt-cont-emit.
            BUFFER-COPY cont-emit TO tt-cont-emit
                 ASSIGN tt-cont-emit.r-rowid = ROWID(cont-emit).
            FIND FIRST tt-cont-emit NO-LOCK NO-ERROR.                  
                
            RUN pi-validar(INPUT 3).            
                
            IF NOT CAN-FIND(FIRST RowErrors NO-LOCK
                            WHERE RowErrors.ErrorSubType = "ERROR") THEN DO:            
                
                /** Instancia os handles que serao usados no programa **/
                IF NOT VALID-HANDLE(h-dbo-cont-emit) THEN
                    RUN adbo/boad043na.p PERSISTENT SET h-dbo-cont-emit.               
                       
                RUN openQueryStatic     IN h-dbo-cont-emit(INPUT "Main":U).
                RUN goToKey             IN h-dbo-cont-emit(INPUT tt-cont-emit.cod-emitente,
                                                           INPUT tt-cont-emit.sequencia).                                
                RUN emptyRowErrors      IN h-dbo-cont-emit.    
                RUN deleteRecord        IN h-dbo-cont-emit.     
                RUN getRowErrors        IN h-dbo-cont-emit(OUTPUT TABLE RowErrors).                                                  
            END.
        END.
        ELSE DO:
            RUN pi-erros-fnd(INPUT 2,
                             INPUT "Contatos do Emitente",
                             INPUT ""
                             ).                  
        END.
    END.
    CATCH err AS PROGRESS.Lang.Error: 
        RUN pi-erros(INPUT err). 
    END CATCH.
    FINALLY:
        /** Delete os handles usados no programa **/
        IF VALID-HANDLE(h-dbo-cont-emit) THEN
            DELETE OBJECT h-dbo-cont-emit.       
    
        RETURN "OK".
    END FINALLY.                
END PROCEDURE.

PROCEDURE pi-erros:
/*------------------------------------------------------------------------------
  Purpose:      Realiza o tratamento de erros e cria a temp-table RowErrors
  Parameters: 
  Notes:       
------------------------------------------------------------------------------*/ 
    DEFINE INPUT PARAMETER err          AS PROGRESS.Lang.Error.
   
    DO  iCount = 1 TO err:NumMessages:
        CREATE RowErrors.
        ASSIGN RowErrors.ErrorNumber        = err:GetMessageNum(iCount)
               RowErrors.ErrorType          = "EMS"
               RowErrors.ErrorSubType       = "ERROR"                        
               RowErrors.ErrorDescription   = err:GetMessage(iCount).
    END.
    RETURN "NOK". 
END PROCEDURE.

PROCEDURE pi-erros-fnd:
/*------------------------------------------------------------------------------
  Purpose:      Realiza o tratamento de erros e cria a temp-table RowErrors de
                acordo com um erro ja cadastrado na tabela cadas_msg
  Parameters: 
  Notes:       
------------------------------------------------------------------------------*/ 
    DEFINE INPUT PARAM ip-cod-erro      AS INTEGER   NO-UNDO.
    DEFINE INPUT PARAM ip-param1        AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAM ip-param2        AS CHARACTER NO-UNDO.         

    DEFINE VARIABLE c-sub-tipo          AS CHARACTER NO-UNDO.

    FIND FIRST cadast_msg NO-LOCK 
         WHERE cadast_msg.cdn_msg = ip-cod-erro NO-ERROR.
    IF AVAIL cadast_msg THEN DO:        
        CASE cadast_msg.idi_tip_msg:
            WHEN 1 THEN
                ASSIGN c-sub-tipo = "ERROR":U.
            WHEN 2 THEN
                ASSIGN c-sub-tipo = "WARNING":U.
            WHEN 4 THEN
                ASSIGN c-sub-tipo = "INFORMATION":U.
        END CASE.
        
                
      CREATE RowErrors.
      ASSIGN RowErrors.ErrorSequence    = 1
             RowErrors.ErrorNumber      = cadast_msg.cdn_msg
             RowErrors.ErrorHelp        = cadast_msg.dsl_help_msg
             RowErrors.ErrorHelp        = REPLACE(cadast_msg.dsl_help_msg,'&1',ip-param1)
             RowErrors.ErrorHelp        = REPLACE(RowErrors.ErrorHelp,'&2',ip-param2)             
             RowErrors.ErrorType        = STRING(cadast_msg.cdn_msg_substdo)
             RowErrors.ErrorSubType     = c-sub-tipo
             RowErrors.ErrorDescription = REPLACE(cadast_msg.des_text_msg,'&1',ip-param1)
             RowErrors.ErrorDescription = REPLACE(RowErrors.ErrorDescription,'&2',ip-param2).
    END.
    RETURN "NOK". 
END PROCEDURE.

PROCEDURE pi-validar :
/*------------------------------------------------------------------------------
  Purpose:      Validar os dados informados
  Parameters: 
  Notes:        
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER ip-tipo            AS INTEGER     NO-UNDO.
    
    FIND FIRST b-cont-emit NO-LOCK
                    WHERE b-cont-emit.cod-emitente = tt-cont-emit.cod-emitente
                      AND b-cont-emit.nome         = tt-cont-emit.nome NO-ERROR.
    
    IF ip-tipo = 1 
    OR ip-tipo = 2 THEN DO: /** Inclusao ou Alteracao **/   
        /** Validacao de existencia de emitente **/
        IF NOT CAN-FIND(FIRST emitente NO-LOCK
                        WHERE emitente.cod-emitente = tt-cont-emit.cod-emitente
                        AND   emitente.identIFic   <> 1) THEN DO:
                        
            RUN pi-erros-fnd(INPUT 2,
                             INPUT "Contatos do Emitente",
                             INPUT STRING(tt-cont-emit.cod-emitente)
                             ).                              
                             
        END.  
        
        /** Validacao de ja existencia do registro com o mesmo nome**/
        IF CAN-FIND(FIRST b-cont-emit NO-LOCK
                    WHERE b-cont-emit.cod-emitente = tt-cont-emit.cod-emitente
                      AND b-cont-emit.nome         = tt-cont-emit.nome) 
                      AND ROWID(b-cont-emit)      <> tt-cont-emit.r-rowid THEN DO.
            RUN pi-erros-fnd(INPUT 16443,
                             INPUT STRING(tt-cont-emit.cod-emitente),
                             INPUT STRING(tt-cont-emit.nome)
                             ).
        END. 
        
         /* Validacao de informar mais de um contato com a aplicacao igual a Destinatario*/
        IF tt-cont-emit.int-1 = 2 THEN DO:
            IF CAN-FIND(FIRST b-cont-emit NO-LOCK
                        WHERE b-cont-emit.cod-emitente         = tt-cont-emit.cod-emitente
                          AND b-cont-emit.int-1                = 2
                          AND ROWID(b-cont-emit)              <> ROWID(tt-cont-emit)) THEN DO:
                RUN pi-erros-fnd(INPUT 17006,
                                 INPUT "J  existe outro contato com a aplica‡Æo informada",
                                 INPUT "NÆo pode ser informado mais de um contato com a aplica‡Æo igual a Destinat rio XML NFE"
                                 ).                         
                          
            END.
        END.         
    END.
    
    IF ip-tipo = 1 THEN DO: /** Inclusao **/   
        /** Validacao de ja existencia do registro **/
        IF CAN-FIND(FIRST b-cont-emit NO-LOCK
                    WHERE b-cont-emit.cod-emitente         = tt-cont-emit.cod-emitente
                      AND b-cont-emit.sequencia            = tt-cont-emit.sequencia) THEN DO:
            RUN pi-erros-fnd(INPUT 1,
                             INPUT "Contatos do Emitente",
                             INPUT ""                                 
                             ).                 
        END.       
    END.
                 
    RETURN "OK".
END PROCEDURE.
