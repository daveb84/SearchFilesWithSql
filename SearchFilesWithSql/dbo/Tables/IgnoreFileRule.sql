CREATE TABLE [dbo].[IgnoreFileRule]
(
	[IgnoreFileRuleId] INT            IDENTITY (1, 1) NOT NULL,
	[PathRegex]		   VARCHAR(200)   NOT NULL
)
