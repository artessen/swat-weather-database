Attribute VB_Name = "Form_frmWriteWGENtoFile"
Attribute VB_Base = "0{BCE01B78-017C-400C-B576-3C598C2557D2}"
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
    Me.tbxMessageBox.Value = "Hello! Please inform the desired WGEN file name and extension to be saved."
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

Private Sub cmdCalculateWGENdata_Click()

    'Get relevant information ---------------------------------------------------------------------
    Dim strWGENfileName As String
    Dim strWGENfileType As String
    On Error GoTo Err_Report
    strWGENfileName = IIf(IsNull(Me.tbxWGENfileName.Value), "WGEN", Me.tbxWGENfileName.Value)
    strWGENfileType = IIf(IsNull(Me.cbxWGENfileType.Value), ".xls", Me.cbxWGENfileType.Value)
    '----------------------------------------------------------------------------------------------
    
    'Export desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Calculating WGEN statistics... Please wait! This might take a while, grab a cup of coffee :)"
    funPause 1#
    funExportWGEN strWGENfileName, strWGENfileType
    '----------------------------------------------------------------------------------------------
    
    Exit Sub
    
Err_Report:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Me.tbxMessageBox.Value = "Error:" & Err.Number & " - " & Err.Description
    Exit Sub

End Sub
