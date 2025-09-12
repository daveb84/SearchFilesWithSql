CREATE FUNCTION [dbo].[FindFiles]
(
	@SearchTerms dbo.SearchTerm READONLY
)
RETURNS TABLE
RETURN 
(
	WITH MatchesAny AS
	(
		SELECT s.*, f.FileInfoId
		FROM 
			FileInfo f
			JOIN FileWord fw ON f.FileInfoId = fw.FileInfoId
			JOIN @SearchTerms s 
				ON s.SearchTerm = fw.Word
				AND s.SearchType = 'Word'

		UNION

		SELECT s.*, fl.FileInfoId
		FROM 
			FileInfo f
			JOIN FileLine fl ON f.FileInfoId = fl.FileInfoId
			JOIN @SearchTerms s 
				ON fl.LineCleaned LIKE s.SearchTerm + '%'
				AND s.SearchType = 'LineStart'

		UNION

		SELECT s.*, fl.FileInfoId
		FROM 
			FileInfo f
			JOIN FileLine fl ON f.FileInfoId = fl.FileInfoId
			JOIN @SearchTerms s 
				ON fl.LineCleaned LIKE '%' + s.SearchTerm
				AND s.SearchType = 'LineEnd'

		UNION

		SELECT s.*, fl.FileInfoId
		FROM 
			FileInfo f
			JOIN FileLine fl ON f.FileInfoId = fl.FileInfoId
			JOIN @SearchTerms s 
				ON fl.LineCleaned LIKE '%' + s.SearchTerm + '%'
				AND s.SearchType = 'LineContains'
	),
	MatchesAll AS
	(
		SELECT a.*
		FROM
			MatchesAny a
			LEFT JOIN 
			(
				SELECT f.FileInfoId
				FROM 
					@SearchTerms t
					CROSS JOIN FileInfo f

					LEFT JOIN MatchesAny a 
						ON f.FileInfoId = a.FileInfoId
						AND t.SearchTerm = a.SearchTerm
						AND t.SearchType = a.SearchType
				WHERE
					a.FileInfoId IS NULL	
			) m ON a.FileInfoId = m.FileInfoId
		WHERE
			m.FileInfoId IS NULL		
	)
	SELECT DISTINCT a.FileInfoId
	FROM MatchesAll a
)