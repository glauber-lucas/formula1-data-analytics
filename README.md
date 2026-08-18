# 🏎️ Formula 1 Data Analytics & Business Intelligence Pipeline

[![SQL Server](https://img.shields.io/badge/Database-Microsoft_SQL_Server-CC292B?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)](https://www.microsoft.com/sql-server)
[![Oracle SQL](https://img.shields.io/badge/Source-Oracle_SQL_Developer-F80000?style=for-the-badge&logo=oracle&logoColor=white)](https://www.oracle.com/database/sqldeveloper/)
[![Power BI](https://img.shields.io/badge/Analytics-Power_BI_Desktop-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)](https://powerbi.microsoft.com/)
[![DAX](https://img.shields.io/badge/Language-DAX-005B94?style=for-the-badge)](https://learn.microsoft.com/dax/)
[![HTML5 & Chart.js](https://img.shields.io/badge/Web_Dashboard-HTML5_%26_Chart.js-E34F26?style=for-the-badge&logo=html5&logoColor=white)](https://www.chartjs.org/)

> **Projeto de Engenharia de Dados & Business Intelligence**  
> **Autor:** Glauber  
> **Tecnologias Utilizadas:** Microsoft SQL Server (T-SQL), Oracle SQL Developer, Power BI Desktop, DAX, HTML5, CSS3, Chart.js.

---

## 📌 1. Resumo Executivo & Objetivos

Este projeto consiste em um **pipeline completo de Engenharia de Dados e Business Intelligence** baseado no histórico completo da Fórmula 1 (1950 até as temporadas recentes).

O objetivo principal foi realizar a extração e estruturação do banco de dados legado em **Oracle SQL Developer**, construir um **Data Warehouse de alta performance em Microsoft SQL Server** estruturado em *Star Schema*, e disponibilizar visualizações executivas através de dashboards no **Power BI Desktop** e protótipos web responsivos com **Chart.js**.

```mermaid
flowchart TD
    subgraph Fontes_de_Dados ["Fontes de Dados Legadas"]
        A1["Oracle Database DUMP <br> (Oracle SQL Developer)"]
        A2["Arquivos de Dados CSV"]
    end

    subgraph Data_Warehouse ["Data Warehouse (Microsoft SQL Server)"]
        B1["Schema app (Star Schema)"]
        B2["Dimensões: circuitos, pilotos, equipes, corridas, status"]
        B3["Tabela Fato: resultados (35.000+ linhas)"]
    end

    subgraph Camada_Analitica ["Camada Analítica (T-SQL Views)"]
        C1["vw_ranking_historico_pistas_2024 <br> (Rei da Pista)"]
        C2["vw_ranking_pilotos_por_ano <br> (Estatísticas do Campeonato)"]
    end

    subgraph BI_e_Visualizacao ["Visualização & Business Intelligence"]
        D1["Power BI Desktop <br> (Star Schema & Medidas DAX)"]
        D2["Web Dashboards Interativos <br> (HTML5 & Chart.js)"]
    end

    A1 --> B1
    A2 --> B1
    B1 --> B2 & B3
    B2 & B3 --> C1 & C2
    C1 & C2 --> D1 & D2
```

---

## 🗄️ 2. Arquitetura do Data Warehouse (T-SQL)

O banco de dados foi modelado em **Microsoft SQL Server** no schema `app`, garantindo alta velocidade para consultas analíticas (OLAP).

### Modelo de Dados (Esquema Estrela / Star Schema):
* **Fato:** `app.resultados` (desempenho de cada carro em cada GP)
* **Dimensões:**
  * `app.circuitos` (informações geográficas e dados das pistas)
  * `app.pilotos` (nacionalidade, código, data de nascimento, número)
  * `app.equipes` (construtores históricos e atuais)
  * `app.corridas` (temporadas, rodadas, datas e horários)
  * `app.status` (motivos de abandono, posições de chegada)

```sql
-- Exemplo de T-SQL DDL: Tabela Fato Resultados no SQL Server
CREATE TABLE app.resultados (
    res_id INT IDENTITY(1,1) PRIMARY KEY,
    res_nr_carro INT,
    res_posicao_grid INT,
    res_posicao_final INT,
    res_texto_posicao VARCHAR(10),
    res_pontos DECIMAL(5,2),
    res_voltas INT,
    res_tempo_prova VARCHAR(50),
    res_milissegundos BIGINT,
    res_cor_id INT FOREIGN KEY REFERENCES app.corridas(cor_id),
    res_pil_id INT FOREIGN KEY REFERENCES app.pilotos(pil_id),
    res_equ_id INT FOREIGN KEY REFERENCES app.equipes(equ_id),
    res_sta_id INT FOREIGN KEY REFERENCES app.status(sta_id)
);
```

---

## 📊 3. Camada Analítica: Views T-SQL de Alta Performance

### 3.1 View 1: Ranking Histórico por Circuito (`vw_ranking_historico_pistas_2024`)
Determina o piloto com maior pontuação acumulada na história para cada circuito do calendário recente:

```sql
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
```

---

## 📈 4. Business Intelligence: Power BI & Fórmulas DAX

Foram desenvolvidas **20+ medidas DAX avançadas** no Power BI Desktop para análise dinâmica do campeonato e cálculo de regularidade de pilotos.

### Principais Medidas DAX Desenvolvidas (`POWERBI_RANKING_DAX.txt`):

```dax
// 1. Nome do Campeão do Ano Selecionado
Campeao = 
CALCULATE(
    MAX('mvw_ranking_pilotos_por_ano'[nome_completo_piloto]),
    'mvw_ranking_pilotos_por_ano'[posicao_ranking] = 1
)

// 2. Pontuação do Campeão
Pontos Campeao = 
CALCULATE(
    MAX('mvw_ranking_pilotos_por_ano'[total_pontos]),
    'mvw_ranking_pilotos_por_ano'[posicao_ranking] = 1
)

// 3. Diferença de Pontos para o Líder
Diferenca Para Lider = 
VAR PontosLider = [Pontos Campeao]
VAR PontosPiloto = SUM('mvw_ranking_pilotos_por_ano'[total_pontos])
RETURN
    PontosLider - PontosPiloto

// 4. Taxa Média de Pódio (%)
Taxa Media Podio = 
DIVIDE(
    SUM('mvw_ranking_pilotos_por_ano'[podios]),
    SUM('mvw_ranking_pilotos_por_ano'[corridas_disputadas]),
    0
) * 100
```

---

## 🌐 5. Dashboards Web Interativos (HTML5 & Chart.js)

Para demonstração rápida e interativa sem necessidade de licença Power BI, foram codificados dashboards web responsivos com suporte a temas escuros dinâmicos (*F1 Dark Mode*):

* 📊 **[ranking_pistas_f1.html](file:///c:/Users/glaub/OneDrive/Documentos/projeto_f1_export/ranking_pistas_f1.html)**: Visualização dos "Reis das Pistas" com gráficos de rosca, dispersão (eficiência corridas x pódios) e tabela detalhada.
* 🏆 **[ranking_pilotos_ano.html](file:///c:/Users/glaub/OneDrive/Documentos/projeto_f1_export/ranking_pilotos_ano.html)**: Ranking histórico de pilotos por temporada com seletores interativos.

---

## 📁 6. Estrutura do Repositório

```text
projeto_f1_export/
├── README.md                            <-- Documentação principal do repositório
├── sql/
│   ├── 01_oracle_export_schema.sql      <-- DDL do banco legado Oracle SQL Developer
│   └── 02_sqlserver_dw_schema.sql       <-- DDL & Views T-SQL do Microsoft SQL Server DW
├── powerbi/
│   ├── POWERBI_RANKING_DAX.txt          <-- Código das 20+ Medidas DAX
│   ├── POWERBI_MEDIDAS_DAX.txt          <-- Medidas DAX adicionais
│   ├── POWERBI_GUIA.md                  <-- Guia passo a passo para o Power BI
│   └── POWERBI_RANKING_PILOTOS_GUIA.md  <-- Guia de modelagem de campeonato
├── web_dashboards/
│   ├── ranking_pistas_f1.html           <-- Dashboard Web: Reis das Pistas (Chart.js)
│   └── ranking_pilotos_ano.html         <-- Dashboard Web: Ranking por Ano (Chart.js)
└── data/
    ├── ranking_pistas_powerbi.csv       <-- Dataset de resultados por pista
    └── ranking_pilotos_ano.csv          <-- Dataset de resultados por ano (3.200+ linhas)
```

---

## 🚀 7. Como Executar este Projeto

1. **Estruturar o Banco no SQL Server:**
   - Abra o **SQL Server Management Studio (SSMS)**.
   - Execute o script `sql/02_sqlserver_dw_schema.sql` para criar o schema `app`, tabelas e views.

2. **Conectar o Power BI:**
   - Abra o Power BI Desktop.
   - Vá em `Obter Dados` -> `Banco de dados do SQL Server`.
   - Conecte ao banco `F1_DW` e importe as views `app.vw_ranking_historico_pistas_2024` ou `app.vw_ranking_pilotos_por_ano`.
   - Importe as medidas DAX disponíveis em `powerbi/POWERBI_RANKING_DAX.txt`.

3. **Visualizar Dashboards Web:**
   - Dê um duplo clique nos arquivos `ranking_pistas_f1.html` ou `ranking_pilotos_ano.html` para abrir diretamente em qualquer navegador web.
