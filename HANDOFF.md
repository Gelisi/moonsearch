# MoonSearch (`Gelisi/moonsearch`) 交接手册与后续开发计划（Handoff Manual）

> 以下为 2026-12-22 的 v1.0.0 历史交接记录。当前版本见 [v1.2.0 发布说明](docs/RELEASE_NOTES_v1.2.0.md) 和[验收清单](docs/ACCEPTANCE_CHECKLIST.md)。
> 当时版本：**`v1.0.0`**（四阶段代码交付完成：WAND 剪枝、IVF-PQ8/MIPQ、MSCH v3 Delta、Transformers.js 示例、基准套件、CLI/MCP、API 契约审校；仅剩需要凭据的发布动作）
> 仓库地址：https://github.com/Gelisi/moonsearch
> 在线 Playground：https://gelisi.github.io/moonsearch/
> 包发布页：https://mooncakes.io/docs/Gelisi/moonsearch
> GitHub 发布状态：`main` 已推送（含 v1.0.0 GitHub Release、CI / Pages / Sync Prebuilt Demo Bundle 全绿）；mooncakes.io 已发布 `Gelisi/moonsearch@0.9.0`（registry 限制 major>0）；npm `@gelisi/moonsearch` 发布待 `NPM_TOKEN` secret

---

## 1. 当前状态全景快照

### 1.1 版本与交付状态
- **当前 `main` 版本**：`v1.0.0`（四阶段代码交付完成：阶段二检索内核演进、阶段三基准套件与热路径优化、阶段四 CLI/MCP/API 契约与发布准备；仅剩需要发布凭据的 npm / mooncakes / GitHub Release 实际发布动作）。
- **核心新增能力（`v0.6.0`）**：
  - `inverted/wand.mbt`：64-posting 分块上界 Block-Max WAND Top-K 剪枝 + `search_with_stats`/`search_exhaustive` 对拍，10K 文档 JS 实测中位数 ≈ 15.5× 加速；
  - `vector/ivf_pq.mbt` + `codec/ivf_pq_codec.mbt`：`IvfPq8Index` 粗排桶 + 残差 PQ8 ADC 与 CRC32 校验的 `MIPQ` 零重训练快照；
  - `vector/hnsw.mbt`：删除时同层重连 tombstone healing、`tombstone_count()`、确定性 `compact()`；
  - `codec/delta_snapshot.mbt` + `moonsearch.mbt`：`"MSCH"` v3 全量快照（向后兼容 v1/v2 解码）与轻量增量 Delta 帧（新增文档 + 软删 ID 集合 + 可选向量 + CRC32，`base_checksum` 链式绑定，引擎级 `to_delta_snapshot_bytes` / `apply_delta_snapshot_bytes` / `apply_delta_snapshots_bytes`）；
  - `web/bridge.mbt`：新增 4 个外部真实向量 ESM 导出（`ms_add_document_with_vector`、`ms_search_vector_json`、`ms_search_hybrid_vector_json`、`ms_search_vector_pq8_json`，累计 27 个导出）；
  - `examples/transformers-js-rag/`：Transformers.js `all-MiniLM-L6-v2` / `bge-small-zh-v1.5` 真实 384d/512d 向量灌入 HNSW 并对比 Hybrid RRF / PQ8 / MSCH v3 快照的浏览器示例；
  - 证据：`codec/delta_snapshot_test.mbt`、`delta_snapshot_test.mbt`、`web/web_test.mbt`、`cmd/cli/lib/helpers_test.mbt`、`cmd/api-audit/lib/manifest_test.mbt`、`benchmarks/lib/eval_test.mbt`、`benchmarks/lib/beir_test.mbt`、`benchmarks/lib/gzip_test.mbt`、`benchmarks/lib/dataset_json_test.mbt`、`vector/pq_adc_test.mbt`、`hybrid/fusion_opt_test.mbt`、`vector/embedder_opt_test.mbt`、`tokenizer/terms_opt_test.mbt` 等；总测试数提升至 **331 tests**（`wasm` / `wasm-gc` / `js` 三端全绿，0 warnings）。
- **核心新增能力（`v0.5.1`）**：
  - `hybrid/eval.mbt`：批量 IR 评测数据结构与流水线（`EvalCase`、`EvalReport`、`evaluate_batch`，汇总 NDCG@K / MRR@K / MAP / P@K / R@K）；
  - `moonsearch.mbt`：引擎级 Multi-Query 混合检索与 RAG 组装（`SearchEngine::search_multi_query_hybrid`、`retrieve_rag_context_multi_query`、`evaluate_retrieval`）；
  - `integration_v051_test.mbt` + `hybrid/eval_test.mbt`：总测试数提升至 **291 tests**（`wasm` & `wasm-gc` 双目标全绿，0 warnings）；
  - `docs/COOKBOOK.md`：补齐 Multi-Query RAG 与批量 IR 评测实战章节。
  - **`v0.5.2` 增量**：`web/bridge.mbt` 新增 `ms_search_multi_query_json`、`ms_retrieve_rag_multi_query_json`、`ms_evaluate_batch_json` 三个 ESM 导出；`demo/index.html` 新增「Multi-Query RAG & IR Eval Lab」Tab（多查询融合检索、多查询 RAG 上下文、Single-Query vs Multi-Query 在线 NDCG@5 / MRR@5 对比）；`web/web_test.mbt` 补齐端到端断言，总测试数提升至 **305 tests**（`wasm` / `wasm-gc` / `js` 三端全绿）。
- **9 个核心子包架构（零外部依赖）**：
  - `Gelisi/moonsearch`（根 Facade：`SearchEngine`）
  - `tokenizer`（`CjkDict` 双向最大匹配、Porter Stemmer、EN/ZH 停用词与同义词）
  - `chunker`（Markdown 标题面包屑切片、代码块保护、EN/ZH 句子边界滑动重叠）
  - `inverted`（BM25F / BM25+ / TF-IDF、`explain()`、`PrefixTrie`、短语/模糊/拼写纠错、分片 `merge()`、软删与 `compact()`）
  - `query`（Lucene 风格布尔/范围/通配/模糊/加权 DSL + Strict Hybrid DSL）
  - `vector`（Cosine/Dot/L2/L1、SQ8、PQ8 乘积量化、VP-Tree、IVF-Flat、HNSW-lite、`search_filtered()`、`HashEmbedder`）
  - `hybrid`（N-way RRF / Linear / Z-Score 融合、指数/高斯/线性数值与 ISO-8601 时间衰减、MMR 多样性重排、批量 IR 评测、预算引用 RAG 上下文组装、Facet 与 `<mark>` 高亮）
  - `codec`（LEB128/Delta 压缩、带 CRC32 校验的 `MSCH v1/v2/v3`（含增量 Delta 帧）、`MIVF`、`MPQ8`、`MIPQ` 二进制快照与零依赖 JSON/Base64）
  - `web`（27 个 `#export_name` ESM 导出函数 → `demo/moonsearch_web.js` + `demo/index.html`）

### 1.2 黑客松参赛与兑现节点
- **关联赛事**：2026 MoonBit 开源黑客松（十二月赛 · IDEA 研究院）
- **已完成项**：飞书申报、MoonBit365 绑定、群昵称改为 `Gelisi`、发布 `mooncakes.io` 与 GitHub Release。
- **奖金与追踪节点**：初审通过次日 ¥300 MoonBit365 Token + 验收通过 ¥500 现金 + 季度 ¥12,000 / 半年 ¥24,000 / 年度 ¥36,000 叠加评选。

---

## 2. 开发与发布环境速查

- **本地目录**：`/Users/censhipeng/.gemini/antigravity/scratch/moonsearch`
- **远程 Linux x86_64 编译机**：`21.6.137.48:~/moonsearch_build`（MoonBit 工具链位于 `~/.moon/bin/moon`；**严禁**执行 `source .../proxy.sh`）

### 标准同步、验证与发布命令
```bash
# 1. 同步本地改动到远程编译机
rsync -avz --delete --exclude='.git' --exclude='target' --exclude='_build' \
  /Users/censhipeng/.gemini/antigravity/scratch/moonsearch/ \
  21.6.137.48:~/moonsearch_build/

# 2. 远程执行全量质量门禁（0 warning + 3 targets）
ssh -o BatchMode=yes 21.6.137.48 "cd ~/moonsearch_build && \
  ~/.moon/bin/moon fmt && \
  ~/.moon/bin/moon info && \
  ~/.moon/bin/moon check --deny-warn && \
  ~/.moon/bin/moon test --target wasm && \
  ~/.moon/bin/moon test --target wasm-gc && \
  ~/.moon/bin/moon test --target js"

# 3. 如改动了 web/ 或 demo/，重新打包浏览器 ESM 产物
ssh -o BatchMode=yes 21.6.137.48 "cd ~/moonsearch_build && bash scripts/build_demo.sh"

# 4. 同步回本地（含 moon fmt 与 .mbti 更新）
rsync -avz --exclude='.git' --exclude='target' --exclude='_build' \
  21.6.137.48:~/moonsearch_build/ \
  /Users/censhipeng/.gemini/antigravity/scratch/moonsearch/

# 5. 发布到 mooncakes.io（发版时执行）
ssh -o BatchMode=yes 21.6.137.48 "cd ~/moonsearch_build && ~/.moon/bin/moon publish"
```

---

## 3. 后续细致开发计划（面向季度 ¥12k / 半年 ¥24k / 年度 ¥36k 大奖）

### 阶段一：`v0.5.1` → `v0.5.2`（第 1 周 — 发布收口与 Playground 升级）
- [ ] **发布 `v0.5.1` 到 `mooncakes.io` 与 GitHub Release**：
  - 在 `21.6.137.48:~/moonsearch_build` 执行 `moon publish`；
  - 在 GitHub Releases 创建 `v0.5.1` Release Notes（突出 Batch IR Eval + Multi-Query RAG + 291 tests）。
- [x] **升级 `web/bridge.mbt` 与 Offline Playground**：
  - 新增 3 个 ESM 导出函数：`ms_search_multi_query_json`、`ms_retrieve_rag_multi_query_json`、`ms_evaluate_batch_json`；
  - 运行 `scripts/build_demo.sh` 更新 `demo/moonsearch_web.js`；
  - 在 `demo/index.html` 增加「Multi-Query RAG & 在线 IR 评测实验室」Tab，让评委可一键对比 Single-Query vs Multi-Query 的 NDCG@5 / MRR 提升。

### 阶段二：`v0.6.0`（第 2–3 周 — 检索内核深度演进）
- [x] **BM25 Block-Max WAND / MaxScore 剪枝（`inverted/`）**：
  - 为倒排链表增加固定块（64 docs）的局部最大 pseudo-TF 上界，并按索引 `state_version` 失效/懒加载缓存；
  - 已实现单术语整块跳过、双术语专用 WAND、多术语 Block-Max WAND（`search_with_stats` 暴露剪枝统计），并保留 `search_exhaustive` 作为穷举对拍基线；
  - 证据：`inverted/wand_test.mbt`（模型 × limit × 软删/compact 对拍、单术语块跳过、多术语剪枝、同分 tie-break、limit 回退共 5 个测试）；`cmd/bench` §10（10K docs、K=10、10 条混合查询：`all_topk_match=true`、`max_score_err=0`，本机 JS 实测 median ≈ 15.5×、P99 ≈ 3.6×，其余模型与 wasm 目标复用同一对拍路径）。
- [x] **IVF-PQ8 联合索引与 HNSW 删除修复（`vector/` + `codec/`）**：
  - `vector/ivf_pq.mbt`：新增 `IvfPq8Index` + `IvfPqConfig`（粗排 IVF 桶 + 相对质心残差 PQ8 编码 + 桶内残差 ADC 查表，支持 Dot/Cosine/L2/L1、`search_with_stats`、自适应 `search_filtered` 与增量 `add`）；
  - `codec/ivf_pq_codec.mbt`：新增 CRC32 校验的 `"MIPQ"` 二进制格式（`encode_ivf_pq_snapshot` / `decode_ivf_pq_snapshot`，零重训练零重聚类恢复）；
  - `vector/hnsw.mbt`：删除时执行同层邻接重连（tombstone healing）、清理陈旧边并重选存活 entry point；新增 `tombstone_count()` 与确定性 `compact()` 压缩重建；`SearchEngine::compact()` 同步压缩向量索引；
  - 证据：`vector/ivf_pq_test.mbt`（残差 ADC 探测统计/Recall/确定性/过滤/metrics/增量 add）、`vector/hnsw_healing_test.mbt`（批量删除后 entry point/邻接表/Recall、compact 确定性与空重建）、`codec/ivf_pq_codec_test.mbt`（MIPQ 逐字节往返、损坏/截断/空/非整除维度）。
- [x] **增量 Delta 快照（`codec/` — `MSCH v3`）**：
  - 支持在全量快照之外追加轻量增量帧（新增文档 + 软删 ID 集合 + 可选向量 + CRC32），适配浏览器 IndexedDB / Edge KV 的高频增量写入场景；
  - 已实现 `codec/delta_snapshot.mbt`（`encode_delta_snapshot` / `decode_delta_snapshot` / `frame_checksum`，`MSCH` v3 魔术头 + delta 标志位 + base CRC32 指纹绑定 + 边界/截断/损坏校验，同时保留 v1/v2 解码兼容）与引擎级 `SearchEngine::to_delta_snapshot_bytes/base64`、`apply_delta_snapshot_bytes/base64`、`apply_delta_snapshots_bytes`、`snapshot_base_checksum`（支持按帧顺序链式应用）；
  - 证据：`codec/delta_snapshot_test.mbt`（增量帧往返/向量过滤/确定性/空帧/损坏截断/错误帧类型大计数防护/v2 向后兼容）与 `delta_snapshot_test.mbt`（全量 + 链式 Delta 恢复新增/软删/自定义向量/Base64/错误 base 指纹拒绝/v3 快照再导出），web bridge 同步更新错误映射。
- [x] **真实语义向量桥接示例（`examples/transformers-js-rag/`）**：
  - 提供浏览器端结合 `Transformers.js`（`all-MiniLM-L6-v2` 384d / `bge-small-zh-v1.5` 512d）生成真实向量并灌入 `moonsearch` HNSW/PQ8 的完整示例；
  - 新增 4 个 ESM 导出：`ms_add_document_with_vector`、`ms_search_vector_json`、`ms_search_hybrid_vector_json`、`ms_search_vector_pq8_json`（累计 27 个导出），并在 `web/web_test.mbt` 添加外部向量写入、过滤、Hybrid RRF 与 PQ8 压缩比端到端测试；
  - 示例目录包含 `index.html`、`app.js`、`README.md`，支持模型切换、语料编辑、Dense HNSW / Hybrid BM25F+Vector / PQ8 三路结果对比与 MSCH v3 快照写入 localStorage。

### 阶段三：`v0.7.0`（第 4–6 周 — 权威公开评测集横向对标）
- [x] **BEIR + 中文技术文档公开基准套件（`benchmarks/`）**：
  - 已实现确定性中文技术文档数据集（12 文档 × 10 分级查询）、BEIR `corpus.jsonl`/`queries.jsonl`/`qrels.tsv` 解析器与 `benchmarks/beir` 运行器 + fixtures、raw+gzip 快照体积统计、`benchmarks/dataset.json` 导出与 `benchmarks/compare.mjs`（MoonSearch vs MiniSearch / Orama / FlexSearch / Lunr 统一对比脚本，支持 `--self-test` 无依赖自检与可选 `benchmarks/package.json` 依赖）；
  - 证据：`benchmarks/lib` 8 个自动化测试（数据集完整性/percentile/检索质量下限、BEIR 解析与错误输入、gzip 往返、dataset JSON 形状），CI 已接入 `benchmarks`、`benchmarks/beir` fixture、dataset 同步校验与 compare self-test；实测 MoonSearch Hybrid RRF NDCG@10 = 0.9842、Recall@10 = 1.0，MSCH v3 / SQ8 原始与 gzip 体积已写入 `benchmarks/README.md`；对手完整对比表可在具备 npm 网络环境执行 `cd benchmarks && npm install && node compare.mjs` 生成。
- [x] **WASM 热路径微优化**：
  - 已完成 PQ8 ADC 热路径优化（`pq_adc_sum` 共享前缀求和 + `PqIndex::search_filtered` 按度量一次分支，避免逐候选 metric match/重复查表）与 RRF `fuse_ranked_lists` 排名登记去重 Map 探测；`vector/embedder.mbt` 直接流式哈希 `T:`/`G:` 特征（消除 `"T:"+t`、padded 数组与逐 trigram `StringBuilder`）；`tokenizer/tokenizer.mbt` 改用 `String::from_array` 构造 CJK bigram 并预分配 `terms()` 结果数组；
  - 证据：新增 5 个对拍测试 `vector/pq_adc_test.mbt`、`hybrid/fusion_opt_test.mbt`、`vector/embedder_opt_test.mbt`（与字符串拼接参考实现 bit-compatible）、`tokenizer/terms_opt_test.mbt`（tokenize/terms 投影一致），`cmd/bench` 与 `benchmarks` 质量指标保持一致。

### 阶段四：`v1.0.0`（第 7–10 周 — 生态分发与杀手级 Agent 应用）
- [x] **零配置 npm 包清单就绪（`@gelisi/moonsearch`）**：
  - 根目录 `package.json` 已配置 `name/version=1.0.0`、`type=module`、`main/module/types/exports` 自引用导出与 `files` 白名单（`demo/moonsearch_web.js` + `.d.ts` + `demo/moonbit.d.ts` + LICENSE/NOTICE），支持 Browser/Node.js/Deno/Cloudflare Workers；
  - 实际发布动作（`npm publish`）仍需 npm 账号凭据，本地未执行。
- [x] **本地知识库 MCP Server 示例（`examples/mcp-server/`）**：
  - 已实现零外部依赖的 Node.js stdio MCP Server（`examples/mcp-server/server.mjs` + `README.md`），完整支持 `initialize`、`tools/list`、`tools/call` JSON-RPC 2.0；
  - 暴露 `index_directory`（递归 Markdown/文本切块索引）、`search_hybrid_dsl`（严格混合 Query DSL）、`retrieve_rag_context_multi_query`（多查询 RRF/MMR 带引用 RAG 上下文），并附 Claude Desktop / Cursor 配置与冒烟测试命令。
- [x] **独立 CLI 工具（`cmd/cli`）**：
  - 已实现 `cmd/cli`（MoonBit executable）：`index <dir> <snapshot.b64> [--sq8] [--tags=a,b]` 递归标题感知切块并导出 MSCH v3 Base64 快照；`search <snapshot.b64> <query> [limit]` 严格混合 DSL 检索；`rag` / `multi-rag` 输出预算受限带引用 RAG 上下文；`info` 查看文档/向量/词表统计；
  - 已通过 `moon check --deny-warn` 与命令行冒烟测试（2 份 Markdown 索引 → 快照 3988 chars → search/rag/info 全部正常）；新增 `cmd/cli/lib/helpers_test.mbt` 4 个单元测试、`scripts/test_cli.sh` 端到端冒烟脚本并接入 CI；CLI 包限制 `supported_targets = "wasm"`，避免无 fs 的 wasm-gc/js 目标编译失败。
- [x] **API 冻结与 `v1.0.0` 发布准备**：
  - `docs/API_CONTRACT.txt` 固化 9 个核心子包共 378 行公共声明；`cmd/api-audit` 支持 `--update` 与 removed/added 审计并已接入 CI；`cmd/api-audit/lib/manifest_test.mbt` 3 个测试；版本号统一升级为 `1.0.0`（`moon.mod`、`package.json`、CLI、MCP Server、Playground），全量 331 测试三端通过、0 警告；
  - GitHub Release `v1.0.0`、`main` 推送与 Actions（CI / Pages / Sync Demo Bundle）均已完成；`moon publish` / `npm publish` 的 v1.0.0 版本仍需对应 registry 登录凭据（现有 mooncakes 包版本 0.1.0）。

---

## 4. 每次提交的质量门禁（Checklist）

1. `moon fmt` 格式化无 diff；
2. `moon info` 检查所有 `.mbti` 变更是否符合预期（无意外破坏性变更）；
3. `moon check --deny-warn` 必须 **0 errors / 0 warnings**；
4. `moon test --target wasm`、`moon test --target wasm-gc`、`moon test --target js` 全部通过；
5. 若修改 `web/`，必须重新运行 `bash scripts/build_demo.sh` 验证 `demo/` 无回归；
6. 等待 GitHub Actions `CI` 与 `Deploy Offline Playground to GitHub Pages` 全绿。
