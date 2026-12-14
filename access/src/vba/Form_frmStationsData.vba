Attribute VB_Name = "Form_frmStationsData"
Attribute VB_Base = "0{BB5D0416-C671-4CE6-BFD1-59D4D0CA7209}"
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
    Me.tbxMessageBox.Value = "Hello! Please select what operation would you like to perform with the stored station database."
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

Private Sub cmdExportXLS_Click()
    
    'Get relevant information ---------------------------------------------------------------------
    On Error GoTo Err_WriteXLS
    '----------------------------------------------------------------------------------------------
    
    'Export desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Exporting the stations database."
    DoCmd.OutputTo acOutputTable, "tblStations", acFormatXLS, _
                                  CurrentProject.Path & "\Stations.xls", True
    Me.frmtblStations.Requery
    Me.tbxMessageBox.Value = "Done! File saved as: Stations.xls"
    '----------------------------------------------------------------------------------------------
    
    Exit Sub
    
Err_WriteXLS:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Me.tbxMessageBox.Value = "Error:" & Err.Number & " - " & Err.Description
    Exit Sub
    
End Sub

Private Sub cmdExportXLSX_Click()
    
    'Get relevant information ---------------------------------------------------------------------
    On Error GoTo Err_WriteXLSX
    '----------------------------------------------------------------------------------------------
    
    'Export desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Exporting the stations database."
    DoCmd.OutputTo acOutputTable, "tblStations", acFormatXLSX, _
                                  CurrentProject.Path & "\Stations.xlsx", True
    Me.frmtblStations.Requery
    Me.tbxMessageBox.Value = "Done! File saved as: Stations.xlsx"
    '----------------------------------------------------------------------------------------------
    
    Exit Sub
    
Err_WriteXLSX:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Me.tbxMessageBox.Value = "Error:" & Err.Number & " - " & Err.Description
    Exit Sub
    
End Sub

Private Sub cmdExportCSV_Click()
    
    'Get relevant information ---------------------------------------------------------------------
    On Error GoTo Err_WriteCSV
    '----------------------------------------------------------------------------------------------
    
    'Export desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Exporting the stations database."
    DoCmd.TransferText acExportDelim, , "tblStations", _
                                   CurrentProject.Path & "\Stations.csv", True
    Me.frmtblStations.Requery
    Me.tbxMessageBox.Value = "Done! File saved as: Stations.csv"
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
    On Error GoTo Err_ImportCSV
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
    Me.tbxMessageBox.Value = "Importing the stations database."
    DoCmd.TransferText acImportDelim, , "tblStations", strFileNameAndPath, chkFileHasHeader
    Me.frmtblStations.Requery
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
    On Error GoTo Err_UpdateCSV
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
    Me.tbxMessageBox.Value = "Importing the stations database."
    DoCmd.TransferDatabase acExport, "Microsoft Access", CurrentDb.Name, acTable, _
                           "tblStations", "tmptblStations", StructureOnly:=True
    DoCmd.TransferText acImportDelim, , "tmptblStations", strFileNameAndPath, chkFileHasHeader
    Me.tbxMessageBox.Value = "Updating the selected database. This might take a while."
    DoCmd.OpenQuery "qryUpdateStations"
    DoCmd.DeleteObject acTable, "tmptblStations"
    Me.frmtblStations.Requery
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
    On Error GoTo Err_Report
    '----------------------------------------------------------------------------------------------
    
    'Export desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Deleting the stations database."
    DoCmd.RunSQL "DELETE * FROM " & "tblStations"
    Me.frmtblStations.Requery
    Me.tbxMessageBox.Value = "Done!"
    '----------------------------------------------------------------------------------------------
    
    Exit Sub
    
Err_Report:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Me.tbxMessageBox.Value = "Error:" & Err.Number & " - " & Err.Description
    Exit Sub
    
End Sub
