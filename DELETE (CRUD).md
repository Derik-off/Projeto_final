# DELETE — Sistema de Clínica Veterinária

Exclusão do tutor e do medicamento de teste. Como a tabela `telefone_tutor` usa `ON DELETE CASCADE`, o telefone do tutor é apagado junto com ele.

## Excluir tutor

```sql
DELETE FROM clinica.tutor
WHERE cpf = '52998224725'
RETURNING id_tutor, nome;
```

## Excluir medicamento

```sql
DELETE FROM clinica.medicamento
WHERE nome = 'Vermífugo Teste CRUD 50 mg comprimido'
RETURNING id_medicamento, nome;
```

## Conferir a exclusão

```sql
SELECT COUNT(*) AS tutores_restantes
FROM clinica.tutor
WHERE cpf = '52998224725';
```

```sql
SELECT COUNT(*) AS telefones_restantes
FROM clinica.telefone_tutor tt
LEFT JOIN clinica.tutor t ON t.id_tutor = tt.id_tutor
WHERE t.id_tutor IS NULL;
```

## Resultado esperado

- Os dois DELETEs retornam o registro que foi excluído.
- `tutores_restantes` = 0: o tutor não existe mais.
- `telefones_restantes` = 0: nenhum telefone ficou sem dono, porque o CASCADE apagou o telefone junto.
