CREATE TABLE [dbo].[IndexableExtension] (
    [Extension]   VARCHAR (50)  NOT NULL,
    [WordPattern] VARCHAR (500) NULL,
    PRIMARY KEY CLUSTERED ([Extension] ASC)
);

