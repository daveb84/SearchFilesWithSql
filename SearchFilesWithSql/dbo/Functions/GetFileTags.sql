
CREATE   FUNCTION GetFileTags(
	@RelativePath VARCHAR(2000)
) 
RETURNS TABLE
AS 
RETURN
	SELECT r.Tag
	FROM
		FileTagRule r
	WHERE
		dbo.RegexIsMatch(@RelativePath, r.PathRegex, NULL) = 1
GO


