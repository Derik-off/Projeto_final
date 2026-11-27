# UPDATE — Sistema de Clínica Veterinária

Atualização do e-mail e do endereço do tutor de teste e do preço do medicamento de teste. O `RETURNING` mostra os valores já alterados.

## Atualizar tutor

```sql
UPDATE clinica.tutor
SET email = 'derik.atualizado@email.com', bairro = 'Jardim Petráglia', numero = '250'
WHERE cpf = '52998224725'
RETURNING id_tutor, nome, email, bairro, numero;
```

## Atualizar medicamento

```sql
UPDATE clinica.medicamento
SET valor = 34.50
WHERE nome = 'Vermífugo Teste CRUD 50 mg comprimido'
RETURNING id_medicamento, nome, valor;
```

## Conferir a alteração

```sql
SELECT t.id_tutor, t.nome, t.email, t.bairro, t.numero, tt.telefone
FROM clinica.tutor t
JOIN clinica.telefone_tutor tt ON tt.id_tutor = t.id_tutor
WHERE t.cpf = '52998224725'
ORDER BY tt.telefone;
```

## Resultado esperado

- O tutor passa a ter o e-mail derik.atualizado@email.com, o bairro Jardim Petráglia e o número 250.
- O medicamento passa a custar R$ 34,50.
- A consulta de conferência mostra os dados novos gravados no banco.
