@echo off
setlocal EnableDelayedExpansion

set "BASE_URL=https://search.cve.org"
set "RESULT_FILE=CVE_API_Strict_Test.json"

echo ======================================
echo CVE Search API Strict Test (Based on OAS 3.0)
echo This is a community project. It is not an official AWG or CVE Program tool.
echo ======================================
echo.

echo [TEST 1] Exact CVE ID Search (cveIds)...
curl.exe -s -X POST "%BASE_URL%/search" -H "Content-Type: application/json" -d "{\"cveIds\":\"CVE-2021-44228\"}" -w "\nHTTP_STATUS: %%{http_code}\n\n" > "%RESULT_FILE%"

echo [TEST 2] Keyword Search (keywordSearch)...
curl.exe -s -X POST "%BASE_URL%/search" -H "Content-Type: application/json" -d "{\"keywordSearch\":\"remote code execution\"}" -w "\nHTTP_STATUS: %%{http_code}\n\n" >> "%RESULT_FILE%"

echo [TEST 3] CWE Search (cweIds)...
curl.exe -s -X POST "%BASE_URL%/search" -H "Content-Type: application/json" -d "{\"cweIds\":\"CWE-79,CWE-89\"}" -w "\nHTTP_STATUS: %%{http_code}\n\n" >> "%RESULT_FILE%"

echo [TEST 4] Pagination & Sorting (resultsPerPage + sort)...
curl.exe -s -X POST "%BASE_URL%/search" -H "Content-Type: application/json" -d "{\"keywordSearch\":\"buffer overflow\",\"resultsPerPage\":5,\"sort\":{\"property\":\"datePublished\",\"order\":\"desc\"}}" -w "\nHTTP_STATUS: %%{http_code}\n\n" >> "%RESULT_FILE%"

echo [TEST 5] Invalid CVE ID format (Negative Test)...
curl.exe -s -X POST "%BASE_URL%/search" -H "Content-Type: application/json" -d "{\"cveIds\":\"NOT-A-CVE\"}" -w "\nHTTP_STATUS: %%{http_code}\n\n" >> "%RESULT_FILE%"

type "%RESULT_FILE%"
echo.
echo Testing finished. Results saved to %RESULT_FILE%
pause
