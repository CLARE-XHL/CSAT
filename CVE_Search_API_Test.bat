@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul

set "BASE_URL=https://search.cve.org"
set "RESULT_FILE=CVE_Search_API_Result-%date:~0,4%%date:~5,2%%date:~8,2%-%time:~0,2%%time:~3,2%%time:~6,2%.json"
set "RESULT_FILE=%RESULT_FILE: =0%"

echo ======================================
echo CVE Search API Beta Test Helper / CVE Search API Beta 测试辅助工具
echo Community project - not an official CVE/AWG tool / 社区项目，不是 CVE/AWG 官方工具
echo ======================================
echo.
echo [0] Run all tests / 运行全部测试
echo [1] Health check / 健康检查
echo [2] Ready check / 就绪检查
echo [3] Search by CVE ID / 按 CVE 编号查询
echo [4] Keyword search / 关键词查询
echo [5] Raw web search / 原始文本检索
echo [6] Invalid CVE ID test / 非法 CVE 编号测试
echo [7] Fetch OpenAPI description / 获取 OpenAPI 描述
echo.
set /p CHOICE=Choice / 请选择:

if "%CHOICE%"=="0" goto :ALL
if "%CHOICE%"=="1" goto :HEALTH
if "%CHOICE%"=="2" goto :READY
if "%CHOICE%"=="3" goto :CVE
if "%CHOICE%"=="4" goto :KEYWORD
if "%CHOICE%"=="5" goto :WEB
if "%CHOICE%"=="6" goto :INVALID
if "%CHOICE%"=="7" goto :OPENAPI
goto :END

:ALL
call :HEALTH
call :READY
call :CVE
call :KEYWORD
call :WEB
call :INVALID
call :OPENAPI
goto :END

:HEALTH
echo.
echo === Health check / 健康检查 ===
curl.exe -s -w "\nHTTP_STATUS:%%{http_code}\n" "%BASE_URL%/api/health-check"
goto :EOF

:READY
echo.
echo === Ready check / 就绪检查 ===
curl.exe -s -w "\nHTTP_STATUS:%%{http_code}\n" "%BASE_URL%/api/ready-check"
goto :EOF

:CVE
echo.
echo === Search by CVE ID / 按 CVE 编号查询 ===
curl.exe -s -X POST "%BASE_URL%/search" ^
  -H "Content-Type: application/json" ^
  -d "{\"query\":\"CVE-2021-44228\"}" ^
  -w "\nHTTP_STATUS:%%{http_code}\n"
goto :EOF

:KEYWORD
echo.
echo === Keyword search / 关键词查询 ===
curl.exe -s -X POST "%BASE_URL%/search" ^
  -H "Content-Type: application/json" ^
  -d "{\"query\":\"log4j\"}" ^
  -w "\nHTTP_STATUS:%%{http_code}\n"
goto :EOF

:WEB
echo.
echo === Raw web search / 原始文本检索 ===
curl.exe -s -X POST "%BASE_URL%/webSearch" ^
  -H "Content-Type: application/json" ^
  -d "{\"query\":\"CVE-2021-44228\"}" ^
  -w "\nHTTP_STATUS:%%{http_code}\n"
goto :EOF

:INVALID
echo.
echo === Invalid CVE ID test / 非法 CVE 编号测试 ===
curl.exe -s -X POST "%BASE_URL%/search" ^
  -H "Content-Type: application/json" ^
  -d "{\"query\":\"NOT-A-CVE-ID-0000\"}" ^
  -w "\nHTTP_STATUS:%%{http_code}\n"
goto :EOF

:OPENAPI
echo.
echo === Fetch OpenAPI description / 获取 OpenAPI 描述 ===
curl.exe -s "%BASE_URL%/openapi.json" -o openapi.json
echo Saved to openapi.json / 已保存到 openapi.json
goto :EOF

:END
echo.
echo Test finished / 测试完成.
pause
