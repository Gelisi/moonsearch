# Gelisi/moonsearch

Pure MoonBit zero-dependency embedded hybrid search & RAG retrieval engine.

## Features

- **Bilingual CJK + English Tokenizer (`Gelisi/moonsearch/tokenizer`)**: Unicode normalization, English Porter-style stemming, configurable EN/ZH stopword filtering, CJK unigram + sliding bigram indexing, and character-offset tracking.
- **RAG Document Chunker (`Gelisi/moonsearch/chunker`)**: Markdown heading-hierarchy chunker (preserving fenced code blocks and breadcrumb headings) plus recursive EN/ZH sentence-boundary chunking with overlap.
- **Positional Inverted Index (`Gelisi/moonsearch/inverted`)**: Okapi BM25, multi-field weighted BM25F, TF-IDF cosine, exact phrase & proximity search, bounded Damerau-Levenshtein fuzzy search, prefix autocomplete, soft delete, and index compaction.

## Usage

```bash
moon test
moon run cmd/main
```
