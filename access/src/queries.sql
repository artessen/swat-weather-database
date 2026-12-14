
-- ===== qryCrossHMD
-- 6
-- params: [StationName]
SELECT
  HMD.Date,
  tblStations.[Station Name],
  Avg(HMD.HMD) AS [AvgOfHMD]
FROM HMD, tblStations
JOIN tblStations -> HMD (flag 1) ON tblStations.[Station Code] = HMD.Station
WHERE (((tblStations.[Station Name]) Like IIf(IsNull([StationName]),"*",[StationName])))
GROUP BY HMD.Date, tblStations.[Station Name]
ORDER BY HMD.Date

-- ===== qryCrossPCP
-- 6
-- params: [StationName]
SELECT
  PCP.Date,
  tblStations.[Station Name],
  Avg(PCP.PCP) AS [AvgOfPCP]
FROM PCP, tblStations
JOIN tblStations -> PCP (flag 1) ON tblStations.[Station Code] = PCP.Station
WHERE (((tblStations.[Station Name]) Like IIf(IsNull([StationName]),"*",[StationName])))
GROUP BY PCP.Date, tblStations.[Station Name]
ORDER BY PCP.Date

-- ===== qryCrossSLR
-- 6
-- params: [StationName]
SELECT
  SLR.Date,
  tblStations.[Station Name],
  Avg(SLR.SLR) AS [AvgOfSLR]
FROM SLR, tblStations
JOIN tblStations -> SLR (flag 1) ON tblStations.[Station Code] = SLR.Station
WHERE (((tblStations.[Station Name]) Like IIf(IsNull([StationName]),"*",[StationName])))
GROUP BY SLR.Date, tblStations.[Station Name]
ORDER BY SLR.Date

-- ===== qryCrossTMPmax
-- 6
-- params: [StationName]
SELECT
  TMP.Date,
  tblStations.[Station Name],
  Avg(TMP.TMPmax) AS [AvgOfTMPmax]
FROM TMP, tblStations
JOIN tblStations -> TMP (flag 1) ON tblStations.[Station Code] = TMP.Station
WHERE (((tblStations.[Station Name]) Like IIf(IsNull([StationName]),"*",[StationName])))
GROUP BY TMP.Date, tblStations.[Station Name]
ORDER BY TMP.Date

-- ===== qryCrossTMPmin
-- 6
-- params: [StationName]
SELECT
  TMP.Date,
  tblStations.[Station Name],
  Avg(TMP.TMPmin) AS [AvgOfTMPmin]
FROM TMP, tblStations
JOIN tblStations -> TMP (flag 1) ON tblStations.[Station Code] = TMP.Station
WHERE (((tblStations.[Station Name]) Like IIf(IsNull([StationName]),"*",[StationName])))
GROUP BY TMP.Date, tblStations.[Station Name]
ORDER BY TMP.Date

-- ===== qryCrossWND
-- 6
-- params: [StationName]
SELECT
  WND.Date,
  tblStations.[Station Name],
  Avg(WND.WND) AS [AvgOfWND]
FROM WND, tblStations
JOIN tblStations -> WND (flag 1) ON tblStations.[Station Code] = WND.Station
WHERE (((tblStations.[Station Name]) Like IIf(IsNull([StationName]),"*",[StationName])))
GROUP BY WND.Date, tblStations.[Station Name]
ORDER BY WND.Date

-- ===== qryFilterHMD
-- 1
SELECT
  HMD.Date,
  HMD.Station,
  HMD.HMD
FROM HMD
ORDER BY HMD.Date, HMD.Station

-- ===== qryFilterPCP
-- 1
SELECT
  PCP.Date,
  PCP.Station,
  PCP.PCP
FROM PCP
ORDER BY PCP.Date, PCP.Station

-- ===== qryFilterSLR
-- 1
SELECT
  SLR.Date,
  SLR.Station,
  SLR.SLR
FROM SLR
ORDER BY SLR.Date, SLR.Station

-- ===== qryFilterTMP
-- 1
SELECT
  TMP.Date,
  TMP.Station,
  TMP.TMPmax,
  TMP.TMPmin
FROM TMP
ORDER BY TMP.Date, TMP.Station

-- ===== qryFilterWND
-- 1
SELECT
  WND.Date,
  WND.Station,
  WND.WND
FROM WND
ORDER BY WND.Date, WND.Station

-- ===== qryNoDataFix_HMD
-- 3
SELECT
  tblNoData.DATES,
  tblStations.[Station Code],
  tblNoData.VALUES
FROM tblStations, tblNoData

-- ===== qryNoDataFix_PCP
-- 3
SELECT
  tblNoData.DATES,
  tblStations.[Station Code],
  tblNoData.VALUES
FROM tblStations, tblNoData

-- ===== qryNoDataFix_SLR
-- 3
SELECT
  tblNoData.DATES,
  tblStations.[Station Code],
  tblNoData.VALUES
FROM tblStations, tblNoData

-- ===== qryNoDataFix_TMP
-- 3
SELECT
  tblNoData.DATES,
  tblStations.[Station Code],
  tblNoData.VALUES,
  tblNoData.VALUES
FROM tblStations, tblNoData

-- ===== qryNoDataFix_WND
-- 3
SELECT
  tblNoData.DATES,
  tblStations.[Station Code],
  tblNoData.VALUES
FROM tblStations, tblNoData

-- ===== qryStationsHMD_2009
-- 1
SELECT
  tblStations.[Station Code] AS [ID],
  CStr(tblStations![Station Name] & "_HMD") AS [NAME],
  CStr(tblStations![Longitude]) AS [XPR],
  CStr(tblStations![Latitude]) AS [YPR],
  tblStations.Elevation AS [ELEVATION]
FROM tblStations, HMD
JOIN tblStations -> HMD (flag 1) ON tblStations.[Station Code] = HMD.Station
GROUP BY tblStations.[Station Code], CStr(tblStations![Station Name] & "_HMD"), CStr(tblStations![Longitude]), CStr(tblStations![Latitude]), tblStations.Elevation

-- ===== qryStationsHMD_2012
-- 1
SELECT
  tblStations.[Station Code] AS [ID],
  CStr(tblStations![Station Name] & "_HMD") AS [NAME],
  CStr(tblStations![Latitude]) AS [LAT],
  CStr(tblStations![Longitude]) AS [LONG],
  tblStations.Elevation AS [ELEVATION]
FROM tblStations, HMD
JOIN tblStations -> HMD (flag 1) ON tblStations.[Station Code] = HMD.Station
GROUP BY tblStations.[Station Code], CStr(tblStations![Station Name] & "_HMD"), CStr(tblStations![Latitude]), CStr(tblStations![Longitude]), tblStations.Elevation

-- ===== qryStationsPCP_2009
-- 1
SELECT
  tblStations.[Station Code] AS [ID],
  CStr(tblStations![Station Name] & "_PCP") AS [NAME],
  CStr([tblStations]![Longitude]) AS [XPR],
  CStr([tblStations]![Latitude]) AS [YPR],
  tblStations.Elevation AS [ELEVATION]
FROM tblStations, PCP
JOIN tblStations -> PCP (flag 1) ON tblStations.[Station Code] = PCP.Station
GROUP BY tblStations.[Station Code], CStr(tblStations![Station Name] & "_PCP"), CStr([tblStations]![Longitude]), CStr([tblStations]![Latitude]), tblStations.Elevation

-- ===== qryStationsPCP_2012
-- 1
SELECT
  tblStations.[Station Code] AS [ID],
  CStr(tblStations![Station Name] & "_PCP") AS [NAME],
  CStr([tblStations]![Latitude]) AS [LAT],
  CStr([tblStations]![Longitude]) AS [LONG],
  tblStations.Elevation AS [ELEVATION]
FROM tblStations, PCP
JOIN tblStations -> PCP (flag 1) ON tblStations.[Station Code] = PCP.Station
GROUP BY tblStations.[Station Code], CStr(tblStations![Station Name] & "_PCP"), CStr([tblStations]![Latitude]), CStr([tblStations]![Longitude]), tblStations.Elevation

-- ===== qryStationsSLR_2009
-- 1
SELECT
  tblStations.[Station Code] AS [ID],
  CStr(tblStations![Station Name] & "_SLR") AS [NAME],
  CStr([tblStations]![Longitude]) AS [XPR],
  CStr([tblStations]![Latitude]) AS [YPR],
  tblStations.Elevation AS [ELEVATION]
FROM tblStations, SLR
JOIN tblStations -> SLR (flag 1) ON tblStations.[Station Code] = SLR.Station
GROUP BY tblStations.[Station Code], CStr(tblStations![Station Name] & "_SLR"), CStr([tblStations]![Longitude]), CStr([tblStations]![Latitude]), tblStations.Elevation

-- ===== qryStationsSLR_2012
-- 1
SELECT
  tblStations.[Station Code] AS [ID],
  CStr(tblStations![Station Name] & "_SLR") AS [NAME],
  CStr([tblStations]![Latitude]) AS [LAT],
  CStr([tblStations]![Longitude]) AS [LONG],
  tblStations.Elevation AS [ELEVATION]
FROM tblStations, SLR
JOIN tblStations -> SLR (flag 1) ON tblStations.[Station Code] = SLR.Station
GROUP BY tblStations.[Station Code], CStr(tblStations![Station Name] & "_SLR"), CStr([tblStations]![Latitude]), CStr([tblStations]![Longitude]), tblStations.Elevation

-- ===== qryStationsTMP_2009
-- 1
SELECT
  tblStations.[Station Code] AS [ID],
  CStr(tblStations![Station Name] & "_TMP") AS [NAME],
  CStr([tblStations]![Longitude]) AS [XPR],
  CStr([tblStations]![Latitude]) AS [YPR],
  tblStations.Elevation AS [ELEVATION]
FROM tblStations, TMP
JOIN tblStations -> TMP (flag 1) ON tblStations.[Station Code] = TMP.Station
GROUP BY tblStations.[Station Code], CStr(tblStations![Station Name] & "_TMP"), CStr([tblStations]![Longitude]), CStr([tblStations]![Latitude]), tblStations.Elevation

-- ===== qryStationsTMP_2012
-- 1
SELECT
  tblStations.[Station Code] AS [ID],
  CStr(tblStations![Station Name] & "_TMP") AS [NAME],
  CStr([tblStations]![Latitude]) AS [LAT],
  CStr([tblStations]![Longitude]) AS [LONG],
  tblStations.Elevation AS [ELEVATION]
FROM tblStations, TMP
JOIN tblStations -> TMP (flag 1) ON tblStations.[Station Code] = TMP.Station
GROUP BY tblStations.[Station Code], CStr(tblStations![Station Name] & "_TMP"), CStr([tblStations]![Latitude]), CStr([tblStations]![Longitude]), tblStations.Elevation

-- ===== qryStationsWND_2009
-- 1
SELECT
  tblStations.[Station Code] AS [ID],
  CStr(tblStations![Station Name] & "_WND") AS [NAME],
  CStr([tblStations]![Longitude]) AS [XPR],
  CStr([tblStations]![Latitude]) AS [YPR],
  tblStations.Elevation AS [ELEVATION]
FROM tblStations, WND
JOIN tblStations -> WND (flag 1) ON tblStations.[Station Code] = WND.Station
GROUP BY tblStations.[Station Code], CStr(tblStations![Station Name] & "_WND"), CStr([tblStations]![Longitude]), CStr([tblStations]![Latitude]), tblStations.Elevation

-- ===== qryStationsWND_2012
-- 1
SELECT
  tblStations.[Station Code] AS [ID],
  CStr(tblStations![Station Name] & "_WND") AS [NAME],
  CStr([tblStations]![Latitude]) AS [LAT],
  CStr([tblStations]![Longitude]) AS [LONG],
  tblStations.Elevation AS [ELEVATION]
FROM tblStations, WND
JOIN tblStations -> WND (flag 1) ON tblStations.[Station Code] = WND.Station
GROUP BY tblStations.[Station Code], CStr(tblStations![Station Name] & "_WND"), CStr([tblStations]![Latitude]), CStr([tblStations]![Longitude]), tblStations.Elevation

-- ===== qryUpdateHMD
-- 4
SELECT
  [tmpHMD]![HMD]
FROM tmpHMD, HMD
JOIN tmpHMD -> HMD (flag 1) ON tmpHMD.Date = HMD.Date
JOIN tmpHMD -> HMD (flag 1) ON tmpHMD.Station = HMD.Station

-- ===== qryUpdatePCP
-- 4
SELECT
  [tmpPCP]![PCP]
FROM tmpPCP, PCP
JOIN tmpPCP -> PCP (flag 1) ON tmpPCP.Date = PCP.Date
JOIN tmpPCP -> PCP (flag 1) ON tmpPCP.Station = PCP.Station

-- ===== qryUpdateSLR
-- 4
SELECT
  [tmpSLR]![SLR]
FROM tmpSLR, SLR
JOIN tmpSLR -> SLR (flag 1) ON tmpSLR.Date = SLR.Date
JOIN tmpSLR -> SLR (flag 1) ON tmpSLR.Station = SLR.Station

-- ===== qryUpdateStations
-- 4
SELECT
  [tmptblStations]![Station Name],
  [tmptblStations]![Station Description],
  [tmptblStations]![Elevation],
  [tmptblStations]![Longitude],
  [tmptblStations]![Latitude],
  [tmptblStations]![Other Information]
FROM tmptblStations, tblStations
JOIN tmptblStations -> tblStations (flag 1) ON tmptblStations.[Station Code] = tblStations.[Station Code]

-- ===== qryUpdateTMP
-- 4
SELECT
  [tmpTMP]![TMPmax],
  [tmpTMP]![TMPmin]
FROM tmpTMP, TMP
JOIN tmpTMP -> TMP (flag 1) ON tmpTMP.Date = TMP.Date
JOIN tmpTMP -> TMP (flag 1) ON tmpTMP.Station = TMP.Station

-- ===== qryUpdateWND
-- 4
SELECT
  [tmpWND]![WND]
FROM tmpWND, WND
JOIN tmpWND -> WND (flag 1) ON tmpWND.Date = WND.Date
JOIN tmpWND -> WND (flag 1) ON tmpWND.Station = WND.Station

-- ===== qryWGEN
-- None
SELECT
  qryWGEN_03_TMPSTDMX.TMPSTDMX10,
  qryWGEN_03_TMPSTDMX.TMPSTDMX3,
  qryWGEN_03_TMPSTDMX.TMPSTDMX4,
  qryWGEN_03_TMPSTDMX.TMPSTDMX5,
  qryWGEN_03_TMPSTDMX.TMPSTDMX6,
  qryWGEN_03_TMPSTDMX.TMPSTDMX7,
  qryWGEN_03_TMPSTDMX.TMPSTDMX8,
  qryWGEN_03_TMPSTDMX.TMPSTDMX9,
  qryWGEN_03_TMPSTDMX.TMPSTDMX11,
  qryWGEN_03_TMPSTDMX.TMPSTDMX12,
  qryWGEN_04_TMPSTDMN.TMPSTDMN1,
  qryWGEN_04_TMPSTDMN.TMPSTDMN2,
  qryWGEN_04_TMPSTDMN.TMPSTDMN3,
  qryWGEN_04_TMPSTDMN.TMPSTDMN4,
  qryWGEN_04_TMPSTDMN.TMPSTDMN5,
  qryWGEN_04_TMPSTDMN.TMPSTDMN6,
  qryWGEN_04_TMPSTDMN.TMPSTDMN7,
  qryWGEN_04_TMPSTDMN.TMPSTDMN8,
  qryWGEN_04_TMPSTDMN.TMPSTDMN9,
  qryWGEN_04_TMPSTDMN.TMPSTDMN10,
  qryWGEN_04_TMPSTDMN.TMPSTDMN11,
  qryWGEN_04_TMPSTDMN.TMPSTDMN12,
  qryWGEN_05_PCPMM.PCPMM1,
  qryWGEN_05_PCPMM.PCPMM2,
  qryWGEN_05_PCPMM.PCPMM3,
  qryWGEN_05_PCPMM.PCPMM4,
  qryWGEN_05_PCPMM.PCPMM5,
  qryWGEN_05_PCPMM.PCPMM6,
  qryWGEN_05_PCPMM.PCPMM7,
  qryWGEN_05_PCPMM.PCPMM8,
  qryWGEN_05_PCPMM.PCPMM9,
  qryWGEN_05_PCPMM.PCPMM10,
  qryWGEN_05_PCPMM.PCPMM11,
  qryWGEN_05_PCPMM.PCPMM12,
  qryWGEN_06_PCPSTD.PCPSTD1,
  qryWGEN_06_PCPSTD.PCPSTD2,
  qryWGEN_06_PCPSTD.PCPSTD3,
  qryWGEN_06_PCPSTD.PCPSTD4,
  qryWGEN_06_PCPSTD.PCPSTD5,
  qryWGEN_06_PCPSTD.PCPSTD6,
  qryWGEN_06_PCPSTD.PCPSTD7,
  qryWGEN_06_PCPSTD.PCPSTD8,
  qryWGEN_06_PCPSTD.PCPSTD9,
  qryWGEN_06_PCPSTD.PCPSTD10,
  qryWGEN_06_PCPSTD.PCPSTD11,
  qryWGEN_06_PCPSTD.PCPSTD12,
  qryWGEN_07_PCPSKW.PCPSKW1,
  qryWGEN_07_PCPSKW.PCPSKW2,
  qryWGEN_07_PCPSKW.PCPSKW3,
  qryWGEN_07_PCPSKW.PCPSKW4,
  qryWGEN_07_PCPSKW.PCPSKW5,
  qryWGEN_07_PCPSKW.PCPSKW6,
  qryWGEN_07_PCPSKW.PCPSKW7,
  qryWGEN_07_PCPSKW.PCPSKW8,
  qryWGEN_07_PCPSKW.PCPSKW9,
  qryWGEN_07_PCPSKW.PCPSKW10,
  qryWGEN_07_PCPSKW.PCPSKW11,
  qryWGEN_07_PCPSKW.PCPSKW12,
  qryWGEN_08_PR_W1.PR_W1_1,
  qryWGEN_08_PR_W1.PR_W1_2,
  qryWGEN_08_PR_W1.PR_W1_3,
  qryWGEN_01_TMPMX.TMPMX5,
  qryWGEN_01_TMPMX.TMPMX8,
  qryWGEN_01_TMPMX.TMPMX4,
  tblStations.[Station Name] AS [STATION],
  tblStations.Latitude AS [WLATITUDE],
  tblStations.Longitude AS [WLONGITUDE],
  tblStations.Elevation AS [WELEV],
  10 AS [RAIN_YRS],
  qryWGEN_01_TMPMX.TMPMX1,
  qryWGEN_01_TMPMX.TMPMX2,
  qryWGEN_01_TMPMX.TMPMX3,
  qryWGEN_01_TMPMX.TMPMX6,
  qryWGEN_01_TMPMX.TMPMX7,
  qryWGEN_01_TMPMX.TMPMX9,
  qryWGEN_01_TMPMX.TMPMX10,
  qryWGEN_01_TMPMX.TMPMX11,
  qryWGEN_01_TMPMX.TMPMX12,
  qryWGEN_02_TMPMN.TMPMN1,
  qryWGEN_02_TMPMN.TMPMN2,
  qryWGEN_02_TMPMN.TMPMN3,
  qryWGEN_02_TMPMN.TMPMN4,
  qryWGEN_02_TMPMN.TMPMN5,
  qryWGEN_02_TMPMN.TMPMN6,
  qryWGEN_02_TMPMN.TMPMN7,
  qryWGEN_02_TMPMN.TMPMN8,
  qryWGEN_02_TMPMN.TMPMN9,
  qryWGEN_02_TMPMN.TMPMN10,
  qryWGEN_02_TMPMN.TMPMN11,
  qryWGEN_02_TMPMN.TMPMN12,
  qryWGEN_03_TMPSTDMX.TMPSTDMX1,
  qryWGEN_03_TMPSTDMX.TMPSTDMX2,
  qryWGEN_11_RAINHHMX.RAINHHMX2,
  qryWGEN_11_RAINHHMX.RAINHHMX3,
  qryWGEN_11_RAINHHMX.RAINHHMX4,
  qryWGEN_11_RAINHHMX.RAINHHMX5,
  qryWGEN_11_RAINHHMX.RAINHHMX6,
  qryWGEN_11_RAINHHMX.RAINHHMX7,
  qryWGEN_11_RAINHHMX.RAINHHMX8,
  qryWGEN_11_RAINHHMX.RAINHHMX9,
  qryWGEN_11_RAINHHMX.RAINHHMX10,
  qryWGEN_11_RAINHHMX.RAINHHMX11,
  qryWGEN_11_RAINHHMX.RAINHHMX12,
  qryWGEN_12_SOLARAV.SOLARAV1,
  qryWGEN_12_SOLARAV.SOLARAV2,
  qryWGEN_12_SOLARAV.SOLARAV3,
  qryWGEN_12_SOLARAV.SOLARAV4,
  qryWGEN_12_SOLARAV.SOLARAV5,
  qryWGEN_12_SOLARAV.SOLARAV6,
  qryWGEN_12_SOLARAV.SOLARAV7,
  qryWGEN_12_SOLARAV.SOLARAV8,
  qryWGEN_12_SOLARAV.SOLARAV9,
  qryWGEN_12_SOLARAV.SOLARAV10,
  qryWGEN_12_SOLARAV.SOLARAV11,
  qryWGEN_12_SOLARAV.SOLARAV12,
  qryWGEN_13_DEWPT.DEWPT1,
  qryWGEN_13_DEWPT.DEWPT2,
  qryWGEN_13_DEWPT.DEWPT3,
  qryWGEN_13_DEWPT.DEWPT4,
  qryWGEN_13_DEWPT.DEWPT5,
  qryWGEN_13_DEWPT.DEWPT6,
  qryWGEN_13_DEWPT.DEWPT7,
  qryWGEN_13_DEWPT.DEWPT8,
  qryWGEN_13_DEWPT.DEWPT9,
  qryWGEN_13_DEWPT.DEWPT10,
  qryWGEN_13_DEWPT.DEWPT11,
  qryWGEN_13_DEWPT.DEWPT12,
  qryWGEN_14_WNDAV.WNDAV1,
  qryWGEN_14_WNDAV.WNDAV2,
  qryWGEN_14_WNDAV.WNDAV3,
  qryWGEN_14_WNDAV.WNDAV4,
  qryWGEN_14_WNDAV.WNDAV5,
  qryWGEN_14_WNDAV.WNDAV6,
  qryWGEN_14_WNDAV.WNDAV7,
  qryWGEN_14_WNDAV.WNDAV8,
  qryWGEN_14_WNDAV.WNDAV9,
  qryWGEN_14_WNDAV.WNDAV10,
  qryWGEN_14_WNDAV.WNDAV11,
  qryWGEN_14_WNDAV.WNDAV12,
  qryWGEN_08_PR_W1.PR_W1_4,
  qryWGEN_08_PR_W1.PR_W1_5,
  qryWGEN_08_PR_W1.PR_W1_6,
  qryWGEN_08_PR_W1.PR_W1_7,
  qryWGEN_08_PR_W1.PR_W1_8,
  qryWGEN_08_PR_W1.PR_W1_9,
  qryWGEN_08_PR_W1.PR_W1_10,
  qryWGEN_08_PR_W1.PR_W1_11,
  qryWGEN_08_PR_W1.PR_W1_12,
  qryWGEN_09_PR_W2.PR_W2_1,
  qryWGEN_09_PR_W2.PR_W2_2,
  qryWGEN_09_PR_W2.PR_W2_3,
  qryWGEN_09_PR_W2.PR_W2_4,
  qryWGEN_09_PR_W2.PR_W2_5,
  qryWGEN_09_PR_W2.PR_W2_6,
  qryWGEN_09_PR_W2.PR_W2_7,
  qryWGEN_09_PR_W2.PR_W2_8,
  qryWGEN_09_PR_W2.PR_W2_9,
  qryWGEN_09_PR_W2.PR_W2_10,
  qryWGEN_09_PR_W2.PR_W2_11,
  qryWGEN_09_PR_W2.PR_W2_12,
  qryWGEN_10_PCPD.PCPD1,
  qryWGEN_10_PCPD.PCPD2,
  qryWGEN_10_PCPD.PCPD3,
  qryWGEN_10_PCPD.PCPD4,
  qryWGEN_10_PCPD.PCPD5,
  qryWGEN_10_PCPD.PCPD6,
  qryWGEN_10_PCPD.PCPD7,
  qryWGEN_10_PCPD.PCPD8,
  qryWGEN_10_PCPD.PCPD9,
  qryWGEN_10_PCPD.PCPD10,
  qryWGEN_10_PCPD.PCPD11,
  qryWGEN_10_PCPD.PCPD12,
  qryWGEN_11_RAINHHMX.RAINHHMX1
FROM qryWGEN_09_PR_W2, qryWGEN_12_SOLARAV, qryWGEN_08_PR_W1, tblStations, qryWGEN_01_TMPMX, qryWGEN_02_TMPMN, qryWGEN_03_TMPSTDMX, qryWGEN_04_TMPSTDMN, qryWGEN_05_PCPMM, qryWGEN_06_PCPSTD, qryWGEN_07_PCPSKW, qryWGEN_10_PCPD, qryWGEN_11_RAINHHMX, qryWGEN_13_DEWPT, qryWGEN_14_WNDAV
JOIN tblStations -> qryWGEN_06_PCPSTD (flag 2) ON tblStations.[Station Code] = qryWGEN_06_PCPSTD.[Station Code]
JOIN tblStations -> qryWGEN_09_PR_W2 (flag 2) ON tblStations.[Station Code] = qryWGEN_09_PR_W2.[Station Code]
JOIN tblStations -> qryWGEN_05_PCPMM (flag 2) ON tblStations.[Station Code] = qryWGEN_05_PCPMM.[Station Code]
JOIN tblStations -> qryWGEN_01_TMPMX (flag 2) ON tblStations.[Station Code] = qryWGEN_01_TMPMX.[Station Code]
JOIN tblStations -> qryWGEN_01_TMPMX (flag 2) ON tblStations.[Station Code] = qryWGEN_01_TMPMX.[Station Code]
JOIN tblStations -> qryWGEN_01_TMPMX (flag 2) ON tblStations.[Station Code] = qryWGEN_01_TMPMX.[Station Code]
JOIN tblStations -> qryWGEN_02_TMPMN (flag 2) ON tblStations.[Station Code] = qryWGEN_02_TMPMN.[Station Code]
JOIN tblStations -> qryWGEN_02_TMPMN (flag 2) ON tblStations.[Station Code] = qryWGEN_02_TMPMN.[Station Code]
JOIN tblStations -> qryWGEN_03_TMPSTDMX (flag 2) ON tblStations.[Station Code] = qryWGEN_03_TMPSTDMX.[Station Code]
JOIN tblStations -> qryWGEN_03_TMPSTDMX (flag 2) ON tblStations.[Station Code] = qryWGEN_03_TMPSTDMX.[Station Code]
JOIN tblStations -> qryWGEN_04_TMPSTDMN (flag 2) ON tblStations.[Station Code] = qryWGEN_04_TMPSTDMN.[Station Code]
JOIN tblStations -> qryWGEN_07_PCPSKW (flag 2) ON tblStations.[Station Code] = qryWGEN_07_PCPSKW.[Station Code]
JOIN tblStations -> qryWGEN_08_PR_W1 (flag 2) ON tblStations.[Station Code] = qryWGEN_08_PR_W1.[Station Code]
JOIN tblStations -> qryWGEN_10_PCPD (flag 2) ON tblStations.[Station Code] = qryWGEN_10_PCPD.[Station Code]
JOIN tblStations -> qryWGEN_11_RAINHHMX (flag 2) ON tblStations.[Station Code] = qryWGEN_11_RAINHHMX.[Station Code]
JOIN tblStations -> qryWGEN_12_SOLARAV (flag 2) ON tblStations.[Station Code] = qryWGEN_12_SOLARAV.[Station Code]
JOIN tblStations -> qryWGEN_13_DEWPT (flag 2) ON tblStations.[Station Code] = qryWGEN_13_DEWPT.[Station Code]
JOIN tblStations -> qryWGEN_14_WNDAV (flag 2) ON tblStations.[Station Code] = qryWGEN_14_WNDAV.[Station Code]

-- ===== qryWGEN_01_TMPMX
-- 6
SELECT
  tblStations.[Station Code],
  CStr("TMPMX") & Month([TMP]![Date]) AS [TMPMX-Month],
  Avg(TMP.TMPmax) AS [TMPMX]
FROM TMP, tblStations
JOIN tblStations -> TMP (flag 2) ON tblStations.[Station Code] = TMP.Station
WHERE (((TMP.TMPmax)<>-99))
GROUP BY tblStations.[Station Code], CStr("TMPMX") & Month([TMP]![Date])

-- ===== qryWGEN_02_TMPMN
-- 6
SELECT
  tblStations.[Station Code],
  CStr("TMPMN") & Month([TMP]![Date]) AS [TMPMN-Month],
  Avg(TMP.TMPmin) AS [TMPMN]
FROM TMP, tblStations
JOIN tblStations -> TMP (flag 2) ON tblStations.[Station Code] = TMP.Station
WHERE (((TMP.TMPmin)<>-99))
GROUP BY tblStations.[Station Code], CStr("TMPMN") & Month([TMP]![Date])

-- ===== qryWGEN_03_TMPSTDMX
-- 6
SELECT
  tblStations.[Station Code],
  CStr("TMPSTDMX") & Month([TMP]![Date]) AS [TMPSTDMX-Month],
  StDev(TMP.TMPmax) AS [TMPSTDMX]
FROM TMP, tblStations
JOIN tblStations -> TMP (flag 2) ON tblStations.[Station Code] = TMP.Station
WHERE (((TMP.TMPmax)<>-99))
GROUP BY tblStations.[Station Code], CStr("TMPSTDMX") & Month([TMP]![Date])

-- ===== qryWGEN_04_TMPSTDMN
-- 6
SELECT
  tblStations.[Station Code],
  CStr("TMPSTDMN") & Month([TMP]![Date]) AS [TMPSTDMN-Month],
  StDev(TMP.TMPmin) AS [TMPSTDMN]
FROM TMP, tblStations
JOIN tblStations -> TMP (flag 2) ON tblStations.[Station Code] = TMP.Station
WHERE (((TMP.TMPmin)<>-99))
GROUP BY tblStations.[Station Code], CStr("TMPSTDMN") & Month([TMP]![Date])

-- ===== qryWGEN_05_PCPMM
-- 6
SELECT
  Avg(tblqryWGEN_Aux_03_GroupYearPCP.TotalPCP) AS [PCPMM],
  tblStations.[Station Code],
  CStr("PCPMM" & [tblqryWGEN_Aux_03_GroupYearPCP]![Month])
FROM tblStations, tblqryWGEN_Aux_03_GroupYearPCP
JOIN tblStations -> tblqryWGEN_Aux_03_GroupYearPCP (flag 2) ON tblStations.[Station Code] = tblqryWGEN_Aux_03_GroupYearPCP.Station
GROUP BY tblStations.[Station Code], CStr("PCPMM" & [tblqryWGEN_Aux_03_GroupYearPCP]![Month])

-- ===== qryWGEN_06_PCPSTD
-- 6
SELECT
  Avg(tblqryWGEN_Aux_04_GroupMonthPCP.PCPSTD) AS [AvgOfPCPSTD],
  tblStations.[Station Code],
  CStr("PCPSTD" & [tblqryWGEN_Aux_04_GroupMonthPCP]![Month])
FROM tblStations, tblqryWGEN_Aux_04_GroupMonthPCP
JOIN tblStations -> tblqryWGEN_Aux_04_GroupMonthPCP (flag 2) ON tblStations.[Station Code] = tblqryWGEN_Aux_04_GroupMonthPCP.Station
GROUP BY tblStations.[Station Code], CStr("PCPSTD" & [tblqryWGEN_Aux_04_GroupMonthPCP]![Month])

-- ===== qryWGEN_07_PCPSKW
-- 6
SELECT
  Avg(tblqryWGEN_Aux_06_PCPSKW.PCPSKW) AS [PCPSKW],
  tblStations.[Station Code],
  CStr("PCPSKW") & [tblqryWGEN_Aux_06_PCPSKW]![Month]
FROM tblStations, tblqryWGEN_Aux_06_PCPSKW
JOIN tblStations -> tblqryWGEN_Aux_06_PCPSKW (flag 2) ON tblStations.[Station Code] = tblqryWGEN_Aux_06_PCPSKW.Station
GROUP BY tblStations.[Station Code], CStr("PCPSKW") & [tblqryWGEN_Aux_06_PCPSKW]![Month]

-- ===== qryWGEN_08_PR_W1
-- 6
SELECT
  Avg(tblqryWGEN_Aux_08_PR_W.PR_W1) AS [PR_W1],
  tblStations.[Station Code],
  CStr("PR_W1_" & [tblqryWGEN_Aux_03_GroupYearPCP]![Month])
FROM tblStations, tblqryWGEN_Aux_03_GroupYearPCP, tblqryWGEN_Aux_08_PR_W
JOIN tblqryWGEN_Aux_03_GroupYearPCP -> tblqryWGEN_Aux_08_PR_W (flag 2) ON tblqryWGEN_Aux_03_GroupYearPCP.Month = tblqryWGEN_Aux_08_PR_W.Month
JOIN tblqryWGEN_Aux_03_GroupYearPCP -> tblqryWGEN_Aux_08_PR_W (flag 2) ON tblqryWGEN_Aux_03_GroupYearPCP.Station = tblqryWGEN_Aux_08_PR_W.Station
JOIN tblStations -> tblqryWGEN_Aux_03_GroupYearPCP (flag 2) ON tblStations.[Station Code] = tblqryWGEN_Aux_03_GroupYearPCP.Station
GROUP BY tblStations.[Station Code], CStr("PR_W1_" & [tblqryWGEN_Aux_03_GroupYearPCP]![Month])

-- ===== qryWGEN_09_PR_W2
-- 6
SELECT
  Avg(tblqryWGEN_Aux_08_PR_W.PR_W2) AS [PR_W2],
  tblStations.[Station Code],
  CStr("PR_W2_" & [tblqryWGEN_Aux_03_GroupYearPCP]![Month])
FROM tblStations, tblqryWGEN_Aux_03_GroupYearPCP, tblqryWGEN_Aux_08_PR_W
JOIN tblqryWGEN_Aux_03_GroupYearPCP -> tblqryWGEN_Aux_08_PR_W (flag 2) ON tblqryWGEN_Aux_03_GroupYearPCP.Month = tblqryWGEN_Aux_08_PR_W.Month
JOIN tblqryWGEN_Aux_03_GroupYearPCP -> tblqryWGEN_Aux_08_PR_W (flag 2) ON tblqryWGEN_Aux_03_GroupYearPCP.Station = tblqryWGEN_Aux_08_PR_W.Station
JOIN tblStations -> tblqryWGEN_Aux_03_GroupYearPCP (flag 2) ON tblStations.[Station Code] = tblqryWGEN_Aux_03_GroupYearPCP.Station
GROUP BY tblStations.[Station Code], CStr("PR_W2_" & [tblqryWGEN_Aux_03_GroupYearPCP]![Month])

-- ===== qryWGEN_10_PCPD
-- 6
SELECT
  Avg(tblqryWGEN_Aux_03_GroupYearPCP.PCPD) AS [PCPD],
  tblStations.[Station Code],
  CStr("PCPD" & [tblqryWGEN_Aux_03_GroupYearPCP]![Month])
FROM tblStations, tblqryWGEN_Aux_03_GroupYearPCP
JOIN tblStations -> tblqryWGEN_Aux_03_GroupYearPCP (flag 2) ON tblStations.[Station Code] = tblqryWGEN_Aux_03_GroupYearPCP.Station
GROUP BY tblStations.[Station Code], CStr("PCPD" & [tblqryWGEN_Aux_03_GroupYearPCP]![Month])

-- ===== qryWGEN_11_RAINHHMX
-- 6
SELECT
  Avg([tblqryWGEN_Aux_03_GroupYearPCP]![MaxPCP]/3) AS [RAINHHMX],
  tblStations.[Station Code],
  CStr("RAINHHMX" & [tblqryWGEN_Aux_03_GroupYearPCP]![Month])
FROM tblStations, tblqryWGEN_Aux_03_GroupYearPCP
JOIN tblStations -> tblqryWGEN_Aux_03_GroupYearPCP (flag 2) ON tblStations.[Station Code] = tblqryWGEN_Aux_03_GroupYearPCP.Station
GROUP BY tblStations.[Station Code], CStr("RAINHHMX" & [tblqryWGEN_Aux_03_GroupYearPCP]![Month])

-- ===== qryWGEN_12_SOLARAV
-- 6
SELECT
  tblStations.[Station Code],
  CStr("SOLARAV") & Month([SLR]![Date]) AS [SOLARAV-Month],
  Avg(SLR.SLR) AS [SOLARAV]
FROM SLR, tblStations
JOIN tblStations -> SLR (flag 2) ON tblStations.[Station Code] = SLR.Station
WHERE (((SLR.SLR)<>-99))
GROUP BY tblStations.[Station Code], CStr("SOLARAV") & Month([SLR]![Date])

-- ===== qryWGEN_13_DEWPT
-- 6
SELECT
  tblStations.[Station Code],
  CStr("DEWPT") & Month([HMD]![Date]) AS [DEWPT-Month],
  Avg(HMD.HMD) AS [DEWPT]
FROM HMD, tblStations
JOIN tblStations -> HMD (flag 2) ON tblStations.[Station Code] = HMD.Station
WHERE (((HMD.HMD)<>-99))
GROUP BY tblStations.[Station Code], CStr("DEWPT") & Month([HMD]![Date])

-- ===== qryWGEN_14_WNDAV
-- 6
SELECT
  tblStations.[Station Code],
  CStr("WNDAV") & Month([WND]![Date]) AS [WNDAV-Month],
  Avg(WND.WND) AS [WNDAV]
FROM WND, tblStations
JOIN tblStations -> WND (flag 2) ON tblStations.[Station Code] = WND.Station
WHERE (((WND.WND)<>-99))
GROUP BY tblStations.[Station Code], CStr("WNDAV") & Month([WND]![Date])

-- ===== qryWGEN_Aux_01_PCP
-- 2
SELECT
  PCP.Station,
  PCP.Date,
  Year([Date]) AS [Year],
  Month([Date]) AS [Month],
  PCP.PCP,
  IIf([PCP]>0,"WET","DRY") AS [Wet/Dry]
FROM PCP
GROUP BY PCP.Station, PCP.Date, Year([Date]), Month([Date]), PCP.PCP, IIf([PCP]>0,"WET","DRY")
HAVING (((PCP.PCP)<>-99))
ORDER BY PCP.Station, PCP.Date

-- ===== qryWGEN_Aux_02_PCP_day-1
-- 2
SELECT
  PCP.Station,
  [PCP]![Date]+1 AS [Date],
  PCP.PCP,
  IIf([PCP]>0,"WET","DRY") AS [Wet/Dry]
FROM PCP
GROUP BY PCP.Station, [PCP]![Date]+1, PCP.PCP, IIf([PCP]>0,"WET","DRY")
HAVING (((PCP.PCP)<>-99))
ORDER BY PCP.Station, [PCP]![Date]+1

-- ===== qryWGEN_Aux_03_GroupYearPCP
-- 2
SELECT
  Year([PCP]![Date]) AS [Year],
  Month([PCP]![Date]) AS [Month],
  PCP.Station,
  Sum(PCP.PCP) AS [TotalPCP],
  Max(PCP.PCP) AS [MaxPCP],
  Sum(IIf([PCP]![PCP]>0,1,0)) AS [PCPD]
FROM PCP
WHERE (((PCP.PCP)<>-99))
GROUP BY Year([PCP]![Date]), Month([PCP]![Date]), PCP.Station

-- ===== qryWGEN_Aux_04_GroupMonthPCP
-- 2
SELECT
  tblqryWGEN_Aux_03_GroupYearPCP.Month,
  tblqryWGEN_Aux_03_GroupYearPCP.Station,
  Avg(tblqryWGEN_Aux_03_GroupYearPCP.TotalPCP) AS [PCPMM],
  Avg(tblqryWGEN_Aux_01_PCP.PCP) AS [PCPDM],
  StDev(tblqryWGEN_Aux_01_PCP.PCP) AS [PCPSTD],
  Avg([tblqryWGEN_Aux_03_GroupYearPCP]![MaxPCP]/3) AS [RAINHHMX]
FROM tblqryWGEN_Aux_03_GroupYearPCP, tblqryWGEN_Aux_01_PCP
JOIN tblqryWGEN_Aux_03_GroupYearPCP -> tblqryWGEN_Aux_01_PCP (flag 1) ON tblqryWGEN_Aux_03_GroupYearPCP.Station = tblqryWGEN_Aux_01_PCP.Station
JOIN tblqryWGEN_Aux_03_GroupYearPCP -> tblqryWGEN_Aux_01_PCP (flag 1) ON tblqryWGEN_Aux_03_GroupYearPCP.Month = tblqryWGEN_Aux_01_PCP.Month
JOIN tblqryWGEN_Aux_03_GroupYearPCP -> tblqryWGEN_Aux_01_PCP (flag 1) ON tblqryWGEN_Aux_03_GroupYearPCP.Year = tblqryWGEN_Aux_01_PCP.Year
GROUP BY tblqryWGEN_Aux_03_GroupYearPCP.Month, tblqryWGEN_Aux_03_GroupYearPCP.Station

-- ===== qryWGEN_Aux_05_PCP-PCPDM
-- 2
SELECT
  tblqryWGEN_Aux_01_PCP.Date,
  tblqryWGEN_Aux_01_PCP.Year,
  tblqryWGEN_Aux_01_PCP.Month,
  tblqryWGEN_Aux_01_PCP.Station,
  ([tblqryWGEN_Aux_01_PCP]![PCP]-[tblqryWGEN_Aux_04_GroupMonthPCP]![PCPDM]) AS [PCP-PCPMM],
  tblqryWGEN_Aux_04_GroupMonthPCP.PCPSTD
FROM tblqryWGEN_Aux_04_GroupMonthPCP, tblqryWGEN_Aux_01_PCP
JOIN tblqryWGEN_Aux_04_GroupMonthPCP -> tblqryWGEN_Aux_01_PCP (flag 1) ON tblqryWGEN_Aux_04_GroupMonthPCP.Month = tblqryWGEN_Aux_01_PCP.Month
JOIN tblqryWGEN_Aux_04_GroupMonthPCP -> tblqryWGEN_Aux_01_PCP (flag 1) ON tblqryWGEN_Aux_04_GroupMonthPCP.Station = tblqryWGEN_Aux_01_PCP.Station
GROUP BY tblqryWGEN_Aux_01_PCP.Date, tblqryWGEN_Aux_01_PCP.Year, tblqryWGEN_Aux_01_PCP.Month, tblqryWGEN_Aux_01_PCP.Station, ([tblqryWGEN_Aux_01_PCP]![PCP]-[tblqryWGEN_Aux_04_GroupMonthPCP]![PCPDM]), tblqryWGEN_Aux_04_GroupMonthPCP.PCPSTD

-- ===== qryWGEN_Aux_06_PCPSKW
-- 2
SELECT
  [tblqryWGEN_Aux_05_PCP-PCPDM].Month AS [Month],
  [tblqryWGEN_Aux_05_PCP-PCPDM].Station AS [Station],
  Count([tblqryWGEN_Aux_05_PCP-PCPDM]![PCP-PCPMM])*Sum([tblqryWGEN_Aux_05_PCP-PCPDM]![PCP-PCPMM]^3)/((Count([tblqryWGEN_Aux_05_PCP-PCPDM]![PCP-PCPMM])-1)*(Count([tblqryWGEN_Aux_05_PCP-PCPDM]![PCP-PCPMM])-2)*Avg([tblqryWGEN_Aux_05_PCP-PCPDM]!PCPSTD^3)) AS [PCPSKW]
FROM tblqryWGEN_Aux_05_PCP-PCPDM
GROUP BY [tblqryWGEN_Aux_05_PCP-PCPDM].Month, [tblqryWGEN_Aux_05_PCP-PCPDM].Station

-- ===== qryWGEN_Aux_07_PR_W-step1
-- 2
SELECT
  IIf([tblqryWGEN_Aux_01_PCP]![Wet/Dry]="WET",1,0) AS [WetDay],
  IIf([tblqryWGEN_Aux_01_PCP]![Wet/Dry]<>[tblqryWGEN_Aux_02_PCP_day-1]![Wet/Dry],IIf([tblqryWGEN_Aux_02_PCP_day-1]![Wet/Dry]="DRY",1,0),0) AS [PR_W1],
  tblqryWGEN_Aux_01_PCP.Station,
  tblqryWGEN_Aux_01_PCP.Date,
  tblqryWGEN_Aux_01_PCP.Year,
  tblqryWGEN_Aux_01_PCP.Month,
  tblqryWGEN_Aux_01_PCP.PCP AS [PCP-Today],
  tblqryWGEN_Aux_01_PCP.[Wet/Dry] AS [Wet/Dry-Today],
  [tblqryWGEN_Aux_02_PCP_day-1].[Wet/Dry] AS [Wet/Dry-Yesterday],
  IIf([tblqryWGEN_Aux_01_PCP]![Wet/Dry]="DRY",1,0) AS [DryDay],
  IIf([tblqryWGEN_Aux_01_PCP]![Wet/Dry]=[tblqryWGEN_Aux_02_PCP_day-1]![Wet/Dry],IIf([tblqryWGEN_Aux_02_PCP_day-1]![Wet/Dry]="WET",1,0),0) AS [PR_W2]
FROM tblqryWGEN_Aux_01_PCP, tblqryWGEN_Aux_02_PCP_day-1
JOIN tblqryWGEN_Aux_01_PCP -> tblqryWGEN_Aux_02_PCP_day-1 (flag 1) ON tblqryWGEN_Aux_01_PCP.Station = [tblqryWGEN_Aux_02_PCP_day-1].Station
JOIN tblqryWGEN_Aux_01_PCP -> tblqryWGEN_Aux_02_PCP_day-1 (flag 1) ON tblqryWGEN_Aux_01_PCP.Date = [tblqryWGEN_Aux_02_PCP_day-1].Date
GROUP BY IIf([tblqryWGEN_Aux_01_PCP]![Wet/Dry]="WET",1,0), IIf([tblqryWGEN_Aux_01_PCP]![Wet/Dry]<>[tblqryWGEN_Aux_02_PCP_day-1]![Wet/Dry],IIf([tblqryWGEN_Aux_02_PCP_day-1]![Wet/Dry]="DRY",1,0),0), tblqryWGEN_Aux_01_PCP.Station, tblqryWGEN_Aux_01_PCP.Date, tblqryWGEN_Aux_01_PCP.Year, tblqryWGEN_Aux_01_PCP.Month, tblqryWGEN_Aux_01_PCP.PCP, tblqryWGEN_Aux_01_PCP.[Wet/Dry], [tblqryWGEN_Aux_02_PCP_day-1].[Wet/Dry], IIf([tblqryWGEN_Aux_01_PCP]![Wet/Dry]="DRY",1,0), IIf([tblqryWGEN_Aux_01_PCP]![Wet/Dry]=[tblqryWGEN_Aux_02_PCP_day-1]![Wet/Dry],IIf([tblqryWGEN_Aux_02_PCP_day-1]![Wet/Dry]="WET",1,0),0)
ORDER BY tblqryWGEN_Aux_01_PCP.Station, tblqryWGEN_Aux_01_PCP.Date

-- ===== qryWGEN_Aux_08_PR_W
-- 2
SELECT
  [tblqryWGEN_Aux_07_PR_W-step1].Month AS [Month],
  [tblqryWGEN_Aux_07_PR_W-step1].Station AS [Station],
  IIf(Sum([tblqryWGEN_Aux_07_PR_W-step1]![DryDay])=0,0,Sum([tblqryWGEN_Aux_07_PR_W-step1]![PR_W1])/Sum([tblqryWGEN_Aux_07_PR_W-step1]![DryDay])) AS [PR_W1],
  IIf(Sum([tblqryWGEN_Aux_07_PR_W-step1]![WetDay])=0,0,Sum([tblqryWGEN_Aux_07_PR_W-step1]![PR_W2])/Sum([tblqryWGEN_Aux_07_PR_W-step1]![WetDay])) AS [PR_W2]
FROM tblqryWGEN_Aux_07_PR_W-step1
GROUP BY [tblqryWGEN_Aux_07_PR_W-step1].Month, [tblqryWGEN_Aux_07_PR_W-step1].Station

-- ===== qryWGEN_BAK
-- None
SELECT
  qryWGEN_03_TMPSTDMX.TMPSTDMX10,
  qryWGEN_03_TMPSTDMX.TMPSTDMX3,
  qryWGEN_03_TMPSTDMX.TMPSTDMX4,
  qryWGEN_03_TMPSTDMX.TMPSTDMX5,
  qryWGEN_03_TMPSTDMX.TMPSTDMX6,
  qryWGEN_03_TMPSTDMX.TMPSTDMX7,
  qryWGEN_03_TMPSTDMX.TMPSTDMX8,
  qryWGEN_03_TMPSTDMX.TMPSTDMX9,
  qryWGEN_03_TMPSTDMX.TMPSTDMX11,
  qryWGEN_03_TMPSTDMX.TMPSTDMX12,
  qryWGEN_04_TMPSTDMN.TMPSTDMN1,
  qryWGEN_04_TMPSTDMN.TMPSTDMN2,
  qryWGEN_04_TMPSTDMN.TMPSTDMN3,
  qryWGEN_04_TMPSTDMN.TMPSTDMN4,
  qryWGEN_04_TMPSTDMN.TMPSTDMN5,
  qryWGEN_04_TMPSTDMN.TMPSTDMN6,
  qryWGEN_04_TMPSTDMN.TMPSTDMN7,
  qryWGEN_04_TMPSTDMN.TMPSTDMN8,
  qryWGEN_04_TMPSTDMN.TMPSTDMN9,
  qryWGEN_04_TMPSTDMN.TMPSTDMN10,
  qryWGEN_04_TMPSTDMN.TMPSTDMN11,
  qryWGEN_04_TMPSTDMN.TMPSTDMN12,
  qryWGEN_05_PCPMM.PCPMM1,
  qryWGEN_05_PCPMM.PCPMM2,
  qryWGEN_05_PCPMM.PCPMM3,
  qryWGEN_05_PCPMM.PCPMM4,
  qryWGEN_05_PCPMM.PCPMM5,
  qryWGEN_05_PCPMM.PCPMM6,
  qryWGEN_05_PCPMM.PCPMM7,
  qryWGEN_05_PCPMM.PCPMM8,
  qryWGEN_05_PCPMM.PCPMM9,
  qryWGEN_05_PCPMM.PCPMM10,
  qryWGEN_05_PCPMM.PCPMM11,
  qryWGEN_05_PCPMM.PCPMM12,
  qryWGEN_06_PCPSTD.PCPSTD1,
  qryWGEN_06_PCPSTD.PCPSTD2,
  qryWGEN_06_PCPSTD.PCPSTD3,
  qryWGEN_06_PCPSTD.PCPSTD4,
  qryWGEN_06_PCPSTD.PCPSTD5,
  qryWGEN_06_PCPSTD.PCPSTD6,
  qryWGEN_06_PCPSTD.PCPSTD7,
  qryWGEN_06_PCPSTD.PCPSTD8,
  qryWGEN_06_PCPSTD.PCPSTD9,
  qryWGEN_06_PCPSTD.PCPSTD10,
  qryWGEN_06_PCPSTD.PCPSTD11,
  qryWGEN_06_PCPSTD.PCPSTD12,
  qryWGEN_07_PCPSKW.PCPSKW1,
  qryWGEN_07_PCPSKW.PCPSKW2,
  qryWGEN_07_PCPSKW.PCPSKW3,
  qryWGEN_07_PCPSKW.PCPSKW4,
  qryWGEN_07_PCPSKW.PCPSKW5,
  qryWGEN_07_PCPSKW.PCPSKW6,
  qryWGEN_07_PCPSKW.PCPSKW7,
  qryWGEN_07_PCPSKW.PCPSKW8,
  qryWGEN_07_PCPSKW.PCPSKW9,
  qryWGEN_07_PCPSKW.PCPSKW10,
  qryWGEN_07_PCPSKW.PCPSKW11,
  qryWGEN_07_PCPSKW.PCPSKW12,
  qryWGEN_08_PR_W1.PR_W1_1,
  qryWGEN_08_PR_W1.PR_W1_2,
  qryWGEN_08_PR_W1.PR_W1_3,
  qryWGEN_01_TMPMX.TMPMX5,
  qryWGEN_01_TMPMX.TMPMX8,
  qryWGEN_01_TMPMX.TMPMX4,
  tblStations.[Station Name] AS [STATION],
  tblStations.Latitude AS [WLATITUDE],
  tblStations.Longitude AS [WLONGITUDE],
  tblStations.Elevation AS [WELEV],
  10 AS [RAIN_YRS],
  qryWGEN_01_TMPMX.TMPMX1,
  qryWGEN_01_TMPMX.TMPMX2,
  qryWGEN_01_TMPMX.TMPMX3,
  qryWGEN_01_TMPMX.TMPMX6,
  qryWGEN_01_TMPMX.TMPMX7,
  qryWGEN_01_TMPMX.TMPMX9,
  qryWGEN_01_TMPMX.TMPMX10,
  qryWGEN_01_TMPMX.TMPMX11,
  qryWGEN_01_TMPMX.TMPMX12,
  qryWGEN_02_TMPMN.TMPMN1,
  qryWGEN_02_TMPMN.TMPMN2,
  qryWGEN_02_TMPMN.TMPMN3,
  qryWGEN_02_TMPMN.TMPMN4,
  qryWGEN_02_TMPMN.TMPMN5,
  qryWGEN_02_TMPMN.TMPMN6,
  qryWGEN_02_TMPMN.TMPMN7,
  qryWGEN_02_TMPMN.TMPMN8,
  qryWGEN_02_TMPMN.TMPMN9,
  qryWGEN_02_TMPMN.TMPMN10,
  qryWGEN_02_TMPMN.TMPMN11,
  qryWGEN_02_TMPMN.TMPMN12,
  qryWGEN_03_TMPSTDMX.TMPSTDMX1,
  qryWGEN_03_TMPSTDMX.TMPSTDMX2,
  qryWGEN_11_RAINHHMX.RAINHHMX2,
  qryWGEN_11_RAINHHMX.RAINHHMX3,
  qryWGEN_11_RAINHHMX.RAINHHMX4,
  qryWGEN_11_RAINHHMX.RAINHHMX5,
  qryWGEN_11_RAINHHMX.RAINHHMX6,
  qryWGEN_11_RAINHHMX.RAINHHMX7,
  qryWGEN_11_RAINHHMX.RAINHHMX8,
  qryWGEN_11_RAINHHMX.RAINHHMX9,
  qryWGEN_11_RAINHHMX.RAINHHMX10,
  qryWGEN_11_RAINHHMX.RAINHHMX11,
  qryWGEN_11_RAINHHMX.RAINHHMX12,
  qryWGEN_12_SOLARAV.SOLARAV1,
  qryWGEN_12_SOLARAV.SOLARAV2,
  qryWGEN_12_SOLARAV.SOLARAV3,
  qryWGEN_12_SOLARAV.SOLARAV4,
  qryWGEN_12_SOLARAV.SOLARAV5,
  qryWGEN_12_SOLARAV.SOLARAV6,
  qryWGEN_12_SOLARAV.SOLARAV7,
  qryWGEN_12_SOLARAV.SOLARAV8,
  qryWGEN_12_SOLARAV.SOLARAV9,
  qryWGEN_12_SOLARAV.SOLARAV10,
  qryWGEN_12_SOLARAV.SOLARAV11,
  qryWGEN_12_SOLARAV.SOLARAV12,
  qryWGEN_13_DEWPT.DEWPT1,
  qryWGEN_13_DEWPT.DEWPT2,
  qryWGEN_13_DEWPT.DEWPT3,
  qryWGEN_13_DEWPT.DEWPT4,
  qryWGEN_13_DEWPT.DEWPT5,
  qryWGEN_13_DEWPT.DEWPT6,
  qryWGEN_13_DEWPT.DEWPT7,
  qryWGEN_13_DEWPT.DEWPT8,
  qryWGEN_13_DEWPT.DEWPT9,
  qryWGEN_13_DEWPT.DEWPT10,
  qryWGEN_13_DEWPT.DEWPT11,
  qryWGEN_13_DEWPT.DEWPT12,
  qryWGEN_14_WNDAV.WNDAV1,
  qryWGEN_14_WNDAV.WNDAV2,
  qryWGEN_14_WNDAV.WNDAV3,
  qryWGEN_14_WNDAV.WNDAV4,
  qryWGEN_14_WNDAV.WNDAV5,
  qryWGEN_14_WNDAV.WNDAV6,
  qryWGEN_14_WNDAV.WNDAV7,
  qryWGEN_14_WNDAV.WNDAV8,
  qryWGEN_14_WNDAV.WNDAV9,
  qryWGEN_14_WNDAV.WNDAV10,
  qryWGEN_14_WNDAV.WNDAV11,
  qryWGEN_14_WNDAV.WNDAV12,
  qryWGEN_08_PR_W1.PR_W1_4,
  qryWGEN_08_PR_W1.PR_W1_5,
  qryWGEN_08_PR_W1.PR_W1_6,
  qryWGEN_08_PR_W1.PR_W1_7,
  qryWGEN_08_PR_W1.PR_W1_8,
  qryWGEN_08_PR_W1.PR_W1_9,
  qryWGEN_08_PR_W1.PR_W1_10,
  qryWGEN_08_PR_W1.PR_W1_11,
  qryWGEN_08_PR_W1.PR_W1_12,
  qryWGEN_09_PR_W2.PR_W2_1,
  qryWGEN_09_PR_W2.PR_W2_2,
  qryWGEN_09_PR_W2.PR_W2_3,
  qryWGEN_09_PR_W2.PR_W2_4,
  qryWGEN_09_PR_W2.PR_W2_5,
  qryWGEN_09_PR_W2.PR_W2_6,
  qryWGEN_09_PR_W2.PR_W2_7,
  qryWGEN_09_PR_W2.PR_W2_8,
  qryWGEN_09_PR_W2.PR_W2_9,
  qryWGEN_09_PR_W2.PR_W2_10,
  qryWGEN_09_PR_W2.PR_W2_11,
  qryWGEN_09_PR_W2.PR_W2_12,
  qryWGEN_10_PCPD.PCPD1,
  qryWGEN_10_PCPD.PCPD2,
  qryWGEN_10_PCPD.PCPD3,
  qryWGEN_10_PCPD.PCPD4,
  qryWGEN_10_PCPD.PCPD5,
  qryWGEN_10_PCPD.PCPD6,
  qryWGEN_10_PCPD.PCPD7,
  qryWGEN_10_PCPD.PCPD8,
  qryWGEN_10_PCPD.PCPD9,
  qryWGEN_10_PCPD.PCPD10,
  qryWGEN_10_PCPD.PCPD11,
  qryWGEN_10_PCPD.PCPD12,
  qryWGEN_11_RAINHHMX.RAINHHMX1
FROM qryWGEN_09_PR_W2, qryWGEN_12_SOLARAV, qryWGEN_08_PR_W1, tblStations, qryWGEN_01_TMPMX, qryWGEN_02_TMPMN, qryWGEN_03_TMPSTDMX, qryWGEN_04_TMPSTDMN, qryWGEN_05_PCPMM, qryWGEN_06_PCPSTD, qryWGEN_07_PCPSKW, qryWGEN_10_PCPD, qryWGEN_11_RAINHHMX, qryWGEN_13_DEWPT, qryWGEN_14_WNDAV
JOIN tblStations -> qryWGEN_06_PCPSTD (flag 2) ON tblStations.[Station Code] = qryWGEN_06_PCPSTD.[Station Code]
JOIN tblStations -> qryWGEN_09_PR_W2 (flag 2) ON tblStations.[Station Code] = qryWGEN_09_PR_W2.[Station Code]
JOIN tblStations -> qryWGEN_05_PCPMM (flag 2) ON tblStations.[Station Code] = qryWGEN_05_PCPMM.[Station Code]
JOIN tblStations -> qryWGEN_01_TMPMX (flag 2) ON tblStations.[Station Code] = qryWGEN_01_TMPMX.[Station Code]
JOIN tblStations -> qryWGEN_01_TMPMX (flag 2) ON tblStations.[Station Code] = qryWGEN_01_TMPMX.[Station Code]
JOIN tblStations -> qryWGEN_01_TMPMX (flag 2) ON tblStations.[Station Code] = qryWGEN_01_TMPMX.[Station Code]
JOIN tblStations -> qryWGEN_02_TMPMN (flag 2) ON tblStations.[Station Code] = qryWGEN_02_TMPMN.[Station Code]
JOIN tblStations -> qryWGEN_02_TMPMN (flag 2) ON tblStations.[Station Code] = qryWGEN_02_TMPMN.[Station Code]
JOIN tblStations -> qryWGEN_03_TMPSTDMX (flag 2) ON tblStations.[Station Code] = qryWGEN_03_TMPSTDMX.[Station Code]
JOIN tblStations -> qryWGEN_03_TMPSTDMX (flag 2) ON tblStations.[Station Code] = qryWGEN_03_TMPSTDMX.[Station Code]
JOIN tblStations -> qryWGEN_04_TMPSTDMN (flag 2) ON tblStations.[Station Code] = qryWGEN_04_TMPSTDMN.[Station Code]
JOIN tblStations -> qryWGEN_07_PCPSKW (flag 2) ON tblStations.[Station Code] = qryWGEN_07_PCPSKW.[Station Code]
JOIN tblStations -> qryWGEN_08_PR_W1 (flag 2) ON tblStations.[Station Code] = qryWGEN_08_PR_W1.[Station Code]
JOIN tblStations -> qryWGEN_10_PCPD (flag 2) ON tblStations.[Station Code] = qryWGEN_10_PCPD.[Station Code]
JOIN tblStations -> qryWGEN_11_RAINHHMX (flag 2) ON tblStations.[Station Code] = qryWGEN_11_RAINHHMX.[Station Code]
JOIN tblStations -> qryWGEN_12_SOLARAV (flag 2) ON tblStations.[Station Code] = qryWGEN_12_SOLARAV.[Station Code]
JOIN tblStations -> qryWGEN_13_DEWPT (flag 2) ON tblStations.[Station Code] = qryWGEN_13_DEWPT.[Station Code]
JOIN tblStations -> qryWGEN_14_WNDAV (flag 2) ON tblStations.[Station Code] = qryWGEN_14_WNDAV.[Station Code]

-- ===== qryWGEN_BAK_ALL
-- None
SELECT
  qryWGEN_03_TMPSTDMX.TMPSTDMX10,
  qryWGEN_03_TMPSTDMX.TMPSTDMX3,
  qryWGEN_03_TMPSTDMX.TMPSTDMX4,
  qryWGEN_03_TMPSTDMX.TMPSTDMX5,
  qryWGEN_03_TMPSTDMX.TMPSTDMX6,
  qryWGEN_03_TMPSTDMX.TMPSTDMX7,
  qryWGEN_03_TMPSTDMX.TMPSTDMX8,
  qryWGEN_03_TMPSTDMX.TMPSTDMX9,
  qryWGEN_03_TMPSTDMX.TMPSTDMX11,
  qryWGEN_03_TMPSTDMX.TMPSTDMX12,
  qryWGEN_04_TMPSTDMN.TMPSTDMN1,
  qryWGEN_04_TMPSTDMN.TMPSTDMN2,
  qryWGEN_04_TMPSTDMN.TMPSTDMN3,
  qryWGEN_04_TMPSTDMN.TMPSTDMN4,
  qryWGEN_04_TMPSTDMN.TMPSTDMN5,
  qryWGEN_04_TMPSTDMN.TMPSTDMN6,
  qryWGEN_04_TMPSTDMN.TMPSTDMN7,
  qryWGEN_04_TMPSTDMN.TMPSTDMN8,
  qryWGEN_04_TMPSTDMN.TMPSTDMN9,
  qryWGEN_04_TMPSTDMN.TMPSTDMN10,
  qryWGEN_04_TMPSTDMN.TMPSTDMN11,
  qryWGEN_04_TMPSTDMN.TMPSTDMN12,
  qryWGEN_05_PCPMM.PCPMM1,
  qryWGEN_05_PCPMM.PCPMM2,
  qryWGEN_05_PCPMM.PCPMM3,
  qryWGEN_05_PCPMM.PCPMM4,
  qryWGEN_05_PCPMM.PCPMM5,
  qryWGEN_05_PCPMM.PCPMM6,
  qryWGEN_05_PCPMM.PCPMM7,
  qryWGEN_05_PCPMM.PCPMM8,
  qryWGEN_05_PCPMM.PCPMM9,
  qryWGEN_05_PCPMM.PCPMM10,
  qryWGEN_05_PCPMM.PCPMM11,
  qryWGEN_05_PCPMM.PCPMM12,
  qryWGEN_06_PCPSTD.PCPSTD1,
  qryWGEN_06_PCPSTD.PCPSTD2,
  qryWGEN_06_PCPSTD.PCPSTD3,
  qryWGEN_06_PCPSTD.PCPSTD4,
  qryWGEN_06_PCPSTD.PCPSTD5,
  qryWGEN_06_PCPSTD.PCPSTD6,
  qryWGEN_06_PCPSTD.PCPSTD7,
  qryWGEN_06_PCPSTD.PCPSTD8,
  qryWGEN_06_PCPSTD.PCPSTD9,
  qryWGEN_06_PCPSTD.PCPSTD10,
  qryWGEN_06_PCPSTD.PCPSTD11,
  qryWGEN_06_PCPSTD.PCPSTD12,
  qryWGEN_07_PCPSKW.PCPSKW1,
  qryWGEN_07_PCPSKW.PCPSKW2,
  qryWGEN_07_PCPSKW.PCPSKW3,
  qryWGEN_07_PCPSKW.PCPSKW4,
  qryWGEN_07_PCPSKW.PCPSKW5,
  qryWGEN_07_PCPSKW.PCPSKW6,
  qryWGEN_07_PCPSKW.PCPSKW7,
  qryWGEN_07_PCPSKW.PCPSKW8,
  qryWGEN_07_PCPSKW.PCPSKW9,
  qryWGEN_07_PCPSKW.PCPSKW10,
  qryWGEN_07_PCPSKW.PCPSKW11,
  qryWGEN_07_PCPSKW.PCPSKW12,
  qryWGEN_08_PR_W1.PR_W1_1,
  qryWGEN_08_PR_W1.PR_W1_2,
  qryWGEN_08_PR_W1.PR_W1_3,
  qryWGEN_01_TMPMX.TMPMX5,
  qryWGEN_01_TMPMX.TMPMX8,
  qryWGEN_01_TMPMX.TMPMX4,
  tblStations.[Station Name] AS [STATION],
  tblStations.Latitude AS [WLATITUDE],
  tblStations.Longitude AS [WLONGITUDE],
  tblStations.Elevation AS [WELEV],
  10 AS [RAIN_YRS],
  qryWGEN_01_TMPMX.TMPMX1,
  qryWGEN_01_TMPMX.TMPMX2,
  qryWGEN_01_TMPMX.TMPMX3,
  qryWGEN_01_TMPMX.TMPMX6,
  qryWGEN_01_TMPMX.TMPMX7,
  qryWGEN_01_TMPMX.TMPMX9,
  qryWGEN_01_TMPMX.TMPMX10,
  qryWGEN_01_TMPMX.TMPMX11,
  qryWGEN_01_TMPMX.TMPMX12,
  qryWGEN_02_TMPMN.TMPMN1,
  qryWGEN_02_TMPMN.TMPMN2,
  qryWGEN_02_TMPMN.TMPMN3,
  qryWGEN_02_TMPMN.TMPMN4,
  qryWGEN_02_TMPMN.TMPMN5,
  qryWGEN_02_TMPMN.TMPMN6,
  qryWGEN_02_TMPMN.TMPMN7,
  qryWGEN_02_TMPMN.TMPMN8,
  qryWGEN_02_TMPMN.TMPMN9,
  qryWGEN_02_TMPMN.TMPMN10,
  qryWGEN_02_TMPMN.TMPMN11,
  qryWGEN_02_TMPMN.TMPMN12,
  qryWGEN_03_TMPSTDMX.TMPSTDMX1,
  qryWGEN_03_TMPSTDMX.TMPSTDMX2,
  qryWGEN_11_RAINHHMX.RAINHHMX2,
  qryWGEN_11_RAINHHMX.RAINHHMX3,
  qryWGEN_11_RAINHHMX.RAINHHMX4,
  qryWGEN_11_RAINHHMX.RAINHHMX5,
  qryWGEN_11_RAINHHMX.RAINHHMX6,
  qryWGEN_11_RAINHHMX.RAINHHMX7,
  qryWGEN_11_RAINHHMX.RAINHHMX8,
  qryWGEN_11_RAINHHMX.RAINHHMX9,
  qryWGEN_11_RAINHHMX.RAINHHMX10,
  qryWGEN_11_RAINHHMX.RAINHHMX11,
  qryWGEN_11_RAINHHMX.RAINHHMX12,
  qryWGEN_12_SOLARAV.SOLARAV1,
  qryWGEN_12_SOLARAV.SOLARAV2,
  qryWGEN_12_SOLARAV.SOLARAV3,
  qryWGEN_12_SOLARAV.SOLARAV4,
  qryWGEN_12_SOLARAV.SOLARAV5,
  qryWGEN_12_SOLARAV.SOLARAV6,
  qryWGEN_12_SOLARAV.SOLARAV7,
  qryWGEN_12_SOLARAV.SOLARAV8,
  qryWGEN_12_SOLARAV.SOLARAV9,
  qryWGEN_12_SOLARAV.SOLARAV10,
  qryWGEN_12_SOLARAV.SOLARAV11,
  qryWGEN_12_SOLARAV.SOLARAV12,
  qryWGEN_13_DEWPT.DEWPT1,
  qryWGEN_13_DEWPT.DEWPT2,
  qryWGEN_13_DEWPT.DEWPT3,
  qryWGEN_13_DEWPT.DEWPT4,
  qryWGEN_13_DEWPT.DEWPT5,
  qryWGEN_13_DEWPT.DEWPT6,
  qryWGEN_13_DEWPT.DEWPT7,
  qryWGEN_13_DEWPT.DEWPT8,
  qryWGEN_13_DEWPT.DEWPT9,
  qryWGEN_13_DEWPT.DEWPT10,
  qryWGEN_13_DEWPT.DEWPT11,
  qryWGEN_13_DEWPT.DEWPT12,
  qryWGEN_14_WNDAV.WNDAV1,
  qryWGEN_14_WNDAV.WNDAV2,
  qryWGEN_14_WNDAV.WNDAV3,
  qryWGEN_14_WNDAV.WNDAV4,
  qryWGEN_14_WNDAV.WNDAV5,
  qryWGEN_14_WNDAV.WNDAV6,
  qryWGEN_14_WNDAV.WNDAV7,
  qryWGEN_14_WNDAV.WNDAV8,
  qryWGEN_14_WNDAV.WNDAV9,
  qryWGEN_14_WNDAV.WNDAV10,
  qryWGEN_14_WNDAV.WNDAV11,
  qryWGEN_14_WNDAV.WNDAV12,
  qryWGEN_08_PR_W1.PR_W1_4,
  qryWGEN_08_PR_W1.PR_W1_5,
  qryWGEN_08_PR_W1.PR_W1_6,
  qryWGEN_08_PR_W1.PR_W1_7,
  qryWGEN_08_PR_W1.PR_W1_8,
  qryWGEN_08_PR_W1.PR_W1_9,
  qryWGEN_08_PR_W1.PR_W1_10,
  qryWGEN_08_PR_W1.PR_W1_11,
  qryWGEN_08_PR_W1.PR_W1_12,
  qryWGEN_09_PR_W2.PR_W2_1,
  qryWGEN_09_PR_W2.PR_W2_2,
  qryWGEN_09_PR_W2.PR_W2_3,
  qryWGEN_09_PR_W2.PR_W2_4,
  qryWGEN_09_PR_W2.PR_W2_5,
  qryWGEN_09_PR_W2.PR_W2_6,
  qryWGEN_09_PR_W2.PR_W2_7,
  qryWGEN_09_PR_W2.PR_W2_8,
  qryWGEN_09_PR_W2.PR_W2_9,
  qryWGEN_09_PR_W2.PR_W2_10,
  qryWGEN_09_PR_W2.PR_W2_11,
  qryWGEN_09_PR_W2.PR_W2_12,
  qryWGEN_10_PCPD.PCPD1,
  qryWGEN_10_PCPD.PCPD2,
  qryWGEN_10_PCPD.PCPD3,
  qryWGEN_10_PCPD.PCPD4,
  qryWGEN_10_PCPD.PCPD5,
  qryWGEN_10_PCPD.PCPD6,
  qryWGEN_10_PCPD.PCPD7,
  qryWGEN_10_PCPD.PCPD8,
  qryWGEN_10_PCPD.PCPD9,
  qryWGEN_10_PCPD.PCPD10,
  qryWGEN_10_PCPD.PCPD11,
  qryWGEN_10_PCPD.PCPD12,
  qryWGEN_11_RAINHHMX.RAINHHMX1
FROM qryWGEN_09_PR_W2, qryWGEN_12_SOLARAV, qryWGEN_08_PR_W1, tblStations, qryWGEN_01_TMPMX, qryWGEN_02_TMPMN, qryWGEN_03_TMPSTDMX, qryWGEN_04_TMPSTDMN, qryWGEN_05_PCPMM, qryWGEN_06_PCPSTD, qryWGEN_07_PCPSKW, qryWGEN_10_PCPD, qryWGEN_11_RAINHHMX, qryWGEN_13_DEWPT, qryWGEN_14_WNDAV
JOIN tblStations -> qryWGEN_06_PCPSTD (flag 2) ON tblStations.[Station Code] = qryWGEN_06_PCPSTD.[Station Code]
JOIN tblStations -> qryWGEN_09_PR_W2 (flag 2) ON tblStations.[Station Code] = qryWGEN_09_PR_W2.[Station Code]
JOIN tblStations -> qryWGEN_05_PCPMM (flag 2) ON tblStations.[Station Code] = qryWGEN_05_PCPMM.[Station Code]
JOIN tblStations -> qryWGEN_01_TMPMX (flag 2) ON tblStations.[Station Code] = qryWGEN_01_TMPMX.[Station Code]
JOIN tblStations -> qryWGEN_01_TMPMX (flag 2) ON tblStations.[Station Code] = qryWGEN_01_TMPMX.[Station Code]
JOIN tblStations -> qryWGEN_01_TMPMX (flag 2) ON tblStations.[Station Code] = qryWGEN_01_TMPMX.[Station Code]
JOIN tblStations -> qryWGEN_02_TMPMN (flag 2) ON tblStations.[Station Code] = qryWGEN_02_TMPMN.[Station Code]
JOIN tblStations -> qryWGEN_02_TMPMN (flag 2) ON tblStations.[Station Code] = qryWGEN_02_TMPMN.[Station Code]
JOIN tblStations -> qryWGEN_03_TMPSTDMX (flag 2) ON tblStations.[Station Code] = qryWGEN_03_TMPSTDMX.[Station Code]
JOIN tblStations -> qryWGEN_03_TMPSTDMX (flag 2) ON tblStations.[Station Code] = qryWGEN_03_TMPSTDMX.[Station Code]
JOIN tblStations -> qryWGEN_04_TMPSTDMN (flag 2) ON tblStations.[Station Code] = qryWGEN_04_TMPSTDMN.[Station Code]
JOIN tblStations -> qryWGEN_07_PCPSKW (flag 2) ON tblStations.[Station Code] = qryWGEN_07_PCPSKW.[Station Code]
JOIN tblStations -> qryWGEN_08_PR_W1 (flag 2) ON tblStations.[Station Code] = qryWGEN_08_PR_W1.[Station Code]
JOIN tblStations -> qryWGEN_10_PCPD (flag 2) ON tblStations.[Station Code] = qryWGEN_10_PCPD.[Station Code]
JOIN tblStations -> qryWGEN_11_RAINHHMX (flag 2) ON tblStations.[Station Code] = qryWGEN_11_RAINHHMX.[Station Code]
JOIN tblStations -> qryWGEN_12_SOLARAV (flag 2) ON tblStations.[Station Code] = qryWGEN_12_SOLARAV.[Station Code]
JOIN tblStations -> qryWGEN_13_DEWPT (flag 2) ON tblStations.[Station Code] = qryWGEN_13_DEWPT.[Station Code]
JOIN tblStations -> qryWGEN_14_WNDAV (flag 2) ON tblStations.[Station Code] = qryWGEN_14_WNDAV.[Station Code]

-- ===== qryWGEN_BAK_ORIGINAL
-- None
SELECT
  qryWGEN_03_TMPSTDMX.TMPSTDMX10,
  qryWGEN_03_TMPSTDMX.TMPSTDMX3,
  qryWGEN_03_TMPSTDMX.TMPSTDMX4,
  qryWGEN_03_TMPSTDMX.TMPSTDMX5,
  qryWGEN_03_TMPSTDMX.TMPSTDMX6,
  qryWGEN_03_TMPSTDMX.TMPSTDMX7,
  qryWGEN_03_TMPSTDMX.TMPSTDMX8,
  qryWGEN_03_TMPSTDMX.TMPSTDMX9,
  qryWGEN_03_TMPSTDMX.TMPSTDMX11,
  qryWGEN_03_TMPSTDMX.TMPSTDMX12,
  qryWGEN_04_TMPSTDMN.TMPSTDMN1,
  qryWGEN_04_TMPSTDMN.TMPSTDMN2,
  qryWGEN_04_TMPSTDMN.TMPSTDMN3,
  qryWGEN_04_TMPSTDMN.TMPSTDMN4,
  qryWGEN_04_TMPSTDMN.TMPSTDMN5,
  qryWGEN_04_TMPSTDMN.TMPSTDMN6,
  qryWGEN_04_TMPSTDMN.TMPSTDMN7,
  qryWGEN_04_TMPSTDMN.TMPSTDMN8,
  qryWGEN_04_TMPSTDMN.TMPSTDMN9,
  qryWGEN_04_TMPSTDMN.TMPSTDMN10,
  qryWGEN_04_TMPSTDMN.TMPSTDMN11,
  qryWGEN_04_TMPSTDMN.TMPSTDMN12,
  qryWGEN_05_PCPMM.PCPMM1,
  qryWGEN_05_PCPMM.PCPMM2,
  qryWGEN_05_PCPMM.PCPMM3,
  qryWGEN_05_PCPMM.PCPMM4,
  qryWGEN_05_PCPMM.PCPMM5,
  qryWGEN_05_PCPMM.PCPMM6,
  qryWGEN_05_PCPMM.PCPMM7,
  qryWGEN_05_PCPMM.PCPMM8,
  qryWGEN_05_PCPMM.PCPMM9,
  qryWGEN_05_PCPMM.PCPMM10,
  qryWGEN_05_PCPMM.PCPMM11,
  qryWGEN_05_PCPMM.PCPMM12,
  qryWGEN_06_PCPSTD.PCPSTD1,
  qryWGEN_06_PCPSTD.PCPSTD2,
  qryWGEN_06_PCPSTD.PCPSTD3,
  qryWGEN_06_PCPSTD.PCPSTD4,
  qryWGEN_06_PCPSTD.PCPSTD5,
  qryWGEN_06_PCPSTD.PCPSTD6,
  qryWGEN_06_PCPSTD.PCPSTD7,
  qryWGEN_06_PCPSTD.PCPSTD8,
  qryWGEN_06_PCPSTD.PCPSTD9,
  qryWGEN_06_PCPSTD.PCPSTD10,
  qryWGEN_06_PCPSTD.PCPSTD11,
  qryWGEN_06_PCPSTD.PCPSTD12,
  qryWGEN_07_PCPSKW.PCPSKW1,
  qryWGEN_07_PCPSKW.PCPSKW2,
  qryWGEN_07_PCPSKW.PCPSKW3,
  qryWGEN_07_PCPSKW.PCPSKW4,
  qryWGEN_07_PCPSKW.PCPSKW5,
  qryWGEN_07_PCPSKW.PCPSKW6,
  qryWGEN_07_PCPSKW.PCPSKW7,
  qryWGEN_07_PCPSKW.PCPSKW8,
  qryWGEN_07_PCPSKW.PCPSKW9,
  qryWGEN_07_PCPSKW.PCPSKW10,
  qryWGEN_07_PCPSKW.PCPSKW11,
  qryWGEN_07_PCPSKW.PCPSKW12,
  qryWGEN_08_PR_W1.PR_W1_1,
  qryWGEN_08_PR_W1.PR_W1_2,
  qryWGEN_08_PR_W1.PR_W1_3,
  qryWGEN_01_TMPMX.TMPMX5,
  qryWGEN_01_TMPMX.TMPMX8,
  qryWGEN_01_TMPMX.TMPMX4,
  tblStations.[Station Name] AS [STATION],
  tblStations.Latitude AS [WLATITUDE],
  tblStations.Longitude AS [WLONGITUDE],
  tblStations.Elevation AS [WELEV],
  10 AS [RAIN_YRS],
  qryWGEN_01_TMPMX.TMPMX1,
  qryWGEN_01_TMPMX.TMPMX2,
  qryWGEN_01_TMPMX.TMPMX3,
  qryWGEN_01_TMPMX.TMPMX6,
  qryWGEN_01_TMPMX.TMPMX7,
  qryWGEN_01_TMPMX.TMPMX9,
  qryWGEN_01_TMPMX.TMPMX10,
  qryWGEN_01_TMPMX.TMPMX11,
  qryWGEN_01_TMPMX.TMPMX12,
  qryWGEN_02_TMPMN.TMPMN1,
  qryWGEN_02_TMPMN.TMPMN2,
  qryWGEN_02_TMPMN.TMPMN3,
  qryWGEN_02_TMPMN.TMPMN4,
  qryWGEN_02_TMPMN.TMPMN5,
  qryWGEN_02_TMPMN.TMPMN6,
  qryWGEN_02_TMPMN.TMPMN7,
  qryWGEN_02_TMPMN.TMPMN8,
  qryWGEN_02_TMPMN.TMPMN9,
  qryWGEN_02_TMPMN.TMPMN10,
  qryWGEN_02_TMPMN.TMPMN11,
  qryWGEN_02_TMPMN.TMPMN12,
  qryWGEN_03_TMPSTDMX.TMPSTDMX1,
  qryWGEN_03_TMPSTDMX.TMPSTDMX2,
  qryWGEN_11_RAINHHMX.RAINHHMX2,
  qryWGEN_11_RAINHHMX.RAINHHMX3,
  qryWGEN_11_RAINHHMX.RAINHHMX4,
  qryWGEN_11_RAINHHMX.RAINHHMX5,
  qryWGEN_11_RAINHHMX.RAINHHMX6,
  qryWGEN_11_RAINHHMX.RAINHHMX7,
  qryWGEN_11_RAINHHMX.RAINHHMX8,
  qryWGEN_11_RAINHHMX.RAINHHMX9,
  qryWGEN_11_RAINHHMX.RAINHHMX10,
  qryWGEN_11_RAINHHMX.RAINHHMX11,
  qryWGEN_11_RAINHHMX.RAINHHMX12,
  qryWGEN_12_SOLARAV.SOLARAV1,
  qryWGEN_12_SOLARAV.SOLARAV2,
  qryWGEN_12_SOLARAV.SOLARAV3,
  qryWGEN_12_SOLARAV.SOLARAV4,
  qryWGEN_12_SOLARAV.SOLARAV5,
  qryWGEN_12_SOLARAV.SOLARAV6,
  qryWGEN_12_SOLARAV.SOLARAV7,
  qryWGEN_12_SOLARAV.SOLARAV8,
  qryWGEN_12_SOLARAV.SOLARAV9,
  qryWGEN_12_SOLARAV.SOLARAV10,
  qryWGEN_12_SOLARAV.SOLARAV11,
  qryWGEN_12_SOLARAV.SOLARAV12,
  qryWGEN_13_DEWPT.DEWPT1,
  qryWGEN_13_DEWPT.DEWPT2,
  qryWGEN_13_DEWPT.DEWPT3,
  qryWGEN_13_DEWPT.DEWPT4,
  qryWGEN_13_DEWPT.DEWPT5,
  qryWGEN_13_DEWPT.DEWPT6,
  qryWGEN_13_DEWPT.DEWPT7,
  qryWGEN_13_DEWPT.DEWPT8,
  qryWGEN_13_DEWPT.DEWPT9,
  qryWGEN_13_DEWPT.DEWPT10,
  qryWGEN_13_DEWPT.DEWPT11,
  qryWGEN_13_DEWPT.DEWPT12,
  qryWGEN_14_WNDAV.WNDAV1,
  qryWGEN_14_WNDAV.WNDAV2,
  qryWGEN_14_WNDAV.WNDAV3,
  qryWGEN_14_WNDAV.WNDAV4,
  qryWGEN_14_WNDAV.WNDAV5,
  qryWGEN_14_WNDAV.WNDAV6,
  qryWGEN_14_WNDAV.WNDAV7,
  qryWGEN_14_WNDAV.WNDAV8,
  qryWGEN_14_WNDAV.WNDAV9,
  qryWGEN_14_WNDAV.WNDAV10,
  qryWGEN_14_WNDAV.WNDAV11,
  qryWGEN_14_WNDAV.WNDAV12,
  qryWGEN_08_PR_W1.PR_W1_4,
  qryWGEN_08_PR_W1.PR_W1_5,
  qryWGEN_08_PR_W1.PR_W1_6,
  qryWGEN_08_PR_W1.PR_W1_7,
  qryWGEN_08_PR_W1.PR_W1_8,
  qryWGEN_08_PR_W1.PR_W1_9,
  qryWGEN_08_PR_W1.PR_W1_10,
  qryWGEN_08_PR_W1.PR_W1_11,
  qryWGEN_08_PR_W1.PR_W1_12,
  qryWGEN_09_PR_W2.PR_W2_1,
  qryWGEN_09_PR_W2.PR_W2_2,
  qryWGEN_09_PR_W2.PR_W2_3,
  qryWGEN_09_PR_W2.PR_W2_4,
  qryWGEN_09_PR_W2.PR_W2_5,
  qryWGEN_09_PR_W2.PR_W2_6,
  qryWGEN_09_PR_W2.PR_W2_7,
  qryWGEN_09_PR_W2.PR_W2_8,
  qryWGEN_09_PR_W2.PR_W2_9,
  qryWGEN_09_PR_W2.PR_W2_10,
  qryWGEN_09_PR_W2.PR_W2_11,
  qryWGEN_09_PR_W2.PR_W2_12,
  qryWGEN_10_PCPD.PCPD1,
  qryWGEN_10_PCPD.PCPD2,
  qryWGEN_10_PCPD.PCPD3,
  qryWGEN_10_PCPD.PCPD4,
  qryWGEN_10_PCPD.PCPD5,
  qryWGEN_10_PCPD.PCPD6,
  qryWGEN_10_PCPD.PCPD7,
  qryWGEN_10_PCPD.PCPD8,
  qryWGEN_10_PCPD.PCPD9,
  qryWGEN_10_PCPD.PCPD10,
  qryWGEN_10_PCPD.PCPD11,
  qryWGEN_10_PCPD.PCPD12,
  qryWGEN_11_RAINHHMX.RAINHHMX1
FROM qryWGEN_09_PR_W2, qryWGEN_12_SOLARAV, qryWGEN_08_PR_W1, tblStations, qryWGEN_01_TMPMX, qryWGEN_02_TMPMN, qryWGEN_03_TMPSTDMX, qryWGEN_04_TMPSTDMN, qryWGEN_05_PCPMM, qryWGEN_06_PCPSTD, qryWGEN_07_PCPSKW, qryWGEN_10_PCPD, qryWGEN_11_RAINHHMX, qryWGEN_13_DEWPT, qryWGEN_14_WNDAV
JOIN tblStations -> qryWGEN_06_PCPSTD (flag 1) ON tblStations.[Station Code] = qryWGEN_06_PCPSTD.[Station Code]
JOIN tblStations -> qryWGEN_09_PR_W2 (flag 1) ON tblStations.[Station Code] = qryWGEN_09_PR_W2.[Station Code]
JOIN tblStations -> qryWGEN_05_PCPMM (flag 1) ON tblStations.[Station Code] = qryWGEN_05_PCPMM.[Station Code]
JOIN tblStations -> qryWGEN_01_TMPMX (flag 1) ON tblStations.[Station Code] = qryWGEN_01_TMPMX.[Station Code]
JOIN tblStations -> qryWGEN_01_TMPMX (flag 1) ON tblStations.[Station Code] = qryWGEN_01_TMPMX.[Station Code]
JOIN tblStations -> qryWGEN_01_TMPMX (flag 1) ON tblStations.[Station Code] = qryWGEN_01_TMPMX.[Station Code]
JOIN tblStations -> qryWGEN_02_TMPMN (flag 1) ON tblStations.[Station Code] = qryWGEN_02_TMPMN.[Station Code]
JOIN tblStations -> qryWGEN_02_TMPMN (flag 1) ON tblStations.[Station Code] = qryWGEN_02_TMPMN.[Station Code]
JOIN tblStations -> qryWGEN_03_TMPSTDMX (flag 1) ON tblStations.[Station Code] = qryWGEN_03_TMPSTDMX.[Station Code]
JOIN tblStations -> qryWGEN_03_TMPSTDMX (flag 1) ON tblStations.[Station Code] = qryWGEN_03_TMPSTDMX.[Station Code]
JOIN tblStations -> qryWGEN_04_TMPSTDMN (flag 1) ON tblStations.[Station Code] = qryWGEN_04_TMPSTDMN.[Station Code]
JOIN tblStations -> qryWGEN_07_PCPSKW (flag 1) ON tblStations.[Station Code] = qryWGEN_07_PCPSKW.[Station Code]
JOIN tblStations -> qryWGEN_08_PR_W1 (flag 1) ON tblStations.[Station Code] = qryWGEN_08_PR_W1.[Station Code]
JOIN tblStations -> qryWGEN_10_PCPD (flag 1) ON tblStations.[Station Code] = qryWGEN_10_PCPD.[Station Code]
JOIN tblStations -> qryWGEN_11_RAINHHMX (flag 1) ON tblStations.[Station Code] = qryWGEN_11_RAINHHMX.[Station Code]
JOIN tblStations -> qryWGEN_12_SOLARAV (flag 1) ON tblStations.[Station Code] = qryWGEN_12_SOLARAV.[Station Code]
JOIN tblStations -> qryWGEN_13_DEWPT (flag 1) ON tblStations.[Station Code] = qryWGEN_13_DEWPT.[Station Code]
JOIN tblStations -> qryWGEN_14_WNDAV (flag 1) ON tblStations.[Station Code] = qryWGEN_14_WNDAV.[Station Code]

-- ===== ~sq_cfrmStationsData~sq_cfrmtblStations
-- None
SELECT
  
FROM tblStations

