INSERT INTO clinica.tutor (cpf, nome, email, rua, numero, bairro, cidade, cep)
VALUES ('12345678901', 'Ana Souza', 'ana@email.com', 'Rua A', '100', 'Centro', 'Franca', '14400000');
INSERT INTO clinica.telefone_tutor (id_tutor, telefone) VALUES (1, '16999990000'), (1, '1637220000');
INSERT INTO clinica.animal (id_tutor, nome, raca, sexo, peso, data_nascimento)
VALUES (1, 'Rex', 'Labrador', 'M', 28.50, '2020-03-15');
INSERT INTO clinica.prontuario (id_animal, observacoes) VALUES (1, 'Animal dócil');
INSERT INTO clinica.alergia_prontuario (id_prontuario, alergia) VALUES (1, 'Dipirona'), (1, 'Frango');
INSERT INTO clinica.veterinario (nome, crmv) VALUES ('Dr. Carlos Lima', 'SP-00001');
INSERT INTO clinica.consulta (id_prontuario, id_veterinario, data_hora, motivo, diagnostico, valor)
VALUES (1, 1, '2026-11-20 14:30', 'Vacinação', 'Saudável', 150.00);
INSERT INTO clinica.medicamento (nome, valor, fabricante) VALUES ('Amoxicilina', 45.90, 'EMS');
INSERT INTO clinica.prescreve (id_veterinario, id_medicamento) VALUES (1, 1);

SELECT nome, data_nascimento, EXTRACT(YEAR FROM AGE(data_nascimento)) AS idade
FROM clinica.animal;

INSERT INTO clinica.animal (id_tutor, nome) VALUES (99999, 'Sem dono');

INSERT INTO clinica.prontuario (id_animal) VALUES (1);

INSERT INTO clinica.prescreve (id_veterinario, id_medicamento) VALUES (1, 1);

DELETE FROM clinica.tutor WHERE id_tutor = 1;
