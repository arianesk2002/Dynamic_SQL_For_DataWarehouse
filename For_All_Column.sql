CREATE PROCEDURE Name_Of_Procedure
AS
BEGIN
SET NOCOUNT ON;

DECLARE @SourceDB NVARCHAR(100) = 'SourceA'
DECLARE @TargetDB NVARCHAR(100) = 'SourceB'
DECLARE @Schema NVARCHAR(100) = 'NameOfSchema'
DECLARE @TableName NVARCHAR(100) = 'NameOfTable'
DECLARE @PKColumn NVARCHAR(100) = 'Id'

DECLARE @Columns NVARCHAR(MAX) = ''
DECLARE @UpdateSet NVARCHAR(MAX) = ''
DECLARE @InsertValues NVARCHAR(MAX) = ''
DECLARE @SQL NVARCHAR(MAX) = ''

SELECT
@Columns += QUOTENAME(c.name) + ', ',
@UpdateSet += CASE WHEN c.name = @PKColumn THEN '' ELSE 'Target.' + QUOTENAME(c.name) + ' = Source.' + QUOTENAME(c.name) + ', ' END,
@InsertValues += 'Source.' + QUOTENAME(c.name) + ', '
FROM SourceB.sys.columns c
JOIN SourceB.sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID(@TargetDB + '.' + @Schema + '.' + @TableName)
AND c.is_computed = 0
AND c.is_identity = 0
AND t.name NOT IN ('timestamp', 'rowversion')

IF LEN(@Columns) > 0
BEGIN
SET @Columns = LEFT(@Columns, LEN(@Columns) - 1)
SET @UpdateSet = LEFT(@UpdateSet, LEN(@UpdateSet) - 1)
SET @InsertValues = LEFT(@InsertValues, LEN(@InsertValues) - 1)

SET @SQL = '
MERGE ' + @TargetDB + '.' + @Schema + '.' + @TableName + ' AS Target
USING ' + @SourceDB + '.' + @Schema + '.' + @TableName + ' AS Source
ON (Target.' + QUOTENAME(@PKColumn) + ' = Source.' + QUOTENAME(@PKColumn) + ')

WHEN MATCHED THEN
UPDATE SET ' + @UpdateSet + '

WHEN NOT MATCHED BY TARGET THEN
INSERT (' + @Columns + ')
VALUES (' + @InsertValues + ');'

EXEC sp_executesql @SQL
END
END