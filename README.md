# 🏥 Desafio 04 — SQL e Dashboard: Posto de Saúde

![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![SQL](https://img.shields.io/badge/SQL-336791?style=for-the-badge&logo=postgresql&logoColor=white)

Análise do **tempo de espera no atendimento** em um posto de saúde, com SQL (MySQL) e dashboard no Power BI.

---

## ❓ Pergunta de negócio

> **O tempo de espera no atendimento muda de acordo com o profissional (cargo)?**

## 🗄️ Dados

Base fictícia, feita para treino, em **modelo estrela**:

| Tabela | Registros |
|---|---:|
| `fato_atendimento` | 42.000 atendimentos |
| `dim_paciente` | 10.500 pacientes |
| `dim_profissional` | 72 profissionais (tabela nova) |

- **Métrica:** `tempo_espera_min`
- **Categorias da tabela nova:** `cargo` e `especialidade`

## 🔍 O que foi feito

- ✅ Conferência do banco: linhas por tabela, chave primária única, chave estrangeira sem vazio e sem cadastro faltando, e valores ausentes (**0 ausentes** em `tempo_espera_min`)
- ✅ Cardinalidade confirmada: **1:N** nas duas ligações, com **42.000 linhas** antes e depois dos JOINs
- ✅ Consultas com `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`, múltiplos JOINs e subqueries (Consultas 01 a 19)
- ✅ Reconciliação com o Notebook do Desafio 02: média **63,40**, mediana **51,00** e desvio padrão **51,79** — bateu igual
- ✅ Dashboard no Power BI com cartões, gráficos por cargo/triagem e por cargo/especialidade, leitura, insight novo e recomendação

## 📊 Principais resultados

- A média de espera quase não muda por cargo e especialidade: vai de **61,88 minutos** (enfermeiro(a) na urgencia_emergencia) até **64,20 minutos** (tecnico_enfermagem na atencao_basica) — diferença de só **2,32 minutos**
- A mediana ficou entre **50,00 e 52,00 minutos** nos 6 grupos, bem abaixo da média, porque atendimentos bem demorados, até **358 minutos**, puxam a média para cima
- **156 pacientes** estão cadastrados mas nunca tiveram atendimento; nenhum profissional ficou sem atendimento
- Os outliers de espera são quase todos da **triagem azul**: **2.158 de 2.161** casos acima de 173 minutos (**99,86%**)

## 💡 Recomendação

Como o cargo quase não muda a espera, o posto deveria olhar para a **fila da triagem azul**, onde a espera passa de **148 minutos** em média, e pensar em reforço ou fluxo separado para os casos leves no horário de pico.

## 📁 Arquivos

Na pasta [`desafio-04/`](desafio-04):

- `consultas.sql` — consultas 01 a 19, leituras, insight e reconciliação, com registro de uso de IA
- `der.png` — diagrama entidade-relacionamento em modelo estrela

## 👤 Autor

**Gabriel Fonseca Mangueira** — bootcamp de Análise de Dados, Generation Brasil.
