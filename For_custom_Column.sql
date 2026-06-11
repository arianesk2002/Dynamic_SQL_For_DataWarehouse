CREATE PROCEDURE Name_Of_Procedure
AS
BEGIN
SET NOCOUNT ON;

DECLARE @SourceDB NVARCHAR(100) = 'SourceA'
DECLARE @TargetDB NVARCHAR(100) = 'SourceB'
DECLARE @Schema NVARCHAR(100) = 'NameOfSchema'
DECLARE @TableName NVARCHAR(100) = 'NameOfTable'
DECLARE @PKColumn NVARCHAR(100) = 'Id'

DECLARE @Columns NVARCHAR(MAX) = N''
DECLARE @UpdateSet NVARCHAR(MAX) = N''
DECLARE @InsertValues NVARCHAR(MAX) = N''
DECLARE @SQL NVARCHAR(MAX) = N''

IF OBJECT_ID('tempdb..#CommonColumns') IS NOT NULL DROP TABLE #CommonColumns
CREATE TABLE #CommonColumns (ColName NVARCHAR(200));

INSERT INTO #CommonColumns (ColName)
SELECT c.name
FROM SourceB.sys.columns c
JOIN SourceB.sys.objects o ON c.object_id = o.object_id
JOIN SourceB.sys.schemas s ON o.schema_id = s.schema_id
JOIN SourceB.sys.types t ON c.user_type_id = t.user_type_id
WHERE s.name = @Schema
AND o.name = @TableName
AND c.is_computed = 0
AND c.is_identity = 0
AND t.name NOT IN ('timestamp', 'rowversion')
AND EXISTS (
SELECT 1
FROM SourceA.INFORMATION_SCHEMA.COLUMNS SC
WHERE SC.TABLE_SCHEMA = @Schema
AND SC.TABLE_NAME = @TableName
AND SC.COLUMN_NAME = c.name
);

SELECT
@Columns += QUOTENAME(ColName) + N', ',
@UpdateSet += CASE WHEN ColName = @PKColumn THEN N''
ELSE N'Target.' + QUOTENAME(ColName) + N' = Source.' + QUOTENAME(ColName) + N', ' END,
@InsertValues += N'Source.' + QUOTENAME(ColName) + N', '
FROM #CommonColumns;

IF LEN(@Columns) > 0
BEGIN
SET @Columns = LEFT(@Columns, LEN(@Columns) - 1)
SET @UpdateSet = LEFT(@UpdateSet, LEN(@UpdateSet) - 1)
SET @InsertValues = LEFT(@InsertValues, LEN(@InsertValues) - 1)

SET @SQL = N'
MERGE ' + QUOTENAME(@TargetDB) + N'.' + QUOTENAME(@Schema) + N'.' + QUOTENAME(@TableName) + N' AS Target
USING ' + @SourceDB + N'.' + QUOTENAME(@Schema) + N'.' + QUOTENAME(@TableName) + N' AS Source
ON (Target.' + QUOTENAME(@PKColumn) + N' = Source.' + QUOTENAME(@PKColumn) + N')

WHEN MATCHED THEN
UPDATE SET ' + @UpdateSet + N'

WHEN NOT MATCHED BY TARGET THEN
INSERT (' + @Columns + N')
VALUES (' + @InsertValues + N');'

EXEC sp_executesql @SQL
END

IF OBJECT_ID('tempdb..#CommonColumns') IS NOT NULL DROP TABLE #CommonColumns
END