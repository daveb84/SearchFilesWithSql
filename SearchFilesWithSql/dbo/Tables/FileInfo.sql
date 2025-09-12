CREATE TABLE [dbo].[FileInfo] (
    [FileInfoId]      INT            IDENTITY (1, 1) NOT NULL,
    [FullPath]        VARCHAR (2000) NOT NULL,
    [RelativePath]    VARCHAR (2000) NOT NULL,
    [Name]            VARCHAR (2000) NOT NULL,
    [Directory]       VARCHAR (2000) NOT NULL,
    [Extension]       VARCHAR (50)   NULL,
    [Size]            INT            NULL,
    [RootName] VARCHAR (200)  NULL,
    [RequireReindex]  BIT            DEFAULT ((0)) NOT NULL,
    [Updated]         DATETIME       DEFAULT (getdate()) NOT NULL,
    PRIMARY KEY CLUSTERED ([FileInfoId] ASC)
);

