Attribute VB_Name = "mdlUpdateTableLinks"
Option Compare Database
Option Explicit

Sub subUpdateTableLinks()

    Dim dbs As DAO.Database
    Dim tdf As DAO.TableDef
    Dim strTable As String
    
    Dim rstSavedLinkPath As DAO.Recordset
    Dim strSavedLinkPath
    Dim strCurrentLinkPath
    
    On Error GoTo Err_UpdateLinks
    Set dbs = CurrentDb()
    
    'Get saved link path
    Set rstSavedLinkPath = dbs.OpenRecordset("tblSavedLinkPath")
    rstSavedLinkPath.MoveFirst
    strSavedLinkPath = rstSavedLinkPath!SavedLinkPath
    rstSavedLinkPath.Close
    
    For Each tdf In dbs.TableDefs
        strTable = tdf.Name
        If (strTable <> "tblNoData" And strTable <> "tblSavedLinkPath") Then 'Skip specific tables
            If (Left(strTable, 4) <> "MSys") Then 'Select only link tables
                'Get current linked path
                strCurrentLinkPath = CurrentProject.Path & "\Tables\WeatherDatabase_be.accdb"
                If FileExists(strCurrentLinkPath) Then
                    'Update Link Paths only if they are different
                    If (strSavedLinkPath <> strCurrentLinkPath Or IsNull(strSavedLinkPath)) Then
                        dbs.TableDefs(strTable).Connect = ";DATABASE=" & CurrentProject.Path & "\Tables\WeatherDatabase_be.accdb"
                        dbs.TableDefs(strTable).RefreshLink
                        'Update current linked path
                        strCurrentLinkPath = CurrentProject.Path & "\Tables\WeatherDatabase_be.accdb"
                    End If
                Else
                    Forms("frmHome").Controls("tbxMessageBox").Value = "Table links not updated correctly."
                    MsgBox "Error: ?? - " & "File " & strCurrentLinkPath & " does not exist."
                End If
            End If
        End If
    Next tdf
    
    'Update saved link path
    If (strSavedLinkPath <> strCurrentLinkPath Or IsNull(strSavedLinkPath)) Then
        Set rstSavedLinkPath = dbs.OpenRecordset("tblSavedLinkPath")
        rstSavedLinkPath.MoveFirst
        rstSavedLinkPath.Edit
        rstSavedLinkPath!SavedLinkPath = strCurrentLinkPath
        rstSavedLinkPath.Update
        rstSavedLinkPath.Close
    End If

    Forms("frmHome").Controls("tbxMessageBox").Value = "Table links successfully updated."
Exit Sub

Err_UpdateLinks:
    Forms("frmHome").Controls("tbxMessageBox").Value = "Table links not updated correctly."
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Exit Sub

End Sub

Function FileExists(ByVal strFile As String, Optional bFindFolders As Boolean) As Boolean
    'Purpose:   Return True if the file exists, even if it is hidden.
    'Arguments: strFile: File name to look for. Current directory searched if no path included.
    '           bFindFolders. If strFile is a folder, FileExists() returns False unless this argument is True.
    'Note:      Does not look inside subdirectories for the file.
    'Author:    Allen Browne. http://allenbrowne.com June, 2006.
    Dim lngAttributes As Long

    'Include read-only files, hidden files, system files.
    lngAttributes = (vbReadOnly Or vbHidden Or vbSystem)

    If bFindFolders Then
        lngAttributes = (lngAttributes Or vbDirectory) 'Include folders as well.
    Else
        'Strip any trailing slash, so Dir does not look inside the folder.
        Do While Right$(strFile, 1) = "\"
            strFile = Left$(strFile, Len(strFile) - 1)
        Loop
    End If

    'If Dir() returns something, the file exists.
    On Error Resume Next
    FileExists = (Len(Dir(strFile, lngAttributes)) > 0)
End Function
