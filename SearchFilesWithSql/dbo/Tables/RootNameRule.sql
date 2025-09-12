CREATE TABLE [dbo].[RootNameRule]
(
	[Order] INT NOT NULL PRIMARY KEY,
	[PathRegex] VARCHAR(500), 
	[NameRegexGroup] VARCHAR(20) NULL,
	[Name] VARCHAR(200) NULL
)
