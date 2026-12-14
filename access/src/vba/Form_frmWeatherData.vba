Attribute VB_Name = "Form_frmWeatherData"
Attribute VB_Base = "0{0566A698-AAB0-4B29-8143-3F90989A4999}"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = True
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
Attribute VB_TemplateDerived = False
Attribute VB_Customizable = False
Option Explicit

Private Sub Form_Load()

    'Maximise Window ------------------------------------------------------------------------------
    'DoCmd.Maximize
    Me.tbxMessageBox.Value = "Hello! Please select the desired Weather Data."
    '----------------------------------------------------------------------------------------------
    
End Sub

Private Sub Form_Close()
    
    'Restore Home Form ----------------------------------------------------------------------------
    Call cmdHome_Click
    '----------------------------------------------------------------------------------------------
    
End Sub

Private Sub cmdHome_Click()
    
    On Error Resume Next
    'Restore Home Form ----------------------------------------------------------------------------
    DoCmd.SelectObject acForm, "frmHome"
    DoCmd.Restore
    '----------------------------------------------------------------------------------------------
    
End Sub

Private Sub cmdClose_Click()
    
    On Error Resume Next
    Dim strFormName As String
    strFormName = Me.Name
    
    'Restore Home Form ----------------------------------------------------------------------------
    Call cmdHome_Click
    '----------------------------------------------------------------------------------------------
    
    'Close Opened Home Form -----------------------------------------------------------------------
    DoCmd.SelectObject acForm, strFormName
    DoCmd.Close
    DoCmd.SelectObject acForm, "frmHome"
    '----------------------------------------------------------------------------------------------
    
End Sub

Private Sub cmdViewEdit_Click()
    
    'Get relevant information ---------------------------------------------------------------------
    Dim strWeatherData As String
    On Error GoTo Err_Report
    strWeatherData = Me.cbxWeatherData.Value
    '----------------------------------------------------------------------------------------------
    
    'Export desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Opening the selected database."
    DoCmd.OpenTable strWeatherData, acViewNormal, acEdit
    Me.tbxMessageBox.Value = "Done!"
    '----------------------------------------------------------------------------------------------
    
    Exit Sub
    
Err_Report:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Me.tbxMessageBox.Value = "Error:" & Err.Number & " - " & Err.Description
    Exit Sub
    
End Sub

Private Sub cmdViewByStation_Click()
    
    'Get relevant information ---------------------------------------------------------------------
    Dim strWeatherData As String
    On Error GoTo Err_Report
    strWeatherData = Me.cbxWeatherData.Value
    '----------------------------------------------------------------------------------------------
    
    'Export desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Opening the selected database."
    If (strWeatherData = "TMP") Then
        DoCmd.OpenQuery "qryCross" & strWeatherData & "max", , acReadOnly
        DoCmd.OpenQuery "qryCross" & strWeatherData & "min", , acReadOnly
    Else
        DoCmd.OpenQuery "qryCross" & strWeatherData, , acReadOnly
    End If
    Me.tbxMessageBox.Value = "Done!"
    '----------------------------------------------------------------------------------------------
    
    Exit Sub
    
Err_Report:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Me.tbxMessageBox.Value = "Error:" & Err.Number & " - " & Err.Description
    Exit Sub
    
End Sub

Private Sub cmdExportXLS_Click()
    
    'Get relevant information ---------------------------------------------------------------------
    Dim strWeatherData As String
    Dim strFileName As String
    On Error GoTo Err_WriteXLS
    strWeatherData = Me.cbxWeatherData.Value
    strFileName = CurrentProject.Path & "\" & strWeatherData & ".xls"
    '----------------------------------------------------------------------------------------------
    
    'Warning for databases larger than 65536 records ----------------------------------------------
    'Defining the variables
    Dim dbs As DAO.Database
    Dim rstWeatherData As DAO.Recordset
    Dim intProceedCheck As Integer
    
    'Setting the database and recordset variables
    Set dbs = CurrentDb()
    Set rstWeatherData = dbs.OpenRecordset(strWeatherData)
    
    'Checking if the number of records on the current DAO.Recordset is larger than 65536
    intProceedCheck = 0
    rstWeatherData.MoveLast
    If rstWeatherData.RecordCount >= 65536 Then
        intProceedCheck = MsgBox("The selected database is larger than 65,536 records." & vbNewLine & _
                                 "Some data will be lost due to the maximum limit of 65,536 records for .xls files." & vbNewLine & _
                                 "If possible, save this file as .xlsx instead," & vbNewLine & _
                                 "Would you like to continue saving as .xls anyway?", _
                                 vbYesNo, "Attention!")
        If (intProceedCheck = 1 Or intProceedCheck = 6) Then 'Remove old file
            'Proceed
        Else 'Exit
            Exit Sub
        End If
    End If
    '----------------------------------------------------------------------------------------------
    
    'Check if file already exists -----------------------------------------------------------------
    intProceedCheck = 0
    If Not Dir(strFileName) = "" Then
        intProceedCheck = MsgBox("File " & strFileName & " already exists!" & vbNewLine & _
                                 "Would you like to continue and overwrite it?", _
                                 vbYesNo, "Attention!")
        If (intProceedCheck = 1 Or intProceedCheck = 6) Then 'Remove old file
            Kill strFileName
        Else 'Exit
            Exit Sub
        End If
    End If
    '----------------------------------------------------------------------------------------------
    
    'Export desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Exporting the selected database."
    DoCmd.TransferSpreadsheet acExport, acSpreadsheetTypeExcel9, strWeatherData, strFileName, True
    Me.tbxMessageBox.Value = "Done! File saved as: " & strWeatherData & ".xls"
    '----------------------------------------------------------------------------------------------
    
    Exit Sub
    
Err_WriteXLS:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Me.tbxMessageBox.Value = "Error:" & Err.Number & " - " & Err.Description
    Exit Sub
    
End Sub

Private Sub cmdExportXLSX_Click()
    
    'Get relevant information ---------------------------------------------------------------------
    Dim strWeatherData As String
    Dim strFileName As String
    On Error GoTo Err_WriteXLSX
    strWeatherData = Me.cbxWeatherData.Value
    strFileName = CurrentProject.Path & "\" & strWeatherData & ".xlsx"
    '----------------------------------------------------------------------------------------------
    
    'Check if file already exists -----------------------------------------------------------------
    Dim intProceedCheck As Integer
    If Not Dir(strFileName) = "" Then
        intProceedCheck = MsgBox("File " & strFileName & " already exists!" & vbNewLine & _
                                 "Would you like to continue and overwrite it?", _
                                 vbYesNo, "Attention!")
        If (intProceedCheck = 1 Or intProceedCheck = 6) Then 'Remove old file
            Kill strFileName
        Else 'Exit
            Exit Sub
        End If
    End If
    '----------------------------------------------------------------------------------------------
    
    'Export desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Exporting the selected database."
    DoCmd.TransferSpreadsheet acExport, acSpreadsheetTypeExcel12Xml, strWeatherData, strFileName, True
    Me.tbxMessageBox.Value = "Done! File saved as: " & strWeatherData & ".xlsx"
    '----------------------------------------------------------------------------------------------
    
    Exit Sub
    
Err_WriteXLSX:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Me.tbxMessageBox.Value = "Error:" & Err.Number & " - " & Err.Description
    Exit Sub
    
End Sub

Private Sub cmdExportCSV_Click()
    
    'Get relevant information ---------------------------------------------------------------------
    Dim strWeatherData As String
    On Error GoTo Err_WriteCSV
    strWeatherData = Me.cbxWeatherData.Value
    '----------------------------------------------------------------------------------------------
    
    'Export desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Exporting the selected database."
    DoCmd.TransferText acExportDelim, , strWeatherData, _
                                   CurrentProject.Path & "\" & strWeatherData & ".csv", True
    Me.tbxMessageBox.Value = "Done! File saved as: " & strWeatherData & ".csv"
    '----------------------------------------------------------------------------------------------
    
    Exit Sub
    
Err_WriteCSV:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Me.tbxMessageBox.Value = "Error:" & Err.Number & " - " & Err.Description
    Exit Sub
    
End Sub

Private Sub cmdImportCSV_Click()
    
    'Declare relevant information -----------------------------------------------------------------
    Dim strFileNameAndPath As String
    Dim chkFileHasHeader As Boolean
    Dim intProceedCheck As Integer
    Dim fDialog As Office.FileDialog
    Set fDialog = Application.FileDialog(msoFileDialogFilePicker)
    Dim strWeatherData As String
    On Error GoTo Err_ImportCSV
    strWeatherData = Me.cbxWeatherData.Value
    '----------------------------------------------------------------------------------------------
    
    'Define the fDialog box -----------------------------------------------------------------------
    Me.tbxMessageBox.Value = "Please, select the file path and name to be used as input."
    With fDialog
        .AllowMultiSelect = False
        .Title = "Please select the path and the file to be used as input"
        .Filters.Clear
        .Filters.Add "Comma Separated Values File", "*.CSV"
        .Filters.Add "Text File", "*.TXT"
        If .Show = True Then
            strFileNameAndPath = .SelectedItems(1)
        Else
            Exit Sub
        End If
    End With
    '----------------------------------------------------------------------------------------------
    
    'Ask user if import file has header -----------------------------------------------------------
'    intProceedCheck = MsgBox("Does the selected file has header on the first row?", _
'                                 vbYesNo, "Attention!")
'    If (intProceedCheck = 1 Or intProceedCheck = 6) Then
        chkFileHasHeader = True
'    Else
'        chkFileHasHeader = False
'    End If
    '----------------------------------------------------------------------------------------------
    
    'Import desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Importing the selected database. This might take a while."
    DoCmd.TransferText acImportDelim, , strWeatherData, strFileNameAndPath, chkFileHasHeader
    Me.tbxMessageBox.Value = "Done!"
    '----------------------------------------------------------------------------------------------
    
    Exit Sub
    
Err_ImportCSV:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Me.tbxMessageBox.Value = "Error:" & Err.Number & " - " & Err.Description
    Exit Sub
    
End Sub

Private Sub cmdUpdateCSV_Click()
    
    'Declare relevant information -----------------------------------------------------------------
    Dim strFileNameAndPath As String
    Dim chkFileHasHeader As Boolean
    Dim intProceedCheck As Integer
    Dim fDialog As Office.FileDialog
    Set fDialog = Application.FileDialog(msoFileDialogFilePicker)
    Dim strWeatherData As String
    On Error GoTo Err_UpdateCSV
    strWeatherData = Me.cbxWeatherData.Value
    '----------------------------------------------------------------------------------------------
    
    'Define the fDialog box -----------------------------------------------------------------------
    Me.tbxMessageBox.Value = "Please, select the file path and name to be used as input."
    With fDialog
        .AllowMultiSelect = False
        .Title = "Please select the path and the file to be used as input"
        .Filters.Clear
        .Filters.Add "Comma Separated Values File", "*.CSV"
        .Filters.Add "Text File", "*.TXT"
        If .Show = True Then
            strFileNameAndPath = .SelectedItems(1)
        Else
            Exit Sub
        End If
    End With
    '----------------------------------------------------------------------------------------------
    
    'Ask user if import file has header -----------------------------------------------------------
'    intProceedCheck = MsgBox("Does the selected file has header on the first row?", _
'                                 vbYesNo, "Attention!")
'    If (intProceedCheck = 1 Or intProceedCheck = 6) Then
        chkFileHasHeader = True
'    Else
'        chkFileHasHeader = False
'    End If
    '----------------------------------------------------------------------------------------------
    
    'Import desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Importing the selected database. This might take a while."
    DoCmd.TransferDatabase acExport, "Microsoft Access", CurrentDb.Name, acTable, _
                           strWeatherData, "tmp" & strWeatherData, StructureOnly:=True
    DoCmd.TransferText acImportDelim, , "tmp" & strWeatherData, strFileNameAndPath, chkFileHasHeader
    Me.tbxMessageBox.Value = "Updating the selected database. This might take a while."
    DoCmd.OpenQuery "qryUpdate" & strWeatherData
    DoCmd.DeleteObject acTable, "tmp" & strWeatherData
    Me.tbxMessageBox.Value = "Done!"
    '----------------------------------------------------------------------------------------------
    
    Exit Sub
    
Err_UpdateCSV:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Me.tbxMessageBox.Value = "Error:" & Err.Number & " - " & Err.Description
    Exit Sub
    
End Sub

Private Sub cmdDelete_Click()
    
    'Get relevant information ---------------------------------------------------------------------
    Dim strWeatherData As String
    On Error GoTo Err_Report
    strWeatherData = Me.cbxWeatherData.Value
    '----------------------------------------------------------------------------------------------
    
    'Export desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Deleting the selected database."
    DoCmd.RunSQL "DELETE * FROM " & strWeatherData
    Me.tbxMessageBox.Value = "Done!"
    '----------------------------------------------------------------------------------------------
    
    Exit Sub
    
Err_Report:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Me.tbxMessageBox.Value = "Error:" & Err.Number & " - " & Err.Description
    Exit Sub
    
End Sub
