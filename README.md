# Search Files with SQL

Search files from your local file system with SQL.  I wrote this originally to assist in searching across multiple of repositories of source code, looking for uses of shared code. It can be configured to work with any text-based files.

## Installation

This is a SQL Server Database Project, requiring Visual Studio to open and deploy.  It is best deployed to a SQL Server instance on your local PC, where you want the files to be indexed.

1. SQL CLR must be enabled on the instance of SQL Server that you are installing the database on.  To enable, run the [OneTimeSetup.sql](./SearchFilesWithSql/dbo/Scripts/OneTimeSetup.sql) script against the master database

2. Open the solution file SearchFilesWithSql.sln in Visual Studio 2022.  You may need to install SQL Server Development tools (SSDT) if it isn't installed already

2. Build and publish the database to a local SQL Server instance.

## Configuring file extensions to index

Once the database has been published, the following table configures which file types are to be indexed.  Optionally, you can specify the regular expression to use to extract words, which is used to populate the `FileWord` table with all words in a file.  If not specified, the default `[a-zA-Z_$][a-zA-Z_$0-9]*` will be used.  Entries have been added for some file types already.

```
INSERT INTO IndexableExtension(Extension, WordPattern)
VALUES ('.txt', '[a-zA-Z0-9]+')
```

## Ignoring files

To exclude files/folders from the index, Regular Expressions can be added to the 'IgnoreFileRule' table as follows.  The expression will be evaluated with the file path, relative to the root of the folder being indexed.

```
INSERT INTO dbo.IgnoreFileRule(PathRegex)
VALUES
    -- this will exclude all .\git folders
	('\\\.git\\')
```

## Indexing a directory

Run the following SQL to index a directory

```
EXEC dbo.[RefreshAllFiles] 'C:\MyFolder'
```

## Querying files

Once a folder has been indexed, the following tables will be populated:

| Table | Description
|-|-|
| FileInfo | Main table for a file, containing meta data about the file |
| FileLine | Contains a row for every line of a file. Column `Line` contains the exact line of text, `LineCleaned` is the same but with leading/trailing whitespace removed. |
| FileWord | Contains a row for every unique word in a file. |

### Simple examples

Find all files containing a word:

```
SELECT * 
FROM 
	FileInfo f
	JOIN FileWord w ON f.FileInfoId = w.FileInfoId
WHERE
	w.Word = 'cat'
```

Find all files with lines containing a phrase within the first 5 lines

```
SELECT * 
FROM 
	FileInfo f
	JOIN FileLine l ON l.FileInfoId = f.FileInfoId
WHERE
	l.LineCleaned LIKE '%cat chased the mouse%'
	AND l.LineNumber <= 5
```

Find all files with a certain extension, within a certain folder

```
SELECT * 
FROM 
	FileInfo f
WHERE
	f.Extension = '.java'
    AND f.Directory LIKE 'C:\MyFolder\child-folder\%'
```

### Built in function to match multiple criteria

The [FindFiles](./SearchFilesWithSql/dbo/Functions/FindFiles.sql) can be used to find all files that match multiple criteria, as specified via its `@SearchTerms` table-valued input parameter.  

```
-- specify the search criteria.  
-- The following types are supported: Word, LineContains, LineStart, LineEnd

DECLARE @SearchTerms dbo.SearchTerm

INSERT INTO @SearchTerms(SearchType, SearchTerm)
VALUES 
	('Word', 'dog'),
	('LineContains', 'sleeps in kennel'),
    ('LineStart', 'Cat drinks'),
    ('LineEnd', 'biscuits and canned food');

-- pass search terms into FindFiles function.  
-- This will return a FileInfoId column, which can then be joined to the FileInfo table
SELECT * 
FROM 
	dbo.FindFiles(@SearchTerms) t
	JOIN FileInfo f ON f.FileInfoId = t.FileInfoId
```

## Other useful features

### Configuring the RootName column

There is `RootName` column in the `FileInfo` table, which by default will be the top level folder below the folder you are indexing.  However, you might want this to be defined as something else, depending on the location of the file.  

For example, suppose you are indexing the folder `c:\source-code`, which has the following structure.

```
c:\source-code
    \project1
        ... project 1 files
    \project2
        ... project 2 files
    \mono-repo
        \project3
            ... project 3 files
        \project4
            ... project 3 files
```

In this example, all the files under `project3` and `project4` will have the `RootName` of `mono-repo`, because this is the top-level folder below the root of the index.  It might be more useful if we could use the values `project3` and `project4` instead.  To do this, we can add a `RootNameRule`, which will apply a Regular Expression to the Directory path to extract a value for the `RootName`

```
INSERT INTO RootNameRule(Order, PathRegex, NameRegexGroup)
VALUES (1, '^mono-repo\\(?<Name>[^\\]+)', 'Name')
```

Explanation:

- `Order`: The order in which the rule is applied.  The default rule has a value of 1000, so it just needs to be smaller than 1000.  All rules will be applied to all files until a match is found.

- `PathRegex`: The regular expression that will be evaluated with the path of a file, relative to the folder that is being indexed.  For example, if the path to the file is `c:\source-code\mono-repo\project3\sub-folder\file1.txt`, then the path `mono-repo\project3\sub-folder\file1.txt` will be evaluated against this regular expression.  The result will be a match.

- `NameRegexGroup`: This refers to the name of the named group in the regular expression.  In the example, the named group in the expression is this part, which has the name _Name_: `(?<Name>[^\\]+)`.  This value of this will be used to populate the `RootName` column of the `FileInfo` table.

An alternative to using a Regex groups to extract the `RootName` value from the path is to just specify an explicit value.  In the following example, we can just use the value `legacy-project` for all files under `project2`

```
INSERT INTO RootNameRule(Order, PathRegex, Name,)
VALUES (2, '^project2\\', 'legacy-project')
```

*NOTE*: A re-index will be required for changes to the `RootNameRule` table to take affect (execute `RefreshAllFiles` as above)

### Tags

The `FileTagRule` table can be used to setup Regular Expressions to evaluate against the file path of each file.  If the expression matches, then a `FileTag` record will be saved against the file.

In the following example, all files that have `\src\test\` somewhere in their path are given the tag `Test`

```
INSERT INTO FileTagRule(Tag, PathRegex)
VALUES ('Test', '\\src\\test\\')
```

The following query can then be used to get all files with the tag `Test`:

```
SELECT * 
FROM 
    FileInfo f
    JOIN FileTag t ON t.FileInfoId = f.FileInfoId
WHERE
    t.Tag = 'Test'
```

*NOTE*: To apply any changes made to the `FileTagRule` table, the following proc needs to be run
```
EXEC dbo.RefreshAllTags
```
