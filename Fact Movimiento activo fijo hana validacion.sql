WITH Capitalizacion AS (
    SELECT 
        'Capitalizacion' AS Nombre_TipoMovimientoActivoFijo,
        ACQ1."ItemCode" AS Cod_ActivoFijo,
        COALESCE(OSRN."DistNumber", OITM."U_itemcode") AS Cod_SerieProducto,
        ACQ1."Quantity" AS Cant_MovActivoFijo,
        ACQ1."LineTotal" AS Monto_MovActivoFijo,
        ACQ1."TransType" AS Cod_TipoTransaccion,
        ACQ1."DocEntry" AS DocID,
        OACQ."PostDate" AS Id_fechaMovActivoFijo
    FROM "TECNOFAST"."ACQ1"
    INNER JOIN "TECNOFAST"."OACQ" ON ACQ1."DocEntry" = OACQ."DocEntry"
    INNER JOIN "TECNOFAST"."OITM" ON ACQ1."ItemCode" = OITM."ItemCode" AND OITM."ItemType" = 'F'
    LEFT JOIN "TECNOFAST"."OSRN" ON OITM."ItemCode" = OSRN."DistNumber"
    WHERE OACQ."CancelOpt" = 1
),

DepreciacionManual AS (
    SELECT 
        'Depreciacion Manual',
        MDP1."ItemCode",
        COALESCE(OSRN."DistNumber", OITM."U_itemcode"),
        MDP1."Quantity",
        MDP1."LineTotal",
        MDP1."TransType",
        MDP1."DocEntry",
        OMDP."PostDate"
    FROM "TECNOFAST"."MDP1"
    INNER JOIN "TECNOFAST"."OMDP" ON MDP1."DocEntry" = OMDP."DocEntry"
    INNER JOIN "TECNOFAST"."OITM" ON MDP1."ItemCode" = OITM."ItemCode" AND OITM."ItemType" = 'F'
    LEFT JOIN "TECNOFAST"."OSRN" ON OITM."ItemCode" = OSRN."DistNumber"
    WHERE OMDP."CancelOpt" = 1 AND OMDP."DprArea" = 'FINANCIERA'
),

Baja AS (
    SELECT 
        'Baja',
        RTI1."ItemCode",
        COALESCE(OSRN."DistNumber", OITM."U_itemcode"),
        RTI1."Quantity",
        RTI1."LineTotal",
        RTI1."TransType",
        RTI1."DocEntry",
        ORTI."PostDate"
    FROM "TECNOFAST"."RTI1"
    INNER JOIN "TECNOFAST"."ORTI" ON RTI1."DocEntry" = ORTI."DocEntry"
    INNER JOIN "TECNOFAST"."OITM" ON RTI1."ItemCode" = OITM."ItemCode" AND OITM."ItemType" = 'F'
    LEFT JOIN "TECNOFAST"."OSRN" ON OITM."ItemCode" = OSRN."DistNumber"
    WHERE ORTI."CancelOpt" = 1
),

DepreciacionAutomatica AS (
    SELECT 
        'Depreciacion Automatica',
        DRN2."ItemCode",
        COALESCE(OSRN."DistNumber", OITM."U_itemcode"),
        0 AS Cant_MovActivoFijo,
        DRN2."OrdDprAmt" + DRN2."SpDprAmt" AS Monto_MovActivoFijo,
        ODRN."TransType",
        DRN1."DocEntry",
        ODRN."KeyDate"
    FROM "TECNOFAST"."DRN2"
    INNER JOIN "TECNOFAST"."DRN1" ON DRN2."DocEntry" = DRN1."DocEntry" AND DRN2."AcctDtn" = DRN1."AcctDtn"
    INNER JOIN "TECNOFAST"."ODRN" ON DRN1."DocEntry" = ODRN."DocEntry"
    INNER JOIN "TECNOFAST"."OITM" ON DRN2."ItemCode" = OITM."ItemCode" AND OITM."ItemType" = 'F'
    LEFT JOIN "TECNOFAST"."OSRN" ON OITM."ItemCode" = OSRN."DistNumber"
    WHERE ODRN."Canceled" = 'N' AND ODRN."DprArea" = 'FINANCIERA'
)

-- SELECT FINAL PARA VALIDACIÓN
SELECT * FROM Capitalizacion
UNION ALL
SELECT * FROM DepreciacionManual
UNION ALL
SELECT * FROM Baja
UNION ALL
SELECT * FROM DepreciacionAutomatica
ORDER BY Id_fechaMovActivoFijo, Cod_ActivoFijo;