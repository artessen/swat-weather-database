Attribute VB_Name = "mdlPause"
Option Compare Database
Option Explicit

Public Function funPause(dblNumberOfSeconds As Double)
    
    Dim varPauseTime As Variant
    Dim varStart As Variant
    
    On Error GoTo Err_Pause
    
    varPauseTime = dblNumberOfSeconds
    varStart = Timer
    
    Do While Timer < (varStart + varPauseTime)
        DoEvents
    Loop
    
    Exit Function
    
Err_Pause:
    MsgBox "Error:" & Err.Number & " - " & Err.Description
    Exit Function
    
End Function
