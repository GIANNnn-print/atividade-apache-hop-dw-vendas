# Checklist de entrega

## Documentacao

- [x] README com objetivo da atividade.
- [x] README com tecnologias usadas.
- [x] README com passo a passo de execucao.
- [x] README com explicacao resumida da pipeline.
- [x] Documentacao detalhada da pipeline em `docs/pipeline.md`.
- [x] Preencher os nomes dos integrantes da dupla no `README.md`.

## Banco de dados

- [x] Script SQL de criacao da tabela `dw_vendas` em `sql/criar_dw_vendas.sql`.
- [ ] Executar `Base de dados/tabela-vendedor.sql` no PostgreSQL.
- [ ] Executar `Base de dados/tabela-produto.sql` no PostgreSQL.
- [ ] Executar `Base de dados/tabela-vendas.sql` no PostgreSQL.
- [ ] Executar `sql/criar_dw_vendas.sql` no PostgreSQL.

## Apache Hop

- [x] Criar a metadata da conexao `postgres-hopdb` no projeto Hop.
- [x] Criar tres transforms `Table Input`: `Vendas`, `Produtos` e `Vendedor`.
- [x] Ordenar os dados por `ID_Produto` e `ID_Vendedor`, conforme o enunciado.
- [x] Criar o primeiro `Merge Join` entre `Vendas` e `Produtos` por produto.
- [x] Ordenar o resultado do primeiro join por vendedor.
- [x] Criar o segundo `Merge Join` com `Vendedor` por vendedor.
- [x] Criar o campo `valor_total` no `Calculator`.
- [x] Selecionar e renomear os campos finais no `Select Values`.
- [x] Carregar a tabela `dw_vendas` com `Table Output`.
- [x] Salvar a pipeline `.hpl` em `hop-projects/`.

## Validacao final

- [ ] Executar a pipeline sem erros.
- [ ] Validar `SELECT COUNT(*) FROM dw_vendas;`.
- [ ] Validar que `valor_total = quantidade * preco_unitario`.
- [ ] Confirmar que nenhum dado novo foi inventado ou inserido manualmente.
- [ ] Enviar o projeto completo ao GitHub.
