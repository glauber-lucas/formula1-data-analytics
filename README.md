# 🏎️ Formula 1 Data Analytics & Business Intelligence Pipeline

[![Oracle Data Modeler](https://img.shields.io/badge/Modeling-Oracle_Data_Modeler-F80000?style=for-the-badge&logo=oracle&logoColor=white)](https://www.oracle.com/database/sqldeveloper/technologies/data-modeler/)
[![Oracle SQL Developer](https://img.shields.io/badge/Migration-Oracle_SQL_Developer-F80000?style=for-the-badge&logo=oracle&logoColor=white)](https://www.oracle.com/database/sqldeveloper/)
[![SQL Server](https://img.shields.io/badge/Database-Microsoft_SQL_Server-CC292B?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)](https://www.microsoft.com/sql-server)
[![Power BI](https://img.shields.io/badge/Analytics-Power_BI_Desktop-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)](https://powerbi.microsoft.com/)
[![DAX](https://img.shields.io/badge/Language-DAX-005B94?style=for-the-badge)](https://learn.microsoft.com/dax/)
[![HTML5 & Chart.js](https://img.shields.io/badge/Web_Dashboard-HTML5_%26_Chart.js-E34F26?style=for-the-badge&logo=html5&logoColor=white)](https://www.chartjs.org/)

> **Projeto de Engenharia de Dados, Modelagem Relacional & Business Intelligence**  
> **Autor:** Glauber  
> **Ferramentas & Tecnologias:** Oracle Data Modeler, Oracle SQL Developer, Microsoft SQL Server (T-SQL), Power BI Desktop, DAX, HTML5, CSS3, Chart.js.

---

## 📌 1. Resumo Executivo & Arquitetura End-to-End

Este projeto apresenta a construção de uma **solução completa de Engenharia de Dados e Business Intelligence** cobrindo o histórico completo da Fórmula 1 (desde a primeira temporada em 1950 até os campeonatos recentes).

O fluxo de trabalho foi estruturado através das seguintes etapas fundamentais:

1. **Ingestão dos Dados Brutos**: Coleta e carga dos datasets históricos em arquivos CSV (corridas, pilotos, construtores, circuitos, resultados).
2. **Modelagem de Dados (Oracle Data Modeler)**: Desenho do Modelo Lógico e Relacional (*Star Schema*) definindo entidades, atributos e chaves primárias/estrangeiras.
3. **Engenharia & Migração (Oracle SQL Developer -> SQL Server)**: Tratamento de inconsistências, mapeamento de chaves e geração dos scripts DDL/DML para carga no **Microsoft SQL Server**.
4. **Camada Analítica (T-SQL)**: Construção de Views analíticas de alta performance com agregação condicional e funções de janela (`RANK()`, `DENSE_RANK()`).
5. **Business Intelligence (Power BI & Web)**: Desenvolvimento de 20+ medidas DAX dinâmicas, relatórios no Power BI Desktop e protótipos de dashboards web interativos com **Chart.js**.

```mermaid
flowchart TD
    subgraph Etapa_1 ["1. Origem dos Dados"]
        A1["Datasets Brutos <br> (Arquivos CSV Históricos da F1)"]
    end

    subgraph Etapa_2 ["2. Modelagem Relacional"]
        B1["Oracle Data Modeler <br> (Desenho do Modelo Lógico & Star Schema)"]
    end

    subgraph Etapa_3 ["3. Engenharia & Banco de Dados"]
        C1["Oracle SQL Developer <br> (Geração de DDLs & Migração)"]
        C2["Microsoft SQL Server (F1_DW) <br> (Tabelas Fato e Dimensão)"]
    end

    subgraph Etapa_4 ["4. Camada Analítica"]
        D1["T-SQL Analytical Views <br> (vw_ranking_historico_pistas_2024 <br> vw_ranking_pilotos_por_ano)"]
    end

    subgraph Etapa_5 ["5. Business Intelligence & Dashboards"]
        E1["Power BI Desktop <br> (Modelagem Star Schema & 20+ Medidas DAX)"]
        E2["Web Dashboards Responsivos <br> (HTML5 & Chart.js)"]
    end

    A1 --> B1
    B1 --> C1
    C1 --> C2
    C2 --> D1
    D1 --> E1 & E2
```

---

## 🛠️ 2. Etapas Detalhadas do Projeto

### 2.1 Ingestão & Modelagem de Dados (Oracle Data Modeler)
A partir dos arquivos CSV brutos contendo mais de 35.000 registros de corridas, utilizou-se o **Oracle Data Modeler** para criar a arquitetura de **Data Warehouse em Esquema Estrela (Star Schema)**:
* **Tabela Fato (`resultados`):** Métrica de desempenho por piloto, corrida, equipe e posição final.
* **Tabelas Dimensão (`circuitos`, `pilotos`, `equipes`, `corridas`, `status`):** Atributos descritivos e dados históricos.

### 2.2 Extração, Tratamento & Migração (Oracle SQL Developer -> SQL Server)
Através do **Oracle SQL Developer**, foram tratados problemas legados de integridade referencial:
* Resolução de Foreign Keys nulas e caracteres especiais.
* Conversão e geração dos scripts DDL/DML em T-SQL.
* Carga estruturada e indexação no **Microsoft SQL Server**.

---

## 🗄️ 3. Estrutura do Data Warehouse (T-SQL SQL Server)

```sql
-- DDL T-SQL: Tabela Fato Resultados no SQL Server
CREATE TABLE resultados (
    res_id INT IDENTITY(1,1) PRIMARY KEY,
    res_nr_carro INT,
    res_posicao_grid INT,
    res_posicao_final INT,
    res_texto_posicao VARCHAR(10),
    res_pontos DECIMAL(5,2),
    res_voltas INT,
    res_tempo_prova VARCHAR(50),
    res_milissegundos BIGINT,
    res_cor_id INT FOREIGN KEY REFERENCES corridas(cor_id),
    res_pil_id INT FOREIGN KEY REFERENCES pilotos(pil_id),
    res_equ_id INT FOREIGN KEY REFERENCES equipes(equ_id),
    res_sta_id INT FOREIGN KEY REFERENCES status(sta_id)
);
```

---

## 📊 4. Camada Analítica: Views T-SQL de Alta Performance

### View: Ranking Histórico por Pista (`vw_ranking_historico_pistas_2024`)
Determina o "Rei da Pista" (piloto com maior pontuação acumulada na história) para os circuitos do calendário recente de 2024:

```sql
CREATE OR ALTER VIEW vw_ranking_historico_pistas_2024 AS
WITH 
    ano_recente AS (
        SELECT MAX(cor_ano) AS ano_max FROM corridas
    ),
    pistas_do_ano AS (
        SELECT DISTINCT cor_cir_id 
        FROM corridas 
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
        FROM resultados tr
        JOIN corridas tc ON tr.res_cor_id = tc.cor_id
        JOIN circuitos cir ON tc.cor_cir_id = cir.cir_id
        JOIN pilotos p ON tr.res_pil_id = p.pil_id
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

## 📈 5. Business Intelligence: Power BI & Medidas DAX

Foram criadas **20+ medidas DAX avançadas** no Power BI Desktop para análise dinâmica do campeonato e métricas de desempenho.

### Exemplo de Medidas DAX (`POWERBI_RANKING_DAX.txt`):

```dax
// 1. Nome do Campeão da Temporada Selecionada
Campeao = 
CALCULATE(
    MAX('vw_ranking_pilotos_por_ano'[nome_completo_piloto]),
    'vw_ranking_pilotos_por_ano'[posicao_ranking] = 1
)

// 2. Pontuação do Campeão
Pontos Campeao = 
CALCULATE(
    MAX('vw_ranking_pilotos_por_ano'[total_pontos]),
    'vw_ranking_pilotos_por_ano'[posicao_ranking] = 1
)

// 3. Taxa Média de Pódio (%)
Taxa Media Podio = 
DIVIDE(
    SUM('vw_ranking_pilotos_por_ano'[podios]),
    SUM('vw_ranking_pilotos_por_ano'[corridas_disputadas]),
    0
) * 100
```

---

## 🌐 6. Dashboards Web Interativos (HTML5 & Chart.js)

Para apresentação dinâmica em qualquer navegador:
* 📊 **[ranking_pistas_f1.html](file:///c:/Users/glaub/OneDrive/Documentos/projeto_f1_export/ranking_pistas_f1.html)**: Visualização do domínio histórico em cada pista.
* 🏆 **[ranking_pilotos_ano.html](file:///c:/Users/glaub/OneDrive/Documentos/projeto_f1_export/ranking_pilotos_ano.html)**: Tabela e gráficos do campeonato por ano.

---

## 📁 7. Estrutura do Repositório

```text
projeto_f1_export/
├── README.md                            <-- Documentação principal do repositório
├── sql/
│   ├── 01_oracle_export_schema.sql      <-- DDL exportado via Oracle SQL Developer
│   └── 02_sqlserver_dw_schema.sql       <-- DDL & Views T-SQL do Microsoft SQL Server DW
├── powerbi/
│   ├── POWERBI_RANKING_DAX.txt          <-- Código das 20+ Medidas DAX
│   ├── POWERBI_MEDIDAS_DAX.txt          <-- Medidas DAX adicionais
│   ├── POWERBI_GUIA.md                  <-- Guia de conexão ao SQL Server
│   └── POWERBI_RANKING_PILOTOS_GUIA.md  <-- Guia de dashboards de campeonato
├── web_dashboards/
│   ├── ranking_pistas_f1.html           <-- Dashboard Web: Reis das Pistas (Chart.js)
│   └── ranking_pilotos_ano.html         <-- Dashboard Web: Ranking por Ano (Chart.js)
└── data/
    ├── ranking_pistas_powerbi.csv       <-- Dataset de resultados por pista
    └── ranking_pilotos_ano.csv          <-- Dataset de resultados por ano (3.200+ linhas)
```

---

## 🚀 8. Como Executar o Projeto

1. **Modelagem & Banco de Dados:**
   - Visualize a estrutura DDL em `sql/01_oracle_export_schema.sql` ou execute `sql/02_sqlserver_dw_schema.sql` no **SQL Server Management Studio (SSMS)**.
2. **Power BI Desktop:**
   - Abra o Power BI, conecte ao SQL Server e carregue as views analíticas ou arquivos da pasta `data/`.
   - Adicione as medidas DAX do arquivo `powerbi/POWERBI_RANKING_DAX.txt`.
3. **Dashboards Web:**
   - Abra os arquivos HTML da pasta `web_dashboards/` em qualquer navegador.
