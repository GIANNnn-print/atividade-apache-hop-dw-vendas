# Pipeline `dw_vendas`

Esta documentacao descreve a pipeline da atividade no Apache Hop. O objetivo e integrar as tabelas `Vendas`, `Produtos` e `Vendedor`, calcular `valor_total = quantidade * preco_unitario` e carregar a tabela final `dw_vendas`.

## Origem dos dados

Use somente os arquivos existentes na pasta `Base de dados/`:

- `tabela-vendedor.sql`
- `tabela-produto.sql`
- `tabela-vendas.sql`

Execute esses scripts no PostgreSQL antes de rodar a pipeline. A ordem recomendada e:

1. `tabela-vendedor.sql`
2. `tabela-produto.sql`
3. `tabela-vendas.sql`

## Tabela destino

Antes de executar a pipeline, crie a tabela destino com:

```text
sql/criar_dw_vendas.sql
```

Campos esperados:

| Campo | Origem/calculo |
|---|---|
| `id_venda` | `Vendas.ID_Venda` |
| `data_venda` | `Vendas.Data` |
| `id_vendedor` | `Vendas.ID_Vendedor` |
| `vendedor_nome` | `Vendedor.Nome` |
| `equipe` | `Vendedor.Equipe` |
| `regiao` | `Vendedor.Regiao` |
| `meta_mensal` | `Vendedor.Meta_Mensal` |
| `id_produto` | `Vendas.ID_Produto` |
| `produto_nome` | `Produtos.Nome_Produto` |
| `categoria` | `Produtos.Categoria` |
| `quantidade` | `Vendas.Quantidade` |
| `preco_unitario` | `Produtos.Preco_Unitario` |
| `valor_total` | `Quantidade * Preco_Unitario` |

## Desenho da pipeline

```text
Table Input - Vendas
        |
        | id_produto
        v
Merge Join 1 <----- Table Input - Produtos
        |
        v
Sort Rows - ID_Vendedor
        |
        | id_vendedor
        v
Merge Join 2 <----- Table Input - Vendedor
        |
        v
Calculator - valor_total
        |
        v
Select Values - campos finais
        |
        v
Table Output - dw_vendas
```

## Configuracao dos transforms

### 1. Table Input - Vendas

Conexao: `postgres-hopdb`

```sql
SELECT
    ID_Venda AS id_venda,
    Data AS data_venda,
    ID_Vendedor AS id_vendedor,
    ID_Produto AS id_produto,
    Quantidade AS quantidade
FROM Vendas
ORDER BY ID_Produto, ID_Vendedor;
```

Campos principais:

- `id_venda`
- `data_venda`
- `id_vendedor`
- `id_produto`
- `quantidade`

O campo `Total` pode vir da origem, mas nao deve substituir o calculo solicitado na atividade.

### 2. Table Input - Produtos

Conexao: `postgres-hopdb`

```sql
SELECT
    ID_Produto AS produto_id,
    Nome_Produto AS produto_nome,
    Categoria AS categoria,
    Preco_Unitario AS preco_unitario
FROM Produtos
ORDER BY ID_Produto;
```

Campos principais:

- `produto_id`
- `produto_nome`
- `categoria`
- `preco_unitario`

### 3. Table Input - Vendedor

Conexao: `postgres-hopdb`

```sql
SELECT
    ID_Vendedor AS vendedor_id,
    Nome AS vendedor_nome,
    Equipe AS equipe,
    Regiao AS regiao,
    Meta_Mensal AS meta_mensal
FROM Vendedor
ORDER BY ID_Vendedor;
```

Campos principais:

- `vendedor_id`
- `vendedor_nome`
- `equipe`
- `regiao`
- `meta_mensal`

### 4. Merge Join 1 - Vendas + Produtos

- First Transform: `Vendas`
- Second Transform: `Produtos`
- Join Type: `INNER`
- Key Fields: `id_produto` no fluxo de vendas e `produto_id` no fluxo de produtos

Esse join adiciona as informacoes do produto em cada venda.

### 5. Sort Rows - ID_Vendedor

- Transform de entrada: resultado do `Merge Join 1`
- Campo de ordenacao: `id_vendedor`
- Ordem: crescente

Esse passo garante que o segundo `Merge Join` receba o fluxo principal ordenado pela mesma chave usada no join com `Vendedor`.

### 6. Merge Join 2 - Resultado + Vendedor

- First Transform: resultado do `Sort Rows - ID_Vendedor`
- Second Transform: `Vendedor`
- Join Type: `INNER`
- Key Fields: `id_vendedor` no fluxo principal e `vendedor_id` no fluxo de vendedor

Esse join adiciona as informacoes do vendedor em cada venda.

### 7. Calculator - valor_total

Configure uma nova coluna:

| Opcao | Valor |
|---|---|
| New field | `valor_total` |
| Calculation | `A * B` |
| Field A | `quantidade` |
| Field B | `preco_unitario` |
| Value type | `Number` ou `BigNumber` |

### 8. Select Values - campos finais

Use o `Select Values` para manter e renomear os campos finais:

| Campo de entrada | Campo final |
|---|---|
| `id_venda` | `id_venda` |
| `data_venda` | `data_venda` |
| `id_vendedor` | `id_vendedor` |
| `vendedor_nome` | `vendedor_nome` |
| `equipe` | `equipe` |
| `regiao` | `regiao` |
| `meta_mensal` | `meta_mensal` |
| `id_produto` | `id_produto` |
| `produto_nome` | `produto_nome` |
| `categoria` | `categoria` |
| `quantidade` | `quantidade` |
| `preco_unitario` | `preco_unitario` |
| `valor_total` | `valor_total` |

Os campos tecnicos `produto_id` e `vendedor_id` entram apenas para fazer os joins e nao sao enviados para `dw_vendas`.

### 9. Table Output - dw_vendas

- Target table: `dw_vendas`
- Specify database fields: marcado
- Truncate table: opcional, recomendado para reexecutar a atividade sem duplicar carga
- Mapeamento: campos finais do `Select Values` para as colunas de `dw_vendas`

## Validacao

Depois de executar a pipeline, rode no PostgreSQL:

```sql
SELECT *
FROM dw_vendas
ORDER BY id_venda;
```

Para conferir o calculo:

```sql
SELECT
    id_venda,
    quantidade,
    preco_unitario,
    valor_total,
    quantidade * preco_unitario AS valor_total_conferido
FROM dw_vendas;
```

Os valores de `valor_total` devem coincidir com `quantidade * preco_unitario`.
