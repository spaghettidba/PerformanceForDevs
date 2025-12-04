

-- distinct values
SELECT UnitMeasureCode FROM Production.UnitMeasure -- 38 codes
EXCEPT
SELECT WeightUnitMeasureCode FROM Production.Product -- 2 codes


