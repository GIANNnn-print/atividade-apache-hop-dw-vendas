# Atividade Apache Hop - Pipeline `dw_vendas`

Projeto preparado para a atividade de construcao de uma tabela fato no Apache Hop. A pipeline integra as tabelas `Vendas`, `Produtos` e `Vendedor`, calcula `valor_total = quantidade * preco_unitario` e carrega o resultado na tabela `dw_vendas` no PostgreSQL.

> Observacao: esta entrega nao adiciona dados novos. Ela usa apenas os arquivos SQL ja existentes em `Base de dados/`.

## Integrantes da dupla

- Gianluca Ferrer de Paula Bastos - Matricula: 36019195
- Lyan Luiz Schrock da Costa - Matricula: 36019659

## Tecnologias usadas

- Apache Hop Web
- PostgreSQL 15
- pgAdmin 4
- Docker Compose
- SQL

## Estrutura do projeto

```text
.
|-- Atividade proposta.md
|-- Base de dados/
|   |-- tabela-produto.sql
|   |-- tabela-vendedor.sql
|   |-- tabela-vendas.sql
|   `-- planilhas.txt
|-- docs/
|   `-- pipeline.md
|-- hop-projects/
|   |-- dw_vendas.hpl
|   |-- README.md
|   `-- metadata/rdbms/postgres-hopdb.json
|-- sql/
|   `-- criar_dw_vendas.sql
|-- CHECKLIST_ENTREGA.md
|-- docker-compose.yml
`-- README.md
```

## Passo a passo de execucao

1. Suba o ambiente Docker:

```bash
docker compose up -d
```

2. Acesse o pgAdmin:

```text
http://localhost:5050
```

Credenciais do pgAdmin:

```text
Email: admin@admin.com
Senha: admin
```

3. Conecte o pgAdmin ao PostgreSQL:

```text
Host: postgres
Porta: 5432
Database: hopdb
Usuario: hopuser
Senha: hopsenha
```

4. Execute os scripts de origem no Query Tool do pgAdmin, nesta ordem:

```text
Base de dados/tabela-vendedor.sql
Base de dados/tabela-produto.sql
Base de dados/tabela-vendas.sql
```

5. Execute o script de criacao da tabela destino:

```text
sql/criar_dw_vendas.sql
```

6. Acesse o Apache Hop Web:

```text
http://localhost:8080/ui
```

7. Confirme a conexao relacional no Hop para o PostgreSQL. A metadata ja foi deixada em `hop-projects/metadata/rdbms/postgres-hopdb.json`:

```text
Connection name: postgres-hopdb
Connection type: PostgreSQL
Server host name: postgres
Port number: 5432
Database name: hopdb
Username: hopuser
Password: hopsenha
```

8. Abra a pipeline pronta no Apache Hop:

```text
hop-projects/dw_vendas.hpl
```

9. Execute a pipeline no Apache Hop.

10. Valide a carga no PostgreSQL:

```sql
SELECT * FROM dw_vendas;
SELECT COUNT(*) FROM dw_vendas;
```

## Explicacao da pipeline

A pipeline deve conter tres entradas de tabela:

- `Vendas`: registros de vendas, com `id_venda`, `data`, `id_vendedor`, `id_produto` e `quantidade`.
- `Produtos`: catalogo de produtos, com `id_produto`, `nome_produto`, `categoria` e `preco_unitario`.
- `Vendedor`: cadastro de vendedores, com `id_vendedor`, `nome`, `equipe`, `regiao` e `meta_mensal`.

Os dados precisam estar ordenados antes dos joins. Na pipeline pronta, os `Table Input` usam alias nos campos para evitar duplicidade apos os joins, mantendo somente dados das tabelas originais:

```sql
SELECT ID_Venda AS id_venda, Data AS data_venda, ID_Vendedor AS id_vendedor, ID_Produto AS id_produto, Quantidade AS quantidade
FROM Vendas
ORDER BY ID_Produto, ID_Vendedor;

SELECT ID_Produto AS produto_id, Nome_Produto AS produto_nome, Categoria AS categoria, Preco_Unitario AS preco_unitario
FROM Produtos
ORDER BY ID_Produto;

SELECT ID_Vendedor AS vendedor_id, Nome AS vendedor_nome, Equipe AS equipe, Regiao AS regiao, Meta_Mensal AS meta_mensal
FROM Vendedor
ORDER BY ID_Vendedor;
```

Depois das entradas, a pipeline faz dois `Merge Join`. Antes do segundo join, inclua um `Sort Rows` no resultado do primeiro join para ordenar por `ID_Vendedor`, pois o `Merge Join` exige que os fluxos estejam ordenados pela chave usada.

- `Vendas + Produtos`, usando `id_produto`.
- Resultado anterior + `Vendedor`, usando `id_vendedor`.

Em seguida, o transform `Calculator` cria a coluna:

```text
valor_total = quantidade * preco_unitario
```

O transform `Select Values` organiza os nomes e tipos das colunas finais. Por fim, o transform `Table Output` grava os dados na tabela `dw_vendas`.

## Campos esperados em `dw_vendas`

```text
id_venda
data_venda
id_vendedor
vendedor_nome
equipe
regiao
meta_mensal
id_produto
produto_nome
categoria
quantidade
preco_unitario
valor_total
```

O campo `valor_total` deve ser calculado na pipeline com `quantidade * preco_unitario`. O campo `Total` existente na tabela `Vendas` nao deve substituir esse calculo.

## Arquivos principais da entrega

- `README.md`: documentacao geral da atividade.
- `sql/criar_dw_vendas.sql`: criacao da tabela destino.
- `docs/pipeline.md`: explicacao detalhada da pipeline no Apache Hop.
- `CHECKLIST_ENTREGA.md`: checklist para revisar antes do envio.
- `hop-projects/dw_vendas.hpl`: pipeline pronta para abrir e executar no Apache Hop.
