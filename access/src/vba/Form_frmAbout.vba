Attribute VB_Name = "Form_frmAbout"
Attribute VB_Base = "0{66849C68-8EEF-4479-8364-3395681E581F}"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = True
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
Attribute VB_TemplateDerived = False
Attribute VB_Customizable = False
Option Explicit
Option Compare Database

Private Sub Form_Load()

    'Maximise Window ------------------------------------------------------------------------------
    'DoCmd.Maximize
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

Private Sub cmdManual_Click()

    'Open file ------------------------------------------------------------------------------------
    Call subOpenExternalFile("Documentation", "WeatherDatabase-QuickGuide.pdf")
    '----------------------------------------------------------------------------------------------

End Sub

Private Sub cmdSWATDocumentationInputOutput_Click()
    
    'Open file ------------------------------------------------------------------------------------
    Call subOpenExternalFile("Documentation", "SWAT-IO-Documentation-2012.pdf")
    '----------------------------------------------------------------------------------------------

End Sub

Private Sub cmdSWATDocumentationTheoretical_Click()
    
    'Open file ------------------------------------------------------------------------------------
    Call subOpenExternalFile("Documentation", "SWAT Theoretical Documentation.pdf")
    '----------------------------------------------------------------------------------------------
    
End Sub

Private Sub cmdSWATDocumentationArcSWAT_Click()
    
    'Open file ------------------------------------------------------------------------------------
    Call subOpenExternalFile("Documentation", "ArcSWAT_Documentation_2012.pdf")
    '----------------------------------------------------------------------------------------------
    
End Sub

Private Sub lblVersion_Click()
    
    'Open file ------------------------------------------------------------------------------------
    Call subOpenExternalFile("Documentation", "Versions.txt")
    '----------------------------------------------------------------------------------------------
    
End Sub

Private Sub subOpenExternalFile(strFolderName As String, strFileName As String)

    DoCmd.SetWarnings False
    
    'Get current folder ---------------------------------------------------------------------------
    On Error GoTo Err_OpenFile
    Dim strCurrentPath As String
    strCurrentPath = CurrentProject.Path
    '----------------------------------------------------------------------------------------------
    
    'Open file ------------------------------------------------------------------------------------
    Application.FollowHyperlink strCurrentPath & "\" & strFolderName & "\" & strFileName
    '----------------------------------------------------------------------------------------------

    DoCmd.SetWarnings True
    
Exit Sub

Err_OpenFile:
    DoCmd.SetWarnings True
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Exit Sub

End Sub
