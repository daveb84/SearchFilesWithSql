using System.Collections;
using System.Collections.Generic;
using System.Data.SqlTypes;
using System.IO;
using Microsoft.SqlServer.Server;

public partial class UserDefinedFunctions
{
    [SqlFunction(DataAccess = DataAccessKind.None,
        TableDefinition = "FullPath NVARCHAR(2000), Name NVARCHAR(255), Directory NVARCHAR(2000), Extension NVARCHAR(255), IsDirectory BIT, Depth INT, Size BIGINT",
        FillRowMethodName = "GetFilesFillRow")]
    public static IEnumerable GetFiles(SqlString directory)
    {
        var di = new DirectoryInfo(directory.Value);

        if (di.Exists)
        {
            return GetChildren(di, 0);
        }

        return new object[0];
    }

    private static IEnumerable<FileResult> GetChildren(DirectoryInfo directory, int depth)
    {
        foreach (var file in directory.GetFiles())
        {
            var fileResult = new FileResult(directory, file, depth);

            if (!fileResult.PathTooLong)
            {
                yield return fileResult;
            }
        }

        var childDepth = depth + 1;
        foreach (var child in directory.GetDirectories())
        {
            var directoryResult = new FileResult(directory, child, depth);
            if (!directoryResult.PathTooLong)
            {
                yield return directoryResult;

                var children = GetChildren(child, childDepth);

                foreach (var grandChild in children)
                {
                    yield return grandChild;
                }
            }
        }
    }

    public class FileResult
    {
        public FileResult(DirectoryInfo directory, FileSystemInfo file, int depth)
        {
            try
            {
                FullPath = file.FullName;
                Directory = directory.FullName;
                Name = file.Name;
                Extension = file.Extension;
                IsDirectory = file is DirectoryInfo;
                Depth = depth;
                Size = (file as FileInfo)?.Length ?? 0;
            }
            catch (PathTooLongException)
            {
                PathTooLong = true;
            }
        }

        public bool PathTooLong { get; }
        public SqlString FullPath { get; }
        public SqlString Name { get; }
        public SqlString Directory { get; }
        public SqlString Extension { get; }
        public SqlBoolean IsDirectory { get; }
        public SqlInt32 Depth { get; }
        public SqlInt64 Size { get; }
    }

    public static void GetFilesFillRow(object result, out SqlString fullPath, out SqlString name, out SqlString directory, out SqlString extension, out SqlBoolean isDirectory, out SqlInt32 depth, out SqlInt64 size)
    {
        var entry = (FileResult)result;

        fullPath = entry.FullPath;
        directory = entry.Directory;
        name = entry.Name;
        extension = entry.Extension;
        isDirectory = entry.IsDirectory;
        depth = entry.Depth;
        size = entry.Size;
    }
}
