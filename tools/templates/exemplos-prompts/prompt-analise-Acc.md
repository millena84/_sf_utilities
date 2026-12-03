Contexto
Estamos preparando uma carga de dados de produção para desenvolvimento nesta org Salesforce. O schema de referência é o `_NOME_ORG_`, com o pacote `_Tech_`. Antes de qualquer código, preciso que você entenda e documente como Account e Contact devem ser carregados, e que investigue um erro HTTP 403 ocorrido em uma tentativa de inserção de Account.

Regras desta tarefa
- Somente leitura, salvo a exceção explícita da `Parte C`, que depende de autorização minha.
- Não execute DML, não crie nem altere metadados, não faça deploy e não altere configuração da org.
- Use describe e metadados. Consultas de contagem ou amostra mínima são aceitas, mas não copie registros reais para o repositório, para arquivos versionados ou para a resposta.
- Não invente campos, valores, defaults, caminhos de Setup ou regras. Quando não puder verificar algo, marque como "não verificado".
- Registre a versão da API usada e a data da verificação.
- Não faça commit nem push sem minha autorização.

Parte A: modelo de Account e Contact
1. A org usa Person Accounts (IsPersonAccount)? Se sim, como isso muda o modelo de Account e Contact nesta carga?
2. Campos obrigatórios de Account e Contact (createable e não nillable), defaults e picklists com restrição de valor.
3. Contact.AccountId: é obrigatório nesta org? Contact pode existir sem Account?
4. Hierarquias: Account.ParentId e Contact.ReportsToId. Há risco de ciclo? Como tratar na carga?
5. Lookups de Account e Contact, separados em:
   a. os que pertencem ao escopo do Workflow de Veículos;
   b. os de outros produtos (prefixos `_suprimido$`, entre outros que aparecerem);
   c. os que apontam para User (ex.: _Apr_1__c, _Coo_Man__c, _CoUserId__c e outros), que exigem mapeamento de usuário.
6. Validation rules, triggers, flows, duplicate rules e matching rules em Account e Contact que disparam em insert ou update. Avalie o impacto em uma carga em massa.
7. Campos de dado pessoal ou sensível (nome, CPF/CNPJ, e-mail, telefone, endereço): liste por nome de campo e tipo. Não registre valores.
8. OwnerId e usuários: como mapear para a org de destino? Existe usuário de carga padrão?
9. Campos de sistema, calculados ou somente leitura que não devem ser enviados.

Parte B: investigação do HTTP 403 em insert de Account (somente análise)
Contexto do erro: a tentativa de carregar Account pelo Salesforce Inspector, com usuário System Administrator, sem o campo ParentId, retornou HTTP 403. Na mesma org, outras tabelas carregaram com sucesso pelo mesmo usuário. A permissão "API Enabled" foi descartada como causa, porque ela afetaria todos os objetos.

Referência de documentação: a documentação de códigos de status da API REST descreve o 403 como requisição recusada, em que o usuário logado deve ter as permissões adequadas. Quando o errorCode é REQUEST_LIMIT_EXCEEDED, a org excedeu o limite de requisições à API. Erros de sessão são 401 e erros de requisição malformada são 400. Consulte a documentação da versão usada para confirmar esses mapeamentos.

Importante: não há base na documentação para afirmar que um flow ou trigger retorna 403. Não trate essas hipóteses como causa provável sem evidência do errorCode e do log de depuração.

Hipóteses a verificar, da mais alinhada à mais fraca:
1. Permissão específica de criação de Account para o usuário efetivamente logado. Verifique:
   a. qual usuário aparece no Inspector (a ferramenta pode estar em outra sessão ou outra org);
   b. perfil e conjuntos de permissões atribuídos, com foco na permissão de criação de Account;
   c. existência de regras de restrição ou de escopo aplicadas a Account, e se elas valem para administradores.
2. Limite de API no momento da tentativa. Verifique em que horário as outras tabelas foram carregadas e o consumo de API naquele dia. Carregar outras tabelas não exclui esse caso se os horários forem diferentes.
3. Algum campo específico do payload que o usuário não pode gravar, ou um OwnerId apontando para usuário sem acesso. Trate como hipótese fraca até o teste da Parte C.

Investigue sem alterar configuração:
- descreva o perfil e as permissões do usuário relevantes para Account;
- liste regras de restrição e de escopo existentes para Account;
- liste triggers e flows ativos em Account, indicando quais disparam em insert, e se algum faz chamada externa ou lança exceção explícita;
- verifique o histórico de login do usuário no período da tentativa, sem registrar IPs ou dados pessoais no documento.

Parte C: teste mínimo (somente com minha autorização explícita)
Não execute esta parte sem eu autorizar, nem sem confirmar o alias de destino. Se eu autorizar, a sequência é:
1. Confirme que o alias é de sandbox de desenvolvimento, pelo retorno de `sf org display --json` ou outra forma documentada.
2. Crie uma única Account somente com o campo Name, usando o sf CLI.
3. Se der 403, registre o errorCode e a mensagem completa.
4. Se funcionar, adicione os campos do payload em blocos até reproduzir o erro, e registre o campo que causa a falha.
5. Remova o registro de teste ao final.
Nenhum dado real pode ser usado nesse teste.

Entregáveis
Crie o arquivo `docs/carga/account-contact.md` com:
- resumo executivo;
- universo de campos considerado e como foi obtido;
- classificação de cada campo: escopo, obrigatório, sistema, dado pessoal, lookup externo, lookup para User;
- seção "Investigação do 403", com as hipóteses, a evidência de cada uma (ou a marcação "não verificado"), e o que falta para confirmar;
- riscos e bloqueios encontrados;
- sequência de carga recomendada para Account e Contact, incluindo autorreferências;
- o que foi validado por describe, o que exige teste em sandbox e o que depende de dado que ainda não temos;
- lista de perguntas em aberto que só eu posso responder.

Não altere código existente. Quando terminar a Parte B, pare e me reporte o resumo, as hipóteses em aberto e as perguntas. Só execute a Parte C depois da minha autorização.