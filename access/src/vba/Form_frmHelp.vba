Attribute VB_Name = "Form_frmHelp"
Attribute VB_Base = "0{130400B7-6A11-44D6-B165-C022F1ADA0E1}"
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
    'Call subOpenExternalFile("Documentation", "SWAT-IO-Documentation-2012.pdf")
    Call subOpenExternalLink("http://swat.tamu.edu/media/69296/SWAT-IO-Documentation-2012.pdf")
    '----------------------------------------------------------------------------------------------

End Sub

Private Sub cmdSWATDocumentationTheoretical_Click()
    
    'Open file ------------------------------------------------------------------------------------
    'Call subOpenExternalFile("Documentation", "SWAT Theoretical Documentation.pdf")
    Call subOpenExternalLink("http://swat.tamu.edu/media/99192/swat2009-theory.pdf")
    '----------------------------------------------------------------------------------------------
    
End Sub

Private Sub cmdSWATDocumentationArcSWAT_Click()
    
    'Open file ------------------------------------------------------------------------------------
    'Call subOpenExternalFile("Documentation", "ArcSWAT_Documentation_2012.pdf")
    Call subOpenExternalLink("http://swat.tamu.edu/software/arcswat/")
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

Private Sub subOpenExternalLink(strLink As String)

    DoCmd.SetWarnings False
    
    'Open link ------------------------------------------------------------------------------------
    On Error GoTo Err_OpenLink
    Application.FollowHyperlink strLink
    '----------------------------------------------------------------------------------------------

    DoCmd.SetWarnings True
    
Exit Sub

Err_OpenLink:
    DoCmd.SetWarnings True
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Exit Sub

End Sub
