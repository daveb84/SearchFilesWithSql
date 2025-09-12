CREATE PROCEDURE [dbo].[RefreshAllTags]
AS
	TRUNCATE TABLE FileTag;

	INSERT INTO FileTag(FileInfoId, Tag)
	SELECT fi.FileInfoId, t.Tag
	FROM
		FileInfo fi
		CROSS APPLY dbo.GetFileTags(fi.RelativePath) t

RETURN 0
