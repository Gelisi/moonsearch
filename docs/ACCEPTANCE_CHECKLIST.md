# 验收准备清单（Acceptance Checklist）

面向 2026 年 12 月月度比赛验收（仓库快照时间：2026-12-31 23:59）。

## 先运行一个完整示例

在 `moonc 1.0.0-rc3` 或更新版本的环境中运行。JS 和 MCP 示例还需要 Node.js 18 或更新版本，无需安装 npm 依赖。

```bash
git clone https://github.com/Gelisi/moonsearch.git
cd moonsearch
bash scripts/check_toolchain.sh
moon run cmd/main --target wasm
```

示例会索引两段中英文 Markdown，输出 BM25F 命中、打分解释、拼写建议、范围查询结果和两条 RAG 引用。最后一行应包含 `[SNAPSHOT v3]` 和 `restored_docs=2`。

## 九项要求与证据

| # | 要求 | 如何核对 |
|---|---|---|
| 1 | MoonBit 为主要实现语言，编译器至少为 1.0.0-rc3 | [引擎入口](../moonsearch.mbt)和八个子包以 MoonBit 编写。CI 用 [check_toolchain.sh](../scripts/check_toolchain.sh) 校验编译器。12 月 30 日本地验证版本为 `moonc v1.0.0-rc3+59b6157b9`。 |
| 2 | 仓库公开、提交清晰 | [公开仓库](https://github.com/Gelisi/moonsearch) · [主分支提交记录](https://github.com/Gelisi/moonsearch/commits/main/) |
| 3 | 代码结构和核心功能 | [架构与包职责](../README.md#architecture) · [端到端测试](../integration_test.mbt) · [Markdown 更新测试](../markdown_update_test.mbt) · [公开 API 清单](API_CONTRACT.txt) |
| 4 | 目标、安装、用法与可复现示例 | [中文 README](../README_zh.md) · [English README](../README.md) · [使用手册](COOKBOOK.md)。CI 直接提取并运行两份 README 的示例，断言输出。 |
| 5 | 持续集成覆盖检查、构建和测试 | [工作流](../.github/workflows/ci.yml) · [CI 记录](https://github.com/Gelisi/moonsearch/actions/workflows/ci.yml)。Linux、macOS 和 Windows 分别运行三个目标的调试版和发布版测试。Linux 额外验证格式、API、覆盖率、示例、基准、发布包及 JS 构建。 |
| 6 | 可运行示例 | [命令行示例](../cmd/main/main.mbt) · [在线演示](https://gelisi.github.io/moonsearch/) · [MCP 本地知识库](../examples/mcp-server/) |
| 7 | 核心测试 | 本次本地验证 `wasm`、`wasm-gc`、`js` 的调试版和发布版各通过 355 项测试。覆盖分词、分块、BM25F/WAND、DSL、向量搜索、融合、RAG、快照恢复与增量更新。另有 CLI 和 MCP 进程级测试。 |
| 8 | 发布到 mooncakes.io | [Gelisi/moonsearch@0.11.0](https://mooncakes.io/docs/Gelisi/moonsearch) 可独立安装。对应 [GitHub v1.2.0](RELEASE_NOTES_v1.2.0.md)，包含多来源引用和 Markdown 增量补丁。 |
| 9 | OSI 认可的许可证与上游声明 | [Apache-2.0](https://opensource.org/license/apache-2-0) · [LICENSE](../LICENSE) · [NOTICE](../NOTICE)。[构建脚本](../scripts/build_demo.sh) 在浏览器包中保留上游声明，并同步两份许可文件。 |

## 本地复现

完整验证还需要 Git、Bash 和 Python 3。在仓库根目录执行以下命令。单独使用发布包时，在独立 MoonBit 项目中执行 `moon add Gelisi/moonsearch@0.11.0`，再运行[可直接复制的示例](../README_zh.md#快速上手)。预期依次输出 `guide#0`、`sources=2` 和 `added=1 reused=2 replayed=1`。

```bash
set -e
bash scripts/check_toolchain.sh
moon fmt --check
moon check --deny-warn
moon info
bash scripts/test_readme.sh
python3 scripts/check_notices.py
python3 scripts/test_package.py
bash scripts/coverage.sh
bash scripts/test_cli.sh
node examples/mcp-server/test.mjs
node benchmarks/compare.mjs --self-test
node benchmarks/markdown-delta.mjs
node benchmarks/source-diversity.mjs
cmp LICENSE demo/LICENSE
cmp NOTICE demo/NOTICE
moon run cmd/api-audit --target wasm
moon test --target wasm
moon test --target wasm-gc
moon test --target js
for target in wasm wasm-gc js; do
  moon test --target "$target" --release
done
moon run cmd/main --target wasm
moon run cmd/bench --target js
moon run benchmarks --target wasm
moon run benchmarks/beir --target wasm -- \
  benchmarks/fixtures/sample_corpus.jsonl \
  benchmarks/fixtures/sample_queries.jsonl \
  benchmarks/fixtures/sample_qrels.tsv 5
moon build --target js --release web
```

## 测试覆盖率和发布包

WASM 插桩结果可在 `_build/coverage/html/index.html` 或 GitHub Actions 的 `moonsearch-wasm-coverage` 构件查看。库代码含 web，不含 `cmd/` 和 `benchmarks/`，覆盖 7,087 / 7,806 个插桩点（90.79%）。全模块为 7,364 / 8,802（83.66%）。CLI 和 MCP 的独立进程测试另行统计。

`python3 scripts/test_package.py` 会在独立工作区用本地压缩包跑双语示例。在 `v1.2.0` 标签对应的干净检出目录中，执行 `python3 scripts/test_package.py --registry` 可核对 Mooncakes 上的实际发布包。若升级工具链导致上游 NOTICE 发生变化，先检查差异，然后运行 `python3 scripts/check_notices.py --update` 同步声明。

## 浏览器示例与离线 Playground

```bash
bash scripts/build_demo.sh
python3 -m http.server 8080 --directory demo
# 打开 http://localhost:8080
```

真实语义向量示例：`python3 -m http.server 8080` 后打开 `http://localhost:8080/examples/transformers-js-rag/`。

## 验证多来源引用

[直接打开多来源演示](https://gelisi.github.io/moonsearch/#source-diversity)。默认载入 API 手册，检索 `tokenizer`，预算为 900 字符。勾选 **Prefer multiple sources** 时应看到 `1 grouped → 3 diverse`，3 条引用分别来自 `pkg-tokenizer`、`pkg-inverted` 和 `zh-api-handbook`。取消勾选后，3 条引用都来自 `pkg-tokenizer`。

Mooncakes 0.11.0 支持 `diverse_sources=true`。也可以在仓库根目录运行 `node benchmarks/source-diversity.mjs`，用三份独立文档和 300 字符预算复现单查询、多查询对比。脚本另会加入无关文档，检查额外候选不会仅凭向量排名进入引用。

## 验证删除的章节不会继续出现在搜索结果中

1. 在[在线演示](https://gelisi.github.io/moonsearch/)选择 **Strict Hybrid DSL**，搜索 `quasar`。展开 **Index or update Markdown**，输入以下内容并点击 **Index or update**。

   ```markdown
   # Current
   Alpha
   ## Retired
   A quasar.
   ```

2. 确认命中 `custom-notes#1`。保留文档 ID，删掉 `## Retired` 及其正文，重新索引。`quasar` 应无命中，分块数从 2 降为 1。
3. 搜索 `Alpha` 确认第一段还在。点击 **Remove by ID** 后该文档应从结果中消失。上述操作只修改当前页面的内存索引。
4. 点击 **Undo edit** 恢复第一段，再点击 **Replay patch** 回放删除。面板会显示新增、修改、复用、移除的分块数及补丁和基底大小。
