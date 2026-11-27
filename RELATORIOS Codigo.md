# Relatórios — Sistema de Clínica Veterinária

10 consultas SQL que usam SELECT, WHERE, ORDER BY e JOIN. Rode cada uma separadamente no SQL Editor do Supabase.

## 1. Agenda de consultas de novembro de 2026

Consultas do mês com animal, tutor e veterinário, em ordem cronológica.

```sql
SELECT c.data_hora, a.nome AS animal, a.raca, t.nome AS tutor, v.nome AS veterinario, c.motivo, c.valor
FROM clinica.consulta c
JOIN clinica.prontuario p ON p.id_prontuario = c.id_prontuario
JOIN clinica.animal a ON a.id_animal = p.id_animal
JOIN clinica.tutor t ON t.id_tutor = a.id_tutor
JOIN clinica.veterinario v ON v.id_veterinario = c.id_veterinario
WHERE c.data_hora >= '2026-11-01' AND c.data_hora < '2026-12-01'
ORDER BY c.data_hora;
```

## 2. Animais alérgicos a medicamentos, com telefone do tutor

Ajuda a evitar prescrever algo a que o animal é alérgico e a contatar o tutor.

```sql
SELECT a.nome AS animal, a.raca, ap.alergia, t.nome AS tutor, tt.telefone
FROM clinica.alergia_prontuario ap
JOIN clinica.prontuario p ON p.id_prontuario = ap.id_prontuario
JOIN clinica.animal a ON a.id_animal = p.id_animal
JOIN clinica.tutor t ON t.id_tutor = a.id_tutor
JOIN clinica.telefone_tutor tt ON tt.id_tutor = t.id_tutor
WHERE ap.alergia IN ('Dipirona', 'Penicilina', 'Amoxicilina', 'Cefalexina', 'Ivermectina', 'Sulfa')
ORDER BY ap.alergia, a.nome;
```

## 3. Os 10 veterinários que mais faturaram em 2026

Soma o valor das consultas de cada veterinário no ano.

```sql
SELECT v.nome AS veterinario, v.crmv, COUNT(*) AS qtd_consultas, SUM(c.valor) AS faturamento
FROM clinica.veterinario v
JOIN clinica.consulta c ON c.id_veterinario = v.id_veterinario
WHERE c.data_hora >= '2026-01-01' AND c.data_hora < '2027-01-01'
GROUP BY v.id_veterinario, v.nome, v.crmv
ORDER BY faturamento DESC
LIMIT 10;
```

## 4. Tutores de Franca com dois ou mais animais

Clientes da cidade com mais de um animal cadastrado.

```sql
SELECT t.nome AS tutor, t.bairro, COUNT(a.id_animal) AS qtd_animais
FROM clinica.tutor t
JOIN clinica.animal a ON a.id_tutor = t.id_tutor
WHERE t.cidade = 'Franca'
GROUP BY t.id_tutor, t.nome, t.bairro
HAVING COUNT(a.id_animal) >= 2
ORDER BY qtd_animais DESC, t.nome;
```

## 5. Medicamentos abaixo de R$ 100 mais prescritos

Por quantos veterinários cada medicamento barato é prescrito.

```sql
SELECT m.nome AS medicamento, m.fabricante, m.valor, COUNT(*) AS qtd_veterinarios
FROM clinica.medicamento m
JOIN clinica.prescreve pr ON pr.id_medicamento = m.id_medicamento
WHERE m.valor < 100
GROUP BY m.id_medicamento, m.nome, m.fabricante, m.valor
ORDER BY qtd_veterinarios DESC, m.nome
LIMIT 15;
```

## 6. Animais idosos (12 anos ou mais)

Usa a idade (atributo derivado), calculada com AGE, para listar os pacientes idosos.

```sql
SELECT a.nome AS animal, a.raca, a.data_nascimento,
       EXTRACT(YEAR FROM AGE(a.data_nascimento)) AS idade,
       t.nome AS tutor, t.cidade
FROM clinica.animal a
JOIN clinica.tutor t ON t.id_tutor = a.id_tutor
WHERE AGE(a.data_nascimento) >= INTERVAL '12 years'
ORDER BY idade DESC, a.nome;
```

## 7. Atendimentos de alto valor (acima de R$ 600)

Cirurgias e emergências mais caras, do maior valor para o menor.

```sql
SELECT c.data_hora, c.motivo, c.diagnostico, c.valor, a.nome AS animal, v.nome AS veterinario
FROM clinica.consulta c
JOIN clinica.prontuario p ON p.id_prontuario = c.id_prontuario
JOIN clinica.animal a ON a.id_animal = p.id_animal
JOIN clinica.veterinario v ON v.id_veterinario = c.id_veterinario
WHERE c.valor > 600
ORDER BY c.valor DESC, c.data_hora;
```

## 8. Histórico de consultas de um animal

Consultas do animal de ID 1, da mais recente para a mais antiga. Troque o ID para ver outro animal.

```sql
SELECT a.nome AS animal, t.nome AS tutor, c.data_hora, c.motivo, c.diagnostico, v.nome AS veterinario
FROM clinica.animal a
JOIN clinica.tutor t ON t.id_tutor = a.id_tutor
JOIN clinica.prontuario p ON p.id_animal = a.id_animal
JOIN clinica.consulta c ON c.id_prontuario = p.id_prontuario
JOIN clinica.veterinario v ON v.id_veterinario = c.id_veterinario
WHERE a.id_animal = 1
ORDER BY c.data_hora DESC;
```

## 9. Motivos de consulta de gatos em 2025

Quantidade de consultas de felinos por motivo, com o valor médio.

```sql
SELECT c.motivo, COUNT(*) AS qtd_consultas, ROUND(AVG(c.valor), 2) AS valor_medio
FROM clinica.consulta c
JOIN clinica.prontuario p ON p.id_prontuario = c.id_prontuario
JOIN clinica.animal a ON a.id_animal = p.id_animal
WHERE a.raca IN ('SRD (gato)', 'Siamês', 'Persa', 'Maine Coon', 'Angorá', 'Sphynx')
  AND c.data_hora >= '2025-01-01' AND c.data_hora < '2026-01-01'
GROUP BY c.motivo
ORDER BY qtd_consultas DESC;
```

## 10. Veterinários que prescrevem medicamentos da Zoetis

Usa a tabela PRESCREVE (N:N) para ligar veterinários e medicamentos de um fabricante.

```sql
SELECT v.nome AS veterinario, v.crmv, m.nome AS medicamento, m.valor
FROM clinica.veterinario v
JOIN clinica.prescreve pr ON pr.id_veterinario = v.id_veterinario
JOIN clinica.medicamento m ON m.id_medicamento = pr.id_medicamento
WHERE m.fabricante = 'Zoetis'
ORDER BY v.nome, m.nome;
```
