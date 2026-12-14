Attribute VB_Name = "Form_frmHome"
Attribute VB_Base = "0{C0C0BD47-5DD7-4E98-B4FC-B1EB78B3B17A}"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = True
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = False
Attribute VB_TemplateDerived = False
Attribute VB_Customizable = False
Option Explicit
Option Compare Database

Private Sub Form_Open(Cancel As Integer)
    
    'Update table links ---------------------------------------------------------------------------
    Call subRemoveTempTables
    Call subUpdateTableLinks
    '----------------------------------------------------------------------------------------------
    
End Sub

Private Sub Form_Close()
    
    'Closing operations ---------------------------------------------------------------------------
    Me.tbxMessageBox.Value = "Closing the database connections. This could take a while."
    funPause 1#
    Call subCompactRepairDatabase(CurrentProject.Path & "/Tables", "WeatherDatabase_be.accdb")
    Call subRemoveTempTables
    Me.tbxMessageBox.Value = "Done!"
    DoCmd.Quit
    '----------------------------------------------------------------------------------------------
    
End Sub
