CREATE TABLE [dbo].[FileLine] (
    [FileLineId]  INT            IDENTITY (1, 1) NOT NULL,
    [FileInfoId]  INT            NULL,
    [LineNumber]  INT            NOT NULL,
    [Line]        NVARCHAR (MAX) NOT NULL,
    [LineCleaned] NVARCHAR (MAX) NOT NULL,
    [HasContent]  BIT            NOT NULL,
    PRIMARY KEY CLUSTERED ([FileLineId] ASC),
    FOREIGN KEY ([FileInfoId]) REFERENCES [dbo].[FileInfo] ([FileInfoId]) ON DELETE CASCADE
);

