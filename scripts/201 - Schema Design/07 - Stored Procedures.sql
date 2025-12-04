-- http://spaghettidba.com/2011/07/08/my-stored-procedure-code-template/ 

CREATE PROCEDURE ProcedureName
AS
BEGIN
    SET NOCOUNT,
        XACT_ABORT,
        QUOTED_IDENTIFIER,
        ANSI_NULLS,
        ANSI_PADDING,
        ANSI_WARNINGS,
        ARITHABORT,
        CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;
 
    DECLARE @localTran bit;
    IF @@TRANCOUNT = 0
    BEGIN
        SET @localTran = 1
        BEGIN TRANSACTION LocalTran;
    END
 
    BEGIN TRY
 
        --Insert code here
 
        IF @localTran = 1 AND XACT_STATE() = 1
            COMMIT TRAN LocalTran;
 
    END TRY
    BEGIN CATCH
 
        IF @localTran = 1 AND XACT_STATE() <> 0
            ROLLBACK TRAN;
 
        THROW;
 
    END CATCH
 
END
