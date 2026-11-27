# Sistema de Clínica Veterinária

## 1. Cenário

A Clínica Veterinária Patas & Cia, em Franca (SP), atende cães, gatos e outros animais domésticos e precisa de um sistema para organizar suas operações diárias. Hoje o controle é feito em fichas de papel e em uma planilha compartilhada: o histórico de saúde dos animais se perde, a recepção não sabe quais animais pertencem a cada tutor, não há registro de qual veterinário realizou cada consulta nem dos medicamentos que cada veterinário prescreve, e a idade dos animais fica desatualizada.

O sistema deve controlar o cadastro dos tutores e de seus animais, o prontuário de cada animal, as consultas realizadas, a equipe de veterinários e os medicamentos prescritos.

Cada tutor é cadastrado com seus dados pessoais (CPF, nome, e-mail, endereço e telefones) e pode possuir um ou mais animais. Cada animal é cadastrado com nome, raça, sexo, peso e data de nascimento, e a idade é calculada automaticamente a partir da data de nascimento.

Cada animal possui exatamente um prontuário, que guarda as observações gerais e as alergias do animal. Um animal pode ter várias alergias.

Quando o animal é atendido, a consulta é registrada no seu prontuário, com data e hora, motivo, diagnóstico e valor. Um prontuário reúne várias consultas, e cada consulta pertence a um único prontuário. Cada consulta é realizada por um único veterinário, e um veterinário realiza várias consultas.

Os veterinários são cadastrados com nome e CRMV. A clínica mantém um catálogo de medicamentos, com nome, valor e fabricante. Um veterinário prescreve vários medicamentos, e um mesmo medicamento pode ser prescrito por vários veterinários.

### Entidades, Atributos e seus Tipos

#### 1. Tutor

| Atributo | Tipo |
| --- | --- |
| id_tutor | Chave (PK) |
| cpf | Simples (único) |
| nome | Simples |
| email | Simples |
| endereco | Composto (rua, número, bairro, cidade, CEP) |
| telefone | Multivalorado (tutor pode ter mais de um número) |

#### 2. Animal

| Atributo | Tipo |
| --- | --- |
| id_animal | Chave (PK) |
| nome | Simples |
| raca | Simples |
| sexo | Simples |
| peso | Simples |
| data_nascimento | Simples |
| idade | Derivado (calculado a partir de data_nascimento) |

#### 3. Prontuário

| Atributo | Tipo |
| --- | --- |
| id_prontuario | Chave (PK) |
| observacoes | Simples |
| alergia | Multivalorado (animal pode ter várias alergias) |

#### 4. Consulta

| Atributo | Tipo |
| --- | --- |
| id_consulta | Chave (PK) |
| data_hora | Simples |
| motivo | Simples |
| diagnostico | Simples |
| valor | Simples |

#### 5. Veterinário

| Atributo | Tipo |
| --- | --- |
| id_veterinario | Chave (PK) |
| nome | Simples |
| crmv | Simples (único) |

#### 6. Medicamento

| Atributo | Tipo |
| --- | --- |
| id_medicamento | Chave (PK) |
| nome | Simples |
| valor | Simples |
| fabricante | Simples |

### Relacionamentos

| Relacionamento | Tipo | Descrição |
| --- | --- | --- |
| Animal — Prontuário (Tem) | 1:1 | Cada animal tem exatamente um prontuário, e cada prontuário pertence a exatamente um animal |
| Tutor — Animal (Possui) | 1:N | Um tutor pode ter um ou vários animais, e um animal tem apenas um tutor |
| Prontuário — Consulta (Registra) | 1:N | Um prontuário registra várias consultas, mas cada consulta pertence a um único prontuário |
| Veterinário — Consulta (Realiza) | 1:N | Um veterinário realiza várias consultas, mas cada consulta é realizada por um único veterinário |
| Veterinário — Medicamento (Prescreve) | N:N | Um veterinário prescreve vários medicamentos, e um medicamento pode ser prescrito por vários veterinários |

## 2. Modelagem Conceitual

Modelo Diagrama Entidade Relacionamento

![Diagrama Entidade Relacionamento]
<img src="rint/TRABALHOFINALBANCO.drawio.png" alt="Texto">

## 3. Modelagem Lógica

<img src="rint/DERFINAL.drawio.png" alt="Texto">

## 4. Modelagem Física

Para criar o banco de dados foi usado o Supabase. Abaixo o código SQL.

Criando as tabelas (PRINT)

![Criando as tabelas]

<img src="rint/Criação.png" alt="Texto">

Tabelas Criadas (PRINT) 

![Tabelas criadas]

<img src="rint/Tabelas.png" alt="Texto">

Código SQL que foi usado para criar o Schema e as tabelas (arquivo `scripts/01_criacao.sql`)

```sql
DROP SCHEMA IF EXISTS clinica CASCADE;
CREATE SCHEMA IF NOT EXISTS clinica;
SET search_path TO clinica;

CREATE TABLE tutor (
    id_tutor   INT GENERATED ALWAYS AS IDENTITY,
    cpf        VARCHAR(11)  NOT NULL,
    nome       VARCHAR(100) NOT NULL,
    email      VARCHAR(100),
    rua        VARCHAR(100),
    numero     VARCHAR(10),
    bairro     VARCHAR(60),
    cidade     VARCHAR(60),
    cep        VARCHAR(8),
    CONSTRAINT pk_tutor PRIMARY KEY (id_tutor),
    CONSTRAINT uq_tutor_cpf UNIQUE (cpf),
    CONSTRAINT ck_tutor_cpf CHECK (cpf ~ '^[0-9]{11}$'),
    CONSTRAINT ck_tutor_cep CHECK (cep ~ '^[0-9]{8}$')
);

CREATE TABLE telefone_tutor (
    id_telefone INT GENERATED ALWAYS AS IDENTITY,
    id_tutor    INT         NOT NULL,
    telefone    VARCHAR(15) NOT NULL,
    CONSTRAINT pk_telefone_tutor PRIMARY KEY (id_telefone),
    CONSTRAINT fk_telefone_tutor FOREIGN KEY (id_tutor)
        REFERENCES tutor (id_tutor) ON DELETE CASCADE,
    CONSTRAINT uq_telefone_tutor UNIQUE (id_tutor, telefone)
);

CREATE TABLE animal (
    id_animal       INT GENERATED ALWAYS AS IDENTITY,
    id_tutor        INT          NOT NULL,
    nome            VARCHAR(40)  NOT NULL,
    raca            VARCHAR(40),
    sexo            VARCHAR(1),
    peso            DECIMAL(5,2),
    data_nascimento DATE,
    CONSTRAINT pk_animal PRIMARY KEY (id_animal),
    CONSTRAINT fk_animal_tutor FOREIGN KEY (id_tutor)
        REFERENCES tutor (id_tutor) ON DELETE RESTRICT,
    CONSTRAINT ck_animal_sexo CHECK (sexo IN ('M', 'F')),
    CONSTRAINT ck_animal_peso CHECK (peso > 0),
    CONSTRAINT ck_animal_nascimento CHECK (data_nascimento <= CURRENT_DATE)
);

CREATE TABLE prontuario (
    id_prontuario INT GENERATED ALWAYS AS IDENTITY,
    id_animal     INT NOT NULL,
    observacoes   VARCHAR(500),
    CONSTRAINT pk_prontuario PRIMARY KEY (id_prontuario),
    CONSTRAINT fk_prontuario_animal FOREIGN KEY (id_animal)
        REFERENCES animal (id_animal) ON DELETE RESTRICT,
    CONSTRAINT uq_prontuario_animal UNIQUE (id_animal)
);

CREATE TABLE alergia_prontuario (
    id_alergia    INT GENERATED ALWAYS AS IDENTITY,
    id_prontuario INT          NOT NULL,
    alergia       VARCHAR(100) NOT NULL,
    CONSTRAINT pk_alergia_prontuario PRIMARY KEY (id_alergia),
    CONSTRAINT fk_alergia_prontuario FOREIGN KEY (id_prontuario)
        REFERENCES prontuario (id_prontuario) ON DELETE CASCADE,
    CONSTRAINT uq_alergia_prontuario UNIQUE (id_prontuario, alergia)
);

CREATE TABLE veterinario (
    id_veterinario INT GENERATED ALWAYS AS IDENTITY,
    nome           VARCHAR(100) NOT NULL,
    crmv           VARCHAR(20)  NOT NULL,
    CONSTRAINT pk_veterinario PRIMARY KEY (id_veterinario),
    CONSTRAINT uq_veterinario_crmv UNIQUE (crmv)
);

CREATE TABLE consulta (
    id_consulta    INT GENERATED ALWAYS AS IDENTITY,
    id_prontuario  INT           NOT NULL,
    id_veterinario INT           NOT NULL,
    data_hora      TIMESTAMP     NOT NULL,
    motivo         VARCHAR(200),
    diagnostico    VARCHAR(500),
    valor          DECIMAL(10,2),
    CONSTRAINT pk_consulta PRIMARY KEY (id_consulta),
    CONSTRAINT fk_consulta_prontuario FOREIGN KEY (id_prontuario)
        REFERENCES prontuario (id_prontuario) ON DELETE RESTRICT,
    CONSTRAINT fk_consulta_veterinario FOREIGN KEY (id_veterinario)
        REFERENCES veterinario (id_veterinario) ON DELETE RESTRICT,
    CONSTRAINT ck_consulta_valor CHECK (valor >= 0)
);

CREATE TABLE medicamento (
    id_medicamento INT GENERATED ALWAYS AS IDENTITY,
    nome           VARCHAR(100)  NOT NULL,
    valor          DECIMAL(10,2),
    fabricante     VARCHAR(100),
    CONSTRAINT pk_medicamento PRIMARY KEY (id_medicamento),
    CONSTRAINT ck_medicamento_valor CHECK (valor >= 0)
);

CREATE TABLE prescreve (
    id_veterinario INT NOT NULL,
    id_medicamento INT NOT NULL,
    CONSTRAINT pk_prescreve PRIMARY KEY (id_veterinario, id_medicamento),
    CONSTRAINT fk_prescreve_veterinario FOREIGN KEY (id_veterinario)
        REFERENCES veterinario (id_veterinario) ON DELETE RESTRICT,
    CONSTRAINT fk_prescreve_medicamento FOREIGN KEY (id_medicamento)
        REFERENCES medicamento (id_medicamento) ON DELETE RESTRICT
);
```

Os demais scripts usados estão na pasta `scripts`: `05_testes_integridade.sql` (testes das restrições) e `06_conferencia.sql` (consulta das tabelas e restrições criadas).

## 5. Dados

Após a criação das tabelas, foram inseridos dados fictícios nas tabelas: 500 registros em cada tabela, coerentes com as regras de negócio (CPFs válidos, peso de acordo com a raça, um prontuário por animal, consultas de segunda a sábado e sempre depois do nascimento do animal).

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

Quantidade de registros em cada tabela no Supabase, com 500 em todas (PRINT)

![Contagem de registros](prints/dados/07_contagem.png)

Idade dos animais (atributo derivado) calculada a partir da data de nascimento (PRINT)

![Idade calculada](prints/dados/07b_idade_calculada.png)

O código que foi usado para inserir dados se encontra no arquivo `scripts/02_dados.sql`.

## 6. CRUD

O código usado no CRUD se encontra no arquivo `scripts/03_crud.sql`. As operações usam um tutor e um medicamento de teste, que são excluídos no final.

CREATE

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

READ

```sql
SELECT t.id_tutor, t.nome, t.email, t.cidade, tt.telefone
FROM clinica.tutor t
JOIN clinica.telefone_tutor tt ON tt.id_tutor = t.id_tutor
WHERE t.cpf = '52998224725'
ORDER BY tt.telefone;

SELECT id_medicamento, nome, valor, fabricante
FROM clinica.medicamento
WHERE nome LIKE '%Teste CRUD%'
ORDER BY id_medicamento;
```

UPDATE

```sql
UPDATE clinica.tutor
SET email = 'derik.atualizado@email.com', bairro = 'Jardim Petráglia', numero = '250'
WHERE cpf = '52998224725'
RETURNING id_tutor, nome, email, bairro, numero;

UPDATE clinica.medicamento
SET valor = 34.50
WHERE nome = 'Vermífugo Teste CRUD 50 mg comprimido'
RETURNING id_medicamento, nome, valor;

SELECT t.id_tutor, t.nome, t.email, t.bairro, t.numero, tt.telefone
FROM clinica.tutor t
JOIN clinica.telefone_tutor tt ON tt.id_tutor = t.id_tutor
WHERE t.cpf = '52998224725'
ORDER BY tt.telefone;
```

DELETE

```sql
DELETE FROM clinica.tutor
WHERE cpf = '52998224725'
RETURNING id_tutor, nome;

DELETE FROM clinica.medicamento
WHERE nome = 'Vermífugo Teste CRUD 50 mg comprimido'
RETURNING id_medicamento, nome;

SELECT COUNT(*) AS tutores_restantes
FROM clinica.tutor
WHERE cpf = '52998224725';

SELECT COUNT(*) AS telefones_restantes
FROM clinica.telefone_tutor tt
LEFT JOIN clinica.tutor t ON t.id_tutor = tt.id_tutor
WHERE t.id_tutor IS NULL;
```

## 7. Relatórios

O código das 10 consultas se encontra no arquivo `scripts/04_relatorios.sql`. Todas usam SELECT, WHERE, ORDER BY e JOIN.

Relatório 1 - Agenda de consultas de novembro de 2026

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

Relatório 2 - Animais alérgicos a medicamentos, com telefone do tutor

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

Relatório 3 - Os 10 veterinários que mais faturaram em 2026

```sql
SELECT v.nome AS veterinario, v.crmv, COUNT(*) AS qtd_consultas, SUM(c.valor) AS faturamento
FROM clinica.veterinario v
JOIN clinica.consulta c ON c.id_veterinario = v.id_veterinario
WHERE c.data_hora >= '2026-01-01' AND c.data_hora < '2027-01-01'
GROUP BY v.id_veterinario, v.nome, v.crmv
ORDER BY faturamento DESC
LIMIT 10;
```

Resultado no Supabase (PRINT)

![Relatório 3](prints/relatorios/16_relatorio03.png)

Relatório 4 - Tutores de Franca com dois ou mais animais

```sql
SELECT t.nome AS tutor, t.bairro, COUNT(a.id_animal) AS qtd_animais
FROM clinica.tutor t
JOIN clinica.animal a ON a.id_tutor = t.id_tutor
WHERE t.cidade = 'Franca'
GROUP BY t.id_tutor, t.nome, t.bairro
HAVING COUNT(a.id_animal) >= 2
ORDER BY qtd_animais DESC, t.nome;
```

Relatório 5 - Medicamentos abaixo de R$ 100 mais prescritos

```sql
SELECT m.nome AS medicamento, m.fabricante, m.valor, COUNT(*) AS qtd_veterinarios
FROM clinica.medicamento m
JOIN clinica.prescreve pr ON pr.id_medicamento = m.id_medicamento
WHERE m.valor < 100
GROUP BY m.id_medicamento, m.nome, m.fabricante, m.valor
ORDER BY qtd_veterinarios DESC, m.nome
LIMIT 15;
```

Relatório 6 - Animais idosos (12 anos ou mais)

```sql
SELECT a.nome AS animal, a.raca, a.data_nascimento,
       EXTRACT(YEAR FROM AGE(a.data_nascimento)) AS idade,
       t.nome AS tutor, t.cidade
FROM clinica.animal a
JOIN clinica.tutor t ON t.id_tutor = a.id_tutor
WHERE AGE(a.data_nascimento) >= INTERVAL '12 years'
ORDER BY idade DESC, a.nome;
```

Relatório 7 - Atendimentos de alto valor (acima de R$ 600)

```sql
SELECT c.data_hora, c.motivo, c.diagnostico, c.valor, a.nome AS animal, v.nome AS veterinario
FROM clinica.consulta c
JOIN clinica.prontuario p ON p.id_prontuario = c.id_prontuario
JOIN clinica.animal a ON a.id_animal = p.id_animal
JOIN clinica.veterinario v ON v.id_veterinario = c.id_veterinario
WHERE c.valor > 600
ORDER BY c.valor DESC, c.data_hora;
```

Relatório 8 - Histórico de consultas de um animal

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

Relatório 9 - Motivos de consulta de gatos em 2025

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

Relatório 10 - Veterinários que prescrevem medicamentos da Zoetis

```sql
SELECT v.nome AS veterinario, v.crmv, m.nome AS medicamento, m.valor
FROM clinica.veterinario v
JOIN clinica.prescreve pr ON pr.id_veterinario = v.id_veterinario
JOIN clinica.medicamento m ON m.id_medicamento = pr.id_medicamento
WHERE m.fabricante = 'Zoetis'
ORDER BY v.nome, m.nome;
```
