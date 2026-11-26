-- =====================================================================
-- Tema 2 - Streaming: Plataforma de Música
-- Modelo lógico em 3FN (MySQL 8+) - versão para compiladores online
-- (sem CREATE DATABASE / USE: usa o banco que o compilador já fornece)
-- =====================================================================

-- ---------------------------------------------------------------------
-- PLANO: dados do plano em um só lugar (3FN, exemplo A)
-- ---------------------------------------------------------------------
CREATE TABLE PLANO (
    id_plano      INT AUTO_INCREMENT PRIMARY KEY,
    nome_plano    VARCHAR(50)   NOT NULL UNIQUE,
    preco_mensal  DECIMAL(8,2)  NOT NULL CHECK (preco_mensal >= 0),
    limite_telas  INT           NOT NULL CHECK (limite_telas > 0)
);

-- ---------------------------------------------------------------------
-- USUARIO
-- ---------------------------------------------------------------------
CREATE TABLE USUARIO (
    id_usuario  INT AUTO_INCREMENT PRIMARY KEY,
    nome        VARCHAR(100) NOT NULL,
    email       VARCHAR(150) NOT NULL UNIQUE
);

-- ---------------------------------------------------------------------
-- ASSINATURA: apenas FKs, datas e status
-- ---------------------------------------------------------------------
CREATE TABLE ASSINATURA (
    id_assinatura  INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario     INT  NOT NULL,
    id_plano       INT  NOT NULL,
    data_inicio    DATE NOT NULL,
    data_fim       DATE NULL,
    status         VARCHAR(20) NOT NULL DEFAULT 'Ativa'
                   CHECK (status IN ('Ativa', 'Cancelada', 'Suspensa', 'Expirada')),
    CONSTRAINT fk_assinatura_usuario FOREIGN KEY (id_usuario) REFERENCES USUARIO (id_usuario),
    CONSTRAINT fk_assinatura_plano   FOREIGN KEY (id_plano)   REFERENCES PLANO (id_plano),
    CONSTRAINT ck_assinatura_datas   CHECK (data_fim IS NULL OR data_fim >= data_inicio)
);

-- ---------------------------------------------------------------------
-- ARTISTA
-- ---------------------------------------------------------------------
CREATE TABLE ARTISTA (
    id_artista      INT AUTO_INCREMENT PRIMARY KEY,
    nome_artistico  VARCHAR(100) NOT NULL,
    biografia       TEXT NULL
);

-- ---------------------------------------------------------------------
-- ALBUM: título e data do álbum (3FN, exemplo B)
-- ---------------------------------------------------------------------
CREATE TABLE ALBUM (
    id_album         INT AUTO_INCREMENT PRIMARY KEY,
    titulo           VARCHAR(150) NOT NULL,
    data_lancamento  DATE NULL
);

-- ---------------------------------------------------------------------
-- MUSICA: dados da música + FK do álbum
-- ---------------------------------------------------------------------
CREATE TABLE MUSICA (
    id_musica          INT AUTO_INCREMENT PRIMARY KEY,
    titulo             VARCHAR(150) NOT NULL,
    duracao_segundos   INT NOT NULL CHECK (duracao_segundos > 0),
    genero             VARCHAR(50) NULL,
    data_lancamento    DATE NULL,
    id_album           INT NULL,
    CONSTRAINT fk_musica_album FOREIGN KEY (id_album) REFERENCES ALBUM (id_album)
);

-- ---------------------------------------------------------------------
-- MUSICA_ARTISTA: N:N entre música e artista (papel depende da chave completa)
-- ---------------------------------------------------------------------
CREATE TABLE MUSICA_ARTISTA (
    id_musica   INT NOT NULL,
    id_artista  INT NOT NULL,
    papel       VARCHAR(30) NOT NULL DEFAULT 'Principal',
    PRIMARY KEY (id_musica, id_artista),
    CONSTRAINT fk_ma_musica  FOREIGN KEY (id_musica)  REFERENCES MUSICA (id_musica)   ON DELETE CASCADE,
    CONSTRAINT fk_ma_artista FOREIGN KEY (id_artista) REFERENCES ARTISTA (id_artista) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- PLAYLIST: guarda só a FK do dono (3FN, exemplo C)
-- ---------------------------------------------------------------------
CREATE TABLE PLAYLIST (
    id_playlist  INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario   INT NOT NULL,
    nome         VARCHAR(100) NOT NULL,
    CONSTRAINT fk_playlist_usuario FOREIGN KEY (id_usuario) REFERENCES USUARIO (id_usuario) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- PLAYLIST_MUSICA: N:N entre playlist e música
-- PK (id_playlist, id_musica): a mesma música não repete na mesma playlist.
-- Para permitir repetição, trocar a PK para (id_playlist, id_musica, ordem_musica).
-- ---------------------------------------------------------------------
CREATE TABLE PLAYLIST_MUSICA (
    id_playlist   INT NOT NULL,
    id_musica     INT NOT NULL,
    data_adicao   DATE NOT NULL DEFAULT (CURRENT_DATE),
    ordem_musica  INT NOT NULL CHECK (ordem_musica > 0),
    PRIMARY KEY (id_playlist, id_musica),
    CONSTRAINT fk_pm_playlist FOREIGN KEY (id_playlist) REFERENCES PLAYLIST (id_playlist) ON DELETE CASCADE,
    CONSTRAINT fk_pm_musica   FOREIGN KEY (id_musica)   REFERENCES MUSICA (id_musica)     ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- SEGUIR_ARTISTA: relacionamento usuário x artista (ajuste do DER)
-- ---------------------------------------------------------------------
CREATE TABLE SEGUIR_ARTISTA (
    id_usuario       INT  NOT NULL,
    id_artista       INT  NOT NULL,
    data_seguimento  DATE NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (id_usuario, id_artista),
    CONSTRAINT fk_sa_usuario FOREIGN KEY (id_usuario) REFERENCES USUARIO (id_usuario) ON DELETE CASCADE,
    CONSTRAINT fk_sa_artista FOREIGN KEY (id_artista) REFERENCES ARTISTA (id_artista) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- HISTORICO_REPRODUCAO: cada audição é um evento (PK própria, sem UNIQUE
-- em (id_usuario, id_musica)), assim nenhuma audição anterior é perdida.
-- ---------------------------------------------------------------------
CREATE TABLE HISTORICO_REPRODUCAO (
    id_reproducao          BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_usuario             INT      NOT NULL,
    id_musica              INT      NOT NULL,
    data_hora_reproducao   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_hr_usuario FOREIGN KEY (id_usuario) REFERENCES USUARIO (id_usuario) ON DELETE CASCADE,
    CONSTRAINT fk_hr_musica  FOREIGN KEY (id_musica)  REFERENCES MUSICA (id_musica)   ON DELETE CASCADE,
    INDEX idx_hr_usuario_data (id_usuario, data_hora_reproducao),
    INDEX idx_hr_musica (id_musica)
);

-- =====================================================================
-- DADOS DE EXEMPLO (baseados nas tabelas do documento)
-- =====================================================================

INSERT INTO PLANO (nome_plano, preco_mensal, limite_telas) VALUES
    ('Gratuito', 0.00, 1),
    ('Premium', 29.90, 3);

INSERT INTO USUARIO (nome, email) VALUES
    ('Ana',   'ana@email.com'),
    ('Bruno', 'bruno@email.com'),
    ('Carla', 'carla@email.com');

INSERT INTO ASSINATURA (id_usuario, id_plano, data_inicio, status) VALUES
    (1, 2, '2026-10-01', 'Ativa'),
    (2, 2, '2026-10-15', 'Ativa'),
    (3, 1, '2026-10-20', 'Ativa');

INSERT INTO ARTISTA (nome_artistico) VALUES
    ('Artista X'), ('Artista Y'), ('Artista Z');

INSERT INTO ALBUM (titulo, data_lancamento) VALUES
    ('Álbum 1', '2025-05-10'),
    ('Álbum 2', '2025-08-22');

INSERT INTO MUSICA (titulo, duracao_segundos, genero, data_lancamento, id_album) VALUES
    ('Música A', 200, 'Pop', '2025-05-10', 1),
    ('Música B', 180, 'Pop', '2025-05-10', 1),
    ('Música C', 210, 'Eletrônica', '2025-08-22', 2);

INSERT INTO MUSICA_ARTISTA (id_musica, id_artista, papel) VALUES
    (1, 1, 'Principal'),
    (1, 2, 'Participação'),
    (2, 1, 'Principal'),
    (3, 3, 'Principal');

INSERT INTO PLAYLIST (id_usuario, nome) VALUES
    (1, 'Treino'),
    (2, 'Relax'),
    (3, 'Treino');

INSERT INTO PLAYLIST_MUSICA (id_playlist, id_musica, data_adicao, ordem_musica) VALUES
    (1, 1, '2026-10-02', 1),
    (1, 2, '2026-10-02', 2),
    (2, 3, '2026-10-16', 1),
    (3, 1, '2026-10-21', 1);

INSERT INTO SEGUIR_ARTISTA (id_usuario, id_artista, data_seguimento) VALUES
    (1, 1, '2026-10-02'),
    (2, 3, '2026-10-16');

-- Ana ouviu a Música A duas vezes: as duas audições ficam registradas
INSERT INTO HISTORICO_REPRODUCAO (id_usuario, id_musica, data_hora_reproducao) VALUES
    (1, 1, '2026-10-03 08:15:00'),
    (1, 1, '2026-10-05 19:40:00'),
    (1, 2, '2026-10-03 08:19:00'),
    (2, 3, '2026-10-17 22:00:00');

-- =====================================================================
-- CONSULTAS DE DEMONSTRAÇÃO
-- =====================================================================

-- 1) Músicas de cada playlist, com artistas e álbum (na ordem da playlist)
SELECT p.nome AS playlist, u.nome AS dono, pm.ordem_musica, m.titulo AS musica,
       GROUP_CONCAT(a.nome_artistico ORDER BY ma.papel SEPARATOR ', ') AS artistas,
       al.titulo AS album
FROM PLAYLIST p
JOIN USUARIO u          ON u.id_usuario = p.id_usuario
JOIN PLAYLIST_MUSICA pm ON pm.id_playlist = p.id_playlist
JOIN MUSICA m           ON m.id_musica = pm.id_musica
JOIN MUSICA_ARTISTA ma  ON ma.id_musica = m.id_musica
JOIN ARTISTA a          ON a.id_artista = ma.id_artista
LEFT JOIN ALBUM al      ON al.id_album = m.id_album
GROUP BY p.id_playlist, u.nome, pm.ordem_musica, m.titulo, al.titulo
ORDER BY p.id_playlist, pm.ordem_musica;

-- 2) Plano atual de cada usuário
SELECT u.nome, pl.nome_plano, pl.preco_mensal, pl.limite_telas, a.status
FROM ASSINATURA a
JOIN USUARIO u ON u.id_usuario = a.id_usuario
JOIN PLANO pl  ON pl.id_plano = a.id_plano
WHERE a.status = 'Ativa';

-- 3) Quantas vezes cada usuário ouviu cada música
SELECT u.nome, m.titulo, COUNT(*) AS total_reproducoes
FROM HISTORICO_REPRODUCAO h
JOIN USUARIO u ON u.id_usuario = h.id_usuario
JOIN MUSICA m  ON m.id_musica = h.id_musica
GROUP BY u.nome, m.titulo
ORDER BY total_reproducoes DESC;

-- 4) Artistas seguidos por usuário
SELECT u.nome AS usuario, a.nome_artistico, s.data_seguimento
FROM SEGUIR_ARTISTA s
JOIN USUARIO u ON u.id_usuario = s.id_usuario
JOIN ARTISTA a ON a.id_artista = s.id_artista;

-- 5) Demonstração da anomalia de atualização resolvida: um único UPDATE
-- UPDATE PLANO SET preco_mensal = 34.90 WHERE nome_plano = 'Premium';
