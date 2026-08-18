-- ============================================================
-- SCRIPT DE DESTINO: MICROSOFT SQL SERVER (DATA WAREHOUSE)
-- Projeto: Formula 1 Business Intelligence & Data Analytics
-- Banco de Dados: F1_DW | Schema: app
-- ============================================================

-- 1. Criação do Schema
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'app')
BEGIN
    EXEC('CREATE SCHEMA app');
END
GO

-- 2. Dimensão: Circuitos
IF OBJECT_ID('app.circuitos', 'U') IS NULL
CREATE TABLE app.circuitos (
    cir_id INT IDENTITY(1,1) PRIMARY KEY,
    cir_id_original INT,
    cir_ref VARCHAR(50),
    cir_nome VARCHAR(100),
    cir_localidade VARCHAR(100),
    cir_pais VARCHAR(50),
    cir_latitude DECIMAL(10,6),
    cir_longitude DECIMAL(10,6),
    cir_altitude DECIMAL(10,2),
    cir_url VARCHAR(255)
);
GO

-- 3. Dimensão: Pilotos
IF OBJECT_ID('app.pilotos', 'U') IS NULL
CREATE TABLE app.pilotos (
    pil_id INT IDENTITY(1,1) PRIMARY KEY,
    pil_id_original INT,
    pil_ref VARCHAR(50),
    pil_numero INT,
    pil_codigo VARCHAR(10),
    pil_nome VARCHAR(50),
    pil_sobrenome VARCHAR(50),
    pil_dt_nascimento DATE,
    pil_nacionalidade VARCHAR(50),
    pil_url VARCHAR(255)
);
GO

-- 4. Dimensão: Equipes
IF OBJECT_ID('app.equipes', 'U') IS NULL
CREATE TABLE app.equipes (
    equ_id INT IDENTITY(1,1) PRIMARY KEY,
    equ_id_original INT,
    equ_ref VARCHAR(50),
    equ_nome VARCHAR(100),
    equ_nacionalidade VARCHAR(50),
    equ_url VARCHAR(255)
);
GO

-- 5. Dimensão: Status
IF OBJECT_ID('app.status', 'U') IS NULL
CREATE TABLE app.status (
    sta_id INT IDENTITY(1,1) PRIMARY KEY,
    sta_id_original INT,
    sta_descricao VARCHAR(100)
);
GO

-- 6. Dimensão: Corridas
IF OBJECT_ID('app.corridas', 'U') IS NULL
CREATE TABLE app.corridas (
    cor_id INT IDENTITY(1,1) PRIMARY KEY,
    cor_id_original INT,
    cor_ano INT,
    cor_rodada INT,
    cor_nome_gp VARCHAR(100),
    cor_dt_corrida DATE,
    cor_horario VARCHAR(50),
    cor_url VARCHAR(255),
    cor_dt_fp1 DATE,
    cor_horario_fp1 VARCHAR(50),
    cor_dt_fp2 DATE,
    cor_horario_fp2 VARCHAR(50),
    cor_dt_fp3 DATE,
    cor_horario_fp3 VARCHAR(50),
    cor_dt_quali DATE,
    cor_horario_quali VARCHAR(50),
    cor_dt_sprint DATE,
    cor_horario_sprint VARCHAR(50),
    cor_cir_id INT FOREIGN KEY REFERENCES app.circuitos(cir_id)
);
GO

-- 7. Tabela Fato: Resultados
IF OBJECT_ID('app.resultados', 'U') IS NULL
CREATE TABLE app.resultados (
    res_id INT IDENTITY(1,1) PRIMARY KEY,
    res_nr_carro INT,
    res_posicao_grid INT,
    res_posicao_final INT,
    res_texto_posicao VARCHAR(10),
    res_ordem_posicao INT,
    res_pontos DECIMAL(5,2),
    res_voltas INT,
    res_tempo_prova VARCHAR(50),
    res_milissegundos BIGINT,
    res_volta_mais_rapida INT,
    res_rank_volta_rapida INT,
    res_tempo_volta_rapida VARCHAR(50),
    res_veloc_volta_rapida VARCHAR(50),
    res_cor_id INT FOREIGN KEY REFERENCES app.corridas(cor_id),
    res_pil_id INT FOREIGN KEY REFERENCES app.pilotos(pil_id),
    res_equ_id INT FOREIGN KEY REFERENCES app.equipes(equ_id),
    res_sta_id INT FOREIGN KEY REFERENCES app.status(sta_id)
);
GO

-- ============================================================
-- CAMADA ANALÍTICA (SQL SERVER VIEWS)
-- ============================================================

-- 8. View: Ranking Histórico de Pistas (Rei da Pista 2024)
CREATE OR ALTER VIEW app.vw_ranking_historico_pistas_2024 AS
WITH 
    ano_recente AS (
        SELECT MAX(cor_ano) AS ano_max FROM app.corridas
    ),
    pistas_do_ano AS (
        SELECT DISTINCT cor_cir_id 
        FROM app.corridas 
        WHERE cor_ano = (SELECT ano_max FROM ano_recente)
    ),
    estatisticas_gerais AS (
        SELECT 
            cir.cir_nome AS nome_pista,
            p.pil_nome + ' ' + p.pil_sobrenome AS nome_completo_piloto,
            p.pil_nacionalidade AS nacionalidade_piloto,
            SUM(ISNULL(tr.res_pontos, 0)) AS total_pontos_historicos,
            SUM(CASE WHEN tr.res_posicao_final = 1 THEN 1 ELSE 0 END) AS total_vitorias,
            SUM(CASE WHEN tr.res_posicao_final <= 3 THEN 1 ELSE 0 END) AS total_podios,
            COUNT(*) AS corridas_disputadas,
            RANK() OVER (PARTITION BY cir.cir_nome ORDER BY SUM(ISNULL(tr.res_pontos, 0)) DESC) AS ranking_na_pista
        FROM app.resultados tr
        JOIN app.corridas tc ON tr.res_cor_id = tc.cor_id
        JOIN app.circuitos cir ON tc.cor_cir_id = cir.cir_id
        JOIN app.pilotos p ON tr.res_pil_id = p.pil_id
        WHERE tc.cor_cir_id IN (SELECT cor_cir_id FROM pistas_do_ano)
        GROUP BY cir.cir_nome, p.pil_id, p.pil_nome, p.pil_sobrenome, p.pil_nacionalidade
    )
SELECT 
    nome_pista,
    nome_completo_piloto AS rei_da_pista,
    nacionalidade_piloto,
    total_pontos_historicos,
    total_vitorias,
    total_podios,
    corridas_disputadas
FROM estatisticas_gerais
WHERE ranking_na_pista = 1;
GO

-- 9. View: Ranking Geral de Pilotos por Ano
CREATE OR ALTER VIEW app.vw_ranking_pilotos_por_ano AS
WITH stats_por_ano AS (
    SELECT 
        tc.cor_ano AS ano,
        p.pil_id,
        p.pil_nome + ' ' + p.pil_sobrenome AS nome_completo_piloto,
        p.pil_nacionalidade AS nacionalidade,
        p.pil_codigo AS codigo_piloto,
        SUM(ISNULL(tr.res_pontos, 0)) AS total_pontos,
        COUNT(*) AS corridas_disputadas,
        SUM(CASE WHEN tr.res_posicao_final = 1 THEN 1 ELSE 0 END) AS vitorias,
        SUM(CASE WHEN tr.res_posicao_final = 2 THEN 1 ELSE 0 END) AS segundo_lugar,
        SUM(CASE WHEN tr.res_posicao_final = 3 THEN 1 ELSE 0 END) AS terceiro_lugar,
        SUM(CASE WHEN tr.res_posicao_final <= 3 THEN 1 ELSE 0 END) AS podios,
        SUM(CASE WHEN tr.res_posicao_final <= 10 THEN 1 ELSE 0 END) AS top10,
        MIN(tr.res_posicao_final) AS melhor_posicao,
        AVG(CAST(tr.res_posicao_final AS DECIMAL(10,2))) AS media_posicao
    FROM app.resultados tr
    JOIN app.corridas tc ON tr.res_cor_id = tc.cor_id
    JOIN app.pilotos p ON tr.res_pil_id = p.pil_id
    GROUP BY tc.cor_ano, p.pil_id, p.pil_nome, p.pil_sobrenome, p.pil_nacionalidade, p.pil_codigo
)
SELECT 
    ano,
    nome_completo_piloto,
    nacionalidade,
    codigo_piloto,
    total_pontos,
    vitorias,
    segundo_lugar,
    terceiro_lugar,
    podios,
    top10,
    corridas_disputadas,
    melhor_posicao,
    ROUND(media_posicao, 2) AS media_posicao,
    DENSE_RANK() OVER (PARTITION BY ano ORDER BY total_pontos DESC) AS posicao_ranking,
    ROUND((total_pontos / NULLIF(MAX(total_pontos) OVER (PARTITION BY ano), 0)) * 100, 1) AS percentual_lider,
    ROUND((CAST(podios AS DECIMAL(10,2)) / NULLIF(corridas_disputadas, 0)) * 100, 1) AS taxa_podio
FROM stats_por_ano;
GO
