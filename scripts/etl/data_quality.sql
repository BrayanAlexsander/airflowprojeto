DO $$
DECLARE
    qtd_fatos INTEGER;
    qtd_invalidos INTEGER;
    qtd_meses INTEGER;
    qtd_produtos INTEGER;
    qtd_clientes INTEGER;
BEGIN
    SELECT COUNT(*) INTO qtd_fatos FROM FactVendas;
    SELECT COUNT(*) INTO qtd_invalidos
    FROM FactVendas
    WHERE OrderQty <= 0 OR LineTotal < 0 OR Freight < 0 OR DataKey IS NULL;
    SELECT COUNT(DISTINCT dt.MesAno) INTO qtd_meses
    FROM FactVendas fv
    INNER JOIN DimTempo dt ON fv.DataKey = dt.DataKey;
    SELECT COUNT(*) INTO qtd_produtos FROM DimProduto;
    SELECT COUNT(*) INTO qtd_clientes FROM DimCliente;

    IF qtd_fatos < 50 OR qtd_invalidos > 0 OR qtd_meses < 12 THEN
        RAISE EXCEPTION
            'Qualidade reprovada: fatos=%, invalidos=%, meses=%',
            qtd_fatos, qtd_invalidos, qtd_meses;
    END IF;

    INSERT INTO AuditCarga (
        NomeProcesso, QtdFatos, QtdProdutos, QtdClientes, Status, Mensagem
    ) VALUES (
        'etl_adventureworks_dw_v2',
        qtd_fatos,
        qtd_produtos,
        qtd_clientes,
        'SUCESSO',
        'Carga valida: sem valores negativos e com cobertura de pelo menos 12 meses'
    );
END $$;
