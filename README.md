# VideoLocadora TOTVS

Sistema de gerenciamento para uma locadora de vídeos, desenvolvido em **Progress OpenEdge ABL** como projeto final do treinamento Progress OpenEdge Básico (TOTVS).

O sistema controla o cadastro de clientes, cidades, filmes e aluguéis, incluindo o relacionamento entre aluguéis e os filmes alugados, com geração de relatórios e exportação de dados.

## Funcionalidades

### Cadastros
- **Cidades** — código gerado automaticamente via sequência na inclusão; bloqueia exclusão se a cidade estiver vinculada a algum cliente.
- **Clientes** — vinculado a uma cidade válida; código gerado via sequência; bloqueia exclusão se o cliente possuir aluguéis.
- **Filmes** — código gerado via sequência; bloqueia exclusão se o filme estiver vinculado a algum aluguel.
- **Aluguéis e Filmes Alugados** — vinculado a um cliente válido; permite adicionar múltiplos filmes por aluguel (cada item validado contra um filme existente); ao eliminar um aluguel, os itens (filmes) são eliminados em cascata.

### Navegação e controle das telas
Todas as telas de cadastro possuem os botões padrão:
`<<` `<` `>` `>>` — navegação entre registros
`Adicionar` `Modificar` `Eliminar` `Salvar` `Cancelar` — manutenção de registros
`Exportar` `Sair`

O habilitar/desabilitar dos botões segue o estado da tela (navegação vs. inclusão/alteração), conforme especificação do treinamento.

### Relatórios
- Relatório de dados cadastrais de Clientes
- Relatório de Aluguéis por Cliente, com os filmes do aluguel, quantidades, valores e totais

### Exportação de dados
Além da exportação padrão em **JSON** e **CSV** (usada para integração com o sistema da franqueadora), foi adicionada uma tela de seleção de formato de exportação, permitindo ao usuário escolher entre:
- **Texto (.txt)**
- **Excel (.xlsx)**
- **Word (.docx)**

Essa melhoria deixa a exportação mais flexível, sem exigir que o usuário abra um arquivo bruto de JSON/CSV para conferir os dados.

## Estrutura do banco de dados

Banco `videoloc.db` (estrutura completa em `videoloc.df`), com as tabelas:

| Tabela | Descrição |
|---|---|
| `Cidades` | Código, nome e UF |
| `Clientes` | Código, nome, endereço, cidade (FK) e observação |
| `Filmes` | Código, nome, sinopse, valor e gênero |
| `Alugueis` | Código, cliente (FK), data e valor total |
| `Aluguel_filmes` | Itens de cada aluguel (filme, quantidade e valor total), com exclusão em cascata pelo aluguel |

Sequências utilizadas para geração automática de código: `seqCidade`, `seqCliente`, `seqFilme`, `seqAluguel`.

## Estrutura do projeto

```
videolocadora/
├── src/
│   └── main/
│       ├── cadastros/     # cad-cidades.p, cad-clientes.p, cad-alugueis.p ...
│       ├── relatorios/    # rel-clientes.p, rel-alugueis.p
│       └── menu.p         # menu principal de acesso ao sistema
├── videoloc.df             # definição/esquema do banco de dados
├── .project / .propath / build.config   # configuração do projeto (Progress Developer Studio)
```

## Tecnologias
- Progress OpenEdge ABL
- Banco de dados Progress OpenEdge (Sports2000-style, estrutura própria `videoloc.db`)

## Origem
Projeto desenvolvido como trabalho final do Bootcamp/Treinamento Progress OpenEdge Básico (TOTVS), a partir das especificações fornecidas, com funcionalidades adicionais de exportação implementadas para enriquecer o sistema.
