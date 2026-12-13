
-- DESAFIO 04 — SQL
-- Tema: Posto de Saúde (db_posto_saude)
-- Tabela Fato: fato_atendimento
-- Tabela Dimensão Original: dim_paciente
-- Tabela Nova (Dimensão): dim_profissional
   
-- Generated-by: AI (Muse)
-- AI-Generated-Date: 2026-12-10
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT

-- Pergunta de negócio: O tempo de espera no atendimento muda de acordo com o profissional (cargo)?
-- Métrica: fato_atendimento.tempo_espera_min
-- Categoria da tabela nova: dim_profissional.cargo e dim_profissional.especialidade
-- Decisão que o resultado apoiaria: Decidir se vale mexer na escala por cargo ou olhar primeiro a fila da triagem

-- PASSO 2 — Obter o banco e conferir estrutura

-- Consulta 01 · Banco e tabelas
USE db_posto_saude;
SHOW TABLES;

-- Consulta 02 · Colunas e tipos das tabelas
DESCRIBE fato_atendimento;
DESCRIBE dim_paciente;
DESCRIBE dim_profissional;

-- PASSO 4 — Checar o banco antes de consulta - Consulta 03 · Linhas por tabela

SELECT 'dim_paciente' AS tabela, COUNT(*) AS linhas FROM dim_paciente
UNION ALL
SELECT 'dim_profissional', COUNT(*) FROM dim_profissional
UNION ALL
SELECT 'fato_atendimento', COUNT(*) FROM fato_atendimento;

-- Consulta 04 · Chave primária única (rodar uma vez para cada tabela)

SELECT COUNT(*) AS linhas, COUNT(DISTINCT atendimento_id) AS ids_distintos
FROM fato_atendimento;

SELECT COUNT(*) AS linhas, COUNT(DISTINCT paciente_id) AS ids_distintos
FROM dim_paciente;

SELECT COUNT(*) AS linhas, COUNT(DISTINCT profissional_id) AS ids_distintos
FROM dim_profissional;

-- Consulta 05 · Chave estrangeira (rodar uma vez para cada FK da fato)

SELECT
    SUM(CASE WHEN f.paciente_id IS NULL THEN 1 ELSE 0 END) AS fk_vazia,
    SUM(CASE WHEN f.paciente_id IS NOT NULL AND d.paciente_id IS NULL THEN 1 ELSE 0 END) AS fk_sem_cadastro
FROM fato_atendimento f
LEFT JOIN dim_paciente d ON f.paciente_id = d.paciente_id;

SELECT
    SUM(CASE WHEN f.profissional_id IS NULL THEN 1 ELSE 0 END) AS fk_vazia,
    SUM(CASE WHEN f.profissional_id IS NOT NULL AND d.profissional_id IS NULL THEN 1 ELSE 0 END) AS fk_sem_cadastro
FROM fato_atendimento f
LEFT JOIN dim_profissional d ON f.profissional_id = d.profissional_id;

-- Consulta 06 · Valores ausentes (métrica e demais colunas da fato)

SELECT COUNT(*) AS total,
       COUNT(tempo_espera_min) AS preenchidos,
       COUNT(*) - COUNT(tempo_espera_min) AS ausentes
FROM fato_atendimento;

SELECT COUNT(*) AS total,
       COUNT(sintoma_principal) AS preenchidos_sintoma,
       COUNT(*) - COUNT(sintoma_principal) AS ausentes_sintoma,
       COUNT(desfecho) AS preenchidos_desfecho,
       COUNT(*) - COUNT(desfecho) AS ausentes_desfecho
FROM fato_atendimento;

-- Generated-by: AI (Muse)
-- AI-Generated-Date: 2026-12-13
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT
-- Leitura da conferência
-- A fato_atendimento tem 42000 linhas, a dim_paciente tem 10500 e a dim_profissional tem 72.
-- A chave primária não se repete em nenhuma tabela, porque as linhas são iguais aos ids distintos nas três.
-- Na chave estrangeira deu 0 vazia e 0 sem cadastro nas duas ligações, então todo atendimento tem paciente e profissional cadastrados.
-- O tempo_espera_min não tem nenhum valor ausente, são 42000 preenchidos e 0 ausentes, então a média vai usar todos os atendimentos.

-- PASSO 5 — Confirmar a cardinalidade com SQL - Consulta 07 · Quantos registros da fato por item da dimensão

SELECT paciente_id, COUNT(*) AS registros
FROM fato_atendimento
GROUP BY paciente_id
ORDER BY registros DESC
LIMIT 5;

SELECT profissional_id, COUNT(*) AS registros
FROM fato_atendimento
GROUP BY profissional_id
ORDER BY registros DESC
LIMIT 5;

-- Consulta 08 · Linhas antes e depois do INNER JOIN
SELECT
    (SELECT COUNT(*) FROM fato_atendimento) AS linhas_fato,
    (SELECT COUNT(*)
     FROM fato_atendimento f
     INNER JOIN dim_paciente d ON f.paciente_id = d.paciente_id) AS linhas_depois_do_join;

SELECT
    (SELECT COUNT(*) FROM fato_atendimento) AS linhas_fato,
    (SELECT COUNT(*)
     FROM fato_atendimento f
     INNER JOIN dim_profissional n ON f.profissional_id = n.profissional_id) AS linhas_depois_do_join;

-- Generated-by: AI (Muse)
-- AI-Generated-Date: 2026-12-13
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT
-- Leitura da cardinalidade
-- Na ligação com dim_paciente deu 42000 linhas na fato e 42000 depois do INNER JOIN, então é 1:N, um paciente tem vários atendimentos.
-- Na ligação com dim_profissional também deu 42000 e 42000, então também é 1:N, um profissional atende vários pacientes.
-- O JOIN não multiplicou nem perdeu nenhuma linha, bateu com o DER que eu desenhei.

-- PASSO 6 e PASSO 7 — Primeira consulta com INNER JOIN e agregação + Insight

-- Consulta 09 · Métrica por categoria da tabela nova (cargo padronizado e especialidade)
SELECT CASE 
           WHEN n.cargo IN ('enfermeiro', 'enfermeira') THEN 'enfermeiro(a)'
           ELSE n.cargo 
       END AS cargo,
       n.especialidade,
       COUNT(*) AS registros,
       ROUND(AVG(f.tempo_espera_min), 2) AS media,
       ROUND(STDDEV_SAMP(f.tempo_espera_min), 2) AS desvio_padrao
FROM fato_atendimento f
INNER JOIN dim_profissional n ON f.profissional_id = n.profissional_id
GROUP BY CASE 
             WHEN n.cargo IN ('enfermeiro', 'enfermeira') THEN 'enfermeiro(a)'
             ELSE n.cargo 
         END, 
         n.especialidade
ORDER BY media DESC;

-- Generated-by: AI (Muse)
-- AI-Generated-Date: 2026-12-13
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT
-- Insight da primeira consulta
-- O tecnico_enfermagem na atencao_basica teve a maior média, 64.20 minutos, e o enfermeiro(a) na urgencia_emergencia teve a menor, 61.88 minutos.
-- A diferença é só de 2.32 minutos, então pra mim o cargo e a especialidade não mudam quase nada no tempo de espera.
-- O desvio padrão do tecnico_enfermagem na atencao_basica é 52.43 minutos, com 4077 registros, então dentro do mesmo grupo tem atendimento bem rápido e bem demorado.
-- Decisão: eu não mexeria na escala só pelo cargo, eu olharia primeiro o nível de triagem e o horário de pico pra entender onde a fila demora mais.




-- PASSO 8 — Ampliar as consultas: LEFT JOIN, RIGHT JOIN, múltiplos JOINs e subqueries


-- Consulta 10 · Itens da dimensão sem nenhum registro (LEFT JOIN)
SELECT d.paciente_id, COUNT(f.atendimento_id) AS registros
FROM dim_paciente d
LEFT JOIN fato_atendimento f ON f.paciente_id = d.paciente_id
GROUP BY d.paciente_id
HAVING COUNT(f.atendimento_id) = 0;

SELECT n.profissional_id, COUNT(f.atendimento_id) AS registros
FROM dim_profissional n
LEFT JOIN fato_atendimento f ON f.profissional_id = n.profissional_id
GROUP BY n.profissional_id
HAVING COUNT(f.atendimento_id) = 0;

-- Consulta 11 · A mesma pergunta com RIGHT JOIN
SELECT d.paciente_id, COUNT(f.atendimento_id) AS registros
FROM fato_atendimento f
RIGHT JOIN dim_paciente d ON f.paciente_id = d.paciente_id
GROUP BY d.paciente_id
HAVING COUNT(f.atendimento_id) = 0;

SELECT n.profissional_id, COUNT(f.atendimento_id) AS registros
FROM fato_atendimento f
RIGHT JOIN dim_profissional n ON f.profissional_id = n.profissional_id
GROUP BY n.profissional_id
HAVING COUNT(f.atendimento_id) = 0;

-- rodei para conferir pacientes com 0 registro de atendimento
SELECT COUNT(*) AS pacientes_sem_atendimento
FROM dim_paciente d
LEFT JOIN fato_atendimento f ON f.paciente_id = d.paciente_id
WHERE f.atendimento_id IS NULL;

-- Consulta 12 · Múltiplos JOINs e HAVING
SELECT 
	   n.cargo, 
       n.especialidade,
       d.tipo_convenio,
       COUNT(*) AS registros,
       ROUND(AVG(f.tempo_espera_min), 2) AS media,
       ROUND(STDDEV_SAMP(f.tempo_espera_min), 2) AS desvio_padrao
FROM fato_atendimento f
INNER JOIN dim_profissional n ON f.profissional_id = n.profissional_id
INNER JOIN dim_paciente d ON f.paciente_id = d.paciente_id
GROUP BY 
		 n.cargo,
         n.especialidade,
         d.tipo_convenio
HAVING COUNT(*) >= 10
ORDER BY media DESC;

-- Generated-by: AI (Muse)
-- AI-Generated-Date: 2026-12-13
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT
-- correção da mediana que dava NULL pra enfermeira, juntando enfermeiro e enfermeira em enfermeiro(a)

-- Consulta 13 · Média e mediana por grupo (editado pela IA Muse) padronizando os cargos
SELECT cargo,
       especialidade,
       COUNT(*) AS registros,
       ROUND(AVG(x), 2) AS media,
       ROUND(AVG(CASE WHEN rn IN (FLOOR((qtd + 1) / 2), CEIL((qtd + 1) / 2)) THEN x END), 2) AS mediana
FROM (
    SELECT CASE WHEN n.cargo IN ('enfermeiro', 'enfermeira') THEN 'enfermeiro(a)' ELSE n.cargo END AS cargo,
           n.especialidade,
           f.tempo_espera_min AS x,
           ROW_NUMBER() OVER (
               PARTITION BY CASE WHEN n.cargo IN ('enfermeiro', 'enfermeira') THEN 'enfermeiro(a)' ELSE n.cargo END, n.especialidade
               ORDER BY f.tempo_espera_min
           ) AS rn,
           COUNT(*) OVER (
               PARTITION BY CASE WHEN n.cargo IN ('enfermeiro', 'enfermeira') THEN 'enfermeiro(a)' ELSE n.cargo END, n.especialidade
           ) AS qtd
    FROM fato_atendimento f
    INNER JOIN dim_profissional n ON f.profissional_id = n.profissional_id
    WHERE f.tempo_espera_min IS NOT NULL
    
) AS t
GROUP BY cargo, especialidade
ORDER BY media DESC;

-- Consulta 14 · Subquery no WHERE
SELECT f.atendimento_id, f.tempo_espera_min
FROM fato_atendimento f
WHERE f.tempo_espera_min > (SELECT AVG(tempo_espera_min) FROM fato_atendimento)
ORDER BY f.tempo_espera_min DESC
LIMIT 10;

-- Generated-by: AI (Muse)
-- AI-Generated-Date: 2026-12-13
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT
-- mesma padronização do cargo, pra bater com a Consulta 09

-- Consulta 15 · Subquery no FROM
SELECT g.cargo, g.especialidade, g.registros, g.media
FROM (
    SELECT CASE WHEN n.cargo IN ('enfermeiro', 'enfermeira') THEN 'enfermeiro(a)' ELSE n.cargo END AS cargo,
           n.especialidade,
           COUNT(*) AS registros,
           ROUND(AVG(f.tempo_espera_min), 2) AS media
    FROM fato_atendimento f
    INNER JOIN dim_profissional n ON f.profissional_id = n.profissional_id
    GROUP BY CASE WHEN n.cargo IN ('enfermeiro', 'enfermeira') THEN 'enfermeiro(a)' ELSE n.cargo END, n.especialidade
) AS g
WHERE g.media > (SELECT AVG(tempo_espera_min) FROM fato_atendimento)
ORDER BY g.media DESC;

-- Generated-by: AI (Muse)
-- AI-Generated-Date: 2026-12-13
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT
-- Leitura das consultas ampliadas
-- Nas Consultas 10 e 11 deu o mesmo resultado: 156 pacientes estão cadastrados mas nunca tiveram atendimento, e nenhum profissional ficou sem atendimento.
-- Na Consulta 12, a maior média foi tecnico_enfermagem + atencao_basica + convenio, com 67.13 minutos e 790 registros.
-- A mediana da Consulta 13 ficou entre 50.00 e 52.00 minutos em todos os grupos, bem abaixo das médias de 61.88 a 64.20, então uns atendimentos bem demorados puxam a média pra cima.
-- O maior desvio padrão da Consulta 12 foi tecnico_enfermagem + saude_da_familia + particular, com 55.72 minutos e 268 registros.
-- Na Consulta 14, os atendimentos mais demorados chegam a 358 minutos, e na Consulta 15, 5 dos 6 grupos ficaram acima da média geral de 63.40 minutos.


-- PASSO 9 — Criar as consultas de análise


-- Consulta 16 · Consulta de análise (fato + dimensão original + tabela nova)
SELECT f.atendimento_id,
       f.data_hora_chegada,
       f.tempo_espera_min,
       f.nivel_triagem,
       f.sintoma_principal,
       f.desfecho,
       d.sexo,
       d.bairro,
       d.tipo_convenio,
       n.cargo,
       n.especialidade
FROM fato_atendimento f
LEFT JOIN dim_paciente d ON f.paciente_id = d.paciente_id
LEFT JOIN dim_profissional n ON f.profissional_id = n.profissional_id;

-- Consulta 17 · Conferir a Consulta 16
-- 17a) A consulta de análise tem as mesmas linhas da fato?
SELECT (SELECT COUNT(*) FROM fato_atendimento) AS linhas_fato,
       (SELECT COUNT(*)
        FROM fato_atendimento f
        LEFT JOIN dim_paciente d ON f.paciente_id = d.paciente_id
        LEFT JOIN dim_profissional n ON f.profissional_id = n.profissional_id) AS linhas_analise;

-- Generated-by: AI (Muse)
-- AI-Generated-Date: 2026-12-13
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT
-- mesma padronização, pra conferir igual à Consulta 09

-- 17b) A consulta de análise, agregada, devolve o mesmo que a Consulta 09?

SELECT CASE WHEN a.cargo IN ('enfermeiro', 'enfermeira') THEN 'enfermeiro(a)' ELSE a.cargo END AS cargo,
       a.especialidade,
       COUNT(*) AS registros,
       ROUND(AVG(a.tempo_espera_min), 2) AS media
FROM (
    SELECT f.atendimento_id,
           f.data_hora_chegada,
           f.tempo_espera_min,
           f.nivel_triagem,
           f.sintoma_principal,
           f.desfecho,
           d.sexo,
           d.bairro,
           d.tipo_convenio,
           n.cargo,
           n.especialidade
    FROM fato_atendimento f
    LEFT JOIN dim_paciente d ON f.paciente_id = d.paciente_id
    LEFT JOIN dim_profissional n ON f.profissional_id = n.profissional_id
) AS a
GROUP BY CASE WHEN a.cargo IN ('enfermeiro', 'enfermeira') THEN 'enfermeiro(a)' ELSE a.cargo END, a.especialidade
ORDER BY media DESC;

-- Consulta 18 · Evolução por mês
SELECT DATE_FORMAT(data_hora_chegada, '%Y-%m') AS mes,
       COUNT(*) AS registros,
       ROUND(AVG(tempo_espera_min), 2) AS media
FROM fato_atendimento
GROUP BY DATE_FORMAT(data_hora_chegada, '%Y-%m')
ORDER BY mes;



-- PASSO 10 — Reconciliar um número com o Notebook do Desafio 02

-- Consulta 19 · Medidas gerais no SQL
-- 19a) Contagem, média e desvio padrão amostral
SELECT COUNT(tempo_espera_min) AS preenchidos,
       ROUND(AVG(tempo_espera_min), 2) AS media,
       ROUND(STDDEV_SAMP(tempo_espera_min), 2) AS desvio_padrao
FROM fato_atendimento;

-- 19b) Mediana
SELECT ROUND(AVG(x), 2) AS mediana
FROM (
    SELECT tempo_espera_min AS x,
           ROW_NUMBER() OVER (ORDER BY tempo_espera_min) AS rn,
           COUNT(*) OVER () AS qtd
    FROM fato_atendimento
    WHERE tempo_espera_min IS NOT NULL
) AS t
WHERE rn IN (FLOOR((qtd + 1) / 2), CEIL((qtd + 1) / 2));

-- Generated-by: AI (Muse)
-- AI-Generated-Date: 2026-12-13
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT
-- Reconciliação com o Notebook do Desafio 02
-- Comparei a média, a mediana e o desvio padrão do tempo_espera_min, com 42000 registros.
-- No Notebook deu média 63.40, mediana 51.00 e desvio padrão 51.79.
-- No SQL, na Consulta 19, deu média 63.40, mediana 51.00 e desvio padrão 51.79.
-- Bateu tudo igual, então posso confiar nos números do dashboard.