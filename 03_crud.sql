INSERT INTO clinica.tutor (cpf, nome, email, rua, numero, bairro, cidade, cep)
VALUES ('52998224725', 'Derik Teste CRUD', 'derik.crud@email.com', 'Rua Voluntários da Franca', '1500', 'Centro', 'Franca', '14400490')
RETURNING *;

INSERT INTO clinica.telefone_tutor (id_tutor, telefone)
SELECT id_tutor, '16991234567' FROM clinica.tutor WHERE cpf = '52998224725'
RETURNING *;

INSERT INTO clinica.medicamento (nome, valor, fabricante)
VALUES ('Vermífugo Teste CRUD 50 mg comprimido', 29.90, 'Ourofino')
RETURNING *;

SELECT t.id_tutor, t.nome, t.email, t.cidade, tt.telefone
FROM clinica.tutor t
JOIN clinica.telefone_tutor tt ON tt.id_tutor = t.id_tutor
WHERE t.cpf = '52998224725'
ORDER BY tt.telefone;

SELECT id_medicamento, nome, valor, fabricante
FROM clinica.medicamento
WHERE nome LIKE '%Teste CRUD%'
ORDER BY id_medicamento;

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
