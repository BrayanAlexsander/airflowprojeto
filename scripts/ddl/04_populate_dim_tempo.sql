CREATE OR REPLACE FUNCTION populate_dim_tempo(start_date DATE, end_date DATE)
RETURNS VOID AS $$
DECLARE
    current_date DATE;
    data_key INTEGER;
BEGIN
    current_date := start_date;
    
    WHILE current_date <= end_date LOOP
        data_key := TO_CHAR(current_date, 'YYYYMMDD')::INTEGER;
        
        INSERT INTO DimTempo (
            DataKey,
            Data,
            Dia,
            Mes,
            Ano,
            Trimestre,
            Semestre,
            NomeMes,
            NomeDiaSemana,
            DiaSemana,
            MesAno,
            TrimestreAno,
            IsFimDeSemana
        ) VALUES (
            data_key,
            current_date,
            EXTRACT(DAY FROM current_date),
            EXTRACT(MONTH FROM current_date),
            EXTRACT(YEAR FROM current_date),
            EXTRACT(QUARTER FROM current_date),
            CASE WHEN EXTRACT(QUARTER FROM current_date) <= 2 THEN 1 ELSE 2 END,
            TO_CHAR(current_date, 'Month'),
            TO_CHAR(current_date, 'Day'),
            EXTRACT(DOW FROM current_date),
            TO_CHAR(current_date, 'YYYY-MM'),
            TO_CHAR(current_date, 'YYYY') || '-Q' || EXTRACT(QUARTER FROM current_date),
            CASE WHEN EXTRACT(DOW FROM current_date) IN (0, 6) THEN TRUE ELSE FALSE END
        )
        ON CONFLICT (DataKey) DO NOTHING;
        
        current_date := current_date + INTERVAL '1 day';
    END LOOP;
END;
$$ LANGUAGE plpgsql;

SELECT populate_dim_tempo('2010-01-01'::DATE, '2024-12-31'::DATE);

DROP FUNCTION IF EXISTS populate_dim_tempo(DATE, DATE);

