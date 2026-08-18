# 🏆 Guia: Dashboard Ranking de Pilotos por Ano - Power BI

## Opção 1: Conectar diretamente ao Microsoft SQL Server (Recomendado)

### Passo a passo

#### 1. Abrir Power BI e conectar ao banco
1. **Obter Dados** → **Banco de Dados** → **Banco de dados do SQL Server**
2. Configurar conexão:
   - **Servidor:** `localhost` (ou nome da instância SQL Server)
   - **Banco de dados:** `F1_DW`
   - **Modo de Conectividade:** `Import`
3. Credenciais:
   - **Autenticação Windows** ou **Autenticação SQL Server**

#### 2. Selecionar a view
Marque a view:
- ✅ `app.vw_ranking_pilotos_por_ano` (View T-SQL)

Ou use query personalizada:
```sql
SELECT * FROM app.vw_ranking_pilotos_por_ano
WHERE ano >= 2020
ORDER BY ano DESC, posicao_ranking;
```

---

## Opção 2: Importar CSV (Mais simples)

1. No Power BI: **Obter Dados** → **Texto/CSV**
2. Selecione: `ranking_pilotos_ano.csv`
3. Clique em **Carregar**

---

## 📊 Estrutura dos Dados

| Coluna | Tipo | Descrição |
|--------|------|-----------|
| `ano` | Número | Ano da temporada |
| `nome_completo_piloto` | Texto | Nome completo do piloto |
| `nacionalidade` | Texto | Nacionalidade do piloto |
| `codigo_piloto` | Texto | Código de 3 letras (VER, HAM, etc) |
| `total_pontos` | Decimal | Pontos totais na temporada |
| `vitorias` | Número | Número de vitórias |
| `segundo_lugar` | Número | Finalizou em 2º lugar |
| `terceiro_lugar` | Número | Finalizou em 3º lugar |
| `podios` | Número | Total de pódios (top 3) |
| `top10` | Número | Finalizou no top 10 |
| `corridas_disputadas` | Número | Total de corridas |
| `melhor_posicao` | Número | Melhor posição na temporada |
| `media_posicao` | Decimal | Média de posições |
| `posicao_ranking` | Número | Posição no campeonato |
| `percentual_lider` | Decimal | % de pontos em relação ao líder |
| `taxa_podio` | Decimal | % de corridas com pódio |

---

## 📊 Visualizações Sugeridas

### Página 1: Visão Geral

#### Filtro de Ano (Slicer)
1. Inserir → **Segmentação de Dados**
2. Campo: `ano`
3. Formato: Lista ou botões

#### Cards KPI (4 cards)
1. **Campeão do Ano:** 
   - Campo: `nome_completo_piloto` (filtrado por `posicao_ranking` = 1)
2. **Pontos do Campeão:**
   - Campo: `total_pontos` (filtrado por `posicao_ranking` = 1)
3. **Número de Pilotos:**
   - Medida: `COUNT(nome_completo_piloto)`
4. **Total de Corridas:**
   - Campo: `corridas_disputadas` (máximo)

---

## 🎨 Tema Visual (Cores F1)

**Para o top 3 (formatação condicional):**
- 🥇 1º lugar: `#FFD700` (Ouro)
- 🥈 2º lugar: `#C0C0C0` (Prata)
- 🥉 3º lugar: `#CD7F32` (Bronze)

**Cores por piloto (principais):**
| Piloto | Cor |
|--------|-----|
| Max Verstappen | `#FF6B00` |
| Lewis Hamilton | `#00CED1` |
| Charles Leclerc | `#DC0000` |
| Lando Norris | `#FF8700` |
| Carlos Sainz | `#E80020` |

---

## 📁 Arquivos disponíveis

- `ranking_pilotos_ano.csv` - Dados completos (3211 linhas)
- `ranking_pilotos_ano.html` - Preview do dashboard (referência visual)
- `sql/02_sqlserver_dw_schema.sql` - Script das tabelas e views no SQL Server
