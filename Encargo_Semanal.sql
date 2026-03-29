--CASO 1
SELECT 
nro_propiedad AS "PROPIEDAD",
direccion_propiedad AS "DIRECCION",
TO_CHAR(valor_arriendo, '$999G999G999') AS "ARRIENDO",
TO_CHAR(valor_gasto_comun, '$999G999G999') AS "GGCC_ACTUAL",
--Cálculo del 10% adicional redondeado a entero
TO_CHAR(ROUND(valor_gasto_comun * 1.1), '$999G999G999') AS "GGCC_AJUSTADO",
--Concatenación de texto con el código de la comuna
'Propiedad ubicada en comuna ' || id_comuna AS "UBICACION"
FROM PROPIEDAD
WHERE 
    --Filtro con variable de sustitución
    valor_arriendo < &VALOR_MAXIMO 
    --Filtro de exclusión de dormitorios no ingresados
    AND nro_dormitorios IS NOT NULL
    --Filtro con las comunas específicas
    AND id_comuna IN (82,84,87)
ORDER BY 
    valor_gasto_comun ASC NULLS LAST, 
    valor_arriendo DESC;
    
--CASO 2
SELECT 
    nro_propiedad AS "Propiedad",
    numrut_cli AS "Código Arrendatario",
    --Formateo de valores de fecha
    TO_CHAR(fecini_arriendo, 'DD"."mon"."YYYY') AS "Fecha Inicio Arriendo",
    --Condición para mostrar texto si no hay fecha de término
    NVL(TO_CHAR(fecter_arriendo, 'DD"."mon"."YYYY'), 'PROPIEDAD ACTUALMENTE ARRENDADA') AS "Fecha Término Arriendo",
    --Cálculo de días con condición de usar día actual si fecha término de arriendo es nulo
    ROUND(NVL(fecter_arriendo, SYSDATE) - fecini_arriendo) AS "Días Arriendo",
    --Cálculo de años con condición de año actual si fecha término es nulo
    TRUNC((NVL(fecter_arriendo, SYSDATE) - fecini_arriendo) / 365) AS "Años Arriendo",
    --Condicionales de clasificación según antigüedad
    CASE 
        WHEN (NVL(fecter_arriendo, SYSDATE) - fecini_arriendo) / 365 >= 10 THEN 'COMPROMISO DE VENTA'
        WHEN (NVL(fecter_arriendo, SYSDATE) - fecini_arriendo) / 365 BETWEEN 5 AND 9 THEN 'CLIENTE ANTIGUO'
        ELSE 'CLIENTE NUEVO'
    END AS "Clasificación Estado"
FROM 
ARRIENDO_PROPIEDAD
WHERE
    --Filtro con variable de sustitución
    (NVL(fecter_arriendo, SYSDATE) - fecini_arriendo) >= &MINIMO_DIAS_ARRIENDO
ORDER BY 
    --Orden descendente de columna
    "Días Arriendo" DESC;
    
    
--CASO 3
SELECT
    p.id_tipo_propiedad AS "TIPO PROPIEDAD",
    t.desc_tipo_propiedad AS "DESCRIPCION",
    --Formateo de moneda y redondeo para el promedio de gastos comunes
    TO_CHAR(ROUND(AVG(p.valor_gasto_comun)), '$999G999G999') AS "PROMEDIO GASTO COMUN",
    --Recuento de números de propiedad por grupo
    COUNT (p.nro_propiedad) AS "CANTIDAD PROPIEDADES",
    --Formateo de moneda y redondeo para el promedio de arriendo
    TO_CHAR(ROUND(AVG(p.valor_arriendo)), '$999G999G999') AS "PROMEDIO VALOR ARRIENDO"
FROM 
    PROPIEDAD p 
JOIN TIPO_PROPIEDAD t ON p.id_tipo_propiedad = t.id_tipo_propiedad
GROUP BY
    p.id_tipo_propiedad,
    t.desc_tipo_propiedad
HAVING
    --Filtro con variable de sustitución para el promedio de arriendo mínimo
    AVG(p.valor_arriendo) >= &VALOR_ARRIENDO_PROMEEDIO_MINIMO
ORDER BY
    p.id_tipo_propiedad ASC,
    AVG(p.valor_arriendo) DESC;