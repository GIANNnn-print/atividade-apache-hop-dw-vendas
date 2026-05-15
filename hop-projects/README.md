# Projetos Apache Hop

Esta pasta contem o arquivo `.hpl` criado para a atividade.

Pipeline pronta:

```text
dw_vendas.hpl
```

A metadata da conexao PostgreSQL tambem foi incluida em:

```text
metadata/rdbms/postgres-hopdb.json
```

Essa pasta e mapeada no container do Hop pelo `docker-compose.yml`:

```text
./hop-projects:/files
```
