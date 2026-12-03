# Base da org — padrões descobertos

> Arquivo vivo. Toda skill **lê** este arquivo antes de começar e **acrescenta** aqui o que descobriu de recorrente na org.
> Cada padrão tem evidência. Nada de suposição.

## Convenções de nome
| Padrão | Exemplo | Evidência |
|---|---|---|
| Sigla = prefixo do objeto | `FNN_Carrinhos__c` → FNN | (lista de objetos de partida) |

## Onde ficam os endpoints
| Padrão | Exemplo | Evidência |
|---|---|---|

## Classes genéricas de integração (HTTP, log, retry)
| Classe | Papel | Quem chama | Evidência |
|---|---|---|---|

## Tratamento de erro e log
| Padrão | Exemplo | Evidência |
|---|---|---|

## Sistemas externos confirmados
| Sistema | Domínio / credencial | Siglas | Evidência |
|---|---|---|---|

## Armadilhas já encontradas
- Named Credential do formato novo: a URL fica em `<namedCredentialParameters>` com `parameterType = Url`.
- `sourceTemplate` de Flow indica origem de criação, não dependência.
- Endereço que chega por parâmetro de uma classe genérica: seguir a trilha **para trás** (quem chama).
- Custom Setting: valor fora do repositório → DANGER.
