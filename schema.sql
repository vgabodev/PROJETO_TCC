-- ─────────────────────────────────────────────────────────────────────────────
-- TCC·LICOMP — Schema do Banco de Dados (MariaDB / XAMPP)
-- Execute este arquivo no phpMyAdmin ou via terminal MySQL:
--   mysql -u root -p < schema.sql
-- ─────────────────────────────────────────────────────────────────────────────

CREATE DATABASE IF NOT EXISTS tcc_licomp
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE tcc_licomp;

-- ── Tabela de Usuários (Alunos, Professores, Admin) ───────────────────────────
CREATE TABLE IF NOT EXISTS usuarios (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    nome       VARCHAR(100)  NOT NULL,
    email      VARCHAR(150)  NOT NULL UNIQUE,
    senha      VARCHAR(255)  NOT NULL,
    tipo       ENUM('aluno', 'professor', 'admin') NOT NULL DEFAULT 'aluno',
    google_id  VARCHAR(255)  NULL,
    criado_em  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Tabela de Turmas (Criadas por Professores) ────────────────────────────────
CREATE TABLE IF NOT EXISTS turmas (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    codigo        VARCHAR(20)  NOT NULL UNIQUE,
    nome          VARCHAR(100) NOT NULL,
    professor_id  INT          NOT NULL,
    criado_em     TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (professor_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Relacionamento Aluno → Turma ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS alunos_turmas (
    aluno_id   INT NOT NULL,
    turma_id   INT NOT NULL,
    entrou_em  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (aluno_id, turma_id),
    FOREIGN KEY (aluno_id)  REFERENCES usuarios(id) ON DELETE CASCADE,
    FOREIGN KEY (turma_id)  REFERENCES turmas(id)   ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Tabela de Fases (Configuradas pelo Professor) ─────────────────────────────
CREATE TABLE IF NOT EXISTS fases (
    id        INT AUTO_INCREMENT PRIMARY KEY,
    turma_id  INT          NOT NULL,
    numero    INT          NOT NULL,
    titulo    VARCHAR(100) NOT NULL,
    descricao TEXT,
    prazo     DATE         NULL,
    icone_conquista VARCHAR(50) DEFAULT '🏆',
    FOREIGN KEY (turma_id) REFERENCES turmas(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Tabela de Requisitos (Itens de cada Fase) ─────────────────────────────────
CREATE TABLE IF NOT EXISTS requisitos (
    id        INT AUTO_INCREMENT PRIMARY KEY,
    fase_id   INT          NOT NULL,
    descricao VARCHAR(255) NOT NULL,
    link_externo VARCHAR(255) NULL,
    imagem_ref   VARCHAR(255) NULL,
    FOREIGN KEY (fase_id) REFERENCES fases(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Progresso do Aluno (Quais requisitos ele concluiu) ────────────────────────
CREATE TABLE IF NOT EXISTS progresso_aluno (
    aluno_id       INT       NOT NULL,
    requisito_id   INT       NOT NULL,
    concluido      TINYINT(1) DEFAULT 0,
    data_conclusao TIMESTAMP NULL,
    PRIMARY KEY (aluno_id, requisito_id),
    FOREIGN KEY (aluno_id)     REFERENCES usuarios(id)   ON DELETE CASCADE,
    FOREIGN KEY (requisito_id) REFERENCES requisitos(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Logs de Acesso (Para o Admin) ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS logs_acesso (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id  INT          NOT NULL,
    acao        VARCHAR(255) NOT NULL,
    data_hora   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ─────────────────────────────────────────────────────────────────────────────
-- DADOS INICIAIS
-- Admin padrão: admin@licomp.com / admin123
-- (Altere a senha após o primeiro acesso!)
-- ─────────────────────────────────────────────────────────────────────────────
INSERT IGNORE INTO usuarios (nome, email, senha, tipo)
VALUES (
    'Administrador',
    'admin@licomp.com',
    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
    'admin'
);
-- Senha acima é o hash bcrypt de "password" — troque imediatamente!
-- Para gerar um novo hash, use: php -r "echo password_hash('sua_senha', PASSWORD_DEFAULT);"

-- ── Tabela de Materiais do Guia (Adicionados pelo Professor) ─────────────────
CREATE TABLE IF NOT EXISTS materiais (
    id        INT AUTO_INCREMENT PRIMARY KEY,
    turma_id  INT          NOT NULL,
    titulo    VARCHAR(100) NOT NULL,
    descricao TEXT,
    link      VARCHAR(255) NULL,
    tipo      ENUM('pdf', 'link', 'video', 'outro') DEFAULT 'link',
    criado_em TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (turma_id) REFERENCES turmas(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
