-- =====================================================================
-- Sistema de Clínica Veterinária — Modelagem Física (PostgreSQL / Supabase)
-- Rodar no Supabase: SQL Editor > New query > colar tudo > Run
-- =====================================================================

-- 1) Schema próprio do trabalho (separa as tabelas do schema public)
CREATE SCHEMA IF NOT EXISTS clinica;
SET search_path TO clinica;

-- 2) TUTOR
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

-- 3) TELEFONE_TUTOR (atributo multivalorado de TUTOR)
CREATE TABLE telefone_tutor (
    id_telefone INT GENERATED ALWAYS AS IDENTITY,
    id_tutor    INT         NOT NULL,
    telefone    VARCHAR(15) NOT NULL,
    CONSTRAINT pk_telefone_tutor PRIMARY KEY (id_telefone),
    CONSTRAINT fk_telefone_tutor FOREIGN KEY (id_tutor)
        REFERENCES tutor (id_tutor) ON DELETE CASCADE,
    CONSTRAINT uq_telefone_tutor UNIQUE (id_tutor, telefone)
);

-- 4) ANIMAL (1:N com TUTOR)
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

-- 5) PRONTUARIO (1:1 com ANIMAL: FK + UNIQUE)
CREATE TABLE prontuario (
    id_prontuario INT GENERATED ALWAYS AS IDENTITY,
    id_animal     INT NOT NULL,
    observacoes   VARCHAR(500),
    CONSTRAINT pk_prontuario PRIMARY KEY (id_prontuario),
    CONSTRAINT fk_prontuario_animal FOREIGN KEY (id_animal)
        REFERENCES animal (id_animal) ON DELETE RESTRICT,
    CONSTRAINT uq_prontuario_animal UNIQUE (id_animal)
);

-- 6) ALERGIA_PRONTUARIO (atributo multivalorado de PRONTUARIO)
CREATE TABLE alergia_prontuario (
    id_alergia    INT GENERATED ALWAYS AS IDENTITY,
    id_prontuario INT          NOT NULL,
    alergia       VARCHAR(100) NOT NULL,
    CONSTRAINT pk_alergia_prontuario PRIMARY KEY (id_alergia),
    CONSTRAINT fk_alergia_prontuario FOREIGN KEY (id_prontuario)
        REFERENCES prontuario (id_prontuario) ON DELETE CASCADE,
    CONSTRAINT uq_alergia_prontuario UNIQUE (id_prontuario, alergia)
);

-- 7) VETERINARIO
CREATE TABLE veterinario (
    id_veterinario INT GENERATED ALWAYS AS IDENTITY,
    nome           VARCHAR(100) NOT NULL,
    crmv           VARCHAR(20)  NOT NULL,
    CONSTRAINT pk_veterinario PRIMARY KEY (id_veterinario),
    CONSTRAINT uq_veterinario_crmv UNIQUE (crmv)
);

-- 8) CONSULTA (1:N com PRONTUARIO e 1:N com VETERINARIO)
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

-- 9) MEDICAMENTO
CREATE TABLE medicamento (
    id_medicamento INT GENERATED ALWAYS AS IDENTITY,
    nome           VARCHAR(100)  NOT NULL,
    valor          DECIMAL(10,2),
    fabricante     VARCHAR(100),
    CONSTRAINT pk_medicamento PRIMARY KEY (id_medicamento),
    CONSTRAINT ck_medicamento_valor CHECK (valor >= 0)
);

-- 10) PRESCREVE (tabela associativa do N:N VETERINARIO x MEDICAMENTO)
CREATE TABLE prescreve (
    id_veterinario INT NOT NULL,
    id_medicamento INT NOT NULL,
    CONSTRAINT pk_prescreve PRIMARY KEY (id_veterinario, id_medicamento),
    CONSTRAINT fk_prescreve_veterinario FOREIGN KEY (id_veterinario)
        REFERENCES veterinario (id_veterinario) ON DELETE RESTRICT,
    CONSTRAINT fk_prescreve_medicamento FOREIGN KEY (id_medicamento)
        REFERENCES medicamento (id_medicamento) ON DELETE RESTRICT
);

-- =====================================================================
-- Conferência (rodar depois, em outra query, para os prints)
-- =====================================================================

-- Tabelas criadas no schema clinica
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'clinica'
ORDER BY table_name;

-- Chaves primárias, estrangeiras, UNIQUE e CHECK de cada tabela
SELECT tc.table_name, tc.constraint_name, tc.constraint_type
FROM information_schema.table_constraints tc
WHERE tc.table_schema = 'clinica'
  AND tc.constraint_type IN ('PRIMARY KEY', 'FOREIGN KEY', 'UNIQUE', 'CHECK')
  AND tc.constraint_name NOT LIKE '%not_null%'
ORDER BY tc.table_name, tc.constraint_type;
