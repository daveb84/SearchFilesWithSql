CREATE PROCEDURE [dbo].[RefreshAllFiles]
	@Root VARCHAR(2000)
AS
	DECLARE @UpdateTime DATETIME = GETDATE();

	DROP TABLE IF EXISTS #Updates;

	WITH IncludedFiles AS
	(
		SELECT f.* 
		FROM 
			(
				SELECT 
					f.*, 
					dbo.GetRelativePath(@Root, f.FullPath) as RelativePath
				FROM
					dbo.GetFiles(@Root) f
					JOIN IndexableExtension e 
						ON f.Extension COLLATE DATABASE_DEFAULT = e.Extension
				WHERE
					f.IsDirectory = 0
			) f
			OUTER APPLY 
			(
				SELECT TOP 1 r.IgnoreFileRuleId
				FROM
					IgnoreFileRule r
				WHERE
					dbo.RegexIsMatch(f.RelativePath, r.PathRegex, NULL) = 1
			) i
		WHERE
			i.IgnoreFileRuleId IS NULL
	),
	NewContent AS
	(
		SELECT 
			f.*, 
			HASHBYTES('SHA2_256', f.Contents) as Hash
		FROM 
		(
			SELECT 
				f.*,
				dbo.GetFileContents(f.FullPath) as Contents
			FROM
				IncludedFiles f
		) f
	),
	OldContent AS
	(
		SELECT 
			f.FileInfoId, 
			f.FullPath, 
			fc.Hash
		FROM
			FileInfo f
			JOIN FileContents fc ON fc.FileInfoId = f.FileInfoId
	)
	SELECT 
			o.FileInfoId,
			n.*,
			CASE 
				WHEN n.Hash IS NULL THEN 'D'
				WHEN o.Hash IS NULL THEN 'N'
				ELSE 'U'
			END AS UpdateType
	INTO #Updates
	FROM
		NewContent n
		FULL JOIN OldContent o ON o.FullPath COLLATE DATABASE_DEFAULT = n.FullPath
	WHERE
		n.Hash IS NULL
		OR o.Hash IS NULL 
		OR n.Hash <> o.Hash

	-- deletions
	DELETE fi 
	FROM 
		FileInfo fi
		JOIN #Updates u 
			ON fi.FileInfoId = u.FileInfoId
	WHERE
		u.UpdateType = 'D'

	-- deletions of words for updates
	DELETE fw 
	FROM 
		FileInfo fi
		JOIN FileWord fw ON fi.FileInfoId = fw.FileInfoId
		JOIN #Updates u 
			ON fi.FileInfoId = u.FileInfoId
	WHERE
		u.UpdateType = 'U'


	-- deletions of lines for updates
	DELETE fl 
	FROM 
		FileInfo fi
		JOIN FileLine fl ON fi.FileInfoId = fl.FileInfoId
		JOIN #Updates u 
			ON fi.FileInfoId = u.FileInfoId
	WHERE
		u.UpdateType = 'U'

	-- new files
	INSERT INTO FileInfo(FullPath, RelativePath, Name, Directory, RootName, Extension, Size, RequireReindex, Updated)
	SELECT 
		FullPath, 
		RelativePath,
		Name,
		Directory, 
		'',
		Extension, 
		Size, 
		1, 
		@UpdateTime
	FROM #Updates u
	WHERE
		u.UpdateType = 'N'

	INSERT INTO FileContents(FileInfoId, Contents, Hash)
	SELECT fi.FileInfoId, u.Contents, u.Hash
	FROM
		FileInfo fi
		JOIN #Updates u ON u.FullPath COLLATE DATABASE_DEFAULT = fi.FullPath
	WHERE
		u.UpdateType = 'N'

	-- updated files
	UPDATE fi
		SET 
			Size = u.Size,
			RequireReindex = 1,
			Updated = @UpdateTime
	FROM
		FileInfo fi
		JOIN #Updates u 
			ON fi.FileInfoId = u.FileInfoId
	WHERE
		u.UpdateType = 'U'

	UPDATE fc
		SET 
			Contents = u.Contents,
			Hash = u.Hash
	FROM
		FileContents fc
		JOIN #Updates u 
			ON fc.FileInfoId = u.FileInfoId
	WHERE
		u.UpdateType = 'U'
	
	INSERT INTO FileWord (FileInfoId, Word)
	SELECT w.FileInfoId, w.Word COLLATE DATABASE_DEFAULT 
	FROM 
	(
		SELECT DISTINCT
			f.FileInfoId, 
			w.Word
		FROM 
			FileInfo f
			JOIN FileContents fc ON f.FileInfoId = fc.FileInfoId
			JOIN IndexableExtension e ON e.Extension = f.Extension
			CROSS APPLY dbo.GetWords(fc.Contents, e.WordPattern) w
		WHERE
			f.RequireReindex = 1
	) w

	INSERT INTO FileLine(FileInfoId, LineNumber, Line, LineCleaned, HasContent)
	SELECT fc.FileInfoId, l.LineNumber, l.Line, l.LineCleaned, l.HasContent
	FROM 
		FileInfo f
		JOIN FileContents fc ON f.FileInfoId = fc.FileInfoId
		CROSS APPLY dbo.GetLines(fc.Contents) l	
	WHERE
		f.RequireReindex = 1


	UPDATE FileInfo SET RequireReindex = 0 WHERE RequireReindex = 1

	UPDATE FileInfo SET RootName = dbo.GetRootName(@Root, RelativePath);

	EXEC RefreshAllTags;

RETURN 0
