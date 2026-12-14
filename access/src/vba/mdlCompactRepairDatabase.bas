Attribute VB_Name = "mdlCompactRepairDatabase"
Option Compare Database
Option Explicit

Sub subCompactRepairDatabase(strDatabasePath As String, strDatabaseName As String)
    
    On Error GoTo Err_CompactAndRepair
    Name strDatabasePath & "/" & strDatabaseName As strDatabasePath & "/tmp" & strDatabaseName
    DBEngine.CompactDatabase strDatabasePath & "/tmp" & strDatabaseName, strDatabasePath & "/" & strDatabaseName
    Kill strDatabasePath & "/tmp" & strDatabaseName
    Forms("frmHome").Controls("tbxMessageBox").Value = "Linked database has been successfully compacted."
    
    Exit Sub
    
Err_CompactAndRepair:
    Forms("frmHome").Controls("tbxMessageBox").Value = "Linked database has not been successfully compacted."
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Exit Sub
    
End Sub
