# Sistema de Clínica Veterinária — Banco de Dados

Trabalho da disciplina de Modelagem de Banco de Dados. O banco foi modelado (conceitual e lógico) e implementado em PostgreSQL no Supabase, no schema `clinica`.

| Pasta | Conteúdo |
| --- | --- |
| [`scripts/`](scripts) | Todos os scripts SQL usados |
| [`diagramas/`](diagramas) | DER e modelo lógico |
| [`prints/`](prints) | Prints do Supabase (implementação física, dados, CRUD e relatórios) |

---

## 1. Cenário

### A empresa

A **Clínica Veterinária Patas & Cia** é uma clínica de pequeno porte em Franca (SP) que atende cães, gatos e outros animais domésticos. Funciona de segunda a sábado e conta com uma recepcionista, médicos veterinários de várias especialidades e um estoque próprio de medicamentos.

Os clientes da clínica são os **tutores**, pessoas responsáveis por um ou mais animais. Cada animal é levado para consultas de rotina, vacinação, retornos ou atendimentos de urgência.

### O problema

Hoje todo o controle é feito em fichas de papel e em uma planilha compartilhada. Isso causa problemas no dia a dia:

- o histórico de saúde do animal fica espalhado em várias fichas e se perde com facilidade;
- a recepção não sabe quais animais pertencem a cada tutor nem como contatá-lo;
- as consultas não ficam ligadas ao prontuário do animal;
- não há registro de qual veterinário realizou cada consulta;
- não se sabe quais medicamentos cada veterinário costuma prescrever;
- a idade dos animais é anotada à mão e fica desatualizada.

### A necessidade

A clínica precisa de um sistema que centralize essas informações. O sistema deve:

1. cadastrar tutores com nome, CPF, e-mail, endereço completo e um ou mais telefones;
2. cadastrar os animais de cada tutor, calculando a idade automaticamente pela data de nascimento;
3. manter um prontuário único por animal, com observações e uma ou mais alergias;
4. registrar as consultas no prontuário do animal, com data e hora, motivo, diagnóstico e valor;
5. cadastrar os veterinários com nome e CRMV e indicar qual veterinário realizou cada consulta;
6. cadastrar os medicamentos e registrar quais medicamentos cada veterinário prescreve.

### Regras de negócio

- Um tutor pode ter vários animais, mas cada animal pertence a um único tutor.
- Cada animal tem exatamente um prontuário, e cada prontuário pertence a um único animal.
- Um prontuário registra várias consultas; cada consulta fica registrada em um único prontuário.
- Um veterinário realiza várias consultas; cada consulta é realizada por um único veterinário.
- Um veterinário prescreve vários medicamentos, e um mesmo medicamento pode ser prescrito por vários veterinários.

### Entidades e atributos

São **6 entidades**. Cada entidade tem um atributo ID como chave primária.

| Entidade | Atributo | Tipo de atributo |
| --- | --- | --- |
| TUTOR | ID_Tutor | Chave primária |
| TUTOR | CPF, Nome, Email | Simples |
| TUTOR | Endereço (Rua, Numero, Bairro, Cidade, Cep) | Composto |
| TUTOR | Telefone | Multivalorado |
| ANIMAL | ID_Animal | Chave primária |
| ANIMAL | Nome, Raça, Sexo, Peso, Data_Nascimento | Simples |
| ANIMAL | Idade | Derivado (de Data_Nascimento) |
| PRONTUARIO | ID_Prontuario | Chave primária |
| PRONTUARIO | Observações | Simples |
| PRONTUARIO | Alergia | Multivalorado |
| CONSULTA | ID_Consulta | Chave primária |
| CONSULTA | Data_Hora, Motivo, Diagnostico, Valor | Simples |
| VETERINARIO | ID_Veterinario | Chave primária |
| VETERINARIO | Nome, CRMV | Simples |
| MEDICAMENTO | ID_Medicamento | Chave primária |
| MEDICAMENTO | Nome, Valor, Fabricante | Simples |

### Relacionamentos

| Relacionamento | Entidades | Cardinalidade |
| --- | --- | --- |
| POSSUI | TUTOR — ANIMAL | 1:N |
| TEM | ANIMAL — PRONTUARIO | 1:1 |
| REGISTRA | PRONTUARIO — CONSULTA | 1:N |
| REALIZA | VETERINARIO — CONSULTA | 1:N |
| PRESCREVE | VETERINARIO — MEDICAMENTO | N:N |

---

## 2. Modelagem Conceitual

DER em notação de Chen, feito no draw.io: entidades em retângulos, relacionamentos em losangos e atributos em elipses (dupla para multivalorado, tracejada para derivado, com sub-atributos para composto). A cardinalidade está junto de cada linha. Seguindo a regra da disciplina, nenhum relacionamento tem atributos.

![DER](diagramas/DER.png)

Leitura: o TUTOR possui vários ANIMAIS (1:N); cada ANIMAL tem um PRONTUARIO (1:1); cada PRONTUARIO registra várias CONSULTAS (1:N); cada CONSULTA é realizada por um VETERINARIO (N:1); e os VETERINARIOS prescrevem MEDICAMENTOS (N:N).

---

## 3. Modelagem Lógica

O DER virou **9 tabelas**: as 6 entidades, duas tabelas para os atributos multivalorados e a tabela associativa do N:N.

![Modelo lógico](diagramas/modelo_logico.png)

### Regras de conversão

- **Composto** (Endereço) → colunas separadas em `tutor`.
- **Multivalorado** (Telefone, Alergia) → tabelas `telefone_tutor` e `alergia_prontuario`, com FK para a tabela dona.
- **Derivado** (Idade) → não vira coluna; é calculado com `AGE(data_nascimento)`.
- **1:N** → FK no lado N.
- **1:1** → FK com UNIQUE em `prontuario.id_animal`.
- **N:N** → tabela associativa `prescreve` com chave primária composta.

### Tabelas, tipos e chaves

| Tabela | Coluna | Tipo | Chave |
| --- | --- | --- | --- |
| tutor | id_tutor | INT | PK |
| tutor | cpf | VARCHAR(11) | UNIQUE |
| tutor | nome | VARCHAR(100) | |
| tutor | email | VARCHAR(100) | |
| tutor | rua | VARCHAR(100) | |
| tutor | numero | VARCHAR(10) | |
| tutor | bairro | VARCHAR(60) | |
| tutor | cidade | VARCHAR(60) | |
| tutor | cep | VARCHAR(8) | |
| telefone_tutor | id_telefone | INT | PK |
| telefone_tutor | id_tutor | INT | FK → tutor |
| telefone_tutor | telefone | VARCHAR(15) | |
| animal | id_animal | INT | PK |
| animal | id_tutor | INT | FK → tutor |
| animal | nome | VARCHAR(40) | |
| animal | raca | VARCHAR(40) | |
| animal | sexo | VARCHAR(1) | |
| animal | peso | DECIMAL(5,2) | |
| animal | data_nascimento | DATE | |
| prontuario | id_prontuario | INT | PK |
| prontuario | id_animal | INT | FK → animal (UNIQUE) |
| prontuario | observacoes | VARCHAR(500) | |
| alergia_prontuario | id_alergia | INT | PK |
| alergia_prontuario | id_prontuario | INT | FK → prontuario |
| alergia_prontuario | alergia | VARCHAR(100) | |
| veterinario | id_veterinario | INT | PK |
| veterinario | nome | VARCHAR(100) | |
| veterinario | crmv | VARCHAR(20) | UNIQUE |
| consulta | id_consulta | INT | PK |
| consulta | id_prontuario | INT | FK → prontuario |
| consulta | id_veterinario | INT | FK → veterinario |
| consulta | data_hora | TIMESTAMP | |
| consulta | motivo | VARCHAR(200) | |
| consulta | diagnostico | VARCHAR(500) | |
| consulta | valor | DECIMAL(10,2) | |
| medicamento | id_medicamento | INT | PK |
| medicamento | nome | VARCHAR(100) | |
| medicamento | valor | DECIMAL(10,2) | |
| medicamento | fabricante | VARCHAR(100) | |
| prescreve | id_veterinario | INT | PK, FK → veterinario |
| prescreve | id_medicamento | INT | PK, FK → medicamento |

### Como as tabelas se relacionam

| Tabela com a FK | Coluna FK | Referencia | Cardinalidade |
| --- | --- | --- | --- |
| telefone_tutor | id_tutor | tutor(id_tutor) | N:1 |
| animal | id_tutor | tutor(id_tutor) | N:1 |
| prontuario | id_animal (UNIQUE) | animal(id_animal) | 1:1 |
| alergia_prontuario | id_prontuario | prontuario(id_prontuario) | N:1 |
| consulta | id_prontuario | prontuario(id_prontuario) | N:1 |
| consulta | id_veterinario | veterinario(id_veterinario) | N:1 |
| prescreve | id_veterinario | veterinario(id_veterinario) | N:1 |
| prescreve | id_medicamento | medicamento(id_medicamento) | N:1 |

---

## 4. Modelagem Física

Implementação em PostgreSQL no Supabase, no schema `clinica`: 9 tabelas e 29 restrições com nome (9 PK, 8 FK, 5 UNIQUE e 7 CHECK).

### Scripts

| Ordem | Script | O que faz |
| --- | --- | --- |
| 1 | [`01_criacao.sql`](scripts/01_criacao.sql) | Apaga o schema se existir e cria o schema e as 9 tabelas |
| 2 | [`06_conferencia.sql`](scripts/06_conferencia.sql) | Lista as tabelas e as restrições criadas |
| 3 | [`05_testes_integridade.sql`](scripts/05_testes_integridade.sql) | Testa as restrições (os 4 últimos comandos devem falhar) |
| 4 | [`02_dados.sql`](scripts/02_dados.sql) | Insere 500 registros em cada tabela |
| 5 | [`03_crud.sql`](scripts/03_crud.sql) | Demonstra INSERT, SELECT, UPDATE e DELETE |
| 6 | [`04_relatorios.sql`](scripts/04_relatorios.sql) | As 10 consultas de relatório |

### Integridade

- **PK** em todas as tabelas, com IDs gerados por `GENERATED ALWAYS AS IDENTITY`; em `prescreve` a PK é composta.
- **FK** com `ON DELETE RESTRICT`: não é possível apagar um registro que ainda está sendo usado por outra tabela.
- **ON DELETE CASCADE** só nas tabelas dos multivalorados (`telefone_tutor` e `alergia_prontuario`).
- **UNIQUE** em CPF, CRMV, `prontuario.id_animal` (garante o 1:1) e nos pares (tutor, telefone) e (prontuário, alergia).
- **CHECK**: CPF com 11 dígitos, CEP com 8 dígitos, sexo M ou F, peso maior que zero, valores não negativos e data de nascimento não futura.
- **NOT NULL** nos campos obrigatórios e em todas as FKs.

### Prints da implementação

Tabelas criadas no schema `clinica`:

![Tabelas criadas](prints/fisica/01_tabelas_criadas.png)

Lista das 9 tabelas:

![Lista das tabelas](prints/fisica/02_lista_tabelas.png)

Restrições (PK, FK, UNIQUE e CHECK):

![Restrições](prints/fisica/03_restricoes.png)

Estrutura da tabela `consulta`:

![Estrutura da tabela consulta](prints/fisica/04_estrutura_consulta.png)

Schema Visualizer com as ligações entre as tabelas:

![Schema Visualizer](prints/fisica/05_schema_visualizer.png)

Teste de integridade referencial: o banco recusa um animal com tutor inexistente.

![Teste de FK](prints/fisica/06_teste_fk.png)

---

## 5. Dados

O script [`02_dados.sql`](scripts/02_dados.sql) insere **500 registros em cada tabela** (4.500 no total). Ele começa com `TRUNCATE ... RESTART IDENTITY`, então pode ser rodado mais de uma vez.

| Tabela | Registros |
| --- | --- |
| tutor | 500 |
| telefone_tutor | 500 |
| animal | 500 |
| prontuario | 500 |
| alergia_prontuario | 500 |
| veterinario | 500 |
| consulta | 500 |
| medicamento | 500 |
| prescreve | 500 |

Como os dados respeitam as regras de negócio:

- **Tutor:** CPFs válidos e únicos; endereços em Franca e cidades da região, com CEP de 8 dígitos.
- **Telefone:** 400 tutores com 1 telefone e 50 com 2, sem repetir número para o mesmo tutor.
- **Animal:** 450 tutores têm animal (47 deles com mais de um). O peso é coerente com a raça e nenhuma data de nascimento é futura.
- **Prontuário:** exatamente um por animal (1:1).
- **Alergia:** de 0 a 2 por prontuário, sem repetir a mesma alergia no mesmo prontuário.
- **Veterinário:** CRMV único no formato SP-00000.
- **Consulta:** entre janeiro de 2023 e novembro de 2026, de segunda a sábado, das 8h às 18h, sempre depois do nascimento do animal; o diagnóstico combina com o motivo e o valor fica na faixa do tipo de atendimento.
- **Medicamento:** nomes únicos com princípio, dose e forma (ex.: Amoxicilina 250 mg comprimido).
- **Prescreve:** 500 pares veterinário–medicamento sem repetição.

Contagem de registros no Supabase:

![Contagem de registros](prints/dados/07_contagem.png)

---

## 6. CRUD

Script: [`03_crud.sql`](scripts/03_crud.sql). O ciclo usa um tutor e um medicamento de teste, localizados pelo CPF e pelo nome, e no fim o banco volta a ficar como estava.

### Create (INSERT)

```sql
INSERT INTO clinica.tutor (cpf, nome, email, rua, numero, bairro, cidade, cep)
VALUES ('52998224725', 'Derik Teste CRUD', 'derik.crud@email.com', 'Rua Voluntários da Franca', '1500', 'Centro', 'Franca', '14400490')
RETURNING *;

INSERT INTO clinica.telefone_tutor (id_tutor, telefone)
SELECT id_tutor, '16991234567' FROM clinica.tutor WHERE cpf = '52998224725'
RETURNING *;

INSERT INTO clinica.medicamento (nome, valor, fabricante)
VALUES ('Vermífugo Teste CRUD 50 mg comprimido', 29.90, 'Ourofino')
RETURNING *;
```

![INSERT do tutor](prints/crud/08_insert_tutor.png)

![INSERT do medicamento](prints/crud/08b_insert_medicamento.png)

### Read (SELECT)

```sql
SELECT t.id_tutor, t.nome, t.email, t.cidade, tt.telefone
FROM clinica.tutor t
JOIN clinica.telefone_tutor tt ON tt.id_tutor = t.id_tutor
WHERE t.cpf = '52998224725'
ORDER BY tt.telefone;
```

![SELECT](prints/crud/09_select.png)

### Update (UPDATE)

```sql
UPDATE clinica.tutor
SET email = 'derik.atualizado@email.com', bairro = 'Jardim Petráglia', numero = '250'
WHERE cpf = '52998224725'
RETURNING id_tutor, nome, email, bairro, numero;
```

![UPDATE](prints/crud/10_update.png)

Conferência depois do UPDATE:

![SELECT depois do UPDATE](prints/crud/11_select_apos_update.png)

### Delete (DELETE)

Como `telefone_tutor` usa `ON DELETE CASCADE`, apagar o tutor também apaga o telefone dele.

```sql
DELETE FROM clinica.tutor
WHERE cpf = '52998224725'
RETURNING id_tutor, nome;

SELECT COUNT(*) AS tutores_restantes
FROM clinica.tutor
WHERE cpf = '52998224725';
```

![DELETE](prints/crud/12_delete.png)

![Conferência da exclusão](prints/crud/13_conferencia_delete.png)

---

## 7. Relatórios

Script: [`04_relatorios.sql`](scripts/04_relatorios.sql). As 10 consultas usam SELECT, WHERE, ORDER BY e JOIN, e várias também usam GROUP BY com COUNT, SUM ou AVG. Nos resultados com mais de 100 linhas, o Supabase mostra só as 100 primeiras na tela.

### 1. Agenda de consultas de novembro de 2026

Quais consultas aconteceram no mês, com animal, tutor e veterinário? (17 linhas)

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

![Relatório 1](prints/relatorios/14_relatorio01.png)

### 2. Animais alérgicos a medicamentos, com telefone do tutor

Quais animais não podem receber certos medicamentos, e como avisar o tutor? (152 linhas)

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

![Relatório 2](prints/relatorios/15_relatorio02.png)

### 3. Os 10 veterinários que mais faturaram em 2026

Quais veterinários geraram mais receita no ano? (10 linhas)

```sql
SELECT v.nome AS veterinario, v.crmv, COUNT(*) AS qtd_consultas, SUM(c.valor) AS faturamento
FROM clinica.veterinario v
JOIN clinica.consulta c ON c.id_veterinario = v.id_veterinario
WHERE c.data_hora >= '2026-01-01' AND c.data_hora < '2027-01-01'
GROUP BY v.id_veterinario, v.nome, v.crmv
ORDER BY faturamento DESC
LIMIT 10;
```

![Relatório 3](prints/relatorios/16_relatorio03.png)

### 4. Tutores de Franca com dois ou mais animais

Quais clientes da cidade têm mais de um animal? (32 linhas)

```sql
SELECT t.nome AS tutor, t.bairro, COUNT(a.id_animal) AS qtd_animais
FROM clinica.tutor t
JOIN clinica.animal a ON a.id_tutor = t.id_tutor
WHERE t.cidade = 'Franca'
GROUP BY t.id_tutor, t.nome, t.bairro
HAVING COUNT(a.id_animal) >= 2
ORDER BY qtd_animais DESC, t.nome;
```

![Relatório 4](prints/relatorios/17_relatorio04.png)

### 5. Medicamentos abaixo de R$ 100 mais prescritos

Quais medicamentos baratos são prescritos pelo maior número de veterinários? (15 linhas)

```sql
SELECT m.nome AS medicamento, m.fabricante, m.valor, COUNT(*) AS qtd_veterinarios
FROM clinica.medicamento m
JOIN clinica.prescreve pr ON pr.id_medicamento = m.id_medicamento
WHERE m.valor < 100
GROUP BY m.id_medicamento, m.nome, m.fabricante, m.valor
ORDER BY qtd_veterinarios DESC, m.nome
LIMIT 15;
```

![Relatório 5](prints/relatorios/18_relatorio05.png)

### 6. Animais idosos (12 anos ou mais)

Quais pacientes são idosos? Usa o atributo derivado idade, calculado com AGE. (183 linhas)

```sql
SELECT a.nome AS animal, a.raca, a.data_nascimento,
       EXTRACT(YEAR FROM AGE(a.data_nascimento)) AS idade,
       t.nome AS tutor, t.cidade
FROM clinica.animal a
JOIN clinica.tutor t ON t.id_tutor = a.id_tutor
WHERE AGE(a.data_nascimento) >= INTERVAL '12 years'
ORDER BY idade DESC, a.nome;
```

![Relatório 6](prints/relatorios/19_relatorio06.png)

### 7. Atendimentos de alto valor (acima de R$ 600)

Quais foram as cirurgias e emergências mais caras? (48 linhas)

```sql
SELECT c.data_hora, c.motivo, c.diagnostico, c.valor, a.nome AS animal, v.nome AS veterinario
FROM clinica.consulta c
JOIN clinica.prontuario p ON p.id_prontuario = c.id_prontuario
JOIN clinica.animal a ON a.id_animal = p.id_animal
JOIN clinica.veterinario v ON v.id_veterinario = c.id_veterinario
WHERE c.valor > 600
ORDER BY c.valor DESC, c.data_hora;
```

![Relatório 7](prints/relatorios/20_relatorio07.png)

### 8. Histórico de consultas de um animal

Qual é o histórico de atendimentos do animal de ID 1? (2 linhas)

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

![Relatório 8](prints/relatorios/21_relatorio08.png)

### 9. Motivos de consulta de gatos em 2025

Por que os gatos mais vieram à clínica em 2025, e quanto custou em média? (10 linhas)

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

![Relatório 9](prints/relatorios/22_relatorio09.png)

### 10. Veterinários que prescrevem medicamentos da Zoetis

Quais veterinários usam medicamentos desse fabricante? Usa a tabela associativa do N:N. (42 linhas)

```sql
SELECT v.nome AS veterinario, v.crmv, m.nome AS medicamento, m.valor
FROM clinica.veterinario v
JOIN clinica.prescreve pr ON pr.id_veterinario = v.id_veterinario
JOIN clinica.medicamento m ON m.id_medicamento = pr.id_medicamento
WHERE m.fabricante = 'Zoetis'
ORDER BY v.nome, m.nome;
```

![Relatório 10](prints/relatorios/23_relatorio10.png)
