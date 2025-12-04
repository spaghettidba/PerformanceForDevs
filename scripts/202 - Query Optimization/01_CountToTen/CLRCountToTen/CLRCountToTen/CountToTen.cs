//------------------------------------------------------------------------------
// <copyright file="CSSqlStoredProcedure.cs" company="Microsoft">
//     Copyright (c) Microsoft Corporation.  All rights reserved.
// </copyright>
//------------------------------------------------------------------------------
using System;
using System.Data;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Microsoft.SqlServer.Server;

public partial class StoredProcedures
{
    [Microsoft.SqlServer.Server.SqlProcedure]
    public static void CountToTen ()
    {
        CountTo(10);
    }


    [Microsoft.SqlServer.Server.SqlProcedure]
    public static void CountToMillion()
    {
        CountTo(1000000);
    }

    [Microsoft.SqlServer.Server.SqlProcedure]
    public static void CountTo(int limit)
    {
        SqlMetaData[] metadata = new SqlMetaData[1];
        metadata[0] = new SqlMetaData("n", SqlDbType.Int);

        if (SqlContext.Pipe.IsSendingResults)
            SqlContext.Pipe.SendResultsEnd();
        SqlDataRecord record = new SqlDataRecord(metadata);

        SqlContext.Pipe.SendResultsStart(record);

        for (int i = 1; i <= limit; i++)
        {
            record.SetInt32(0, i);
            SqlContext.Pipe.SendResultsRow(record);
        }
        SqlContext.Pipe.SendResultsEnd();
    }
}
