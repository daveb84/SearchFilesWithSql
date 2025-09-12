CREATE TABLE [dbo].[FileContents] (
    [FileInfoId] INT            NOT NULL,
    [Contents]   NVARCHAR (MAX) NULL,
    [Hash]       VARBINARY (32) NULL,
    PRIMARY KEY CLUSTERED ([FileInfoId] ASC),
    FOREIGN KEY ([FileInfoId]) REFERENCES [dbo].[FileInfo] ([FileInfoId]) ON DELETE CASCADE
);

