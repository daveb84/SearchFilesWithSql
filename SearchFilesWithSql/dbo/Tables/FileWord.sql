CREATE TABLE [dbo].[FileWord] (
    [FileWordId] INT            IDENTITY (1, 1) NOT NULL,
    [FileInfoId] INT            NULL,
    [Word]       NVARCHAR (200) NULL,
    PRIMARY KEY CLUSTERED ([FileWordId] ASC),
    FOREIGN KEY ([FileInfoId]) REFERENCES [dbo].[FileInfo] ([FileInfoId]) ON DELETE CASCADE
);

