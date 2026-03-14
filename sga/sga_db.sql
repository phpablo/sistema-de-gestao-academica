-- UFCA - UNIVERSIDADE FEDERAL DO CARIRI
-- ANALISE E DESENVOLVIMENTO DE SISTEMAS - TURMA 2025
-- DISCIPLINA PROJETO DE BANCO DE DADOS
-- ALUNO: PABLO HENRIQUE LIMA DE ARAÚJO
-- PROFESSOR : JAYR ALENCAR PEREIRA
--
-- ==============================================================================
-- INSTRUÇÕES DE EXECUÇÃO
-- ==============================================================================
-- 1. Crie um banco de dados chamado 'SGA'.
-- 2. Defina o banco 'SGA' como o esquema padrão (USE SGA;).
-- 3. Execute este script.
--
-- A execução deste script apagará as tabelas existentes
-- e recriará toda a estrutura de dados com a implementação da Etapa 4
-- optando por modificar o CREATE TABLE
-- ==============================================================================
-- 
--
-- ===============================
-- LIMPEZA
-- ===============================

-- Remove tabelas antigas se existirem
DROP TABLE IF EXISTS pre_requisito CASCADE;
DROP TABLE IF EXISTS matricula CASCADE;
DROP TABLE IF EXISTS aluno CASCADE;
DROP TABLE IF EXISTS turma CASCADE;
DROP TABLE IF EXISTS curso CASCADE;
DROP TABLE IF EXISTS pessoa CASCADE;
DROP TABLE IF EXISTS log_operacoes CASCADE;


-- ===============================
-- CRIAÇÃO DAS TABELAS
-- ===============================
-- 1. Tabela Pessoa
CREATE TABLE pessoa (
    id SERIAL PRIMARY KEY NOT NULL,
    nome VARCHAR(100) NOT NULL,
    -- Restrição (UNIQUE) para garantir que cada email registrado seja única
    email VARCHAR(100) NOT NULL UNIQUE
);

-- 2. Tabela Curso
CREATE TABLE curso (
    id SERIAL PRIMARY KEY NOT NULL,
    nome VARCHAR(100) NOT NULL,
    carga_horaria INT NOT NULL,
    ementa TEXT,
    CONSTRAINT ck_curso_carga_horaria
    	-- Restrição (CHECK) para impedir que um curso tenha carga horária zerada ou negativa
    	CHECK (carga_horaria > 0)
);

-- 3. Tabela Turma
CREATE TABLE turma (
    id SERIAL PRIMARY KEY NOT NULL,
    periodo VARCHAR(100),
    dias_horarios VARCHAR(100),
    vagas_totais INT,
    local_aula VARCHAR(100),
    -- Define 'ABERTA' como estado padrão (DEFAULT) para novas turmas, 
    -- garantindo a integridade do status inicial caso não seja informado.
    status VARCHAR(100) DEFAULT 'ABERTA',
    id_curso INTEGER NOT NULL,
    CONSTRAINT fk_turma_curso FOREIGN KEY (id_curso) 
        REFERENCES curso(id) 
        ON UPDATE CASCADE 
        ON DELETE RESTRICT
);

-- 4. Tabela Aluno (Herança com Pessoa)
CREATE TABLE aluno (
    id SERIAL PRIMARY KEY NOT NULL,
    -- Restrição (UNIQUE) para garantir que matrícula gerada seja única
    matricula VARCHAR(100) NOT NULL UNIQUE,
    cr_acumulado DECIMAL(5,2), 
    id_pessoa INTEGER NOT NULL,
    CONSTRAINT fk_aluno_pessoa FOREIGN KEY (id_pessoa) 
        REFERENCES pessoa(id) 
        ON UPDATE CASCADE 
        ON DELETE RESTRICT
);

-- 5. Tabela Matricula (Associação N:N entre Aluno e Turma)
CREATE TABLE matricula (
    id SERIAL PRIMARY KEY NOT NULL,
    nota_final DECIMAL(4,2),
    frequencia INT,
    -- Define 'CURSANDO' como estado padrão (DEFAULT) para novas matrículas, 
    -- garantindo a integridade da situação inicial caso não seja informado.
    situacao VARCHAR(100) DEFAULT 'CURSANDO',
    id_aluno INTEGER NOT NULL,
    id_turma INTEGER NOT NULL,
    CONSTRAINT fk_matricula_aluno FOREIGN KEY (id_aluno) 
        REFERENCES aluno(id) 
        ON UPDATE CASCADE 
        ON DELETE RESTRICT,
    CONSTRAINT fk_matricula_turma FOREIGN KEY (id_turma) 
        REFERENCES turma(id) 
        ON UPDATE CASCADE 
        ON DELETE RESTRICT,
    CONSTRAINT ck_matricula_nota_final
    	-- Restrição (CHECK) para garantir que a nota esteja no intervalo entre 0 e 10.
    	CHECK (nota_final >=0 AND nota_final <=10)
);

-- 6. Tabela Pré-requisito (Auto-relacionamento de Curso)
CREATE TABLE pre_requisito (
    id SERIAL PRIMARY KEY NOT NULL,
    id_curso_principal INTEGER NOT NULL,
    id_curso_necessario INTEGER NOT NULL,
    CONSTRAINT fk_pre_requisito_princ FOREIGN KEY (id_curso_principal) 
        REFERENCES curso(id) 
        ON UPDATE CASCADE 
        -- Se o curso principal for apagado, a regra é apagada junto
        ON DELETE CASCADE,
    CONSTRAINT fk_pre_requisito_nec FOREIGN KEY (id_curso_necessario) 
        REFERENCES curso(id) 
        ON UPDATE CASCADE 
        -- Se o curso necessário for apagado, a regra é apagada junto
        ON DELETE CASCADE
);

-- 7. Tabela de log ( para o trigger after )
CREATE TABLE log_operacoes (
    id SERIAL PRIMARY KEY,
    tabela_afetada VARCHAR(50),
    acao VARCHAR(50),
    data_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- ================================
-- PARTE 2: INSERÇÃO DE DADOS
-- ================================

-- Inserindo Pessoas
INSERT INTO pessoa (nome, email) VALUES 
('Ana Souza', 'ana@email.com'),        -- ID 1
('Bruno Lima', 'bruno@email.com'),     -- ID 2
('Carlos Mendes', 'carlos@email.com'), -- ID 3 (Aluno sem matrícula)
('Prof. Roberto', 'prof@email.com');   -- ID 4 (Não é aluno)

-- Inserindo Cursos
INSERT INTO curso (nome, carga_horaria, ementa) VALUES 
('Lógica de Programação', 60, 'Algoritmos e fluxogramas'), -- ID 1
('Banco de Dados', 80, 'SQL e Modelagem'),                 -- ID 2
('Engenharia de Software', 40, 'UML e Ágil');              -- ID 3

-- Inserindo Pré-requisitos
INSERT INTO pre_requisito (id_curso_principal, id_curso_necessario) VALUES 
(2, 1);

-- Inserindo Turmas
INSERT INTO turma (periodo, dias_horarios, vagas_totais, local_aula, status, id_curso) VALUES 
('2024.1', 'Seg/Qua 19h', 30, 'Lab 01', 'ABERTA', 1), -- Turma de Lógica
('2024.1', 'Ter/Qui 19h', 25, 'Lab 02', 'ABERTA', 2), -- Turma de BD
('2024.1', 'Sex 19h', 40, 'Sala 10', 'FECHADA', 3);   -- Turma de EngSoft

-- Inserindo Alunos
INSERT INTO aluno (matricula, cr_acumulado, id_pessoa) VALUES 
('2024001', 9.5, 1), -- Ana (Pessoa 1)
('2024002', 7.0, 2), -- Bruno (Pessoa 2)
('2024003', 8.2, 3); -- Carlos (Pessoa 3)

-- Inserindo Matrículas
-- Ana faz Lógica e BD
INSERT INTO matricula (id_aluno, id_turma, nota_final, frequencia, situacao) VALUES 
(1, 1, 10.0, 100, 'APROVADO'),
(1, 2, NULL, 100, 'CURSANDO');

-- Bruno faz apenas Lógica
INSERT INTO matricula (id_aluno, id_turma, nota_final, frequencia, situacao) VALUES 
(2, 1, 6.5, 80, 'APROVADO');

-- OBS: Carlos (Aluno 3) NÃO foi matriculado propositalmente para testar o LEFT JOIN.


-- ==============================================
-- PARTE 3: CONSULTAS
-- ==============================================

-- CONSULTA 1: INNER JOIN (Listar Alunos e seus Emails)
-- Objetivo: Cruzar a tabela Aluno com Pessoa para pegar os nomes.
SELECT
	a.matricula AS matricula_aluno,
	p.nome AS nome_aluno,
	p.email AS emai_aluno
FROM aluno a 
INNER JOIN pessoa p ON a.id_pessoa = p.id;

-- CONSULTA 2: JOIN ENTRE 3 TABELAS + WHERE
-- Objetivo: Ver quais alunos foram APROVADOS e em qual curso.
SELECT
	p.nome  AS aluno,
	c.nome  AS curso,
	m.situacao,
	m.nota_final
FROM matricula m 
INNER JOIN aluno a ON m.id_aluno = a.id
INNER JOIN pessoa p ON a.id_pessoa  = p.id
INNER JOIN turma t ON  m.id_turma = t.id 
INNER JOIN curso c ON t.id_curso = c.id
WHERE situacao = 'APROVADO';

	

-- CONSULTA 3: LEFT JOIN
-- Objetivo: Listar TODOS os alunos e seus cursos, inclusive quem NÃO tem matrícula (Carlos).
-- O Carlos aparecerá com o nome do curso como NULL.
SELECT
	p.nome AS aluno,
	c.nome AS curso
FROM aluno a 
INNER JOIN pessoa p ON a.id_pessoa = p.id
LEFT JOIN matricula m ON a.id = m.id_aluno 
LEFT JOIN turma t ON m.id_turma = t.id 
LEFT JOIN curso c ON t.id_curso = c.id;
;

SELECT * FROM pessoa;
-- CONSULTA 4: FILTRO COM WHERE NUMÉRICO
-- Objetivo: Listar cursos com carga horária maior que 50 horas.
SELECT 
    nome AS curso_extenso,
    carga_horaria
FROM curso
WHERE carga_horaria > 50
ORDER BY carga_horaria DESC;

-- CONSULTA 5: RELATÓRIO DE TURMAS ABERTAS
-- Objetivo: Listar onde e quando ocorrem as aulas das turmas abertas.
SELECT 
    c.nome AS materia,
    t.dias_horarios,
    t.local_aula,
    t.vagas_totais
FROM turma t
INNER JOIN curso c ON t.id_curso = c.id
WHERE t.status = 'ABERTA';

-- ===============================
-- VIEW
-- ===============================

-- VIEW para facilitar a listagem geral do boletim e situação dos alunos
CREATE VIEW vw_boletim_aluno AS 
SELECT 
	p.nome AS aluno,
	a.matricula,
	c.nome AS curso,
	t.periodo ,
	m.nota_final ,
	m.situacao 
FROM
	matricula m
INNER JOIN aluno a ON m.id_aluno = a.id
INNER JOIN pessoa p ON a.id_pessoa = p.id
INNER JOIN turma t ON m.id_turma = t.id
INNER JOIN curso c ON t.id_curso = c.id;

-- SELECT * FROM vw_boletim_aluno;

-- ===============================
-- VIEW MATERIALIZADA
-- ===============================

-- MATERIALIZED VIEW para gerar um relatório agregado de desempenho por curso.
-- Guarda o cálculo de médias e totais fisicamente para um acesso muito mais rápido.

CREATE MATERIALIZED VIEW mv_estatisticas_curso AS
SELECT 
	c.nome AS curso,
	t.periodo,
	COUNT(m.id_aluno) AS total_alunos,
    ROUND(AVG(m.nota_final), 2) AS media_notas
FROM 
	curso c
INNER JOIN turma t ON c.id = t.id_curso
LEFT JOIN matricula m ON t.id = m.id_turma
GROUP BY c.nome , t.periodo;

-- comando abaixo caso os dados atualizem
-- REFRESH MATERIALIZED VIEW mv_estatisticas_curso;

-- ===============================
-- TRIGGERS
-- ===============================

-- 1. FUNÇÃO E TRIGGER BEFORE (Padronizar Situação na Matrícula)
CREATE OR REPLACE FUNCTION fn_padronizar_situacao()
RETURNS TRIGGER AS $$
BEGIN
    -- Transforma o texto da situação em MAIÚSCULAS antes de salvar
    NEW.situacao = UPPER(NEW.situacao);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_matricula_before
BEFORE INSERT OR UPDATE ON matricula
FOR EACH ROW
EXECUTE FUNCTION fn_padronizar_situacao();


-- 2. FUNÇÃO E TRIGGER AFTER (Log de novos cursos)
CREATE OR REPLACE FUNCTION fn_log_novo_curso()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO log_operacoes (tabela_afetada, acao)
    VALUES ('CURSO', 'NOVO CURSO INSERIDO: ' || NEW.nome);
    
    RETURN NEW; 
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_curso_after
AFTER INSERT ON curso
FOR EACH ROW
EXECUTE FUNCTION fn_log_novo_curso();

-- ===============================
-- PROCEDURE
-- ===============================

-- PROCEDURE para encerrar todas as turmas de um determinado período
CREATE OR REPLACE PROCEDURE sp_encerrar_periodo(p_periodo TEXT)
AS $$
BEGIN
    UPDATE turma 
    SET status = 'CONCLUÍDA'
    WHERE periodo = p_periodo;
    
    -- Aqui poderíamos adicionar mais lógicas, como logs ou travas
    RAISE NOTICE 'Período % encerrado com sucesso!', p_periodo;
END;
$$ LANGUAGE plpgsql;

-- Chama o procedure
CALL sp_encerrar_periodo('2024.1');



	









































