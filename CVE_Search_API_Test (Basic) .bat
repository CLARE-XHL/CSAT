@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul

:: ============================================================
:: CVE Search API Strict Test Script (Windows Batch Version)
:: This is a community project. It is not an official AWG or CVE Program tool.
:: Based on OAS 3.0 Specification
:: Author: CLARE-XHL
:: ============================================================

set "BASE_URL=https://search.cve.org"
set "OUTPUT_DIR=data"
if not exist "%OUTPUT_DIR%" mkdir "%OUTPUT_DIR%"

:: Generate timestamp (ISO 8601 format)
for /f "tokens=2 delims==" %%I in ('wmic os get localdatetime /value') do set datetime=%%I
set "TIMESTAMP=!datetime:~0,4!-!datetime:~4,2!-!datetime:~6,2!T!datetime:~8,2!-!datetime:~10,2!-!datetime:~12,2!Z"
set "RESULT_FILE=%OUTPUT_DIR%\CVE_API_Test_!TIMESTAMP!.json"

echo ======================================
echo CVE Search API Strict Test (Batch)
echo ======================================
echo.

:: Initialize JSON report structure
echo { > "%RESULT_FILE%"
echo   "metadata": { >> "%RESULT_FILE%"
echo     "baseUrl": "%BASE_URL%", >> "%RESULT_FILE%"
echo     "timestamp": "!TIMESTAMP!", >> "%RESULT_FILE%"
echo     "osVersion": "%OS%" >> "%RESULT_FILE%"
echo   }, >> "%RESULT_FILE%"
echo   "results": [ >> "%RESULT_FILE%"

:: ------------------------------------------------------------
:: Helper function: calculate duration and send request
:: ------------------------------------------------------------
set "TEST_COUNT=0"

:: Test 1: Exact CVE ID
call :RUN_TEST "Exact CVE ID Search" "{\"cveIds\":\"CVE-2021-44228\"}"
echo , >> "%RESULT_FILE%"

:: Test 2: Keyword search
call :RUN_TEST "Keyword Search" "{\"keywordSearch\":\"remote code execution\"}"
echo , >> "%RESULT_FILE%"

:: Test 3: CWE search
call :RUN_TEST "CWE Search" "{\"cweIds\":\"CWE-79,CWE-89\"}"
echo , >> "%RESULT_FILE%"

:: Test 4: Pagination and sorting
call :RUN_TEST "Pagination & Sorting" "{\"keywordSearch\":\"buffer overflow\",\"resultsPerPage\":5,\"sort\":{\"property\":\"datePublished\",\"order\":\"desc\"}}"
echo , >> "%RESULT_FILE%"

:: Test 5: Invalid CVE ID
call :RUN_TEST "Invalid CVE ID format (Negative Test)" "{\"cveIds\":\"NOT-A-CVE\"}"

:: Close JSON structure
echo   ] >> "%RESULT_FILE%"
echo } >> "%RESULT_FILE%"

echo.
echo Testing finished. Results saved to: %RESULT_FILE%
pause
exit /b

:: ============================================================
:: Core test function
:: ============================================================
:RUN_TEST
set "TEST_NAME=%~1"
set "PAYLOAD=%~2"
set /a TEST_COUNT+=1

echo [TEST %TEST_COUNT%] %TEST_NAME%...

:: Get high-precision millisecond timestamp using PowerShell
for /f %%a in ('powershell -NoProfile -Command "[Math]::Round((Get-Date -UFormat %%s) * 1000 + (Get-Date).Millisecond)"') do set "START_TIME=%%a"

:: Execute curl request, save temp response and get HTTP status code
curl.exe -s -w "%%{http_code}" -o temp_resp.json -X POST "%BASE_URL%/search" ^
  -H "Content-Type: application/json" ^
  -H "User-Agent: Linkest-Foundation-CVE-Test/1.0" ^
  -d "%PAYLOAD%" > temp_status.txt

set /p HTTP_STATUS=<temp_status.txt

for /f %%a in ('powershell -NoProfile -Command "[Math]::Round((Get-Date -UFormat %%s) * 1000 + (Get-Date).Millisecond)"') do set "END_TIME=%%a"

:: Calculate duration (milliseconds)
set /a DURATION_MS=END_TIME-START_TIME

:: Determine success
set "SUCCESS=false"
if %HTTP_STATUS% GEQ 200 if %HTTP_STATUS% LSS 300 set "SUCCESS=true"

:: Read response and truncate to first 500 characters (to avoid oversized JSON)
set "RESP_SNIPPET="
for /f "usebackq delims=" %%L in ("temp_resp.json") do (
    if not defined RESP_SNIPPET (
        set "RESP_SNIPPET=%%L"
    ) else (
        set "RESP_SNIPPET=!RESP_SNIPPET!%%L"
    )
)
set "RESP_SNIPPET=!RESP_SNIPPET:~0,500!"

:: Escape double quotes and backslashes in JSON string (basic version)
set "RESP_SNIPPET=!RESP_SNIPPET:\"=\"!"
set "RESP_SNIPPET=!RESP_SNIPPET:\\=\\!"

:: Write to JSON structure
echo     { >> "%RESULT_FILE%"
echo       "testName": "%TEST_NAME%", >> "%RESULT_FILE%"
echo       "requestPayload": %PAYLOAD%, >> "%RESULT_FILE%"
echo       "httpStatus": %HTTP_STATUS%, >> "%RESULT_FILE%"
echo       "durationMs": %DURATION_MS%, >> "%RESULT_FILE%"
echo       "success": %SUCCESS%, >> "%RESULT_FILE%"
echo       "responseSnippet": "%RESP_SNIPPET%..." >> "%RESULT_FILE%"
echo     } >> "%RESULT_FILE%"

echo  -^> Status: %HTTP_STATUS% ^| Time: %DURATION_MS%ms

:: Clean up temp files
del temp_resp.json temp_status.txt >nul 2>&1

goto :EOF
