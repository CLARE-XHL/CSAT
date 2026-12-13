# CVE Search API Strict Test Tool

A lightweight, strict-validation test helper for the official CVE Search API Beta. It is designed to test the exact schemas, boundary conditions, and advanced filters defined in the official OAS 3.0 documentation. / 一个针对官方 CVE Search API Beta 的轻量级严格验证测试辅助工具。它旨在测试官方 OAS 3.0 文档中定义的确切模式、边界条件和高级过滤器。

> This is a community project. It is not an official AWG or CVE Program tool. It is intended for the public Beta environment only and must not be used in production. / 这是社区项目，不是 AWG 或 CVE Program 的官方工具。它仅用于公开 Beta 环境，不得用于生产环境。

## 1. Overview / 概述

According to the official documentation, the CVE Search API (v1.1.0-beta) provides programmatic access to retrieve all matching CVE records by applying request inputs as filters. / 根据官方文档，CVE 搜索 API (v1.1.0-beta) 提供编程访问，通过应用请求输入作为过滤器来检索所有匹配的 CVE 记录。

Unlike simple text searches, this API uses a POST JSON body with specific fields like `cveIds`, `keywordSearch`, and `cweIds` to construct precise queries. / 与简单的文本搜索不同，此 API 使用 POST JSON 请求体，配合 `cveIds`、`keywordSearch` 和 `cweIds` 等特定字段来构建精确查询。

### 1.1 Strict Schemas / 严格模式

The API validates all incoming requests against the OpenAPI 3.0 specification. Unknown fields (e.g., `"query": "..."`) will return `HTTP 400 INVALID_PARAM`. / API 会根据 OpenAPI 3.0 规范验证所有传入的请求。未知字段（例如 `"query": "..."`）将返回 `HTTP 400 INVALID_PARAM`。

## 2. Tool Editions / 工具版本说明

This repository provides two batch scripts tailored for different testing purposes: / 本仓库提供两个批处理脚本，针对不同的测试目的：

| Script / 脚本 | Purpose / 用途 | Output Size / 输出大小 | Use Case / 适用场景 |
| :--- | :--- | :--- | :--- |
| **`Basic.bat`** | Quick schema validation and response checking. / 快速模式验证与响应检查。 | Small (~ KB) / 小 | Daily basic smoke tests. / 日常基础冒烟测试。 |
| **`FULL.bat`** | Full payload stress testing and data analysis. / 全量负载压测与数据分析。 | **Large (~ 234 KB)** / 大 | Analyzing payload bloat, testing downstream parser limits. / 分析负载膨胀，测试下游解析器极限。 |

> **Why two versions?** The `FULL` version captures the complete raw JSON responses without truncation. Since the API defaults to `scope: FULL`, a single query returning 20 records can generate a massive 234KB payload. This is critical for performance testing. / **为什么要两个版本？** `FULL` 版本不截断，会保存完整的原始 JSON 响应。由于 API 默认 `scope` 为 `FULL`，单次查询 20 条记录就能生成高达 234KB 的庞大负载。这对于性能测试至关重要。

## 3. Core Request Parameters / 核心请求参数

### 3.1 Direct Search / 直接搜索

- **`cveIds`**: A comma-separated list of CVE IDs (max 100 IDs). / 以逗号分隔的 CVE 编号列表（最多 100 个）。
- **`keywordSearch`**: Searches description text (max 512 chars, 64 terms). / 搜索描述文本（最多 512 个字符，64 个词）。
- **`keywordExactMatch`**: Boolean. If true, uses an analyzed phrase query instead of prefix matching. / 布尔值。如果为 true，则使用分析的短语查询而不是前缀匹配。
- **`cweIds`**: Comma-separated CWE IDs (e.g., `CWE-79,CWE-89`). / 以逗号分隔的 CWE 编号（例如 `CWE-79,CWE-89`）。

### 3.2 Advanced Filters & Pagination / 高级过滤器与分页

- **`scope`**: Controls container matching (`FULL`, `CNA_ONLY`, `ADP_ONLY`). Defaults to `FULL`. / 控制容器匹配（`FULL`、`CNA_ONLY`、`ADP_ONLY`）。默认为 `FULL`。
- **`resultsPerPage`**: Max 500 records per page. Defaults to 20. / 每页最多 500 条记录。默认为 20。
- **`sort`**: An object containing `property` (`cveId` or `datePublished`) and `order` (`asc` or `desc`). / 一个包含 `property`（`cveId` 或 `datePublished`）和 `order`（`asc` 或 `desc`）的对象。

## 4. Semantic Post-Filtering / 语义后置过滤

Certain filters (e.g., CVSS vectors, CPE matching, and knownExploited searches) use semantic post-filtering. / 某些过滤器（例如 CVSS 向量、CPE 匹配和 knownExploited 搜索）使用语义后置过滤。

This means they evaluate at most 10,000 search candidates, so the returned `totalResults` and pages include only matches found within that bounded candidate set. / 这意味着它们最多评估 10,000 个搜索候选者，因此返回的 `totalResults` 和页面仅包含在该有界候选集内找到的匹配项。

## 5. How to Use the Tools / 如何使用本工具

1. Download `Basic.bat` or `FULL.bat` from the repository. / 从仓库下载 `Basic.bat` 或 `FULL.bat`。
2. Double-click the chosen script on a Windows machine (no installation required). / 在 Windows 机器上双击运行所选脚本（无需安装）。
3. The scripts perform five strict tests covering core API behaviors: / 脚本将执行五项严格测试，涵盖核心 API 行为：
   - Test 1: Exact CVE ID Search / 测试 1：精确 CVE 编号搜索
   - Test 2: Keyword Search / 测试 2：关键词搜索
   - Test 3: CWE Search / 测试 3：CWE 搜索
   - Test 4: Pagination & Sorting / 测试 4：分页与排序
   - Test 5: Invalid CVE ID (Negative Test) / 测试 5：非法 CVE 编号（反向测试）
4. All raw JSON responses and HTTP status codes will be saved to a timestamped `.json` file in the same directory. / 所有原始 JSON 响应和 HTTP 状态码都将保存到同目录下带时间戳的 `.json` 文件中。

## 6. Known Issues & Observations / 已知问题与观察

- **Missing OpenAPI Endpoint**: The official Swagger UI lists a `GET /openapi.json` endpoint, but it currently returns a 404 error. / **缺失 OpenAPI 端点**：官方 Swagger UI 列出了 `GET /openapi.json` 端点，但目前返回 404 错误。
- **Payload Bloat (Critical)**: The `scope` parameter defaults to `FULL`. Our tests show that a single query returning 20 records can exceed **234 KB** in payload size due to extensive ADP containers. This causes significant latency (up to 5.7s in basic clients) and memory overhead. / **负载膨胀（严重）**：`scope` 参数默认为 `FULL`。我们的测试表明，由于包含大量 ADP 容器，单次查询 20 条记录的负载大小可超过 **234 KB**。这会导致显著的延迟（在基础客户端中高达 5.7 秒）和内存开销。

## 7. Feedback / 反馈

If you find unexpected behavior, API inconsistencies, unclear errors, or other issues, please open an issue in the official repository: / 如果发现异常行为、API 不一致、错误提示不清晰或其他问题，请在官方仓库提交 Issue：

[https://github.com/CVEProject/CVE-Search-API](https://github.com/CVEProject/CVE-Search-API)

## 8. License / 许可证

Licensed under the MIT License. / 采用 MIT 许可证。

Made by CLARE-XHL. / 由 CLARE-XHL 开发。
