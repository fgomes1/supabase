# Teste Técnico: Backend de E-commerce com Supabase

Este repositório contém a solução para o teste técnico de Desenvolvedor Júnior/Estagiário, que consiste na construção de um backend para um sistema de e-commerce utilizando os recursos do Supabase.

## 1. Descrição do Projeto

O projeto implementa as seguintes funcionalidades principais[cite: 9]:
- Criação de tabelas para gerenciar clientes, produtos e pedidos[cite: 10].
- Implementação de Row-Level Security (RLS) para garantir o acesso seguro aos dados[cite: 11].
- Funções no banco de dados para automatizar o cálculo do total de pedidos[cite: 12].
- Views para otimizar e simplificar a consulta de dados[cite: 13].
- Edge Functions para automações, como envio de e-mails e exportação de dados em CSV[cite: 14, 15].

## 2. Estrutura do Banco de Dados

### Schema Relacional

O schema foi projetado para ser relacional e escalável, com tabelas para `clientes`, `produtos`, `pedidos` e uma tabela de junção `itens_pedido`.

```mermaid
erDiagram
    clientes {
        UUID id PK
        UUID user_id FK
        TEXT nome
        TEXT email
    }
    pedidos {
        UUID id PK
        UUID cliente_id FK
        status_pedido status
        NUMERIC total
    }
    itens_pedido {
        UUID id PK
        UUID pedido_id FK
        UUID produto_id FK
        INTEGER quantidade
        NUMERIC preco_unitario
    }
    produtos {
        UUID id PK
        TEXT nome
        NUMERIC preco
        INTEGER estoque
    }

    clientes ||--|{ pedidos : "realiza"
    pedidos ||--|{ itens_pedido : "contém"
    produtos ||--|{ itens_pedido : "é um"
```

### Migrations

Todos os scripts SQL para criar e configurar o banco de dados estão na pasta `supabase/migrations/`:
- **`..._criar_schema_inicial.sql`**: Define todas as tabelas e tipos.
- **`..._configurar_rls.sql`**: Ativa o RLS e cria todas as políticas de segurança.
- **`..._criar_views_e_funcoes.sql`**: Contém a view `detalhes_pedidos` e a lógica de trigger para cálculo de totais.

## 3. Segurança (RLS)

As políticas de RLS foram implementadas para garantir que um usuário só possa acessar e gerenciar seus próprios dados.
- **Clientes**: Só podem visualizar e editar seu próprio perfil.
- **Pedidos**: Só podem criar e visualizar seus próprios pedidos.
- **Produtos**: São públicos e podem ser visualizados por qualquer pessoa.

## 4. Edge Functions

Tres Edge Functions foram criadas para automações.

 ### a) Listar Todos os Pedidos 

- **Localização**: `supabase/functions/list-orders/`
- **Descrição**: Função administrativa essencial que retorna uma lista de todos os pedidos no sistema. **Use esta função primeiro para obter os `IDs` de pedidos** necessários para testar as outras duas funções.
- **Como Testar**: Faça uma requisição `GET` para o endpoint `/functions/v1/list-orders`. Nenhum corpo (`body`) é necessário.
- **Autenticação**: Por ser uma operação de administrador, requer a chave `service_role` no cabeçalho: `Authorization: Bearer [SUA_CHAVE_SERVICE_ROLE_AQUI]`.
- **Exemplo de Resposta**:
  ```json
  [
    {
      "id": "a1b2c3d4-e5f6-7890-1234-567890abcdef",
      "created_at": "2025-10-17T14:30:00.123Z",
      "status": "pendente",
      "total": "5150.65",
      "cliente_id": "z9y8x7w6-v5u4-3210-fedc-ba0987654321"
    },
    {
      "id": "f1e2d3c4-b5a6-0987-6543-210987654321",
      "created_at": "2025-10-16T11:00:00.456Z",
      "status": "enviado",
      "total": "399.90",
      "cliente_id": "a1b2c3d4-e5f6-7890-1234-567890abcdef"
    }
  ]
  ```

### b) Alterar Status de um Pedido

- **Localização**: `supabase/functions/alterar-status-pedido/`
- **Descrição**: Função administrativa para alterar o status de um pedido (ex: de 'pago' para 'enviado'). Por ser uma operação privilegiada, requer a chave `service_role` para autenticação.
- **Como Testar**: Faça uma requisição `POST` para o endpoint `/functions/v1/alterar-status-pedido` com o corpo:
  ```json
  {
    "pedido_id": "COLE_O_UUID_DE_UM_PEDIDO_EXISTENTE_AQUI",
    "novo_status": "enviado"
  }
  ```
- **Autenticação**: No cabeçalho (`Header`) da requisição, use `Authorization: Bearer [SUA_CHAVE_SERVICE_ROLE_AQUI]`.

### c) Exportar Pedido para CSV

- **Localização**: `supabase/functions/exportar-pedido-csv/`
- **Descrição**: Recebe um `pedido_id` e retorna um arquivo CSV com todos os itens e detalhes do pedido.
- **Como Testar**: Faça uma requisição `POST` para o endpoint `/functions/v1/exportar-pedido-csv` com o corpo:
  ```json
  {
    "pedido_id": "COLE_O_UUID_DE_UM_PEDIDO_EXISTENTE_AQUI"
  }
  ```
 ## 5. Testando com um Cliente REST

Para facilitar os testes das Edge Functions, o projeto inclui a pasta `testes-edges-functions` com um arquivo `requests.rest` pronto para uso com a extensão [REST Client](https://marketplace.visualstudio.com/items?itemName=humao.rest-client) do VS Code.

Para realizar as requisições, entre em contato pelo e-mail **franciney01@gmail.com** para receber a chave da API (`service_role_key`) e o ID do projeto Supabase. Com essas informações, você poderá preencher as variáveis no arquivo `.rest` e executar os testes sem problemas.

---
*Este projeto foi desenvolvido seguindo os critérios de avaliação de funcionamento, código limpo, segurança, desempenho e clareza.*
