# READ (SELECT) — Sistema de Clínica Veterinária

Consulta dos registros inseridos no CREATE: primeiro a carga completa, depois o registro de teste.

## Consultar todos os tutores (500 registros)

```sql
SELECT id_tutor, nome, cpf, email, cidade
FROM clinica.tutor
WHERE id_tutor <= 500
ORDER BY id_tutor;
```

## Consultar animais com seus tutores (600 registros)

```sql
SELECT a.id_animal, a.nome AS animal, a.raca, a.sexo, a.peso, t.nome AS tutor
FROM clinica.animal a
JOIN clinica.tutor t ON t.id_tutor = a.id_tutor
ORDER BY a.id_animal;
```

## Consultar o tutor de teste e o telefone

```sql
SELECT t.id_tutor, t.nome, t.email, t.cidade, tt.telefone
FROM clinica.tutor t
JOIN clinica.telefone_tutor tt ON tt.id_tutor = t.id_tutor
WHERE t.cpf = '52998224725'
ORDER BY tt.telefone;
```

## Consultar medicamento

```sql
SELECT id_medicamento, nome, valor, fabricante
FROM clinica.medicamento
WHERE nome LIKE '%Teste CRUD%'
ORDER BY id_medicamento;
```

## Resultado esperado

- A consulta de tutores retorna 500 linhas, e a de animais retorna 600, cada animal com o nome do tutor.
- Tutor "Derik Teste CRUD", e-mail derik.crud@email.com, cidade Franca, telefone 16991234567.
- Medicamento "Vermífugo Teste CRUD 50 mg comprimido", R$ 29,90, fabricante Ourofino.
