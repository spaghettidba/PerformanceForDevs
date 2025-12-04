
WITH BOM AS (

    SELECT 
        BillOfMaterialsID, 
        ProductAssemblyID, 
        ComponentID, 
        BOMLevel, 
        PerAssemblyQty
    FROM [Production].[BillOfMaterials]
    WHERE BOMLevel = 0
        --AND ComponentID = 749

    UNION ALL

    SELECT
        PBOM.BillOfMaterialsID, 
        PBOM.ProductAssemblyID, 
        PBOM.ComponentID, 
        PBOM.BOMLevel, 
        PBOM.PerAssemblyQty
    FROM [Production].[BillOfMaterials] AS PBOM
    INNER JOIN BOM 
        ON BOM.ComponentID = PBOM.ProductAssemblyID
    WHERE PBOM.BOMLevel = BOM.BOMLevel + 1
)
SELECT *
FROM BOM
