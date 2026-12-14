Attribute VB_Name = "mdlConsolidateSWATWeatherDatabase"
Option Compare Database
Option Explicit

Public Function funConsolidateSWATWeatherDatabase(strTable As String, strSWATversion As String)

    ' VARIABLES DECLARATION =======================================================================
    'General Variables
    Dim dbs As DAO.Database
    Dim strPath As String
    'Specific Weather Station Variables
    Dim rstStations As DAO.Recordset
    Dim intStationsCount As Long
    Dim i As Long
    Dim rstWeatherData As DAO.Recordset
    Dim intWeatherDataCount As Long
    Dim j As Long
    Dim fso As New FileSystemObject
    Dim oFile As TextStream
    Dim strStationCode As String
    Dim strStationName As String
    Dim datInitialDate As Date
    Dim strYear As String
    Dim strMonth As String
    Dim strDay As String
    'Folder Creation Variables
    Dim strFolderPath As String
    Dim intProceedCheck As Integer
    Dim booProceedCheck As Boolean
    ' =============================================================================================
    
    
    
    ' GENERAL DEFINITIONS =========================================================================
    On Error GoTo Err_ConsolidateSWATWeatherDatabase
    
    Set dbs = CurrentDb()
    strPath = CurrentProject.Path
    ' =============================================================================================
    
    
    
    ' CHECK IF FOLDER TO STORE FILES ALREADY EXISTS ===============================================
    booProceedCheck = True
    strFolderPath = strPath & "\" & strTable
    If Len(Dir(strFolderPath, vbDirectory)) = 0 Then
        MkDir strFolderPath
    Else
        intProceedCheck = MsgBox("Folder " & strFolderPath & " already exists!" & vbNewLine & _
                                 "Would you like to continue?" & vbNewLine & _
                                 "If so, any file inside this folder will be completely overwritten.", _
                                 vbYesNo, "Attention!")
        If (intProceedCheck = 1 Or intProceedCheck = 6) Then
            booProceedCheck = True
        Else
            booProceedCheck = False
        End If
    End If
    ' =============================================================================================
    
    
    If booProceedCheck = True Then
        ' CREATES THE STATIONS .txt FILE ==========================================================
        If strSWATversion = "2009" Then
            DoCmd.TransferText acExportDelim, "Stations-txt_2009", _
                               "qryStations" & strTable & "_" & strSWATversion, _
                               strPath & "\" & strTable & "\St" & strTable & ".txt", True
        ElseIf strSWATversion = "2012" Then
            DoCmd.TransferText acExportDelim, "Stations-txt", _
                               "qryStations" & strTable & "_" & strSWATversion, _
                               strPath & "\" & strTable & "\St" & strTable & ".txt", True
        End If
        ' =========================================================================================
        
        
        
        ' CREATES THE SPECIFIC WEATHER STATION INFO .txt FILES ====================================
        'Reads which station to process, gets the initial date and loop through all the stations
        Set rstStations = dbs.OpenRecordset("qryStations" & strTable & "_" & strSWATversion)
        rstStations.MoveLast
        intStationsCount = rstStations.RecordCount
        rstStations.Sort = "ID"
        rstStations.MoveFirst
        For i = 1 To intStationsCount
            strStationCode = rstStations!ID
            strStationName = rstStations!Name
            datInitialDate = DMin("[Date]", "qryFilter" & strTable, "[Station] = '" & strStationCode & "'")
            
            'Creates the .txt specific file and its header
            Set oFile = fso.CreateTextFile(strPath & "\" & strTable & "\" & strStationName & ".txt", True)
            If strSWATversion = "2009" Then
                If (strTable = "TMP") Then
                    oFile.WriteLine "DATE" & "," & "MAX" & "," & "MIN"
                Else
                    oFile.WriteLine "DATE" & "," & strTable
                End If
            ElseIf strSWATversion = "2012" Then
                strYear = CStr(Year(datInitialDate))
                strMonth = IIf(Month(datInitialDate) < 10, "0" & CStr(Month(datInitialDate)), CStr(Month(datInitialDate)))
                strDay = IIf(Day(datInitialDate) < 10, "0" & CStr(Day(datInitialDate)), CStr(Day(datInitialDate)))
                oFile.WriteLine strYear & strMonth & strDay
            End If
            
            'Loop through the data and save it to the .txt file
            Set rstWeatherData = dbs.OpenRecordset("qryFilter" & strTable)
            rstWeatherData.Filter = "[Station] = '" & strStationCode & "'"
            Set rstWeatherData = rstWeatherData.OpenRecordset
            rstWeatherData.MoveLast
            intWeatherDataCount = rstWeatherData.RecordCount
            rstWeatherData.MoveFirst
            If strSWATversion = "2009" Then
                If (strTable = "TMP") Then
                    For j = 1 To intWeatherDataCount
                        oFile.WriteLine CDate(rstWeatherData("Date").Value) & "," & _
                                        CDbl(rstWeatherData("TMPmax").Value) & "," & _
                                        CDbl(rstWeatherData("TMPmin").Value)
                        rstWeatherData.MoveNext
                    Next j
                Else
                    For j = 1 To intWeatherDataCount
                        oFile.WriteLine CDate(rstWeatherData("Date").Value) & "," & _
                                        CDbl(rstWeatherData(strTable).Value)
                        rstWeatherData.MoveNext
                    Next j
                End If
            ElseIf strSWATversion = "2012" Then
                If (strTable = "TMP") Then
                    For j = 1 To intWeatherDataCount
                        oFile.WriteLine CDbl(rstWeatherData("TMPmax").Value) & "," & _
                                        CDbl(rstWeatherData("TMPmin").Value)
                        rstWeatherData.MoveNext
                    Next j
                Else
                    For j = 1 To intWeatherDataCount
                        oFile.WriteLine CDbl(rstWeatherData(strTable).Value)
                        rstWeatherData.MoveNext
                    Next j
                End If
            End If
            
            'Close the opened weather station and go to the next one
            rstWeatherData.Close
            oFile.Close
            Set oFile = Nothing
            rstStations.MoveNext
        Next i
        rstStations.Close
        ' =========================================================================================
        
        
        
        ' FINALISING THE SUBROUTINE ===============================================================
        Forms("frmWriteArcSWATWeatherData").Controls("tbxMessageBox").Value = "Done!"
        MsgBox "Done!" & vbNewLine & _
               "Files created: " & vbNewLine & _
               "1 summary stations file named 'St" & strTable & "' and " & vbNewLine & _
               CStr(intStationsCount) & " weather station data files.", , "Success!"
        Set fso = Nothing
        ' =========================================================================================
    End If
    
    Set dbs = Nothing
    Exit Function
    
Err_ConsolidateSWATWeatherDatabase:
    Set dbs = Nothing
    Set oFile = Nothing
    Set fso = Nothing
    If Err.Number = 3021 Then
        Forms("frmWriteArcSWATWeatherData").Controls("tbxMessageBox").Value = "No " & strTable & " record found. Please, review your Stations and " & strTable & " database."
        MsgBox "No " & strTable & " record found. Please, review your Stations and " & strTable & " database." & vbNewLine & _
               "Writing " & strTable & " to .txt files is terminating.", , "Error message!"
    Else
        Forms("frmWriteArcSWATWeatherData").Controls("tbxMessageBox").Value = "Error: " & Err.Number & " - " & Err.Description
        MsgBox "Error: " & Err.Number & " - " & Err.Description, , "Error message!"
    End If
    Exit Function

End Function
