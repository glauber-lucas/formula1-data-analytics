# 🏎️ Guia: Dashboard F1 no Power BI

## Opção 1: Conectar diretamente ao Microsoft SQL Server (Recomendado)

### Pré-requisitos
1. Power BI Desktop instalado
2. Microsoft SQL Server / Azure SQL Database com o schema `app` executado (`sql/02_sqlserver_dw_schema.sql`)

### Passo a passo

#### 1. Abrir Power BI e conectar ao banco
1. **Obter Dados** → **Banco de Dados** → **Banco de dados do SQL Server**
2. Configurar conexão:
   - **Servidor:** `localhost` (ou o IP/Instância do servidor SQL Server)
   - **Banco de dados:** `F1_DW`
   - **Modo de Conectividade:** `Import` ou `DirectQuery`
3. Credenciais:
   - **Autenticação do Windows** ou **Usuário do SQL Server**

#### 2. Selecionar tabelas/views
Marque estas tabelas/views:
- ✅ `app.vw_ranking_historico_pistas_2024` (View Analítica - **principal**)
- ✅ `app.circuitos`
- ✅ `app.pilotos`
- ✅ `app.equipes`
- ✅ `app.corridas`
- ✅ `app.resultados`

---

## Opção 2: Importar CSV (Mais simples)

1. No Power BI: **Obter Dados** → **Texto/CSV**
2. Selecione: `powerbi/data/ranking_pistas_powerbi.csv` (ou `ranking_pistas_powerbi.csv`)
3. Clique em **Carregar**

---

## 📊 Criando as Visualizações

### Gráfico 1: Barras - Pontos por Pista
1. Inserir → **Gráfico de Barras Clusterizado**
2. Configurar:
   - **Eixo Y:** `nome_pista`
   - **Eixo X:** `total_pontos_historicos`
   - **Legenda:** `rei_da_pista`
3. Ordenar por pontos (decrescente)

### Gráfico 2: Rosca - Vitórias por Piloto
1. Inserir → **Gráfico de Rosca**
2. Configurar:
   - **Legenda:** `rei_da_pista`
   - **Valores:** Soma de `total_vitorias`

### Gráfico 3: Pizza - Domínio por Piloto
1. Inserir → **Gráfico de Pizza**
2. Configurar:
   - **Legenda:** `rei_da_pista`
   - **Valores:** Contagem de `nome_pista`

### Gráfico 4: Dispersão - Corridas x Pódios
1. Inserir → **Gráfico de Dispersão**
2. Configurar:
   - **Eixo X:** `corridas_disputadas`
   - **Eixo Y:** `total_podios`
   - **Legenda:** `rei_da_pista`
   - **Tamanho:** `total_pontos_historicos`

### Gráfico 5: Tabela Detalhada
1. Inserir → **Tabela**
2. Adicionar colunas:
   - `nome_pista`, `rei_da_pista`, `nacionalidade_piloto`
   - `total_pontos_historicos`, `total_vitorias`, `total_podios`

---

## 🎨 Tema Visual (Cores)

| Piloto | Cor HEX |
|--------|---------|
| Lewis Hamilton | `#00CED1` |
| Max Verstappen | `#FF6B00` |
| Sebastian Vettel | `#FF0000` |
| Michael Schumacher | `#FFD700` |
| Sergio Pérez | `#FF69B4` |

**Tema escuro:**
- Fundo: `#0A0A0F`
- Cards: `#1A1A25`
- Texto: `#FFFFFF`
- Destaque: `#E10600` (vermelho F1)

---

## 🔄 Query T-SQL para View Completa

```sql
SELECT 
    nome_pista,
    rei_da_pista,
    nacionalidade_piloto,
    total_pontos_historicos,
    total_vitorias,
    total_podios,
    corridas_disputadas,
    ROUND(CAST(total_podios AS DECIMAL(10,2)) / NULLIF(corridas_disputadas, 0) * 100, 1) AS taxa_podio
FROM app.vw_ranking_historico_pistas_2024
ORDER BY total_pontos_historicos DESC;
```
