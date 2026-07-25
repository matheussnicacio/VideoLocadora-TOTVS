# VideoLocadora TOTVS

Sistema de gerenciamento para uma locadora de vídeos, desenvolvido em **Progress OpenEdge ABL** como projeto final do treinamento Progress OpenEdge Básico (TOTVS).

O sistema controla o cadastro de clientes, cidades, filmes e aluguéis, incluindo o relacionamento entre aluguéis e os filmes alugados, com geração de relatórios e exportação de dados em múltiplos formatos.

## Índice
- [Sobre o projeto](#sobre-o-projeto)
- [Funcionalidades](#funcionalidades)
- [Regras de negócio](#regras-de-negócio)
- [Estrutura das telas e botões](#estrutura-das-telas-e-botões)
- [Relatórios](#relatórios)
- [Exportação de dados](#exportação-de-dados)
- [Estrutura do banco de dados](#estrutura-do-banco-de-dados)
- [Estrutura do projeto](#estrutura-do-projeto)
- [Como executar](#como-executar)
- [Tecnologias](#tecnologias)
- [Origem](#origem)

## Sobre o projeto

Trabalho final do treinamento Progress OpenEdge Básico (TOTVS), com o objetivo de criar um sistema completo de controle de uma locadora de vídeos: cadastro de clientes, controle financeiro de aluguéis, e emissão de relatórios/arquivos de integração.

Além dos requisitos originais do treinamento, o projeto recebeu melhorias adicionais implementadas por conta própria, com destaque para uma tela de seleção de formato de exportação (Texto, Excel e Word), deixando o sistema mais completo e amigável do que o mínimo especificado.

## Funcionalidades

### Cadastro de Cidades
- Código gerado automaticamente pela sequência `seqCidade` na inclusão (campo fica habilitado somente nesse momento).
- Bloqueia a exclusão caso a cidade esteja vinculada a algum cliente, exibindo mensagem de erro.

### Cadastro de Clientes
- Código gerado automaticamente pela sequência `seqCliente` na inclusão.
- Exige um código de cidade válido — o cliente só é gravado se a cidade informada existir.
- Bloqueia a exclusão caso o cliente possua aluguéis, exibindo mensagem de erro.

### Cadastro de Filmes
- Código gerado automaticamente pela sequência `seqFilme` na inclusão.
- Bloqueia a exclusão caso o filme esteja vinculado a algum aluguel, exibindo mensagem de erro.

### Cadastro de Aluguéis e Filmes Alugados
- Código do aluguel gerado automaticamente pela sequência `seqAluguel` na inclusão.
- Exige um código de cliente válido — o aluguel só é gravado se o cliente informado existir.
- Cada filme do aluguel é adicionado em uma sub-tela própria (Filmes a Alugar), validando o código do filme e calculando o valor total do item (quantidade × valor do filme).
- Ao eliminar um aluguel, todos os itens (filmes) relacionados são eliminados em cascata.

### Menu principal
Tela inicial com acesso a todos os módulos: Cidades, Filmes, Clientes, Aluguéis, Relatório de Clientes, Relatório de Aluguéis e Sair.

## Regras de negócio

| Regra | Onde se aplica |
|---|---|
| Código do registro só é editável na inclusão | Cidades, Clientes, Filmes, Aluguéis |
| Código gerado a partir de sequência própria | Cidades, Clientes, Filmes, Aluguéis |
| Validação de chave estrangeira antes de gravar | Cliente → Cidade / Aluguel → Cliente / Item do aluguel → Filme |
| Bloqueio de exclusão se houver vínculo | Cidade (usada em Cliente), Cliente (usado em Aluguel), Filme (usado em Aluguel) |
| Exclusão em cascata | Aluguel → Itens (Aluguel_filmes) |

## Estrutura das telas e botões

Todas as telas de cadastro seguem o mesmo padrão de botões:

`<<` `<` `>` `>>` — navegação entre registros (primeiro, anterior, próximo, último)
`Adicionar` `Modificar` `Eliminar` — manutenção de registros
`Salvar` `Cancelar` — confirmação/cancelamento de inclusão ou alteração
`Exportar` — geração de arquivos de exportação
`Sair` — fecha a tela

### Regra de habilitação dos botões

| Estado da tela | Navegação / Sair / Exportar / Eliminar | Adicionar / Modificar | Salvar / Cancelar |
|---|---|---|---|
| Navegando (padrão) | Habilitado | Habilitado | Desabilitado |
| Incluindo ou alterando | Desabilitado | Desabilitado | Habilitado |

## Relatórios

- **Relatório de Clientes** — dados cadastrais completos (código, nome, endereço, cidade e observação).
- **Relatório de Aluguéis por Cliente** — lista os aluguéis do cliente com os respectivos filmes, quantidades, valores por item e total geral do aluguel.

## Exportação de dados

Requisito original: geração de um arquivo **JSON** com os aluguéis (incluindo todos os filmes do aluguel e seus valores), usado para integração com o sistema da franqueadora, além de um arquivo **CSV**.

**Melhoria implementada:** foi adicionada uma tela de seleção de formato na exportação, permitindo ao usuário escolher entre:
- **Texto (.txt)**
- **Excel (.xlsx)**
- **Word (.docx)**

Essa melhoria dá mais flexibilidade ao usuário final, que não precisa abrir um JSON/CSV bruto para conferir os dados exportados — pode gerar direto num formato legível e pronto para compartilhar.

## Estrutura do banco de dados

Banco `videoloc.db` (estrutura completa disponível em [`videoloc.df`](videoloc.df)), com as seguintes tabelas:

### Cidades
| Campo | Tipo | Formato | Obrigatório | Índice |
|---|---|---|---|---|
| CodCidade | Integer | `>>>>9` | Sim | PU |
| NomCidade | Character | `x(30)` | Sim | |
| CodUF | Character | `x(2)` | Sim | |

### Clientes
| Campo | Tipo | Formato | Obrigatório | Índice |
|---|---|---|---|---|
| CodCliente | Integer | `>>>>9` | Sim | PU |
| NomCliente | Character | `x(30)` | Sim | |
| CodEndereco | Character | `x(50)` | Não | |
| CodCidade | Integer | `>>>>9` | Sim | CE |
| Observacao | Character | `x(60)` | Não | |

### Filmes
| Campo | Tipo | Formato | Obrigatório | Índice |
|---|---|---|---|---|
| CodFilme | Integer | `>>>>9` | Sim | PU |
| NomFilme | Character | `x(60)` | Sim | |
| DesSinopse | Character | `x(200)` | Sim | |
| ValFilme | Decimal | `>>>>>>>9.99` | Sim | |
| CodGenero | Character | `x(20)` | Sim | |

### Alugueis
| Campo | Tipo | Formato | Obrigatório | Inicial | Índice |
|---|---|---|---|---|---|
| CodAluguel | Integer | `>>>>9` | Sim | | PU |
| CodCliente | Integer | `>>>>9` | Sim | | CE |
| DatAluguel | Date | `99/99/9999` | Sim | Today | |
| ValAluguel | Decimal | `>>>>>>>9.99` | Sim | | |
| Observacao | Character | `x(60)` | Não | | |

### Aluguel_filmes
| Campo | Tipo | Formato | Obrigatório | Índice |
|---|---|---|---|---|
| CodAluguel | Integer | `>>>>9` | Sim | PU |
| CodItem | Integer | `>>>>9` | Sim | PU |
| CodFilme | Integer | `>>>>9` | Sim | CE |
| NumQuantidade | Integer | `>>>>9` | Sim | |
| ValTotal | Decimal | `>>>>>>>9.99` | Sim | |

*PU = Primário e único · CE = Chave Estrangeira*

### Sequências
`seqCidade`, `seqCliente`, `seqAluguel`, `seqFilme` — todas com valor inicial 0, incremento 1, com ciclo (cycle = yes).

## Estrutura do projeto

```
videolocadora/
├── src/
│   └── main/
│       ├── cadastros/     # cad-cidades.p, cad-clientes.p, cad-filmes.p, cad-alugueis.p
│       ├── relatorios/    # rel-clientes.p, rel-alugueis.p
│       └── menu.p         # menu principal de acesso ao sistema
├── videoloc.df             # definição/esquema do banco de dados
├── .project / .propath / build.config   # configuração do projeto (Progress Developer Studio)
```

## Como executar

1. Ter o **Progress OpenEdge** (OpenEdge Developer Studio / Progress Developer Studio) instalado.
2. Criar um banco de dados vazio em `C:\dados\videoloc.db`.
3. Carregar a estrutura a partir do arquivo [`videoloc.df`](videoloc.df) (via `Data Dictionary` → `Load` ou utilitário `proutil`/`dbutil`).
4. Abrir o projeto no Progress Developer Studio, ajustando o `PROPATH` conforme necessário.
5. Configurar a conexão com o banco (`C:\dados\videoloc.db`).
6. Executar `menu.p` para abrir o menu principal do sistema.

## Tecnologias
- Progress OpenEdge ABL
- Banco de dados Progress OpenEdge (schema próprio, `videoloc.db`)

## Origem

Projeto desenvolvido como trabalho final do treinamento Progress OpenEdge Básico (TOTVS), a partir das especificações fornecidas pelo treinamento, com funcionalidades adicionais de exportação (Texto/Excel/Word) implementadas para enriquecer o sistema além do escopo mínimo pedido.
