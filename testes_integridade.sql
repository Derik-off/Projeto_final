-- =====================================================================
-- Testes de integridade referencial (opcional, para os prints)
-- Rodar DEPOIS do script de criação. Cada bloco marcado "deve falhar"
-- precisa mostrar erro: é a prova de que as restrições funcionam.
-- =====================================================================
SET search_path TO clinica;

-- Dados válidos
INSERT INTO tutor (cpf, nome, email, rua, numero, bairro, cidade, cep)
VALUES ('12345678901', 'Ana Souza', 'ana@email.com', 'Rua A', '100', 'Centro', 'Franca', '14400000');
INSERT INTO telefone_tutor (id_tutor, telefone) VALUES (1, '16999990000'), (1, '1637220000');
INSERT INTO animal (id_tutor, nome, raca, sexo, peso, data_nascimento)
VALUES (1, 'Rex', 'Labrador', 'M', 28.50, '2020-03-15');
INSERT INTO prontuario (id_animal, observacoes) VALUES (1, 'Animal dócil');
INSERT INTO alergia_prontuario (id_prontuario, alergia) VALUES (1, 'Dipirona'), (1, 'Frango');
INSERT INTO veterinario (nome, crmv) VALUES ('Dr. Carlos Lima', 'SP-12345');
INSERT INTO consulta (id_prontuario, id_veterinario, data_hora, motivo, diagnostico, valor)
VALUES (1, 1, '2026-11-20 14:30', 'Vacinação', 'Saudável', 150.00);
INSERT INTO medicamento (nome, valor, fabricante) VALUES ('Amoxicilina', 45.90, 'EMS');
INSERT INTO prescreve (id_veterinario, id_medicamento) VALUES (1, 1);

-- Idade (atributo derivado) calculada na consulta, sem coluna
SELECT nome, data_nascimento, EXTRACT(YEAR FROM AGE(data_nascimento)) AS idade
FROM animal;

-- Deve falhar: FK para tutor que não existe
INSERT INTO animal (id_tutor, nome) VALUES (99, 'Sem dono');

-- Deve falhar: segundo prontuário para o mesmo animal (1:1)
INSERT INTO prontuario (id_animal) VALUES (1);

-- Deve falhar: mesma prescrição repetida (PK composta)
INSERT INTO prescreve (id_veterinario, id_medicamento) VALUES (1, 1);

-- Deve falhar: apagar tutor que ainda tem animal (ON DELETE RESTRICT)
DELETE FROM tutor WHERE id_tutor = 1;
