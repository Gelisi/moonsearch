# MoonSearch MCP Server（本地知识库 Agent 工具）

一个**零外部 npm 依赖**的 Model Context Protocol (MCP) stdio Server，用零依赖的 Node.js ES Module 将 MoonSearch 浏览器/Node.js 引擎封装为 Claude Desktop、Cursor、Antigravity 等支持 MCP 的客户端可直接调用的本地知识库工具。

## 暴露的工具

| 工具 | 说明 |
| --- | --- |
| `index_directory` | 递归读取 Markdown 和文本文件，按标题切块并更新 BM25F 和 HNSW 索引。支持多目录和增量同步 |
| `search_hybrid_dsl` | 使用 MoonSearch 严格混合 Query DSL（布尔 AND/OR/NOT、字段限定、数值/日期区间、短语、通配符、模糊与语义向量融合）检索本地知识库 |
| `retrieve_rag_context_multi_query` | 对多个查询改写（中英翻译 / HyDE）做 N-way RRF + MMR 融合，并组装字符预算受限、带编号引用的 LLM RAG 上下文 |

## 前置条件

- Node.js >= 18
- 仓库根目录 `package.json` 已将 `@gelisi/moonsearch` 映射到预构建的 `demo/moonsearch_web.js` 与 `demo/moonsearch_web.d.ts`（无需执行 `npm install`）

## 增量同步

`index_directory` 默认清空所有目录的索引后重建。要保留已有索引，在**同一个服务进程**中传入 `reset: false`。例如，先索引 `docs`，再加入 `examples`，修改文档后只同步 `docs`。以下是三次调用的 `arguments`。

```jsonl
{"path":"docs","tags":["guide"]}
{"path":"examples","tags":["sample"],"reset":false}
{"path":"docs","tags":["guide"],"reset":false}
```

每次同步会读取文件，比较内容摘要和本次传入的标签。内容和标签均相同的文件会跳过切块和向量计算。省略 `tags` 等同于传入空数组。文档缩短时会移除多余的块，完整扫描结束后会清理已删除、已清空或不再符合收录条件的文件。同步一个目录不会清除其他目录的文档。

首个目录使用相对路径作为文档 ID（例如 `guide.md#0`）。后续目录会分配独立的 `id_prefix`（例如 `.moonsearch/2/guide.md#0`），避免同名文件覆盖。重置或退出进程后，目录记录和索引都会清空。

| 返回字段 | 含义 |
| --- | --- |
| `added_files`、`updated_files`、`unchanged_files`、`removed_files` | 本次新增、更新、未变化和移除的文件数 |
| `indexed_files`、`chunks` | 本次写入的文件数（新增 + 更新）和切块数 |
| `stats` | 所有已索引目录的引擎统计 |
| `scan_complete`、`truncated_at_limit`、`read_errors` | 是否完整扫描、是否超出文件数上限、读取失败次数 |

服务收录不超过 1 MiB 的非空 `.md`、`.mdx`、`.markdown`、`.txt`、`.rst` 和 `.adoc` 文件，忽略隐藏目录和常见构建目录。单次最多处理 500 个符合条件的文件。若超出上限或读取失败，`scan_complete` 为 `false`，此次增量同步会保留未扫描到的旧记录。请缩小索引范围或解决读取问题后再同步。

## 多来源引用

调用 `retrieve_rag_context_multi_query` 时，可传入以下参数。

```json
{
  "queries": ["delta snapshot CRC32", "增量 Delta 帧"],
  "limit": 3,
  "max_chars": 1000,
  "diverse_sources": true
}
```

`diverse_sources` 默认为 `false`。开启后，引擎优先从候选文件中各取一个块，再轮流补充其他块。两个目录下的同名文件有不同的 `parent_doc`，按两个来源计。可检查返回的 `citations[].parent_doc` 确认实际引用了哪些文件。若只有一个来源可用，仍可从中选取多个块。

## 自动化冒烟测试

```bash
# 在仓库根目录执行（会自动 spawn server.mjs 验证 initialize / tools/list / 3 个工具调用 / 错误分支）
node examples/mcp-server/test.mjs
# 或：npm test
```

## 手动冒烟测试

```bash
# 在仓库根目录执行：发送 JSON-RPC initialize + tools/list
printf '%s\n' \
  '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"cli","version":"0"}}}' \
  '{"jsonrpc":"2.0","method":"notifications/initialized"}' \
  '{"jsonrpc":"2.0","id":2,"method":"tools/list"}' \
  | node examples/mcp-server/server.mjs
```

也可以索引本仓库文档并检索：

```bash
printf '%s\n' \
  '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05"}}' \
  '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"index_directory","arguments":{"path":"docs","tags":["docs"]}}}' \
  '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"search_hybrid_dsl","arguments":{"query":"MSCH delta snapshot","limit":3}}}' \
  '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"retrieve_rag_context_multi_query","arguments":{"queries":["delta snapshot CRC32","增量 Delta 帧"],"limit":3,"max_chars":1000,"diverse_sources":true}}}' \
  | node examples/mcp-server/server.mjs
```

## 接入 Claude Desktop / Cursor

在客户端的 MCP 配置中添加（将路径替换为你的实际仓库路径）：

```json
{
  "mcpServers": {
    "moonsearch": {
      "command": "node",
      "args": ["/absolute/path/to/moonsearch/examples/mcp-server/server.mjs"]
    }
  }
}
```

Server 通过 stdin/stdout 传输换行分隔的 JSON-RPC 2.0 消息，不访问网络、不依赖外部服务；所有索引与检索都在本地进程内完成。
