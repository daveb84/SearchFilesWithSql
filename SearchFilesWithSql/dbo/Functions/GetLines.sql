
CREATE   FUNCTION GetLines(
	@Contents NVARCHAR(MAX)
) 
RETURNS TABLE
RETURN (
	
	WITH RawLines AS
	(
		SELECT
			COALESCE(w.GroupValue, '') COLLATE DATABASE_DEFAULT AS Line,
			LTRIM(RTRIM(COALESCE(w.GroupValue, ''))) COLLATE DATABASE_DEFAULT AS LineCleaned,
			ROW_NUMBER() OVER(ORDER BY w.MatchPosition) AS LineNumber
		FROM 
			dbo.RegexGetGroups(@Contents, '^(?<Line>[^\r\n]*)', 2) w
		WHERE
			w.GroupName = 'Line'
	)
	SELECT *,
		CAST((CASE WHEN(LEN(l.LineCleaned) > 0) THEN 1 ELSE 0 END) AS BIT) AS HasContent
	FROM
		RawLines l

)

