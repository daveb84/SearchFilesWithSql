
CREATE   FUNCTION GetRootName(
	@Root VARCHAR(2000),
	@RelativePath VARCHAR(2000)
) 
RETURNS VARCHAR(200)
BEGIN

	DECLARE @Result VARCHAR(200);

	WITH MatchingRule AS
	(
		SELECT TOP 1 r.*
		FROM 
			RootNameRule r
		WHERE
			dbo.RegexIsMatch(@RelativePath, r.PathRegex, NULL) = 1
		ORDER BY r.[Order]
	),
	RootName AS
	(
		SELECT m.Name
		FROM
			MatchingRule m
		WHERE 
			m.Name IS NOT NULL

		UNION

		SELECT g.GroupValue COLLATE DATABASE_DEFAULT
		FROM
			MatchingRule m
			CROSS APPLY 
			(
				SELECT * 
				FROM
					dbo.RegexGetGroups(@RelativePath, m.PathRegex, NULL) g
				WHERE
					g.GroupName COLLATE DATABASE_DEFAULT = m.NameRegexGroup
			) g
		WHERE 
			m.Name IS NULL
	)
	SELECT TOP 1 @Result = Name
	FROM 
		RootName

	RETURN @Result

END

