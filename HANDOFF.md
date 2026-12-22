# MoonSearch (`Gelisi/moonsearch`) 交接手册与后续开发计划（Handoff Manual）

> 更新日期：2026-12-22（Asia/Shanghai）
> 当前版本：**`v0.5.1`**（已合入 PR #45：Batch IR Eval + Multi-Query RAG Context Assembly）
> 仓库地址：https://github.com/Gelisi/moonsearch
> 在线 Playground：https://gelisi.github.io/moonsearch/
> 包发布页：https://mooncakes.io/docs/Gelisi/moonsearch

---

## 1. 当前状态全景快照

### 1.1 版本与交付状态
- **当前 `main` 版本**：`v0.5.1`（在 `v0.5.0` 基础上合入了 PR #45 `feat/batch-ir-eval-and-multiquery-rag` 与本交接手册）。
- **核心新增能力（`v0.5.1`）**：
  - `hybrid/eval.mbt`：批量 IR 评测数据结构与流水线（`EvalCase`、`EvalReport`、`evaluate_batch`，汇总 NDCG@K / MRR@K / MAP / P@K / R@K）；
  - `moonsearch.mbt`：引擎级 Multi-Query 混合检索与 RAG 组装（`SearchEngine::search_multi_query_hybrid`、`retrieve_rag_context_multi_query`、`evaluate_retrieval`）；
  - `integration_v051_test.mbt` + `hybrid/eval_test.mbt`：总测试数提升至 **291 tests**（`wasm` & `wasm-gc` 双目标全绿，0 warnings）；
  - `docs/COOKBOOK.md`：补齐 Multi-Query RAG 与批量 IR 评测实战章节。
- **9 个核心子包架构（零外部依赖）**：
  - `Gelisi/moonsearch`（根 Facade：`SearchEngine`）
  - `tokenizer`（`CjkDict` 双向最大匹配、Porter Stemmer、EN/ZH 停用词与同义词）
  - `chunker`（Markdown 标题面包屑切片、代码块保护、EN/ZH 句子边界滑动重叠）
  - `inverted`（BM25F / BM25+ / TF-IDF、`explain()`、`PrefixTrie`、短语/模糊/拼写纠错、分片 `merge()`、软删与 `compact()`）
  - `query`（Lucene 风格布尔/范围/通配/模糊/加权 DSL + Strict Hybrid DSL）
  - `vector`（Cosine/Dot/L2/L1、SQ8、PQ8 乘积量化、VP-Tree、IVF-Flat、HNSW-lite、`search_filtered()`、`HashEmbedder`）
  - `hybrid`（N-way RRF / Linear / Z-Score 融合、指数/高斯/线性数值与 ISO-8601 时间衰减、MMR 多样性重排、批量 IR 评测、预算引用 RAG 上下文组装、Facet 与 `<mark>` 高亮）
  - `codec`（LEB128/Delta 压缩、带 CRC32 校验的 `MSCH v1/v2`、`MIVF`、`MPQ8` 二进制快照与零依赖 JSON/Base64）
  - `web`（20 个 `#export_name` ESM 导出函数 → `demo/moonsearch_web.js` + `demo/index.html`）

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
- [ ] **升级 `web/bridge.mbt` 与 Offline Playground**：
  - 新增 3 个 ESM 导出函数：`ms_search_multi_query_json`、`ms_retrieve_rag_multi_query_json`、`ms_evaluate_batch_json`；
  - 运行 `scripts/build_demo.sh` 更新 `demo/moonsearch_web.js`；
  - 在 `demo/index.html` 增加「Multi-Query RAG & 在线 IR 评测实验室」Tab，让评委可一键对比 Single-Query vs Multi-Query 的 NDCG@5 / MRR 提升。

### 阶段二：`v0.6.0`（第 2–3 周 — 检索内核深度演进）
- [ ] **BM25 Block-Max WAND / MaxScore 剪枝（`inverted/`）**：
  - 为倒排链表增加固定块（如 64/128 docs）的局部最大 TF/权重上界；
  - 在 Top-K 查询中跳过不可能进入堆顶的块，目标在 10K–100K 文档规模下将 BM25F/BM25+ P99 延迟降低 **3×–8×**，并保持与穷举扫描 Top-K 分数误差 `< 1e-9`。
- [ ] **IVF-PQ8 联合索引与 HNSW 删除修复（`vector/` + `codec/`）**：
  - 将现有独立的 IVF-Flat 与 PQ8 组合成 `IvfPq8Index`（粗排倒排桶 + 桶内 PQ8 残差 ADC 查表），并配套 CRC32 校验二进制格式 `"MIPQ"`；
  - 为 `HnswIndex` 补齐节点删除后的邻接表重连（tombstone healing）与压缩重建接口。
- [ ] **增量 Delta 快照（`codec/` — `MSCH v3`）**：
  - 支持在全量快照之外追加轻量增量帧（新增文档 + 软删 ID 集合 + CRC32），适配浏览器 IndexedDB / Edge KV 的高频增量写入场景。
- [ ] **真实语义向量桥接示例（`examples/transformers-js-rag/`）**：
  - 提供浏览器端结合 `Transformers.js`（如 `bge-small-zh-v1.5` / `all-MiniLM-L6-v2`）生成真实 384d 向量并灌入 `moonsearch` HNSW/PQ8 的完整示例，突破离线 `HashEmbedder` 的语义上限。

### 阶段三：`v0.7.0`（第 4–6 周 — 权威公开评测集横向对标）
- [ ] **BEIR + 中文技术文档公开基准套件（`benchmarks/`）**：
  - 选取可复现的公开子集（如 BEIR SciFact / NFCorpus 切片 + 中文技术问答集）；
  - 编写统一脚本横向对比 `moonsearch`（WASM / JS）与 `MiniSearch`、`Orama`、`FlexSearch`、`Lunr`：
    1. 索引构建耗时（ms）
    2. P50 / P99 查询延迟（ms）
    3. 产物体积（KB raw / gzip）
    4. NDCG@10 / MRR@10 / Recall@10 召回质量
  - 将可复现图表与数据表写进 `README.md` 与 `benchmarks/README.md`（这是季度/半年/年度评审最具说服力的硬核证据）。
- [ ] **WASM 热路径微优化**：
  - 基于 `cmd/bench` 定位热点（Tokenizer 切片分配、PQ8 ADC 查表循环、RRF 排序合并），消除中间临时数组，进一步压低 `wasm` / `wasm-gc` 延迟与内存峰值。

### 阶段四：`v1.0.0`（第 7–10 周 — 生态分发与杀手级 Agent 应用）
- [ ] **发布零配置 npm 包（`@gelisi/moonsearch`）**：
  - 封装 `web/` 编译产物与完整 TypeScript 类型定义，开箱支持 Browser、Node.js、Deno、Cloudflare Workers。
- [ ] **本地知识库 MCP Server 示例（`examples/mcp-server/`）**：
  - 用不到 150 行 TypeScript 将 `moonsearch` 封装为标准 Model Context Protocol (MCP) Server，暴露 `index_directory`、`search_hybrid_dsl`、`retrieve_rag_context_multi_query` 工具，可直接接入 Claude Desktop / Cursor / Antigravity，成为社区最易上手的杀手级 Demo。
- [ ] **独立 CLI 工具（`cmd/cli`）**：
  - 支持命令行一键索引本地 Markdown/代码库、导出 `MSCH` 快照、执行混合检索与 RAG 上下文输出。
- [ ] **API 冻结与 `v1.0.0` 正式发布**：
  - 逐包审校 9 个 `pkg.generated.mbti` 公共接口，确保语义化版本向后兼容、0 警告、全量单测与文档示例通过。

---

## 4. 每次提交的质量门禁（Checklist）

1. `moon fmt` 格式化无 diff；
2. `moon info` 检查所有 `.mbti` 变更是否符合预期（无意外破坏性变更）；
3. `moon check --deny-warn` 必须 **0 errors / 0 warnings**；
4. `moon test --target wasm`、`moon test --target wasm-gc`、`moon test --target js` 全部通过；
5. 若修改 `web/`，必须重新运行 `bash scripts/build_demo.sh` 验证 `demo/` 无回归；
6. 等待 GitHub Actions `CI` 与 `Deploy Offline Playground to GitHub Pages` 全绿。
