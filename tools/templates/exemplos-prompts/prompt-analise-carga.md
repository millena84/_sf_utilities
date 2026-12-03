Contexto
Preciso de um utilitário de linha de comando que extraia dados de produção e carregue em um ambiente de desenvolvimento, respeitando as dependências entre objetos. A extração já foi realizada: os dados estão em <DIR_STAGING> e os Ids são os de produção. A carga deve ir para a org de desenvolvimento. O escopo inicial é <OBJ_RAIZ> e os objetos listados abaixo.

Antes de começar, leia <DOC_ANALISE>, <DOC_MAPA_1> e <DOC_MAPA_2>. Se algo nesses documentos conflitar com o describe real da org, pare e me avise antes de seguir.

Ordem de carga (nível N só depende de níveis anteriores)
- Nível 0: <OBJ_NIVEL_0_1>, <OBJ_NIVEL_0_2>, ...
- Nível 1: <OBJ_NIVEL_1_1>, ...
- Nível 2: <OBJ_NIVEL_2_1>, ...
- Nível 3: <OBJ_NIVEL_3_1>, ...
- Nível 4: <OBJ_NIVEL_4_1>, ...
- Nível 5: <OBJ_NIVEL_5_1>, ...
- Nível 6: <OBJ_NIVEL_6_1>, ...
- Nível 7: <OBJ_NIVEL_7_1>, ...

Campo adiado (ciclo no nível de objeto)
- <CAMPO_ADIADO> fica vazio na inserção e é preenchido em uma passagem posterior, depois que <OBJ_REFERENCIADO_ADIADO> existe.

Fora do escopo desta carga
- <OBJS_FORA_ESCOPO>: fluxo próprio ou não carregados nesta carga.
- Custom Metadata: implantação, não carga.
- Lookups para objetos de outros produtos: se o objeto de destino não estiver na carga, o valor é mapeado ou zerado, nunca criado como dependência.
- Autorreferências (Account.ParentId, Contact.ReportsToId e similares): inserir sem o pai e atualizar depois.
- Campos gerenciados pela plataforma (<CAMPOS_GERENCIADOS>) não entram na carga, salvo decisão explícita registrada.

Requisitos funcionais
1. Extração: já foi realizada. Use os dados de <DIR_STAGING> como entrada e não refaça a extração de produção.
2. Staging: leia os dados de <DIR_STAGING>. Não copie esses dados para o repositório.
3. Transformação:
   - mantenha um mapa persistente de Id de origem para Id de destino, por execução;
   - usuários: mapa configurável por username, com usuário de carga como fallback;
   - máscara determinística de dados pessoais nos campos listados em <CAMPOS_PESSOAIS>, usando HMAC com chave lida de variável de ambiente. A chave nunca é gravada;
   - campos de outros produtos, quando não estiverem no escopo, são zerados e registrados no relatório.
4. Carga: use o alias <ALIAS_DEV>, na ordem dos níveis. Prefira upsert com external ID quando houver. Caso contrário, insert com o mapa de Ids. Confirme na documentação qual comando serve para cada volume (ex.: import tree para volumes pequenos, bulk para grandes).
5. Passagem 2: atualize os campos adiados e as autorreferências usando o mapa.
6. Dry-run como padrão: gere um relatório sem nenhuma escrita, com contagem por objeto, lookups sem destino, campos adiados e colisões. A escrita só acontece com flag explícita.

Guardas de segurança (obrigatórias)
- Recuse executar se o alias de origem permitir escrita. Documente como verificou.
- Recuse executar se o alias de destino for de produção. Verifique o tipo da org pelo retorno de `sf org display --json`. Se esse retorno não expuser o tipo, exija confirmação digitada com o nome da org.
- Logs sem dado pessoal: apenas Ids, nomes de objetos, códigos de erro e contagens.
- Nenhuma credencial, token, chave ou registro real no código, nos testes ou na documentação.

Testes
- Unitários: ordenação em níveis, detecção de ciclo (a fixture de ciclo precisa produzir exatamente o campo adiado descrito acima), máscara determinística, mapa de Ids, zeragem de campo fora de escopo.
- Integração: somente em sandbox de desenvolvimento, com amostra pequena. Não rode contra produção.
- No relatório final, separe o que foi validado por teste unitário, por dry-run e por carga real em sandbox. Não declare validação que não foi feita.

Entregáveis
- Código em uma pasta própria, com README de uso.
- Um ADR curto justificando a linguagem escolhida (<LINGUAGEM>: Node/TypeScript como plugin do sf CLI ou Python chamando o sf CLI).
- Testes e relatório de validação.
- Lista de decisões que dependem de mim.

Não faça commit, push nem execução contra nenhuma org sem minha autorização explícita. Quando terminar a implementação e os testes unitários, pare e me reporte o que foi feito, o que foi validado, as pendências e o próximo passo.