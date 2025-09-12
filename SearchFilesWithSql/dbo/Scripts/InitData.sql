IF NOT EXISTS(SELECT 1 FROM dbo.IndexableExtension)
BEGIN

	INSERT INTO dbo.IndexableExtension(Extension, WordPattern)
	VALUES
		-- use default Regular expression to extract words for these file types
		('.java', NULL),
		('.ts', NULL),
		('.cs', NULL),

		-- use different expression for XML
		('.xml', '[^\s<>="/\\]+');
END

IF NOT EXISTS(SELECT 1 FROM dbo.RootNameRule)
BEGIN
	-- add default rule that will define the root name as the folder name

	INSERT dbo.RootNameRule([Order], PathRegex, NameRegexGroup, Name)
	VALUES (1000, '^(?<Name>[^\\]+)', 'Name', NULL)
END


IF NOT EXISTS(SELECT 1 FROM dbo.IgnoreFileRule)
BEGIN

	INSERT INTO dbo.IgnoreFileRule(PathRegex)
	VALUES
	    -- exclude .git folder
		('\\\.git\\')
END