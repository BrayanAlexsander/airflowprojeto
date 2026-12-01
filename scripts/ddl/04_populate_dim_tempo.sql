CREATE OR REPLACE FUNCTION populate_dim_tempo(start_date DATE, end_date DATE)
RETURNS VOID AS $$
DECLARE
    dia_corrente DATE;
    data_key INTEGER;
BEGIN
    dia_corrente := start_date;
    
    WHILE dia_corrente <= end_date LOOP
        data_key := TO_CHAR(dia_corrente, 'YYYYMMDD')::INTEGER;
        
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
            dia_corrente,
            EXTRACT(DAY FROM dia_corrente),
            EXTRACT(MONTH FROM dia_corrente),
            EXTRACT(YEAR FROM dia_corrente),
            EXTRACT(QUARTER FROM dia_corrente),
            CASE WHEN EXTRACT(QUARTER FROM dia_corrente) <= 2 THEN 1 ELSE 2 END,
            TO_CHAR(dia_corrente, 'Month'),
            TO_CHAR(dia_corrente, 'Day'),
            EXTRACT(DOW FROM dia_corrente),
            TO_CHAR(dia_corrente, 'YYYY-MM'),
            TO_CHAR(dia_corrente, 'YYYY') || '-Q' || EXTRACT(QUARTER FROM dia_corrente),
            CASE WHEN EXTRACT(DOW FROM dia_corrente) IN (0, 6) THEN TRUE ELSE FALSE END
        )
        ON CONFLICT (DataKey) DO NOTHING;
        
        dia_corrente := dia_corrente + INTERVAL '1 day';
    END LOOP;
END;
$$ LANGUAGE plpgsql;

SELECT populate_dim_tempo('2010-01-01'::DATE, '2024-12-31'::DATE);

DROP FUNCTION IF EXISTS populate_dim_tempo(DATE, DATE);

