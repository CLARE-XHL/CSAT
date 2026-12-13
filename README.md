# CVE Search API Strict Test Tool

A lightweight, strict-validation test helper for the official CVE Search API Beta. It is designed to test the exact schemas, boundary conditions, and advanced filters defined in the official OAS 3.0 documentation. / 一个针对官方 CVE Search API Beta 的轻量级严格验证测试辅助工具。它旨在测试官方 OAS 3.0 文档中定义的确切模式、边界条件和高级过滤器。

> This is a community project. It is not an official AWG or CVE Program tool. It is intended for the public Beta environment only and must not be used in production. / 这是社区项目，不是 AWG 或 CVE Program 的官方工具。它仅用于公开 Beta 环境，不得用于生产环境。

## 1. Overview / 概述

According to the official documentation, the CVE Search API (v1.1.0-beta) provides programmatic access to retrieve all matching CVE records by applying request inputs as filters. / 根据官方文档，CVE 搜索 API (v1.1.0-beta) 提供编程访问，通过应用请求输入作为过滤器来检索所有匹配的 CVE 记录。

Unlike simple text searches, this API uses a POST JSON body with specific fields like `cveIds`, `keywordSearch`, and `cweIds` to construct precise queries. / 与简单的文本搜索不同，此 API 使用 POST JSON 请求体，配合 `cveIds`、`keywordSearch` 和 `cweIds` 等特定字段来构建精确查询。

### 1.1 Strict Schemas / 严格模式

The API validates all incoming requests against the OpenAPI 3.0 specification. Unknown fields (e.g., `"query": "..."`) will return `HTTP 400 INVALID_PARAM`. / API 会根据 OpenAPI 3.0 规范验证所有传入的请求。未知字段（例如 `"query": "..."`）将返回 `HTTP 400 INVALID_PARAM`。

All enum values (e.g., scope, severity) are accepted case-insensitively and normalized to canonical values. / 所有枚举值（例如作用域、严重性）均接受不区分大小写的输入，并被规范化为标准值。

## 2. Core Request Parameters / 核心请求参数

### 2.1 Direct Search / 直接搜索

- **`cveIds`**: A comma-separated list of CVE IDs (max 100 IDs). / 以逗号分隔的 CVE 编号列表（最多 100 个）。
- **`keywordSearch`**: Searches description text (max 512 chars, 64 terms). / 搜索描述文本（最多 512 个字符，64 个词）。
- **`keywordExactMatch`**: Boolean. If true, uses an analyzed phrase query instead of prefix matching. / 布尔值。如果为 true，则使用分析的短语查询而不是前缀匹配。
- **`cweIds`**: Comma-separated CWE IDs (e.g., `CWE-79,CWE-89`). / 以逗号分隔的 CWE 编号（例如 `CWE-79,CWE-89`）。

### 2.2 Advanced Filters / 高级过滤器

- **`cvssV2Severity` / `cvssV3Severity` / `cvssV4Severity`**: Filter by qualitative severity (e.g., `CRITICAL`, `HIGH`). / 按定性严重性过滤（例如 `CRITICAL`、`HIGH`）。
- **`cpeName`**: Filter by exact CPE 2.3 asset name. / 按确切的 CPE 2.3 资产名称过滤。
- **`knownExploited`**: Boolean. Filters records with a KEV metric (requires `kevDateAddedStartDate` if true). / 布尔值。过滤具有 KEV 指标的记录（若为 true 则需要 `kevDateAddedStartDate`）。
- **`scope`**: Controls container matching (`FULL`, `CNA_ONLY`, `ADP_ONLY`). Defaults to `FULL`. / 控制容器匹配（`FULL`、`CNA_ONLY`、`ADP_ONLY`）。默认为 `FULL`。

### 2.3 Pagination & Sorting / 分页与排序

- **`resultsPerPage`**: Max 500 records per page. Defaults to 20. / 每页最多 500 条记录。默认为 20。
- **`pageNumber`**: One-based page number. Defaults to 1. / 从 1 开始的页码。默认为 1。
- **`sort`**: An object containing `property` (`cveId` or `datePublished`) and `order` (`asc` or `desc`). / 一个包含 `property`（`cveId` 或 `datePublished`）和 `order`（`asc` 或 `desc`）的对象。

## 3. Semantic Post-Filtering / 语义后置过滤

Certain filters (e.g., CVSS vectors, CPE matching, and knownExploited searches) use semantic post-filtering. / 某些过滤器（例如 CVSS 向量、CPE 匹配和 knownExploited 搜索）使用语义后置过滤。

This means they evaluate at most 10,000 search candidates, so the returned `totalResults` and pages include only matches found within that bounded candidate set. / 这意味着它们最多评估 10,000 个搜索候选者，因此返回的 `totalResults` 和页面仅包含在该有界候选集内找到的匹配项。

## 4. How to Use the Tool / 如何使用本工具

1. Download `CVE_Search_API_Test.bat`. / 下载 `CVE_Search_API_Test.bat`。
2. Double-click it on a Windows machine (no installation required). / 在 Windows 机器上双击运行（无需安装）。
3. The script performs five strict tests covering core API behaviors: / 该脚本执行五项严格测试，涵盖核心 API 行为：
   - Test 1: Exact CVE ID Search / 测试 1：精确 CVE 编号搜索
   - Test 2: Keyword Search / 测试 2：关键词搜索
   - Test 3: CWE Search / 测试 3：CWE 搜索
   - Test 4: Pagination & Sorting / 测试 4：分页与排序
   - Test 5: Invalid CVE ID (Negative Test) / 测试 5：非法 CVE 编号（反向测试）
4. All raw JSON responses and HTTP status codes will be saved to `CVE_API_Strict_Test.json`. / 所有原始 JSON 响应和 HTTP 状态码都将保存到 `CVE_API_Strict_Test.json`。

## 5. Known Issues / 已知问题

- The official Swagger UI lists a `GET /openapi.json` endpoint, but it returns a 404 error. / 官方 Swagger UI 列出了 `GET /openapi.json` 端点，但它返回 404 错误。
- The `scope` parameter defaults to `FULL`, which can cause significant JSON payload bloat for high-volume queries due to extensive ADP containers. / `scope` 参数默认为 `FULL`，由于包含大量 ADP 容器，这可能导致大容量查询产生显著的 JSON 负载膨胀。

## 6. Feedback / 反馈

If you find unexpected behavior, API inconsistencies, unclear errors, or other issues, please open an issue in the official repository: / 如果发现异常行为、API 不一致、错误提示不清晰或其他问题，请在官方仓库提交 Issue：

[https://github.com/CVEProject/CVE-Search-API](https://github.com/CVEProject/CVE-Search-API)

Please do not include internal meeting materials or non-public attachments. / 请勿包含内部会议材料或非公开附件。

## 7. License / 许可证

Licensed under the MIT License. / 采用 MIT 许可证。

Made by CLARE-XHL. / 由 CLARE-XHL 开发。
