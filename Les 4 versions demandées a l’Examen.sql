/* =========================================================
   1. VERSION SIMPLE (STATIQUE)
   ========================================================= */
SELECT 
    corr(age, salaire) AS corr_age_salaire,
    corr(age, experience) AS corr_age_experience,
    corr(salaire, experience) AS corr_salaire_experience
FROM employes;


/* =========================================================
   2. VERSION FORMAT MATRICE (STYLE POWER BI)
   ========================================================= */
WITH correlations AS (
    SELECT 'age' AS col1, 'salaire' AS col2, corr(age, salaire) AS val FROM employes
    UNION ALL
    SELECT 'age', 'experience', corr(age, experience) FROM employes
    UNION ALL
    SELECT 'salaire', 'experience', corr(salaire, experience) FROM employes
)
SELECT *
FROM correlations
ORDER BY col1, col2;


/* =========================================================
   3. VERSION AVANCÉE (MATRICE SYMÉTRIQUE AUTOMATIQUE)
   ========================================================= */
WITH cols AS (
    SELECT column_name
    FROM information_schema.columns
    WHERE table_name = 'ma_table'
    AND data_type IN ('integer','numeric','double precision','real')
),
pairs AS (
    SELECT c1.column_name AS col1, c2.column_name AS col2
    FROM cols c1
    CROSS JOIN cols c2
)
SELECT 
    col1,
    col2,
    (
        SELECT corr(
            ((t.*)::json->>col1)::numeric,
            ((t.*)::json->>col2)::numeric
        )
        FROM ma_table t
    ) AS correlation
FROM pairs
ORDER BY col1, col2;


/* =========================================================
   4. OPTIMISATION (INDEX POUR GROS VOLUMES)
   ========================================================= */
-- Index individuels recommandés
CREATE INDEX IF NOT EXISTS idx_age ON ma_table(age);
CREATE INDEX IF NOT EXISTS idx_salaire ON ma_table(salaire);
CREATE INDEX IF NOT EXISTS idx_experience ON ma_table(experience);

-- Statistiques pour optimiser le planner
ANALYZE ma_table;
