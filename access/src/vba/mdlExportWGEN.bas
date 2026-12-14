Attribute VB_Name = "mdlExportWGEN"
Option Compare Database
Option Explicit

Public Function funExportWGEN(strFileName As String, strFileType As String)

    ' VARIABLES DECLARATION =======================================================================
    'General Variables
    Dim dbs As DAO.Database
    Dim strPath As String
    'Specific WGEN Variables
    Dim rstWGEN As DAO.Recordset
    'File Creation Variables
    Dim intProceedCheck As Integer
    Dim booProceedCheck As Boolean
    'NoData Database Check
    Dim booNoDataHMDcheck As Boolean
    Dim booNoDataPCPcheck As Boolean
    Dim booNoDataSLRcheck As Boolean
    Dim booNoDataTMPcheck As Boolean
    Dim booNoDataWNDcheck As Boolean
    'Array for the file names
    Dim strWGENaux(8) As String
    Dim i As Integer
    ' =============================================================================================
    
    
    
    ' GENERAL DEFINITIONS =========================================================================
    On Error GoTo Err_ExportWGEN
    
    Set dbs = CurrentDb()
    strPath = CurrentProject.Path
    
    'Auxiliary WGEN Queries
    strWGENaux(0) = ""
    strWGENaux(1) = "qryWGEN_Aux_01_PCP"
    strWGENaux(2) = "qryWGEN_Aux_02_PCP_day-1"
    strWGENaux(3) = "qryWGEN_Aux_03_GroupYearPCP"
    strWGENaux(4) = "qryWGEN_Aux_04_GroupMonthPCP"
    strWGENaux(5) = "qryWGEN_Aux_05_PCP-PCPDM"
    strWGENaux(6) = "qryWGEN_Aux_06_PCPSKW"
    strWGENaux(7) = "qryWGEN_Aux_07_PR_W-step1"
    strWGENaux(8) = "qryWGEN_Aux_08_PR_W"
    ' =============================================================================================
    
    
    
    ' CHECK IF WGEN FILE ALREADY EXISTS ===========================================================
    booProceedCheck = True
    If Dir(strPath & "\" & strFileName & strFileType) = "" Then
        booProceedCheck = True
    Else
        intProceedCheck = MsgBox("File " & strPath & strFileName & strFileType & " already exists!" & vbNewLine & _
                                 "Would you like to continue and overwrite it?", _
                                 vbYesNo, "Attention!")
        If (intProceedCheck = 1 Or intProceedCheck = 6) Then
            booProceedCheck = True
        Else
            booProceedCheck = False
        End If
    End If
    ' =============================================================================================
    
    
    
    ' CHECK IF ANY WEATHER VARIABLE IS EMPTY ======================================================
    ' Initialising the boolean variables
    booNoDataHMDcheck = False
    booNoDataPCPcheck = False
    booNoDataSLRcheck = False
    booNoDataTMPcheck = False
    booNoDataWNDcheck = False
    
    ' Checking if there are missing data
    If (DCount("*", "HMD") = 0) Then booNoDataHMDcheck = True
    If (DCount("*", "PCP") = 0) Then booNoDataPCPcheck = True
    If (DCount("*", "SLR") = 0) Then booNoDataSLRcheck = True
    If (DCount("*", "TMP") = 0) Then booNoDataTMPcheck = True
    If (DCount("*", "WND") = 0) Then booNoDataWNDcheck = True
    
    ' If so, apply the workaround fix to calculate WGEN
    DoCmd.SetWarnings False
    If (DCount("*", "HMD") = 0) Then
        MsgBox "Warning! Table HMD has no data." & vbNewLine & _
               "WGEN Statistics for this variable will be set to zero.", , "Warning!"
        DoCmd.OpenQuery "qryNoDataFix_HMD"
    End If
    If (DCount("*", "PCP") = 0) Then
        MsgBox "Warning! Table PCP has no data." & vbNewLine & _
               "WGEN Statistics for this variable will be set to zero.", , "Warning!"
        DoCmd.OpenQuery "qryNoDataFix_PCP"
    End If
    If (DCount("*", "SLR") = 0) Then
        MsgBox "Warning! Table SLR has no data." & vbNewLine & _
               "WGEN Statistics for this variable will be set to zero.", , "Warning!"
        DoCmd.OpenQuery "qryNoDataFix_SLR"
    End If
    If (DCount("*", "TMP") = 0) Then
        MsgBox "Warning! Table TMP has no data." & vbNewLine & _
               "WGEN Statistics for this variable will be set to zero.", , "Warning!"
        DoCmd.OpenQuery "qryNoDataFix_TMP"
    End If
    If (DCount("*", "WND") = 0) Then
        MsgBox "Warning! Table WND has no data." & vbNewLine & _
               "WGEN Statistics for this variable will be set to zero.", , "Warning!"
        DoCmd.OpenQuery "qryNoDataFix_WND"
    End If
    DoCmd.SetWarnings True
    ' =============================================================================================
    
    
    
    ' IF NOT, CALCULATE THE WGEN STATISTICS =======================================================
    If booProceedCheck = True Then
        
        ' Export the Auxiliary Queries as tables
        DoCmd.SetWarnings False
        For i = 1 To 8
            DoCmd.OpenQuery strWGENaux(i)
        Next i
        DoCmd.SetWarnings True
        
        ' Workaround bug 3066 where qryWGEN would become NULL
        DoCmd.DeleteObject acQuery, "qryWGEN"
        DoCmd.CopyObject , "qryWGEN", acQuery, "qryWGEN_BAK"
        
        ' Run the WGEN Query
        Select Case strFileType
            Case ".xls"
                DoCmd.OutputTo acOutputQuery, "qryWGEN", acFormatXLS, _
                               strPath & "\" & strFileName & strFileType, True
            Case ".xlsx"
                DoCmd.OutputTo acOutputQuery, "qryWGEN", acFormatXLSX, _
                               strPath & "\" & strFileName & strFileType, True
            Case ".csv"
                DoCmd.TransferText acExportDelim, , "qryWGEN", _
                                   strPath & "\" & strFileName & strFileType, True
            Case ".txt"
                DoCmd.OutputTo acOutputQuery, "qryWGEN", acFormatTXT, _
                               strPath & "\" & strFileName & strFileType, True
        End Select
        
        ' Removing the temporary tables and temporary folder
        For i = 1 To 8
            DoCmd.DeleteObject acTable, "tbl" & strWGENaux(i)
        Next i
        ' =========================================================================================
        
        
        
        ' IF ANY WEATHER VARIABLE WAS EMPTY, ERASE DUMMY DATA =====================================
        DoCmd.SetWarnings False
        If (booNoDataHMDcheck) Then dbs.Execute "DELETE * FROM HMD"
        If (booNoDataPCPcheck) Then dbs.Execute "DELETE * FROM PCP"
        If (booNoDataSLRcheck) Then dbs.Execute "DELETE * FROM SLR"
        If (booNoDataTMPcheck) Then dbs.Execute "DELETE * FROM TMP"
        If (booNoDataWNDcheck) Then dbs.Execute "DELETE * FROM WND"
        DoCmd.SetWarnings True
        ' =========================================================================================
        
        
        
        ' FINALISING THE SUBROUTINE ===============================================================
        Forms("frmWriteWGENtoFile").Controls("tbxMessageBox").Value = "Done! File " & strFileName & strFileType & " successfully saved."
        MsgBox "Done!" & vbNewLine & _
               "File created: " & strFileName & strFileType & "", , "Success!"
        ' =========================================================================================
    End If
    
    Set dbs = Nothing
    Exit Function
    
Err_ExportWGEN:
    Set dbs = Nothing
    If Err.Number = 3070 Then
        Forms("frmWriteWGENtoFile").Controls("tbxMessageBox").Value = "Not enough weather records or missing stations data. Please, review your database."
        MsgBox "Not enough weather records or missing stations data. Please, review your database." & vbNewLine & _
               "The calculation of WGEN statistics is terminating.", , "Error message!"
    Else
        Forms("frmWriteWGENtoFile").Controls("tbxMessageBox").Value = "Error: " & Err.Number & " - " & Err.Description
        MsgBox "Error: " & Err.Number & " - " & Err.Description, , "Error message!"
    End If
    Exit Function

End Function
