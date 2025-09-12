

CREATE   FUNCTION GetWords(
	@Contents NVARCHAR(MAX),
	@WordPattern VARCHAR(500)
) 
RETURNS TABLE
RETURN (
	SELECT DISTINCT
		w.Value COLLATE sql_latin1_general_cp1_cs_as AS Word
	FROM 
		dbo.RegexGetMatches(@Contents, COALESCE(@WordPattern, '[a-zA-Z_$][a-zA-Z_$0-9]*'), NULL) w
	WHERE
		LEN(w.Value) <= 200
)

