Attribute VB_Name = "mdlRemoveTempTables"
Option Compare Database
Option Explicit

Sub subRemoveTempTables()

    Dim dbs As DAO.Database
    Dim tdf As DAO.TableDef
    Dim strTable As String
    
    On Error GoTo Err_RemoveTempTables
    Set dbs = CurrentDb()
    For Each tdf In dbs.TableDefs
        strTable = tdf.Name
        'Select only the temporary tblqry* or export errors *_ExportErrors tables
        If (Left(strTable, 6) = "tblqry" Or Right(strTable, 13) = "_ExportErrors") Then
            DoCmd.DeleteObject acTable, strTable
        End If
    Next tdf

    Forms("frmHome").Controls("tbxMessageBox").Value = "Temporary tables successfully removed."
Exit Sub

Err_RemoveTempTables:
    Forms("frmHome").Controls("tbxMessageBox").Value = "Temporary tables not removed."
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Exit Sub

End Sub
