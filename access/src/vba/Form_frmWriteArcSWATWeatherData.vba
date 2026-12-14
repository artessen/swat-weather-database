Attribute VB_Name = "Form_frmWriteArcSWATWeatherData"
Attribute VB_Base = "0{3A645BE6-435C-4A41-AB5B-78F15CC30004}"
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
    Me.tbxMessageBox.Value = "Hello! Please select the desired SWAT Version and Weather Data to be written."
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

Private Sub cmdGenerateData_Click()

    'Get relevant information ---------------------------------------------------------------------
    Dim strWeatherData As String
    Dim strArcSWATversion As String
    On Error GoTo Err_Report
    strWeatherData = Me.cbxWeatherData.Value
    strArcSWATversion = Me.cbxSWATversion.Value
    '----------------------------------------------------------------------------------------------
    
    'Export desired report configuration ----------------------------------------------------------
    Me.tbxMessageBox.Value = "Generating files... Please wait!"
    funConsolidateSWATWeatherDatabase strWeatherData, strArcSWATversion
    '----------------------------------------------------------------------------------------------
    
    Exit Sub
    
Err_Report:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Me.tbxMessageBox.Value = "Error:" & Err.Number & " - " & Err.Description
    Exit Sub

End Sub
