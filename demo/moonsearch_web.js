/*!
 * moonsearch_web.js — Prebuilt browser ES module bundle for Gelisi/moonsearch
 * SPDX-License-Identifier: Apache-2.0
 *
 * Copyright 2026 Gelisi
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at http://www.apache.org/licenses/LICENSE-2.0
 *
 * Upstream Notice (Apache-2.0 Sections 4(a) & 4(d)):
 * This compiled bundle embeds unmodified runtime and standard library code from
 * moonbitlang/core (https://github.com/moonbitlang/core), including its builtin
 * Map, StringBuilder, Array, and runtime/math implementations:
 *   Copyright 2026 International Digital Economy Academy
 *   Licensed under the Apache License, Version 2.0
 *   This product includes software developed at
 *   International Digital Economy Academy (https://www.idea.edu.cn/).
 *
 * The full verbatim Apache License, Version 2.0 text and all applicable upstream
 * third-party notices (moonbitlang/core, fdlibm, V8, Go, musl, Arm, FreeBSD,
 * Orson Peters) are distributed alongside this bundle in:
 *   - ./LICENSE and ../LICENSE
 *   - ./NOTICE  and ../NOTICE
 */

function _M0TP36Gelisi10moonsearch7chunker13ChunkerConfig(param0, param1, param2, param3, param4) {
  this.max_chars = param0;
  this.overlap_chars = param1;
  this.min_chunk_chars = param2;
  this.preserve_code_blocks = param3;
  this.prepend_headings = param4;
}
function _M0TP36Gelisi10moonsearch8inverted10Bm25Config(param0, param1, param2, param3) {
  this.k1 = param0;
  this.b = param1;
  this.title_weight = param2;
  this.body_weight = param3;
}
function _M0TP36Gelisi10moonsearch6vector10HnswConfig(param0, param1, param2, param3, param4, param5) {
  this.m = param0;
  this.m_max0 = param1;
  this.ef_construction = param2;
  this.ef_search = param3;
  this.metric = param4;
  this.seed = param5;
}
function _M0TP36Gelisi10moonsearch6hybrid15HighlightConfig(param0, param1, param2, param3) {
  this.max_chars = param0;
  this.open_tag = param1;
  this.close_tag = param2;
  this.ellipsis = param3;
}
function _M0DTP36Gelisi10moonsearch6hybrid14FusionStrategy3Rrf(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP36Gelisi10moonsearch6hybrid14FusionStrategy3Rrf.prototype.$tag = 0;
function _M0DTP36Gelisi10moonsearch6hybrid14FusionStrategy6Linear(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP36Gelisi10moonsearch6hybrid14FusionStrategy6Linear.prototype.$tag = 1;
function _M0DTP36Gelisi10moonsearch6hybrid14FusionStrategy6ZScore(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP36Gelisi10moonsearch6hybrid14FusionStrategy6ZScore.prototype.$tag = 2;
function _M0TP36Gelisi10moonsearch5query12ParseOptions(param0, param1) {
  this.default_op = param0;
  this.default_fuzzy_edits = param1;
}
function _M0TP36Gelisi10moonsearch3web12EngineHolder(param0) {
  this.engine = param0;
}
function _M0TPC16string10StringView(param0, param1, param2) {
  this.str = param0;
  this.start = param1;
  this.end = param2;
}
function _M0DTPB6ResultGdRP36Gelisi10moonsearch5query10ParseErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGdRP36Gelisi10moonsearch5query10ParseErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGdRP36Gelisi10moonsearch5query10ParseErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGdRP36Gelisi10moonsearch5query10ParseErrorE2Ok.prototype.$tag = 1;
function _M0DTP36Gelisi10moonsearch5codec10CodecError12InvalidMagic() {}
_M0DTP36Gelisi10moonsearch5codec10CodecError12InvalidMagic.prototype.$tag = 0;
var _M0DTP36Gelisi10moonsearch5codec10CodecError12InvalidMagic__ = new _M0DTP36Gelisi10moonsearch5codec10CodecError12InvalidMagic();
function _M0DTP36Gelisi10moonsearch5codec10CodecError18UnsupportedVersion(param0) {
  this._0 = param0;
}
_M0DTP36Gelisi10moonsearch5codec10CodecError18UnsupportedVersion.prototype.$tag = 1;
function _M0DTP36Gelisi10moonsearch5codec10CodecError14TruncatedInput() {}
_M0DTP36Gelisi10moonsearch5codec10CodecError14TruncatedInput.prototype.$tag = 2;
var _M0DTP36Gelisi10moonsearch5codec10CodecError14TruncatedInput__ = new _M0DTP36Gelisi10moonsearch5codec10CodecError14TruncatedInput();
function _M0DTP36Gelisi10moonsearch5codec10CodecError16ChecksumMismatch(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP36Gelisi10moonsearch5codec10CodecError16ChecksumMismatch.prototype.$tag = 3;
function _M0DTP36Gelisi10moonsearch5codec10CodecError15MalformedVarint() {}
_M0DTP36Gelisi10moonsearch5codec10CodecError15MalformedVarint.prototype.$tag = 4;
var _M0DTP36Gelisi10moonsearch5codec10CodecError15MalformedVarint__ = new _M0DTP36Gelisi10moonsearch5codec10CodecError15MalformedVarint();
function _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8() {}
_M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8.prototype.$tag = 5;
var _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8__ = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8();
function _M0DTP36Gelisi10moonsearch5codec10CodecError15MalformedBase64() {}
_M0DTP36Gelisi10moonsearch5codec10CodecError15MalformedBase64.prototype.$tag = 6;
var _M0DTP36Gelisi10moonsearch5codec10CodecError15MalformedBase64__ = new _M0DTP36Gelisi10moonsearch5codec10CodecError15MalformedBase64();
function _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson(param0) {
  this._0 = param0;
}
_M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson.prototype.$tag = 7;
function _M0DTPB6ResultGsRP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGsRP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGsRP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGsRP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
function _M0DTPB6ResultGRPB5ArrayGsERP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB5ArrayGsERP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRPB5ArrayGsERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB5ArrayGsERP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
function _M0DTPB6ResultGRPB3MapGssERP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB3MapGssERP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRPB3MapGssERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB3MapGssERP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
function _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
function _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentERP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentERP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentERP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
function $oob() {
  throw new Error("Index out of bounds");
}
class $PanicError extends Error {}
function $panic(message) {
  throw new $PanicError(message);
}
function _M0TPB13StringBuilder(param0) {
  this.val = param0;
}
var _M0FPB12random__seed = () => {
  const cryptoObj = globalThis.crypto;
  if (cryptoObj != null && typeof cryptoObj.getRandomValues === "function") {
    try {
      const array = new Uint32Array(1);
      cryptoObj.getRandomValues(array);
      return array[0] | 0; // Convert to signed 32
    } catch (_) {
      // The host refuses Web Crypto here, e.g. Workers at module load
    }
  }
  return Math.floor(Math.random() * 0x100000000) | 0; // Fallback to Math.random
};
var _M0FPB19int__to__string__js = (x, radix) => {
  return x.toString(radix);
};
var _M0FPB20uint__to__string__js = (x, radix) => {
  return (x >>> 0).toString(radix);
};
function _M0TPB4IterGUiRP36Gelisi10moonsearch8inverted7PostingEE(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function $make_array_len_and_init(a, b) {
  const arr = new Array(a);
  arr.fill(b);
  return arr;
}
var _M0FPB13js__index__of = (s, start, end, p) => {
  if (end - start < p.length) return -1;
  if (end === s.length) return s.indexOf(p, start);
  const i = s.substring(start, end).indexOf(p);
  return i < 0 ? i : start + i;
};
var _M0FPB13js__substring = (s, start, end) => start === 0 && end === s.length ? s : s.substring(start, end);
var _M0FPB22js__code__unit__string = (c) => String.fromCharCode(c);
function _M0TPB5ArrayGcE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function $compare_int(a, b) {
  return (a >= b) - (a <= b);
}
function _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGiE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGdE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGbE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB3MapGsiE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGiiE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGssE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGsdE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGidE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGibE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGiRPB5ArrayGsEE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGsbE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGiUdRPB5ArrayGsEEE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGiRP36Gelisi10moonsearch8inverted7PostingE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB5EntryGsiE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGiiE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGssE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsdE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGidE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsRPB5ArrayGsEE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGibE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGiRPB5ArrayGsEE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsbE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsRPB5ArrayGiEE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsRPB5ArrayGdEE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGiUdRPB5ArrayGsEEE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGiRP36Gelisi10moonsearch8inverted7PostingE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0DTPC16option6OptionGdE4None() {}
_M0DTPC16option6OptionGdE4None.prototype.$tag = 0;
var _M0DTPC16option6OptionGdE4None__ = new _M0DTPC16option6OptionGdE4None();
function _M0DTPC16option6OptionGdE4Some(param0) {
  this._0 = param0;
}
_M0DTPC16option6OptionGdE4Some.prototype.$tag = 1;
function _M0TPB8MutLocalGORPB5EntryGsiEE(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGiE(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGORPB5EntryGssEE(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGORPB5EntryGsdEE(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGORPB5EntryGidEE(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGORPB5EntryGiUdRPB5ArrayGsEEEE(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGORPB5EntryGiRP36Gelisi10moonsearch8inverted7PostingEE(param0) {
  this.val = param0;
}
function _M0TPB12MutArrayViewGUiiEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB12MutArrayViewGiE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGUsiiEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP36Gelisi10moonsearch7chunker5ChunkE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP36Gelisi10moonsearch7chunker5Chunk(param0, param1, param2, param3, param4, param5) {
  this.doc_id = param0;
  this.chunk_index = param1;
  this.text = param2;
  this.headings = param3;
  this.start_offset = param4;
  this.end_offset = param5;
}
function _M0TPB5ArrayGsE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGURPB5ArrayGsEsiiEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGUisEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP36Gelisi10moonsearch9tokenizer15TokenizerConfig(param0, param1, param2, param3, param4, param5, param6, param7) {
  this.lowercase = param0;
  this.stem_english = param1;
  this.remove_stopwords = param2;
  this.cjk_bigrams = param3;
  this.cjk_unigrams = param4;
  this.min_token_len = param5;
  this.max_token_len = param6;
  this.custom_stopwords = param7;
}
function _M0TP36Gelisi10moonsearch9tokenizer9Tokenizer(param0) {
  this.config = param0;
}
function _M0TPB5ArrayGRP36Gelisi10moonsearch9tokenizer5TokenE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP36Gelisi10moonsearch9tokenizer5Token(param0, param1, param2, param3, param4) {
  this.text = param0;
  this.position = param1;
  this.start_offset = param2;
  this.end_offset = param3;
  this.is_cjk = param4;
}
function _M0TP36Gelisi10moonsearch8inverted8Document(param0, param1, param2, param3, param4) {
  this.id = param0;
  this.title = param1;
  this.body = param2;
  this.tags = param3;
  this.metadata = param4;
}
function _M0TP36Gelisi10moonsearch8inverted13InvertedIndex(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9) {
  this.tokenizer = param0;
  this.bm25 = param1;
  this.docs = param2;
  this.id_to_slot = param3;
  this.title_lengths = param4;
  this.body_lengths = param5;
  this.postings = param6;
  this.live_docs = param7;
  this.total_title_len = param8;
  this.total_body_len = param9;
}
function _M0TPB5ArrayGORP36Gelisi10moonsearch8inverted8DocumentE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGUsiEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB9ArrayViewGUsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB9ArrayViewGUsRPB5ArrayGiEEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TP36Gelisi10moonsearch8inverted7Posting(param0, param1, param2, param3) {
  this.doc_slot = param0;
  this.title_tf = param1;
  this.body_tf = param2;
  this.positions = param3;
}
function _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGUidEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB9ArrayViewGUiRPB5ArrayGsEEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TP36Gelisi10moonsearch8inverted9SearchHit(param0, param1, param2) {
  this.doc_id = param0;
  this.score = param1;
  this.matched_terms = param2;
}
function _M0TPB5ArrayGRPB3MapGiRP36Gelisi10moonsearch8inverted7PostingEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGUiRP36Gelisi10moonsearch8inverted7PostingEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGRPB5ArrayGiEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGUsiEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGUiUdRPB5ArrayGsEEEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGRP36Gelisi10moonsearch6vector9VectorHitE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP36Gelisi10moonsearch6vector9HnswIndex(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9) {
  this.config = param0;
  this.ids = param1;
  this.vectors = param2;
  this.deleted = param3;
  this.id_to_slot = param4;
  this.neighbors = param5;
  this.entry_point = param6;
  this.max_level = param7;
  this.live_count = param8;
  this.rng_state = param9;
}
function _M0TPB5ArrayGRPB5ArrayGdEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRPB5ArrayGRPB5ArrayGiEEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGUsRPB5ArrayGdEEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function $f64_convert_i64_u(a) {
  return Number(a);
}
function _M0TPB9ArrayViewGUibEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGUidEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP36Gelisi10moonsearch6vector9VectorHit(param0, param1, param2) {
  this.id = param0;
  this.score = param1;
  this.distance = param2;
}
function _M0TP36Gelisi10moonsearch6vector12HashEmbedder(param0, param1) {
  this.dim = param0;
  this.tokenizer = param1;
}
function _M0DTPB6ResultGUmiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUmiERP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGUmiERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUmiERP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
function _M0TPB5ArrayGyE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
var $reinterpret_view = new DataView(new ArrayBuffer(8));
function $f64_reinterpret_i64(a) {
  $reinterpret_view.setFloat64(0, a, false);
  return BigInt.asUintN(64, $reinterpret_view.getBigUint64(0, false));
}
function _M0DTPB6ResultGUdiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUdiERP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGUdiERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUdiERP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
function $i64_reinterpret_f64(a) {
  $reinterpret_view.setBigUint64(0, BigInt.asUintN(64, a), false);
  return $reinterpret_view.getFloat64(0, false);
}
function _M0DTPB6ResultGUjiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUjiERP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGUjiERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGUjiERP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
function _M0DTPB6ResultGRPB5ArrayGyERP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB5ArrayGyERP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRPB5ArrayGyERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB5ArrayGyERP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
function _M0TPB9ArrayViewGUiiEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGUsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
function _M0TPB9ArrayViewGUssEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TP36Gelisi10moonsearch5codec12SnapshotData(param0, param1, param2, param3) {
  this.documents = param0;
  this.vectors = param1;
  this.vocab_count = param2;
  this.posting_bytes = param3;
}
function _M0DTPB6ResultGuRP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGuRP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGuRP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGuRP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
function _M0TP36Gelisi10moonsearch5codec10JsonReader(param0, param1) {
  this.chars = param0;
  this.pos = param1;
}
function _M0TPB5ArrayGRP36Gelisi10moonsearch6hybrid9HybridHitE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGUiiEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGUsbEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB9ArrayViewGUsdEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB9ArrayViewGUsRPB5ArrayGsEEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TP36Gelisi10moonsearch6hybrid9HybridHit(param0, param1, param2, param3, param4, param5, param6, param7) {
  this.doc_id = param0;
  this.score = param1;
  this.lexical_score = param2;
  this.vector_score = param3;
  this.lexical_rank = param4;
  this.vector_rank = param5;
  this.matched_terms = param6;
  this.snippet = param7;
}
function _M0TPB9ArrayViewGUsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP36Gelisi10moonsearch6hybrid11FacetBucket(param0, param1) {
  this.value = param0;
  this.count = param1;
}
function _M0TP36Gelisi10moonsearch5query10ParseError(param0, param1) {
  this.message = param0;
  this.position = param1;
}
function _M0DTP36Gelisi10moonsearch5query9QueryNode5Empty() {}
_M0DTP36Gelisi10moonsearch5query9QueryNode5Empty.prototype.$tag = 0;
var _M0DTP36Gelisi10moonsearch5query9QueryNode5Empty__ = new _M0DTP36Gelisi10moonsearch5query9QueryNode5Empty();
function _M0DTP36Gelisi10moonsearch5query9QueryNode8MatchAll() {}
_M0DTP36Gelisi10moonsearch5query9QueryNode8MatchAll.prototype.$tag = 1;
var _M0DTP36Gelisi10moonsearch5query9QueryNode8MatchAll__ = new _M0DTP36Gelisi10moonsearch5query9QueryNode8MatchAll();
function _M0DTP36Gelisi10moonsearch5query9QueryNode4Term(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP36Gelisi10moonsearch5query9QueryNode4Term.prototype.$tag = 2;
function _M0DTP36Gelisi10moonsearch5query9QueryNode6Phrase(param0, param1, param2, param3) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
}
_M0DTP36Gelisi10moonsearch5query9QueryNode6Phrase.prototype.$tag = 3;
function _M0DTP36Gelisi10moonsearch5query9QueryNode6Prefix(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP36Gelisi10moonsearch5query9QueryNode6Prefix.prototype.$tag = 4;
function _M0DTP36Gelisi10moonsearch5query9QueryNode5Fuzzy(param0, param1, param2, param3) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
}
_M0DTP36Gelisi10moonsearch5query9QueryNode5Fuzzy.prototype.$tag = 5;
function _M0DTP36Gelisi10moonsearch5query9QueryNode5Boost(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP36Gelisi10moonsearch5query9QueryNode5Boost.prototype.$tag = 6;
function _M0DTP36Gelisi10moonsearch5query9QueryNode3Not(param0) {
  this._0 = param0;
}
_M0DTP36Gelisi10moonsearch5query9QueryNode3Not.prototype.$tag = 7;
function _M0DTP36Gelisi10moonsearch5query9QueryNode3And(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP36Gelisi10moonsearch5query9QueryNode3And.prototype.$tag = 8;
function _M0DTP36Gelisi10moonsearch5query9QueryNode2Or(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP36Gelisi10moonsearch5query9QueryNode2Or.prototype.$tag = 9;
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind4Word(param0) {
  this._0 = param0;
}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind4Word.prototype.$tag = 0;
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind6Phrase(param0) {
  this._0 = param0;
}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind6Phrase.prototype.$tag = 1;
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind6LParen() {}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind6LParen.prototype.$tag = 2;
var _M0DTP36Gelisi10moonsearch5query12LexTokenKind6LParen__ = new _M0DTP36Gelisi10moonsearch5query12LexTokenKind6LParen();
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind6RParen() {}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind6RParen.prototype.$tag = 3;
var _M0DTP36Gelisi10moonsearch5query12LexTokenKind6RParen__ = new _M0DTP36Gelisi10moonsearch5query12LexTokenKind6RParen();
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind3And() {}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind3And.prototype.$tag = 4;
var _M0DTP36Gelisi10moonsearch5query12LexTokenKind3And__ = new _M0DTP36Gelisi10moonsearch5query12LexTokenKind3And();
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind2Or() {}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind2Or.prototype.$tag = 5;
var _M0DTP36Gelisi10moonsearch5query12LexTokenKind2Or__ = new _M0DTP36Gelisi10moonsearch5query12LexTokenKind2Or();
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind3Not() {}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind3Not.prototype.$tag = 6;
var _M0DTP36Gelisi10moonsearch5query12LexTokenKind3Not__ = new _M0DTP36Gelisi10moonsearch5query12LexTokenKind3Not();
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind4Plus() {}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind4Plus.prototype.$tag = 7;
var _M0DTP36Gelisi10moonsearch5query12LexTokenKind4Plus__ = new _M0DTP36Gelisi10moonsearch5query12LexTokenKind4Plus();
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Minus() {}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind5Minus.prototype.$tag = 8;
var _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Minus__ = new _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Minus();
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Colon() {}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind5Colon.prototype.$tag = 9;
var _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Colon__ = new _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Colon();
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind4Star() {}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind4Star.prototype.$tag = 10;
var _M0DTP36Gelisi10moonsearch5query12LexTokenKind4Star__ = new _M0DTP36Gelisi10moonsearch5query12LexTokenKind4Star();
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Tilde() {}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind5Tilde.prototype.$tag = 11;
var _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Tilde__ = new _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Tilde();
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Caret() {}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind5Caret.prototype.$tag = 12;
var _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Caret__ = new _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Caret();
function _M0DTP36Gelisi10moonsearch5query12LexTokenKind3Eof() {}
_M0DTP36Gelisi10moonsearch5query12LexTokenKind3Eof.prototype.$tag = 13;
var _M0DTP36Gelisi10moonsearch5query12LexTokenKind3Eof__ = new _M0DTP36Gelisi10moonsearch5query12LexTokenKind3Eof();
function _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok.prototype.$tag = 1;
function _M0TPB5ArrayGRP36Gelisi10moonsearch5query8LexTokenE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP36Gelisi10moonsearch5query8LexToken(param0, param1, param2) {
  this.kind = param0;
  this.start = param1;
  this.end = param2;
}
function _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch5query8LexTokenERP36Gelisi10moonsearch5query10ParseErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch5query8LexTokenERP36Gelisi10moonsearch5query10ParseErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch5query8LexTokenERP36Gelisi10moonsearch5query10ParseErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch5query8LexTokenERP36Gelisi10moonsearch5query10ParseErrorE2Ok.prototype.$tag = 1;
function _M0TP36Gelisi10moonsearch5query6Parser(param0, param1, param2) {
  this.tokens = param0;
  this.pos = param1;
  this.options = param2;
}
function _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitERP36Gelisi10moonsearch5query10ParseErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitERP36Gelisi10moonsearch5query10ParseErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitERP36Gelisi10moonsearch5query10ParseErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitERP36Gelisi10moonsearch5query10ParseErrorE2Ok.prototype.$tag = 1;
function _M0TP26Gelisi10moonsearch12SearchEngine(param0, param1, param2, param3) {
  this.index = param0;
  this.chunker_config = param1;
  this.vector_index = param2;
  this.embedder = param3;
}
function _M0TPB9ArrayViewGUsRPB5ArrayGdEEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0DTPB6ResultGRP26Gelisi10moonsearch12SearchEngineRP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP26Gelisi10moonsearch12SearchEngineRP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGRP26Gelisi10moonsearch12SearchEngineRP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGRP26Gelisi10moonsearch12SearchEngineRP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
function _M0DTPB6ResultGiRP36Gelisi10moonsearch5codec10CodecErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGiRP36Gelisi10moonsearch5codec10CodecErrorE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGiRP36Gelisi10moonsearch5codec10CodecErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGiRP36Gelisi10moonsearch5codec10CodecErrorE2Ok.prototype.$tag = 1;
function _M0TPB5ArrayGRP36Gelisi10moonsearch6hybrid6FilterE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTP36Gelisi10moonsearch6hybrid6Filter3All() {}
_M0DTP36Gelisi10moonsearch6hybrid6Filter3All.prototype.$tag = 0;
function _M0DTP36Gelisi10moonsearch6hybrid6Filter2Eq(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP36Gelisi10moonsearch6hybrid6Filter2Eq.prototype.$tag = 1;
function _M0DTP36Gelisi10moonsearch6hybrid6Filter2Ne(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP36Gelisi10moonsearch6hybrid6Filter2Ne.prototype.$tag = 2;
function _M0DTP36Gelisi10moonsearch6hybrid6Filter2In(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP36Gelisi10moonsearch6hybrid6Filter2In.prototype.$tag = 3;
function _M0DTP36Gelisi10moonsearch6hybrid6Filter6Prefix(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP36Gelisi10moonsearch6hybrid6Filter6Prefix.prototype.$tag = 4;
function _M0DTP36Gelisi10moonsearch6hybrid6Filter11ContainsTag(param0) {
  this._0 = param0;
}
_M0DTP36Gelisi10moonsearch6hybrid6Filter11ContainsTag.prototype.$tag = 5;
function _M0DTP36Gelisi10moonsearch6hybrid6Filter5Range(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP36Gelisi10moonsearch6hybrid6Filter5Range.prototype.$tag = 6;
function _M0DTP36Gelisi10moonsearch6hybrid6Filter3And(param0) {
  this._0 = param0;
}
_M0DTP36Gelisi10moonsearch6hybrid6Filter3And.prototype.$tag = 7;
function _M0DTP36Gelisi10moonsearch6hybrid6Filter2Or(param0) {
  this._0 = param0;
}
_M0DTP36Gelisi10moonsearch6hybrid6Filter2Or.prototype.$tag = 8;
function _M0DTP36Gelisi10moonsearch6hybrid6Filter3Not(param0) {
  this._0 = param0;
}
_M0DTP36Gelisi10moonsearch6hybrid6Filter3Not.prototype.$tag = 9;
function _M0DTPC16option6OptionGORP36Gelisi10moonsearch6hybrid6FilterE4None() {}
_M0DTPC16option6OptionGORP36Gelisi10moonsearch6hybrid6FilterE4None.prototype.$tag = 0;
function _M0DTPC16option6OptionGORP36Gelisi10moonsearch6hybrid6FilterE4Some(param0) {
  this._0 = param0;
}
_M0DTPC16option6OptionGORP36Gelisi10moonsearch6hybrid6FilterE4Some.prototype.$tag = 1;
function _M0DTPC16option6OptionGORPB5ArrayGdEE4None() {}
_M0DTPC16option6OptionGORPB5ArrayGdEE4None.prototype.$tag = 0;
var _M0DTPC16option6OptionGORPB5ArrayGdEE4None__ = new _M0DTPC16option6OptionGORPB5ArrayGdEE4None();
function _M0DTPC16option6OptionGORPB5ArrayGdEE4Some(param0) {
  this._0 = param0;
}
_M0DTPC16option6OptionGORPB5ArrayGdEE4Some.prototype.$tag = 1;
var _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger = { method_0: _M0IPB13StringBuilderPB6Logger13write__string, method_1: _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE, method_2: _M0IPB13StringBuilderPB6Logger11write__view, method_3: _M0IPB13StringBuilderPB6Logger11write__char, method_4: _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE, method_5: _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE };
var _M0MPB4Iter4nextN6constrS918GUiRP36Gelisi10moonsearch8inverted7PostingEE = 0;
var _M0MPB4Iter4nextN6constrS919GUiRP36Gelisi10moonsearch8inverted7PostingEE = 0;
var _M0MPB4Iter4IterN6constrS986GUiRP36Gelisi10moonsearch8inverted7PostingEE = 0;
var _M0MP36Gelisi10moonsearch7chunker13ChunkerConfig7defaultN6recordS4439 = new _M0TP36Gelisi10moonsearch7chunker13ChunkerConfig(512, 64, 24, true, true);
var _M0MP36Gelisi10moonsearch8inverted10Bm25Config7defaultN6recordS4751 = new _M0TP36Gelisi10moonsearch8inverted10Bm25Config(1.2, 0.75, 2.5, 1);
var _M0MP36Gelisi10moonsearch6vector10HnswConfig7defaultN6recordS5537 = new _M0TP36Gelisi10moonsearch6vector10HnswConfig(12, 24, 64, 48, 0, 11400714819323198485n);
var _M0MP36Gelisi10moonsearch6hybrid15HighlightConfig7defaultN6recordS6469 = new _M0TP36Gelisi10moonsearch6hybrid15HighlightConfig(160, "<mark>", "</mark>", "...");
var _M0MP36Gelisi10moonsearch6hybrid14FusionStrategy12default__rrfN6constrS6565 = new _M0DTP36Gelisi10moonsearch6hybrid14FusionStrategy3Rrf(60, 1, 1);
var _M0MP36Gelisi10moonsearch5query12ParseOptions7defaultN6recordS7078 = new _M0TP36Gelisi10moonsearch5query12ParseOptions(1, 1);
var _M0FPB4seed = _M0FPB12random__seed();
var _M0FP36Gelisi10moonsearch3web5state = new _M0TP36Gelisi10moonsearch3web12EngineHolder(_M0MP26Gelisi10moonsearch12SearchEngine3new(undefined, undefined, undefined, undefined, undefined));
var _M0MPC16string6String4trimN6recordS1730 = new _M0TPC16string10StringView("\t\n\r ", 0, 4);
var _M0FP36Gelisi10moonsearch7chunker15is__fence__lineN6recordS4524 = new _M0TPC16string10StringView("```", 0, 3);
var _M0FP36Gelisi10moonsearch7chunker15is__fence__lineN6recordS4525 = new _M0TPC16string10StringView("~~~", 0, 3);
var _M0MPC16string10StringView4findN6constrS1175 = 0;
var _M0FP36Gelisi10moonsearch7chunker23chunk__markdown_2einnerN6recordS4539 = new _M0TPC16string10StringView("```", 0, 3);
var _M0MP36Gelisi10moonsearch5query6Parser22parse__optional__boostN6constrS6873 = new _M0DTPB6ResultGdRP36Gelisi10moonsearch5query10ParseErrorE2Ok(1);
var _M0FP36Gelisi10moonsearch3web16ms__search__jsonN6constrS7586 = new _M0DTP36Gelisi10moonsearch6hybrid14FusionStrategy6Linear(0.6, 0.4);
var _M0FP36Gelisi10moonsearch3web16ms__search__jsonN6constrS7587 = new _M0DTP36Gelisi10moonsearch6hybrid14FusionStrategy6ZScore(0.6, 0.4);
var _M0FP36Gelisi10moonsearch3web16ms__search__jsonN6constrS7588 = true;
var _M0FP36Gelisi10moonsearch5codec13b64__alphabet = _M0MPC16string6String9to__array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/");
var _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6256 = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson("unterminated escape sequence");
var _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6257 = new _M0DTPB6ResultGsRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6256);
var _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6258 = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson("incomplete \\uXXXX escape");
var _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6259 = new _M0DTPB6ResultGsRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6258);
var _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6260 = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson("invalid hex digit in \\u escape");
var _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6261 = new _M0DTPB6ResultGsRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6260);
var _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6262 = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson("invalid Unicode scalar in \\u");
var _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6263 = new _M0DTPB6ResultGsRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6262);
var _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6264 = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson("unterminated JSON string");
var _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6265 = new _M0DTPB6ResultGsRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6264);
var _M0MP36Gelisi10moonsearch5codec10JsonReader20parse__string__arrayN6constrS6288 = 93;
var _M0MP36Gelisi10moonsearch5codec10JsonReader20parse__string__arrayN6constrS6289 = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson("expected ',' or ']' in string array");
var _M0MP36Gelisi10moonsearch5codec10JsonReader20parse__string__arrayN6constrS6290 = new _M0DTPB6ResultGRPB5ArrayGsERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0MP36Gelisi10moonsearch5codec10JsonReader20parse__string__arrayN6constrS6289);
var _M0MP36Gelisi10moonsearch5codec10JsonReader18parse__string__mapN6constrS6306 = 125;
var _M0MP36Gelisi10moonsearch5codec10JsonReader18parse__string__mapN6constrS6307 = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson("expected ',' or '}' in metadata object");
var _M0MP36Gelisi10moonsearch5codec10JsonReader18parse__string__mapN6constrS6308 = new _M0DTPB6ResultGRPB3MapGssERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0MP36Gelisi10moonsearch5codec10JsonReader18parse__string__mapN6constrS6307);
var _M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6333 = 125;
var _M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6334 = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson("document object missing required field 'id'");
var _M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6335 = new _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6334);
var _M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6336 = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson("expected ',' or '}' in document object");
var _M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6337 = new _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6336);
var _M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6338 = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson("document missing required field 'id'");
var _M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6339 = new _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6338);
var _M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6390 = 93;
var _M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6391 = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson("unexpected trailing characters after ']'");
var _M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6392 = new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6391);
var _M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6393 = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson("expected ',' or ']' in document array");
var _M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6394 = new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6393);
var _M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6395 = new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson("unexpected trailing content after JSON array");
var _M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6396 = new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6395);
function _M0FPB13consume4__acc(acc, input) {
  const _p = (acc >>> 0) + ((Math.imul(input, -1028477379) | 0) >>> 0) | 0;
  return Math.imul(_p << 17 | (_p >>> 15 | 0), 668265263) | 0;
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGcEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRPB5ArrayGiEEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGiEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGdEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGbEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGORP36Gelisi10moonsearch8inverted8DocumentEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGyEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPB18UninitializedArray12unsafe__blitGRPB5ArrayGdEE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRPB5ArrayGiEEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGyE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGyEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGORP36Gelisi10moonsearch8inverted8DocumentE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGORP36Gelisi10moonsearch8inverted8DocumentEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGcE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGcEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGiE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGiEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGdE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGdEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGbE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGbEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGRPB5ArrayGdEE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGRPB5ArrayGdEE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGyE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Uint8Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGyE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGORP36Gelisi10moonsearch8inverted8DocumentE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGORP36Gelisi10moonsearch8inverted8DocumentE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGcE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGcE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGiE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGiE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGdE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGdE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGbE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGbE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB13StringBuilder13write__objectGcE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGcE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGjE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGjE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGsE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGsE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGiE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGiE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGdE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGdE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGbE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGbE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGRPB5ArrayGdEE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGRPB5ArrayGdEE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGyE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGyE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGORP36Gelisi10moonsearch8inverted8DocumentE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGORP36Gelisi10moonsearch8inverted8DocumentE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGcE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGcE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGiE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGiE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGdE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGdE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGbE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGbE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB13StringBuilder21StringBuilder_2einner(capacity) {
  return capacity >= 0 ? new _M0TPB13StringBuilder("") : $panic("capacity must be non-negative");
}
function _M0IPB13StringBuilderPB6Logger11write__char(self, ch) {
  self.val = `${self.val}${String.fromCodePoint(ch)}`;
}
function _M0IPB13StringBuilderPB6Logger13write__string(self, str) {
  self.val = `${self.val}${str}`;
}
function _M0FPB32code__point__of__surrogate__pair(leading, trailing) {
  return (((Math.imul(leading - 55296 | 0, 1024) | 0) + trailing | 0) - 56320 | 0) + 65536 | 0;
}
function _M0MPC16string6String16unsafe__char__at(self, index) {
  const c1 = self.charCodeAt(index);
  if (c1 >= 55296 && c1 <= 56319) {
    const c2 = self.charCodeAt(index + 1 | 0);
    return _M0FPB32code__point__of__surrogate__pair(c1, c2);
  } else {
    return c1;
  }
}
function _M0IP016_24default__implPB2Eq10not__equalGRP36Gelisi10moonsearch5query12LexTokenKindE(x, y) {
  return !_M0IP36Gelisi10moonsearch5query12LexTokenKindPB2Eq5equal(x, y);
}
function _M0FPB14avalanche__acc(acc) {
  let acc$2 = acc;
  acc$2 = acc$2 ^ (acc$2 >>> 15 | 0);
  acc$2 = Math.imul(acc$2, -2048144777) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 13 | 0);
  acc$2 = Math.imul(acc$2, -1028477379) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 16 | 0);
  return acc$2;
}
function _M0FPB13finalize__acc(acc) {
  return _M0FPB14avalanche__acc(acc);
}
function _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPC16string6String21clamped__view_2einner(self, start, end) {
  const len = self.length;
  let lo;
  if (start <= 0) {
    lo = 0;
  } else {
    if (start >= len) {
      lo = len;
    } else {
      let _tmp;
      const _p = self.charCodeAt(start);
      if (_p >= 56320 && _p <= 57343) {
        const _p$2 = self.charCodeAt(start - 1 | 0);
        _tmp = _p$2 >= 55296 && _p$2 <= 56319;
      } else {
        _tmp = false;
      }
      if (_tmp) {
        lo = start + 1 | 0;
      } else {
        lo = start;
      }
    }
  }
  let hi;
  if (end === undefined) {
    hi = len;
  } else {
    const _Some = end;
    const _e = _Some;
    if (_e <= 0) {
      hi = 0;
    } else {
      if (_e >= len) {
        hi = len;
      } else {
        let _tmp;
        const _p = self.charCodeAt(_e);
        if (_p >= 56320 && _p <= 57343) {
          const _p$2 = self.charCodeAt(_e - 1 | 0);
          _tmp = _p$2 >= 55296 && _p$2 <= 56319;
        } else {
          _tmp = false;
        }
        if (_tmp) {
          hi = _e - 1 | 0;
        } else {
          hi = _e;
        }
      }
    }
  }
  return lo >= hi ? new _M0TPC16string10StringView(self, lo, lo) : new _M0TPC16string10StringView(self, lo, hi);
}
function _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(self, value, start, len) {
  _M0IPB13StringBuilderPB6Logger11write__view(self, _M0MPC16string6String21clamped__view_2einner(value, start, start + len | 0));
}
function _M0IP016_24default__implPB4Show6outputGcE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC14char4CharPB4Show10to__string(self));
}
function _M0IP016_24default__implPB4Show6outputGjE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC14uint4UIntPB4Show10to__string(self));
}
function _M0IP016_24default__implPB4Show6outputGsE(self, logger) {
  logger.method_table.method_0(logger.self, self);
}
function _M0IP016_24default__implPB4Show6outputGiE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC13int3IntPB4Show10to__string(self));
}
function _M0IP016_24default__implPB4Show6outputGdE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC16double6DoublePB4Show10to__string(self));
}
function _M0IP016_24default__implPB4Show6outputGbE(self, logger) {
  logger.method_table.method_0(logger.self, self ? "true" : "false");
}
function _M0MPB4Iter4nextGUiRP36Gelisi10moonsearch8inverted7PostingEE(self) {
  const _func = self.f;
  const result = _func();
  const _bind = self.size_hint;
  if (result === undefined) {
    self.size_hint = _M0MPB4Iter4nextN6constrS919GUiRP36Gelisi10moonsearch8inverted7PostingEE;
  } else {
    if (_bind === undefined) {
    } else {
      const _Some = _bind;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : _M0MPB4Iter4nextN6constrS918GUiRP36Gelisi10moonsearch8inverted7PostingEE;
    }
  }
  return result;
}
function _M0MPC13int3Int18to__string_2einner(self, radix) {
  return _M0FPB19int__to__string__js(self, radix);
}
function _M0MPC14uint4UInt18to__string_2einner(self, radix) {
  return _M0FPB20uint__to__string__js(self, radix);
}
function _M0MPB4Iter4IterGUiRP36Gelisi10moonsearch8inverted7PostingEE(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : _M0MPB4Iter4IterN6constrS986GUiRP36Gelisi10moonsearch8inverted7PostingEE;
  }
  return new _M0TPB4IterGUiRP36Gelisi10moonsearch8inverted7PostingEE(f, size_hint$2);
}
function _M0MPC16string10StringView9to__owned(self) {
  return self.str.substring(self.start, self.end);
}
function _M0MPC16string6String20unsafe__range__equal(self, start, other, other_start, len) {
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < len) {
      if (self.charCodeAt(start + i | 0) === other.charCodeAt(other_start + i | 0)) {
      } else {
        return false;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0MPC16string6String31offset__of__nth__char__backward(self, n, start_offset, end_offset) {
  let _tmp = end_offset;
  let _tmp$2 = 0;
  while (true) {
    const utf16_offset = _tmp;
    const char_count = _tmp$2;
    if ((utf16_offset - 1 | 0) >= start_offset && char_count < n) {
      const c = self.charCodeAt(utf16_offset - 1 | 0);
      if (c >= 56320 && c <= 57343) {
        _tmp = utf16_offset - 2 | 0;
        _tmp$2 = char_count + 1 | 0;
        continue;
      } else {
        _tmp = utf16_offset - 1 | 0;
        _tmp$2 = char_count + 1 | 0;
        continue;
      }
    } else {
      return char_count < n || utf16_offset < start_offset ? undefined : utf16_offset;
    }
  }
}
function _M0MPC16string6String30offset__of__nth__char__forward(self, n, start_offset, end_offset) {
  if (start_offset >= 0 && start_offset <= end_offset) {
    let _tmp = start_offset;
    let _tmp$2 = 0;
    while (true) {
      const utf16_offset = _tmp;
      const char_count = _tmp$2;
      if (utf16_offset < end_offset && char_count < n) {
        const c = self.charCodeAt(utf16_offset);
        if (c >= 55296 && c <= 56319) {
          _tmp = utf16_offset + 2 | 0;
          _tmp$2 = char_count + 1 | 0;
          continue;
        } else {
          _tmp = utf16_offset + 1 | 0;
          _tmp$2 = char_count + 1 | 0;
          continue;
        }
      } else {
        return char_count < n || utf16_offset >= end_offset ? undefined : utf16_offset;
      }
    }
  } else {
    return $panic("Invalid start index");
  }
}
function _M0MPC16string6String29offset__of__nth__char_2einner(self, i, start, end) {
  let end$2;
  if (end === undefined) {
    end$2 = self.length;
  } else {
    const _Some = end;
    end$2 = _Some;
  }
  return i >= 0 ? _M0MPC16string6String30offset__of__nth__char__forward(self, i, start, end$2) : _M0MPC16string6String31offset__of__nth__char__backward(self, -i | 0, start, end$2);
}
function _M0IPB13StringBuilderPB6Logger11write__view(self, str) {
  self.val = `${self.val}${_M0MPC16string10StringView9to__owned(str)}`;
}
function _M0FPB19kmp__failure__table(pattern) {
  const m = pattern.end - pattern.start | 0;
  const table = $make_array_len_and_init(m, 0);
  let k = 0;
  let _tmp = 1;
  while (true) {
    const i = _tmp;
    if (i < m) {
      const c = pattern.str.charCodeAt(pattern.start + i | 0);
      while (true) {
        if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
          const _tmp$2 = k - 1 | 0;
          k = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
          continue;
        } else {
          break;
        }
      }
      if (c === pattern.str.charCodeAt(pattern.start + k | 0)) {
        k = k + 1 | 0;
      }
      if (i >>> 0 < table.length) {
        table[i] = k;
      } else {
        $oob();
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return table;
}
function _M0FPB24find__pattern__kmp__from(target, pattern, start) {
  const n = target.end - target.start | 0;
  const m = pattern.end - pattern.start | 0;
  const table = _M0FPB19kmp__failure__table(pattern);
  let k = 0;
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < n) {
      const c = target.str.charCodeAt(target.start + i | 0);
      while (true) {
        if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
          const _tmp$2 = k - 1 | 0;
          k = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
          continue;
        } else {
          break;
        }
      }
      if (c === pattern.str.charCodeAt(pattern.start + k | 0)) {
        k = k + 1 | 0;
      }
      if (k === m) {
        return (i - m | 0) + 1 | 0;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FPB36find__two__anchor__candidate__scalar(data, start, candidate_end, first, last_offset, last) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    if (pos < candidate_end) {
      if (data.charCodeAt(pos) === first && data.charCodeAt(pos + last_offset | 0) === last) {
        return pos;
      }
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return -1;
    }
  }
}
function _M0FPB42find__two__anchor__candidate__from__string(data, start, candidate_end, first, last_offset, last) {
  return _M0FPB36find__two__anchor__candidate__scalar(data, start, candidate_end, first, last_offset, last);
}
function _M0FPB21string__ranges__equal(left, left_start, right, right_start, length) {
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < length) {
      if (left.charCodeAt(left_start + i | 0) !== right.charCodeAt(right_start + i | 0)) {
        return false;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FPB22find__by__two__anchors(target, pattern) {
  const target_len = target.end - target.start | 0;
  const pattern_len = pattern.end - pattern.start | 0;
  const target_start = target.start;
  const pattern_start = pattern.start;
  const last_offset = pattern_len - 1 | 0;
  const candidate_end = ((target_start + target_len | 0) - pattern_len | 0) + 1 | 0;
  const first = pattern.str.charCodeAt(pattern.start);
  const last = pattern.str.charCodeAt(pattern.start + last_offset | 0);
  const middle_len = last_offset - 1 | 0;
  let _tmp = target_start;
  let _tmp$2 = 0;
  while (true) {
    const pos = _tmp;
    const failures = _tmp$2;
    if (pos < candidate_end) {
      const found = _M0FPB42find__two__anchor__candidate__from__string(target.str, pos, candidate_end, first, last_offset, last);
      if (found < 0) {
        return undefined;
      }
      if (_M0FPB21string__ranges__equal(target.str, found + 1 | 0, pattern.str, pattern_start + 1 | 0, middle_len)) {
        return found - target_start | 0;
      }
      const failures$2 = failures + 1 | 0;
      const scanned = found - target_start | 0;
      if (failures$2 > 64 || failures$2 > (4 + (scanned / 8 | 0) | 0)) {
        return _M0FPB24find__pattern__kmp__from(target, pattern, scanned + 1 | 0);
      }
      _tmp = found + 1 | 0;
      _tmp$2 = failures$2;
      continue;
    } else {
      return undefined;
    }
  }
}
function _M0FPB13find__pattern(target, pattern) {
  if ((pattern.end - pattern.start | 0) <= 250) {
    const target_start = target.start;
    const pattern_start = pattern.start;
    const found = _M0FPB13js__index__of(target.str, target_start, target_start + (target.end - target.start | 0) | 0, _M0FPB13js__substring(pattern.str, pattern_start, pattern_start + (pattern.end - pattern.start | 0) | 0));
    return found < 0 ? undefined : found - target_start | 0;
  } else {
    return _M0FPB22find__by__two__anchors(target, pattern);
  }
}
function _M0FPB24find__code__unit__scalar(data, start, end, code) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    if (pos < end) {
      if (data.charCodeAt(pos) === code) {
        return pos;
      }
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return -1;
    }
  }
}
function _M0FPB30find__code__unit__from__string(data, start, end, code) {
  return (end - start | 0) <= 8 ? _M0FPB24find__code__unit__scalar(data, start, end, code) : _M0FPB13js__index__of(data, start, end, _M0FPB22js__code__unit__string(code));
}
function _M0FPB28find__code__unit__from__view(target, start, end, code) {
  const target_start = target.start;
  const found = _M0FPB30find__code__unit__from__string(target.str, target_start + start | 0, target_start + end | 0, code);
  return found < 0 ? -1 : found - target_start | 0;
}
function _M0MPC16string10StringView16find__code__unit(self, code) {
  const found = _M0FPB28find__code__unit__from__view(self, 0, self.end - self.start | 0, code);
  return found < 0 ? undefined : found;
}
function _M0MPC16string10StringView4find(self, str) {
  const pattern_len = str.end - str.start | 0;
  switch (pattern_len) {
    case 0: {
      return _M0MPC16string10StringView4findN6constrS1175;
    }
    case 1: {
      return _M0MPC16string10StringView16find__code__unit(self, str.str.charCodeAt(str.start));
    }
    default: {
      return pattern_len > (self.end - self.start | 0) ? undefined : _M0FPB13find__pattern(self, str);
    }
  }
}
function _M0MPC16string6String8find__by(self, pred) {
  const _p = new _M0TPC16string10StringView(self, 0, self.length);
  const _p$2 = _p.str;
  const _p$3 = _p.start;
  const _p$4 = _p.end;
  let _tmp = _p$3;
  let _tmp$2 = 0;
  while (true) {
    const _p$5 = _tmp;
    const _p$6 = _tmp$2;
    if (_p$5 < _p$4) {
      let _p$7;
      let _p$8;
      _L: {
        const _p$9 = _p$2.charCodeAt(_p$5);
        if (_p$9 >= 55296 && _p$9 <= 56319 && (_p$5 + 1 | 0) < _p$4) {
          const _p$10 = _p$2.charCodeAt(_p$5 + 1 | 0);
          if (_p$10 >= 56320 && _p$10 <= 57343) {
            const _tmp$3 = _p$5 + 2 | 0;
            const _p$11 = (((Math.imul(_p$9 - 55296 | 0, 1024) | 0) + _p$10 | 0) - 56320 | 0) + 65536 | 0;
            _p$7 = _tmp$3;
            _p$8 = _p$11;
            break _L;
          } else {
            const _tmp$3 = _p$5 + 1 | 0;
            const _p$11 = _p$9;
            _p$7 = _tmp$3;
            _p$8 = _p$11;
            break _L;
          }
        } else {
          const _tmp$3 = _p$5 + 1 | 0;
          const _p$10 = _p$9;
          _p$7 = _tmp$3;
          _p$8 = _p$10;
          break _L;
        }
      }
      if (pred(_p$8)) {
        return _p$6;
      }
      _tmp = _p$7;
      const _p$9 = _p$8;
      _tmp$2 = _p$6 + (_p$9 <= 65535 ? 1 : 2) | 0;
      continue;
    } else {
      return undefined;
    }
  }
}
function _M0MPC16string10StringView11has__prefix(self, str) {
  const str_len = str.end - str.start | 0;
  return str_len <= (self.end - self.start | 0) ? (str_len === 0 || self.str.charCodeAt(self.start) === str.str.charCodeAt(str.start) ? _M0MPC16string6String20unsafe__range__equal(self.str, self.start, str.str, str.start, str_len) : false) : false;
}
function _M0MPC16string6String11has__prefix(self, str) {
  return _M0MPC16string10StringView11has__prefix(new _M0TPC16string10StringView(self, 0, self.length), str);
}
function _M0MPC15array5Array13Array_2einnerGcE(capacity) {
  return capacity >= 0 ? (capacity === 0 ? new _M0TPB5ArrayGcE([], 0) : new _M0TPB5ArrayGcE(new Array(capacity), 0)) : $panic("capacity must be non-negative");
}
function _M0FPB23array__growth__capacity(current, len, required) {
  if (required < len) {
    $panic("Array capacity overflow");
  }
  const start = current === 0 ? 8 : current;
  let _tmp = start;
  while (true) {
    const space = _tmp;
    if (space < required) {
      const next = Math.imul(space, 2) | 0;
      if (next <= space) {
        return required;
      }
      _tmp = next;
      continue;
    } else {
      return space;
    }
  }
}
function _M0MPC15array5Array8capacityGRPB5ArrayGdEE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGyE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGORP36Gelisi10moonsearch8inverted8DocumentE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGcE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGiE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGdE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGbE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array14resize__bufferGRPB5ArrayGdEE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGRPB5ArrayGdEE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGyE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = new Uint8Array([]);
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGyE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGORP36Gelisi10moonsearch8inverted8DocumentE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGORP36Gelisi10moonsearch8inverted8DocumentE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGcE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGcE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGiE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGiE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGdE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGdE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGbE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGbE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array7reallocGRPB5ArrayGdEE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGRPB5ArrayGdEE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGRPB5ArrayGdEE(self, new_cap);
}
function _M0MPC15array5Array7reallocGyE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGyE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGyE(self, new_cap);
}
function _M0MPC15array5Array7reallocGORP36Gelisi10moonsearch8inverted8DocumentE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGORP36Gelisi10moonsearch8inverted8DocumentE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGORP36Gelisi10moonsearch8inverted8DocumentE(self, new_cap);
}
function _M0MPC15array5Array7reallocGcE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGcE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGcE(self, new_cap);
}
function _M0MPC15array5Array7reallocGiE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGiE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGiE(self, new_cap);
}
function _M0MPC15array5Array7reallocGdE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGdE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGdE(self, new_cap);
}
function _M0MPC15array5Array7reallocGbE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGbE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGbE(self, new_cap);
}
function _M0MPC15array5Array4pushGRPB5ArrayGdEE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGRPB5ArrayGdEE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGyE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGyE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGORP36Gelisi10moonsearch8inverted8DocumentE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGORP36Gelisi10moonsearch8inverted8DocumentE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGcE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGcE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGiE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGiE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGdE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGdE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGbE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGbE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0FPB36string__contains__code__unit__scalar(str, start, end, code) {
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < end) {
      if (str.charCodeAt(i) === code) {
        return true;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FPB28string__contains__code__unit(str, start, end, code) {
  return _M0FPB36string__contains__code__unit__scalar(str, start, end, code);
}
function _M0MPC16string10StringView20contains__code__unit(self, code) {
  return _M0FPB28string__contains__code__unit(self.str, self.start, self.end, code);
}
function _M0MPC16string10StringView8contains(self, str) {
  const _bind = str.end - str.start | 0;
  switch (_bind) {
    case 0: {
      return true;
    }
    case 1: {
      return _M0MPC16string10StringView20contains__code__unit(self, str.str.charCodeAt(str.start));
    }
    default: {
      const _bind$2 = _M0MPC16string10StringView4find(self, str);
      return !(_bind$2 === undefined);
    }
  }
}
function _M0MPC16string6String8contains(self, str) {
  return _M0MPC16string10StringView8contains(new _M0TPC16string10StringView(self, 0, self.length), str);
}
function _M0FPB23build__ascii__char__set(chars) {
  let bits0 = 0;
  let bits1 = 0;
  let bits2 = 0;
  let bits3 = 0;
  const _bind = chars.str;
  const _bind$2 = chars.start;
  const _bind$3 = chars.end;
  let _tmp = _bind$2;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind$3) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$4 = _bind.charCodeAt(_string_index);
        if (_bind$4 >= 55296 && _bind$4 <= 56319 && (_string_index + 1 | 0) < _bind$3) {
          const _bind$5 = _bind.charCodeAt(_string_index + 1 | 0);
          if (_bind$5 >= 56320 && _bind$5 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$4 - 55296 | 0, 1024) | 0) + _bind$5 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$4;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p = _bind$4;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p;
          break _L;
        }
      }
      const code = _decoded_char;
      if (code >>> 0 < 128 >>> 0) {
        const bit = 1 << (code & 31);
        const _bind$4 = code >>> 5 | 0;
        switch (_bind$4) {
          case 0: {
            bits0 = bits0 | bit;
            break;
          }
          case 1: {
            bits1 = bits1 | bit;
            break;
          }
          case 2: {
            bits2 = bits2 | bit;
            break;
          }
          default: {
            bits3 = bits3 | bit;
          }
        }
      } else {
        return undefined;
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return { _0: bits0, _1: bits1, _2: bits2, _3: bits3 };
}
function _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, code) {
  if (code >>> 0 < 128 >>> 0) {
    const bit = 1 << (code & 31);
    const _bind = code >>> 5 | 0;
    switch (_bind) {
      case 0: {
        return (bits0 & bit) !== 0;
      }
      case 1: {
        return (bits1 & bit) !== 0;
      }
      case 2: {
        return (bits2 & bit) !== 0;
      }
      default: {
        return (bits3 & bit) !== 0;
      }
    }
  } else {
    return false;
  }
}
function _M0FPB34string__trim__start__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    let _tmp$2;
    if (pos < end) {
      const _p = str.charCodeAt(pos);
      _tmp$2 = _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, _p);
    } else {
      _tmp$2 = false;
    }
    if (_tmp$2) {
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return pos;
    }
  }
}
function _M0FPB32string__trim__end__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3) {
  let _tmp = end;
  while (true) {
    const pos = _tmp;
    let _tmp$2;
    if (pos > start) {
      const _p = str.charCodeAt(pos - 1 | 0);
      _tmp$2 = _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, _p);
    } else {
      _tmp$2 = false;
    }
    if (_tmp$2) {
      _tmp = pos - 1 | 0;
      continue;
    } else {
      return pos;
    }
  }
}
function _M0FPB26string__trim__start__ascii(str, start, end, _chars, bits0, bits1, bits2, bits3) {
  return _M0FPB34string__trim__start__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3);
}
function _M0FPB24string__trim__end__ascii(str, start, end, _chars, bits0, bits1, bits2, bits3) {
  return _M0FPB32string__trim__end__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3);
}
function _M0MPC16string10StringView14contains__char(self, c) {
  const len = self.end - self.start | 0;
  if (len > 0) {
    const c$2 = c;
    if (c$2 >= 0 && c$2 <= 65535) {
      return _M0MPC16string10StringView20contains__code__unit(self, c$2 & 65535);
    } else {
      if (c$2 < 0) {
        return false;
      } else {
        if (len >= 2) {
          const adj = c$2 - 65536 | 0;
          const high = 55296 + (adj >> 10) | 0;
          if (high <= 65535) {
            const high$2 = high & 65535;
            const low = (56320 + (adj & 1023) | 0) & 65535;
            let _tmp = 0;
            while (true) {
              const i = _tmp;
              if (i < (len - 1 | 0)) {
                if (self.str.charCodeAt(self.start + i | 0) === high$2) {
                  if (self.str.charCodeAt(self.start + (i + 1 | 0) | 0) === low) {
                    return true;
                  }
                  _tmp = i + 2 | 0;
                  continue;
                }
                _tmp = i + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          } else {
            return false;
          }
        } else {
          return false;
        }
      }
    }
    return false;
  } else {
    return false;
  }
}
function _M0MPC16string10StringView24trim__start__with__chars(self, chars) {
  let _tmp = self;
  while (true) {
    const x = _tmp;
    if ((x.end - x.start | 0) === 0) {
      return x;
    } else {
      const _c = _M0MPC16string6String16unsafe__char__at(x.str, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, 0, x.start, x.end));
      const _tmp$2 = x.str;
      const _bind = _M0MPC16string6String29offset__of__nth__char_2einner(x.str, 1, x.start, x.end);
      let _tmp$3;
      if (_bind === undefined) {
        _tmp$3 = x.end;
      } else {
        const _Some = _bind;
        _tmp$3 = _Some;
      }
      const _x = new _M0TPC16string10StringView(_tmp$2, _tmp$3, x.end);
      if (_M0MPC16string10StringView14contains__char(chars, _c)) {
        _tmp = _x;
        continue;
      } else {
        return x;
      }
    }
  }
}
function _M0MPC16string10StringView22trim__end__with__chars(self, chars) {
  let _tmp = self;
  while (true) {
    const x = _tmp;
    if ((x.end - x.start | 0) === 0) {
      return x;
    } else {
      const _c = _M0MPC16string6String16unsafe__char__at(x.str, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, -1, x.start, x.end));
      const _x = new _M0TPC16string10StringView(x.str, x.start, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, -1, x.start, x.end));
      if (_M0MPC16string10StringView14contains__char(chars, _c)) {
        _tmp = _x;
        continue;
      } else {
        return x;
      }
    }
  }
}
function _M0MPC16string10StringView12trim_2einner(self, chars) {
  const _bind = _M0FPB23build__ascii__char__set(chars);
  if (_bind === undefined) {
    return _M0MPC16string10StringView22trim__end__with__chars(_M0MPC16string10StringView24trim__start__with__chars(self, chars), chars);
  } else {
    const _Some = _bind;
    const _x = _Some;
    const _bits0 = _x._0;
    const _bits1 = _x._1;
    const _bits2 = _x._2;
    const _bits3 = _x._3;
    const start = _M0FPB26string__trim__start__ascii(self.str, self.start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    const end = _M0FPB24string__trim__end__ascii(self.str, start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    return new _M0TPC16string10StringView(self.str, start, end);
  }
}
function _M0MPC16string6String12trim_2einner(self, chars) {
  return _M0MPC16string10StringView12trim_2einner(new _M0TPC16string10StringView(self, 0, self.length), chars);
}
function _M0MPC16string6String4trim(self, chars$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = _M0MPC16string6String4trimN6recordS1730;
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  return _M0MPC16string6String12trim_2einner(self, chars);
}
function _M0IPC14char4CharPB4Show10to__string(self) {
  return String.fromCodePoint(self);
}
function _M0MPC14char4Char20is__ascii__uppercase(self) {
  return self >= 65 && self <= 90;
}
function _M0MPC16string6String9to__lower(self) {
  const _bind = _M0MPC16string6String8find__by(self, (c) => _M0MPC14char4Char20is__ascii__uppercase(c));
  if (_bind === undefined) {
    return self;
  } else {
    const _Some = _bind;
    const _idx = _Some;
    const buf = _M0MPB13StringBuilder21StringBuilder_2einner(self.length);
    const head = new _M0TPC16string10StringView(self, 0, _idx);
    _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(buf, head.str, head.start, _idx);
    const _bind_end = self.length;
    let _tmp = _idx;
    while (true) {
      const _string_index = _tmp;
      if (_string_index < _bind_end) {
        let _decoded_next_string_index;
        let _decoded_char;
        _L: {
          const _bind$2 = self.charCodeAt(_string_index);
          if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind_end) {
            const _bind$3 = self.charCodeAt(_string_index + 1 | 0);
            if (_bind$3 >= 56320 && _bind$3 <= 57343) {
              const _tmp$2 = _string_index + 2 | 0;
              const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
              _decoded_next_string_index = _tmp$2;
              _decoded_char = _p;
              break _L;
            } else {
              const _tmp$2 = _string_index + 1 | 0;
              const _p = _bind$2;
              _decoded_next_string_index = _tmp$2;
              _decoded_char = _p;
              break _L;
            }
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        }
        if (_M0MPC14char4Char20is__ascii__uppercase(_decoded_char)) {
          _M0IPB13StringBuilderPB6Logger11write__char(buf, _decoded_char + 32 | 0);
        } else {
          _M0IPB13StringBuilderPB6Logger11write__char(buf, _decoded_char);
        }
        _tmp = _decoded_next_string_index;
        continue;
      } else {
        break;
      }
    }
    return buf.val;
  }
}
function _M0MPC14char4Char20is__ascii__lowercase(self) {
  return self >= 97 && self <= 122;
}
function _M0IPC16string6StringPB7Compare7compare(self, other) {
  const len = self.length;
  const _bind = $compare_int(len, other.length);
  if (_bind === 0) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const x = self.charCodeAt(i);
        const y = other.charCodeAt(i);
        if (x !== y) {
          return x < y ? -1 : 1;
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return 0;
  } else {
    return _bind;
  }
}
function _M0MPC16string6String9to__array(self) {
  const chars = _M0MPC15array5Array13Array_2einnerGcE(self.length);
  const _bind = self.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = self.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = self.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p = _bind$2;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p;
          break _L;
        }
      }
      _M0MPC15array5Array4pushGcE(chars, _decoded_char);
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return chars;
}
function _M0IPC13int3IntPB4Show10to__string(self) {
  return _M0MPC13int3Int18to__string_2einner(self, 10);
}
function _M0IPC14uint4UIntPB4Show10to__string(self) {
  return _M0MPC14uint4UInt18to__string_2einner(self, 10);
}
function _M0MPC15array5Array20unsafe__make__uninitGRP36Gelisi10moonsearch8inverted7PostingE(len) {
  return new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingE(new Array(len), len);
}
function _M0MPC15array5Array20unsafe__make__uninitGiE(len) {
  return new _M0TPB5ArrayGiE(new Array(len), len);
}
function _M0MPC15array5Array20unsafe__make__uninitGdE(len) {
  return new _M0TPB5ArrayGdE(new Array(len), len);
}
function _M0MPC15array5Array20unsafe__make__uninitGbE(len) {
  return new _M0TPB5ArrayGbE(new Array(len), len);
}
function _M0IPC16option6OptionPB2Eq5equalGcE(self, other) {
  if (self === -1) {
    return other === -1;
  } else {
    const _Some = self;
    const _x = _Some;
    if (other === -1) {
      return false;
    } else {
      const _Some$2 = other;
      const _y = _Some$2;
      return _x === _y;
    }
  }
}
function _M0MPC16option6Option10unwrap__orGRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(self, default$$) {
  if (self === undefined) {
    return default$$;
  } else {
    const _Some = self;
    const _t = _Some;
    return _t;
  }
}
function _M0MPC16option6Option10unwrap__orGiE(self, default$$) {
  if (self === undefined) {
    return default$$;
  } else {
    const _Some = self;
    const _t = _Some;
    return _t;
  }
}
function _M0MPC16option6Option10unwrap__orGdE(self, default$$) {
  if (self.$tag === 1) {
    const _Some = self;
    const _t = _Some._0;
    return _t;
  } else {
    return default$$;
  }
}
function _M0FPB21calc__grow__threshold(capacity) {
  return (Math.imul(capacity / 16 | 0, 13) | 0) + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
}
function _M0MPC13int3Int20next__power__of__two(self) {
  if (self >= 0) {
    if (self <= 1) {
      return 1;
    }
    if (self > 1073741824) {
      return 1073741824;
    }
    return (2147483647 >> (Math.clz32(self - 1 | 0) - 1 | 0)) + 1 | 0;
  } else {
    return $panic();
  }
}
function _M0FPB8new__mapGsiE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGsiE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGiiE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGiiE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGssE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGssE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGsdE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGsdE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGidE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGidE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGibE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGibE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGiRPB5ArrayGsEE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGiRPB5ArrayGsEE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGsbE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGsbE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGiUdRPB5ArrayGsEEE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGiUdRPB5ArrayGsEEE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGiRP36Gelisi10moonsearch8inverted7PostingE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGiRP36Gelisi10moonsearch8inverted7PostingE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB21capacity__for__length(length) {
  if (length <= _M0FPB21calc__grow__threshold(1073741824)) {
    let capacity = _M0MPC13int3Int20next__power__of__two(length);
    if (length > _M0FPB21calc__grow__threshold(capacity)) {
      capacity = Math.imul(capacity, 2) | 0;
    }
    return capacity;
  } else {
    return $panic("Map capacity overflow");
  }
}
function _M0MPB3Map20add__entry__to__tailGsiE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGiiE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGsdE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGidE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGibE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGiRPB5ArrayGsEE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGsbE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGiUdRPB5ArrayGsEEE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGiRP36Gelisi10moonsearch8inverted7PostingE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map10set__entryGsiE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGiiE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGssE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGsdE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGidE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGibE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGiRPB5ArrayGsEE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGsbE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGiUdRPB5ArrayGsEEE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGiRP36Gelisi10moonsearch8inverted7PostingE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10push__awayGsiE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGsiE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGsiE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGiiE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGiiE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGiiE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGssE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGssE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGssE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGsdE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGsdE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGsdE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGidE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGidE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGidE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGibE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGibE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGibE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGiRPB5ArrayGsEE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGiRPB5ArrayGsEE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGiRPB5ArrayGsEE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGsbE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGsbE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGsbE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGiUdRPB5ArrayGsEEE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGiUdRPB5ArrayGsEEE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGiUdRPB5ArrayGsEEE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGiRP36Gelisi10moonsearch8inverted7PostingE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGiRP36Gelisi10moonsearch8inverted7PostingE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGiRP36Gelisi10moonsearch8inverted7PostingE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGsiE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGsiE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGsiE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGsiE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGiiE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGiiE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGiiE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGiiE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGssE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGssE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGsdE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGsdE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGsdE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGsdE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGidE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGidE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGidE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGidE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGibE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGibE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGibE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGibE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGiRPB5ArrayGsEE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGiRPB5ArrayGsEE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGiRPB5ArrayGsEE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGiRPB5ArrayGsEE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGsbE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGsbE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGsbE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGsbE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGiUdRPB5ArrayGsEEE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGiUdRPB5ArrayGsEEE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGiUdRPB5ArrayGsEEE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGiUdRPB5ArrayGsEEE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGiRP36Gelisi10moonsearch8inverted7PostingE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGiRP36Gelisi10moonsearch8inverted7PostingE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGiRP36Gelisi10moonsearch8inverted7PostingE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGiRP36Gelisi10moonsearch8inverted7PostingE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map4growGsiE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGsiE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGiiE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGiiE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGssE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGssE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGsdE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGsdE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGidE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGidE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGibE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGibE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGiRPB5ArrayGsEE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGiRPB5ArrayGsEE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGsbE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGsbE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGiUdRPB5ArrayGsEEE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGiUdRPB5ArrayGsEEE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGiRP36Gelisi10moonsearch8inverted7PostingE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGiRP36Gelisi10moonsearch8inverted7PostingE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsiE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsiE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsiE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGsiE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGsiE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGsiE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsiE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGsiE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGiiE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGiiE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGiiE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGiiE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGiiE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGiiE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGiiE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGiiE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGssE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGssE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGssE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsdE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsdE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsdE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGsdE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGsdE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGsdE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsdE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGsdE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGidE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGidE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGidE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGidE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGidE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGidE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGidE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGidE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRPB5ArrayGsEE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRPB5ArrayGsEE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRPB5ArrayGsEE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGibE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGibE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGibE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGibE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGibE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGibE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGibE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGibE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGiRPB5ArrayGsEE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGiRPB5ArrayGsEE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGiRPB5ArrayGsEE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGiRPB5ArrayGsEE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGiRPB5ArrayGsEE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGiRPB5ArrayGsEE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGiRPB5ArrayGsEE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGiRPB5ArrayGsEE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsbE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsbE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsbE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGsbE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGsbE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGsbE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsbE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGsbE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRPB5ArrayGiEE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRPB5ArrayGiEE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRPB5ArrayGiEE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRPB5ArrayGdEE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRPB5ArrayGdEE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRPB5ArrayGdEE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGssE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGssE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGssE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGssE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGiUdRPB5ArrayGsEEE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGiUdRPB5ArrayGsEEE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGiUdRPB5ArrayGsEEE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGiUdRPB5ArrayGsEEE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGiUdRPB5ArrayGsEEE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGiUdRPB5ArrayGsEEE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGiUdRPB5ArrayGsEEE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGiUdRPB5ArrayGsEEE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGiRP36Gelisi10moonsearch8inverted7PostingE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGiRP36Gelisi10moonsearch8inverted7PostingE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGiRP36Gelisi10moonsearch8inverted7PostingE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGiRP36Gelisi10moonsearch8inverted7PostingE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGiRP36Gelisi10moonsearch8inverted7PostingE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGiRP36Gelisi10moonsearch8inverted7PostingE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGiRP36Gelisi10moonsearch8inverted7PostingE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGiRP36Gelisi10moonsearch8inverted7PostingE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3setGsiE(self, key, value) {
  _M0MPB3Map15set__with__hashGsiE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGiiE(self, key, value) {
  _M0MPB3Map15set__with__hashGiiE(self, key, value, _M0IPC13int3IntPB4Hash4hash(key));
}
function _M0MPB3Map3setGssE(self, key, value) {
  _M0MPB3Map15set__with__hashGssE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsdE(self, key, value) {
  _M0MPB3Map15set__with__hashGsdE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGidE(self, key, value) {
  _M0MPB3Map15set__with__hashGidE(self, key, value, _M0IPC13int3IntPB4Hash4hash(key));
}
function _M0MPB3Map3setGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsRPB5ArrayGsEE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRPB5ArrayGsEE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGibE(self, key, value) {
  _M0MPB3Map15set__with__hashGibE(self, key, value, _M0IPC13int3IntPB4Hash4hash(key));
}
function _M0MPB3Map3setGiRPB5ArrayGsEE(self, key, value) {
  _M0MPB3Map15set__with__hashGiRPB5ArrayGsEE(self, key, value, _M0IPC13int3IntPB4Hash4hash(key));
}
function _M0MPB3Map3setGsbE(self, key, value) {
  _M0MPB3Map15set__with__hashGsbE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsRPB5ArrayGiEE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRPB5ArrayGiEE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsRPB5ArrayGdEE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRPB5ArrayGdEE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGiUdRPB5ArrayGsEEE(self, key, value) {
  _M0MPB3Map15set__with__hashGiUdRPB5ArrayGsEEE(self, key, value, _M0IPC13int3IntPB4Hash4hash(key));
}
function _M0MPB3Map3setGiRP36Gelisi10moonsearch8inverted7PostingE(self, key, value) {
  _M0MPB3Map15set__with__hashGiRP36Gelisi10moonsearch8inverted7PostingE(self, key, value, _M0IPC13int3IntPB4Hash4hash(key));
}
function _M0MPB3Map3MapGsiE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGsiE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsiE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGiiE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGiiE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGiiE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGssE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGssE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsdE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGsdE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsdE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGidE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGidE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGidE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRPB5ArrayGsEE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRPB5ArrayGsEE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGibE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGibE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGibE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGiRPB5ArrayGsEE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGiRPB5ArrayGsEE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGiRPB5ArrayGsEE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsbE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGsbE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsbE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRPB5ArrayGiEE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRPB5ArrayGiEE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRPB5ArrayGdEE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRPB5ArrayGdEE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGiUdRPB5ArrayGsEEE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGiUdRPB5ArrayGsEEE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGiUdRPB5ArrayGsEEE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGiRP36Gelisi10moonsearch8inverted7PostingE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGiRP36Gelisi10moonsearch8inverted7PostingE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGiRP36Gelisi10moonsearch8inverted7PostingE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3getGiiE(self, key) {
  const hash = _M0IPC13int3IntPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsiE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGssE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsdE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return _M0DTPC16option6OptionGdE4None__;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return new _M0DTPC16option6OptionGdE4Some(_entry.value);
      }
      if (i > _entry.psl) {
        return _M0DTPC16option6OptionGdE4None__;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGidE(self, key) {
  const hash = _M0IPC13int3IntPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return _M0DTPC16option6OptionGdE4None__;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return new _M0DTPC16option6OptionGdE4Some(_entry.value);
      }
      if (i > _entry.psl) {
        return _M0DTPC16option6OptionGdE4None__;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsRPB5ArrayGsEE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGibE(self, key) {
  const hash = _M0IPC13int3IntPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return -1;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return -1;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGiRPB5ArrayGsEE(self, key) {
  const hash = _M0IPC13int3IntPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsbE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return -1;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return -1;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsRPB5ArrayGiEE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsRPB5ArrayGdEE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGiUdRPB5ArrayGsEEE(self, key) {
  const hash = _M0IPC13int3IntPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGiRP36Gelisi10moonsearch8inverted7PostingE(self, key) {
  const hash = _M0IPC13int3IntPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map13remove__entryGsiE(self, entry) {
  const _bind = entry.prev;
  if (_bind === -1) {
    self.head = entry.next;
  } else {
    const _tmp = self.entries;
    const _p = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry.next;
  }
  const _bind$2 = entry.next;
  if (_bind$2 === undefined) {
    self.tail = entry.prev;
    return;
  } else {
    const _Some = _bind$2;
    const _next = _Some;
    _next.prev = entry.prev;
    return;
  }
}
function _M0MPB3Map11shift__backGsiE(self, idx) {
  let _tmp = idx;
  while (true) {
    const cur = _tmp;
    const next = cur + 1 & self.capacity_mask;
    _L: {
      const _bind = self.entries[next];
      if (_bind === undefined) {
        break _L;
      } else {
        const _Some = _bind;
        const _x = _Some;
        const _x$2 = _x.psl;
        if (_x$2 === 0) {
          break _L;
        } else {
          _x.psl = _x.psl - 1 | 0;
          _M0MPB3Map10set__entryGsiE(self, _x, cur);
          _tmp = next;
          continue;
        }
      }
    }
    self.entries[cur] = undefined;
    return;
  }
}
function _M0MPB3Map18remove__with__hashGsiE(self, key, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        _M0MPB3Map13remove__entryGsiE(self, _entry);
        _M0MPB3Map11shift__backGsiE(self, idx);
        self.size = self.size - 1 | 0;
        return;
      }
      if (i > _entry.psl) {
        return;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map6removeGsiE(self, key) {
  _M0MPB3Map18remove__with__hashGsiE(self, key, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map4iterGsiE(self) {
  const curr_entry = new _M0TPB8MutLocalGORPB5EntryGsiEE(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return _M0MPB4Iter4IterGUiRP36Gelisi10moonsearch8inverted7PostingEE(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind = curr_entry.val;
        if (_bind === undefined) {
          break _L;
        } else {
          const _Some = _bind;
          const _x = _Some;
          const _key = _x.key;
          const _value = _x.value;
          const _next = _x.next;
          curr_entry.val = _next;
          remaining.val = remaining.val - 1 | 0;
          return { _0: _key, _1: _value };
        }
      } else {
        break _L;
      }
    }
    return undefined;
  }, len);
}
function _M0MPB3Map4iterGssE(self) {
  const curr_entry = new _M0TPB8MutLocalGORPB5EntryGssEE(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return _M0MPB4Iter4IterGUiRP36Gelisi10moonsearch8inverted7PostingEE(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind = curr_entry.val;
        if (_bind === undefined) {
          break _L;
        } else {
          const _Some = _bind;
          const _x = _Some;
          const _key = _x.key;
          const _value = _x.value;
          const _next = _x.next;
          curr_entry.val = _next;
          remaining.val = remaining.val - 1 | 0;
          return { _0: _key, _1: _value };
        }
      } else {
        break _L;
      }
    }
    return undefined;
  }, len);
}
function _M0MPB3Map4iterGsdE(self) {
  const curr_entry = new _M0TPB8MutLocalGORPB5EntryGsdEE(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return _M0MPB4Iter4IterGUiRP36Gelisi10moonsearch8inverted7PostingEE(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind = curr_entry.val;
        if (_bind === undefined) {
          break _L;
        } else {
          const _Some = _bind;
          const _x = _Some;
          const _key = _x.key;
          const _value = _x.value;
          const _next = _x.next;
          curr_entry.val = _next;
          remaining.val = remaining.val - 1 | 0;
          return { _0: _key, _1: _value };
        }
      } else {
        break _L;
      }
    }
    return undefined;
  }, len);
}
function _M0MPB3Map4iterGidE(self) {
  const curr_entry = new _M0TPB8MutLocalGORPB5EntryGidEE(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return _M0MPB4Iter4IterGUiRP36Gelisi10moonsearch8inverted7PostingEE(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind = curr_entry.val;
        if (_bind === undefined) {
          break _L;
        } else {
          const _Some = _bind;
          const _x = _Some;
          const _key = _x.key;
          const _value = _x.value;
          const _next = _x.next;
          curr_entry.val = _next;
          remaining.val = remaining.val - 1 | 0;
          return { _0: _key, _1: _value };
        }
      } else {
        break _L;
      }
    }
    return undefined;
  }, len);
}
function _M0MPB3Map4iterGiUdRPB5ArrayGsEEE(self) {
  const curr_entry = new _M0TPB8MutLocalGORPB5EntryGiUdRPB5ArrayGsEEEE(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return _M0MPB4Iter4IterGUiRP36Gelisi10moonsearch8inverted7PostingEE(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind = curr_entry.val;
        if (_bind === undefined) {
          break _L;
        } else {
          const _Some = _bind;
          const _x = _Some;
          const _key = _x.key;
          const _value = _x.value;
          const _next = _x.next;
          curr_entry.val = _next;
          remaining.val = remaining.val - 1 | 0;
          return { _0: _key, _1: _value };
        }
      } else {
        break _L;
      }
    }
    return undefined;
  }, len);
}
function _M0MPB3Map4iterGiRP36Gelisi10moonsearch8inverted7PostingE(self) {
  const curr_entry = new _M0TPB8MutLocalGORPB5EntryGiRP36Gelisi10moonsearch8inverted7PostingEE(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return _M0MPB4Iter4IterGUiRP36Gelisi10moonsearch8inverted7PostingEE(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind = curr_entry.val;
        if (_bind === undefined) {
          break _L;
        } else {
          const _Some = _bind;
          const _x = _Some;
          const _key = _x.key;
          const _value = _x.value;
          const _next = _x.next;
          curr_entry.val = _next;
          remaining.val = remaining.val - 1 | 0;
          return { _0: _key, _1: _value };
        }
      } else {
        break _L;
      }
    }
    return undefined;
  }, len);
}
function _M0MPB3Map5iter2GsiE(self) {
  return _M0MPB3Map4iterGsiE(self);
}
function _M0MPB3Map5iter2GssE(self) {
  return _M0MPB3Map4iterGssE(self);
}
function _M0MPB3Map5iter2GsdE(self) {
  return _M0MPB3Map4iterGsdE(self);
}
function _M0MPB3Map5iter2GidE(self) {
  return _M0MPB3Map4iterGidE(self);
}
function _M0MPB3Map5iter2GiUdRPB5ArrayGsEEE(self) {
  return _M0MPB3Map4iterGiUdRPB5ArrayGsEEE(self);
}
function _M0MPB3Map5iter2GiRP36Gelisi10moonsearch8inverted7PostingE(self) {
  return _M0MPB3Map4iterGiRP36Gelisi10moonsearch8inverted7PostingE(self);
}
function _M0MPB5Iter24nextGsiE(self) {
  return _M0MPB4Iter4nextGUiRP36Gelisi10moonsearch8inverted7PostingEE(self);
}
function _M0MPB5Iter24nextGssE(self) {
  return _M0MPB4Iter4nextGUiRP36Gelisi10moonsearch8inverted7PostingEE(self);
}
function _M0MPB5Iter24nextGsdE(self) {
  return _M0MPB4Iter4nextGUiRP36Gelisi10moonsearch8inverted7PostingEE(self);
}
function _M0MPB5Iter24nextGidE(self) {
  return _M0MPB4Iter4nextGUiRP36Gelisi10moonsearch8inverted7PostingEE(self);
}
function _M0MPB5Iter24nextGiUdRPB5ArrayGsEEE(self) {
  return _M0MPB4Iter4nextGUiRP36Gelisi10moonsearch8inverted7PostingEE(self);
}
function _M0MPB5Iter24nextGiRP36Gelisi10moonsearch8inverted7PostingE(self) {
  return _M0MPB4Iter4nextGUiRP36Gelisi10moonsearch8inverted7PostingEE(self);
}
function _M0MPC13int3Int8to__char(self) {
  _L: {
    if (self >= 0 && self <= 55295) {
      break _L;
    } else {
      if (self >= 57344 && self <= 1114111) {
        break _L;
      } else {
        return -1;
      }
    }
  }
  return self;
}
function _M0IPC16string6StringPB4Hash4hash(self) {
  let acc = (_M0FPB4seed >>> 0) + (374761393 >>> 0) | 0;
  const _bind = self.length;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < _bind) {
      acc = (acc >>> 0) + (4 >>> 0) | 0;
      const v = self.charCodeAt(i);
      acc = _M0FPB13consume4__acc(acc, v);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FPB13finalize__acc(acc);
}
function _M0IPC13int3IntPB4Hash4hash(self) {
  const acc = (((_M0FPB4seed >>> 0) + (374761393 >>> 0) | 0) >>> 0) + (4 >>> 0) | 0;
  return _M0FPB13finalize__acc(_M0FPB13consume4__acc(acc, self));
}
function _M0MPC16double6Double7to__int(self) {
  return self !== self ? 0 : self >= 2147483647 ? 2147483647 : self <= -2147483648 ? -2147483648 : self | 0;
}
function _M0MPC16double6Double5floor(_tmp) {
  return Math.floor(_tmp);
}
function _M0IPC16double6DoublePB4Show10to__string(self) {
  return String(self);
}
function _M0MPC14char4Char21is__ascii__alphabetic(self) {
  return self >= 65 && self <= 90 ? true : self >= 97 && self <= 122;
}
function _M0MPC14char4Char16is__ascii__digit(self) {
  return self >= 48 && self <= 57;
}
function _M0MPC14char4Char20to__ascii__lowercase(self) {
  if (_M0MPC14char4Char20is__ascii__uppercase(self)) {
    return self + 32 | 0;
  }
  return self;
}
function _M0MPC15array12MutArrayView4swapGUiiEE(arr, i, j) {
  const temp = arr.buf[arr.start + i | 0];
  arr.buf[arr.start + i | 0] = arr.buf[arr.start + j | 0];
  arr.buf[arr.start + j | 0] = temp;
}
function _M0MPC15array12MutArrayView4swapGiE(arr, i, j) {
  const temp = arr.buf[arr.start + i | 0];
  arr.buf[arr.start + i | 0] = arr.buf[arr.start + j | 0];
  arr.buf[arr.start + j | 0] = temp;
}
function _M0MPC15array12MutArrayView5sliceGUiiEE(arr, start, end) {
  const _bind = arr.end - arr.start | 0;
  if (start < 0 || (start > end || end > _bind)) {
    $panic();
  }
  return new _M0TPB12MutArrayViewGUiiEE(arr.buf, start + arr.start | 0, end + arr.start | 0);
}
function _M0MPC15array12MutArrayView5sliceGiE(arr, start, end) {
  const _bind = arr.end - arr.start | 0;
  if (start < 0 || (start > end || end > _bind)) {
    $panic();
  }
  return new _M0TPB12MutArrayViewGiE(arr.buf, start + arr.start | 0, end + arr.start | 0);
}
function _M0MPC15array5Array6removeGUidEE(self, index) {
  if (index >= 0 && index < self.len) {
    const value = self.buf[index];
    _M0MPB18UninitializedArray12unsafe__blitGRPB5ArrayGdEE(self.buf, index, self.buf, index + 1 | 0, (self.len - index | 0) - 1 | 0);
    const _p = self.len - 1 | 0;
    if (_p <= self.len) {
      self.len = _p;
    } else {
      $panic();
    }
    return value;
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "index out of bounds: the len is from 0 to ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, self.len);
    const _p$2 = " but the index is ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, index);
    return $panic(_string_builder.val);
  }
}
function _M0MPC15array12MutArrayView14rev__in__placeGUiiEE(arr) {
  const len = arr.end - arr.start | 0;
  const mid_len = len / 2 | 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < mid_len) {
      const j = (len - i | 0) - 1 | 0;
      const temp = arr.buf[arr.start + i | 0];
      arr.buf[arr.start + i | 0] = arr.buf[arr.start + j | 0];
      arr.buf[arr.start + j | 0] = temp;
      _tmp = i + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0MPC15array12MutArrayView14rev__in__placeGiE(arr) {
  const len = arr.end - arr.start | 0;
  const mid_len = len / 2 | 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < mid_len) {
      const j = (len - i | 0) - 1 | 0;
      const temp = arr.buf[arr.start + i | 0];
      arr.buf[arr.start + i | 0] = arr.buf[arr.start + j | 0];
      arr.buf[arr.start + j | 0] = temp;
      _tmp = i + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FPB17fixed__get__limit(len) {
  let _tmp = len;
  let _tmp$2 = 0;
  while (true) {
    const len$2 = _tmp;
    const limit = _tmp$2;
    if (len$2 > 0) {
      _tmp = len$2 / 2 | 0;
      _tmp$2 = limit + 1 | 0;
      continue;
    } else {
      return limit;
    }
  }
}
function _M0FPB23fixed__bubble__sort__byGUiiEE(arr, cmp) {
  const _bind = arr.end - arr.start | 0;
  let _tmp = 1;
  while (true) {
    const i = _tmp;
    if (i < _bind) {
      let _tmp$2 = i;
      while (true) {
        const j = _tmp$2;
        if (j > 0 && cmp(arr.buf[arr.start + (j - 1 | 0) | 0], arr.buf[arr.start + j | 0]) > 0) {
          _M0MPC15array12MutArrayView4swapGUiiEE(arr, j, j - 1 | 0);
          _tmp$2 = j - 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FPB23fixed__bubble__sort__byGiE(arr, cmp) {
  const _bind = arr.end - arr.start | 0;
  let _tmp = 1;
  while (true) {
    const i = _tmp;
    if (i < _bind) {
      let _tmp$2 = i;
      while (true) {
        const j = _tmp$2;
        if (j > 0 && cmp(arr.buf[arr.start + (j - 1 | 0) | 0], arr.buf[arr.start + j | 0]) > 0) {
          _M0MPC15array12MutArrayView4swapGiE(arr, j, j - 1 | 0);
          _tmp$2 = j - 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FPB24fixed__choose__pivot__byN7sort__2S3480GUiiEE(_env, a, b) {
  const swaps = _env._2;
  const cmp = _env._1;
  const arr = _env._0;
  if (cmp(arr.buf[arr.start + a | 0], arr.buf[arr.start + b | 0]) > 0) {
    _M0MPC15array12MutArrayView4swapGUiiEE(arr, a, b);
    swaps.val = swaps.val + 1 | 0;
    return;
  } else {
    return;
  }
}
function _M0FPB24fixed__choose__pivot__byN7sort__3S3481GUiiEE(_env, a, b, c) {
  _M0FPB24fixed__choose__pivot__byN7sort__2S3480GUiiEE(_env, a, b);
  _M0FPB24fixed__choose__pivot__byN7sort__2S3480GUiiEE(_env, b, c);
  _M0FPB24fixed__choose__pivot__byN7sort__2S3480GUiiEE(_env, a, b);
}
function _M0FPB24fixed__choose__pivot__byN7sort__2S3600GiE(_env, a, b) {
  const swaps = _env._2;
  const cmp = _env._1;
  const arr = _env._0;
  if (cmp(arr.buf[arr.start + a | 0], arr.buf[arr.start + b | 0]) > 0) {
    _M0MPC15array12MutArrayView4swapGiE(arr, a, b);
    swaps.val = swaps.val + 1 | 0;
    return;
  } else {
    return;
  }
}
function _M0FPB24fixed__choose__pivot__byN7sort__3S3601GiE(_env, a, b, c) {
  _M0FPB24fixed__choose__pivot__byN7sort__2S3600GiE(_env, a, b);
  _M0FPB24fixed__choose__pivot__byN7sort__2S3600GiE(_env, b, c);
  _M0FPB24fixed__choose__pivot__byN7sort__2S3600GiE(_env, a, b);
}
function _M0FPB24fixed__choose__pivot__byGUiiEE(arr, cmp) {
  const len = arr.end - arr.start | 0;
  const swaps = new _M0TPB8MutLocalGiE(0);
  const b = Math.imul(len / 4 | 0, 2) | 0;
  if (len >= 8) {
    const a = Math.imul(len / 4 | 0, 1) | 0;
    const c = Math.imul(len / 4 | 0, 3) | 0;
    const _env = { _0: arr, _1: cmp, _2: swaps };
    if (len > 50) {
      _M0FPB24fixed__choose__pivot__byN7sort__3S3481GUiiEE(_env, a - 1 | 0, a, a + 1 | 0);
      _M0FPB24fixed__choose__pivot__byN7sort__3S3481GUiiEE(_env, b - 1 | 0, b, b + 1 | 0);
      _M0FPB24fixed__choose__pivot__byN7sort__3S3481GUiiEE(_env, c - 1 | 0, c, c + 1 | 0);
    }
    _M0FPB24fixed__choose__pivot__byN7sort__3S3481GUiiEE(_env, a, b, c);
  }
  if (swaps.val === 12) {
    _M0MPC15array12MutArrayView14rev__in__placeGUiiEE(arr);
    return { _0: (len - b | 0) - 1 | 0, _1: true };
  } else {
    return { _0: b, _1: swaps.val === 0 };
  }
}
function _M0FPB24fixed__choose__pivot__byGiE(arr, cmp) {
  const len = arr.end - arr.start | 0;
  const swaps = new _M0TPB8MutLocalGiE(0);
  const b = Math.imul(len / 4 | 0, 2) | 0;
  if (len >= 8) {
    const a = Math.imul(len / 4 | 0, 1) | 0;
    const c = Math.imul(len / 4 | 0, 3) | 0;
    const _env = { _0: arr, _1: cmp, _2: swaps };
    if (len > 50) {
      _M0FPB24fixed__choose__pivot__byN7sort__3S3601GiE(_env, a - 1 | 0, a, a + 1 | 0);
      _M0FPB24fixed__choose__pivot__byN7sort__3S3601GiE(_env, b - 1 | 0, b, b + 1 | 0);
      _M0FPB24fixed__choose__pivot__byN7sort__3S3601GiE(_env, c - 1 | 0, c, c + 1 | 0);
    }
    _M0FPB24fixed__choose__pivot__byN7sort__3S3601GiE(_env, a, b, c);
  }
  if (swaps.val === 12) {
    _M0MPC15array12MutArrayView14rev__in__placeGiE(arr);
    return { _0: (len - b | 0) - 1 | 0, _1: true };
  } else {
    return { _0: b, _1: swaps.val === 0 };
  }
}
function _M0FPB21fixed__sift__down__byGUiiEE(arr, index, cmp) {
  const len = arr.end - arr.start | 0;
  let _tmp = index;
  let _tmp$2 = (Math.imul(index, 2) | 0) + 1 | 0;
  while (true) {
    const index$2 = _tmp;
    const child = _tmp$2;
    if (child < len) {
      const child$2 = (child + 1 | 0) < len && cmp(arr.buf[arr.start + child | 0], arr.buf[arr.start + (child + 1 | 0) | 0]) < 0 ? child + 1 | 0 : child;
      if (cmp(arr.buf[arr.start + index$2 | 0], arr.buf[arr.start + child$2 | 0]) >= 0) {
        return undefined;
      }
      _M0MPC15array12MutArrayView4swapGUiiEE(arr, index$2, child$2);
      _tmp = child$2;
      _tmp$2 = (Math.imul(child$2, 2) | 0) + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FPB21fixed__sift__down__byGiE(arr, index, cmp) {
  const len = arr.end - arr.start | 0;
  let _tmp = index;
  let _tmp$2 = (Math.imul(index, 2) | 0) + 1 | 0;
  while (true) {
    const index$2 = _tmp;
    const child = _tmp$2;
    if (child < len) {
      const child$2 = (child + 1 | 0) < len && cmp(arr.buf[arr.start + child | 0], arr.buf[arr.start + (child + 1 | 0) | 0]) < 0 ? child + 1 | 0 : child;
      if (cmp(arr.buf[arr.start + index$2 | 0], arr.buf[arr.start + child$2 | 0]) >= 0) {
        return undefined;
      }
      _M0MPC15array12MutArrayView4swapGiE(arr, index$2, child$2);
      _tmp = child$2;
      _tmp$2 = (Math.imul(child$2, 2) | 0) + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FPB21fixed__heap__sort__byGUiiEE(arr, cmp) {
  const len = arr.end - arr.start | 0;
  const _bind = len / 2 | 0;
  let _tmp = _bind - 1 | 0;
  let _tmp$2 = _bind > 0;
  while (true) {
    const i = _tmp;
    const _more = _tmp$2;
    if (_more) {
      _M0FPB21fixed__sift__down__byGUiiEE(arr, i, cmp);
      _tmp = i - 1 | 0;
      _tmp$2 = i > 0;
      continue;
    } else {
      break;
    }
  }
  let _tmp$3 = len - 1 | 0;
  let _tmp$4 = len > 1;
  while (true) {
    const i = _tmp$3;
    const _more = _tmp$4;
    if (_more) {
      _M0MPC15array12MutArrayView4swapGUiiEE(arr, 0, i);
      _M0FPB21fixed__sift__down__byGUiiEE(_M0MPC15array12MutArrayView5sliceGUiiEE(arr, 0, i), 0, cmp);
      _tmp$3 = i - 1 | 0;
      _tmp$4 = i > 1;
      continue;
    } else {
      return;
    }
  }
}
function _M0FPB21fixed__heap__sort__byGiE(arr, cmp) {
  const len = arr.end - arr.start | 0;
  const _bind = len / 2 | 0;
  let _tmp = _bind - 1 | 0;
  let _tmp$2 = _bind > 0;
  while (true) {
    const i = _tmp;
    const _more = _tmp$2;
    if (_more) {
      _M0FPB21fixed__sift__down__byGiE(arr, i, cmp);
      _tmp = i - 1 | 0;
      _tmp$2 = i > 0;
      continue;
    } else {
      break;
    }
  }
  let _tmp$3 = len - 1 | 0;
  let _tmp$4 = len > 1;
  while (true) {
    const i = _tmp$3;
    const _more = _tmp$4;
    if (_more) {
      _M0MPC15array12MutArrayView4swapGiE(arr, 0, i);
      _M0FPB21fixed__sift__down__byGiE(_M0MPC15array12MutArrayView5sliceGiE(arr, 0, i), 0, cmp);
      _tmp$3 = i - 1 | 0;
      _tmp$4 = i > 1;
      continue;
    } else {
      return;
    }
  }
}
function _M0FPB20fixed__partition__byGUiiEE(arr, cmp, pivot_index) {
  _M0MPC15array12MutArrayView4swapGUiiEE(arr, pivot_index, (arr.end - arr.start | 0) - 1 | 0);
  const pivot = arr.buf[arr.start + ((arr.end - arr.start | 0) - 1 | 0) | 0];
  const _bind = (arr.end - arr.start | 0) - 1 | 0;
  let _tmp = 0;
  let _tmp$2 = 0;
  let _tmp$3 = true;
  while (true) {
    const j = _tmp;
    const i = _tmp$2;
    const partitioned = _tmp$3;
    if (j < _bind) {
      if (cmp(arr.buf[arr.start + j | 0], pivot) < 0) {
        if (i !== j) {
          _M0MPC15array12MutArrayView4swapGUiiEE(arr, i, j);
          _tmp = j + 1 | 0;
          _tmp$2 = i + 1 | 0;
          _tmp$3 = false;
          continue;
        } else {
          _tmp = j + 1 | 0;
          _tmp$2 = i + 1 | 0;
          continue;
        }
      } else {
        _tmp = j + 1 | 0;
        continue;
      }
    } else {
      _M0MPC15array12MutArrayView4swapGUiiEE(arr, i, (arr.end - arr.start | 0) - 1 | 0);
      return { _0: i, _1: partitioned };
    }
  }
}
function _M0FPB20fixed__partition__byGiE(arr, cmp, pivot_index) {
  _M0MPC15array12MutArrayView4swapGiE(arr, pivot_index, (arr.end - arr.start | 0) - 1 | 0);
  const pivot = arr.buf[arr.start + ((arr.end - arr.start | 0) - 1 | 0) | 0];
  const _bind = (arr.end - arr.start | 0) - 1 | 0;
  let _tmp = 0;
  let _tmp$2 = 0;
  let _tmp$3 = true;
  while (true) {
    const j = _tmp;
    const i = _tmp$2;
    const partitioned = _tmp$3;
    if (j < _bind) {
      if (cmp(arr.buf[arr.start + j | 0], pivot) < 0) {
        if (i !== j) {
          _M0MPC15array12MutArrayView4swapGiE(arr, i, j);
          _tmp = j + 1 | 0;
          _tmp$2 = i + 1 | 0;
          _tmp$3 = false;
          continue;
        } else {
          _tmp = j + 1 | 0;
          _tmp$2 = i + 1 | 0;
          continue;
        }
      } else {
        _tmp = j + 1 | 0;
        continue;
      }
    } else {
      _M0MPC15array12MutArrayView4swapGiE(arr, i, (arr.end - arr.start | 0) - 1 | 0);
      return { _0: i, _1: partitioned };
    }
  }
}
function _M0FPB28fixed__try__bubble__sort__byGUiiEE(arr, cmp) {
  const _bind = arr.end - arr.start | 0;
  let _tmp = 1;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp;
    const tries = _tmp$2;
    if (i < _bind) {
      let sorted;
      let _tmp$3 = i;
      let _tmp$4 = true;
      while (true) {
        const j = _tmp$3;
        const sorted$2 = _tmp$4;
        if (j > 0 && cmp(arr.buf[arr.start + (j - 1 | 0) | 0], arr.buf[arr.start + j | 0]) > 0) {
          _M0MPC15array12MutArrayView4swapGUiiEE(arr, j, j - 1 | 0);
          _tmp$3 = j - 1 | 0;
          _tmp$4 = false;
          continue;
        } else {
          sorted = sorted$2;
          break;
        }
      }
      if (!sorted) {
        const tries$2 = tries + 1 | 0;
        if (tries$2 > 8) {
          return false;
        }
        _tmp = i + 1 | 0;
        _tmp$2 = tries$2;
        continue;
      } else {
        _tmp = i + 1 | 0;
        continue;
      }
    } else {
      return true;
    }
  }
}
function _M0FPB28fixed__try__bubble__sort__byGiE(arr, cmp) {
  const _bind = arr.end - arr.start | 0;
  let _tmp = 1;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp;
    const tries = _tmp$2;
    if (i < _bind) {
      let sorted;
      let _tmp$3 = i;
      let _tmp$4 = true;
      while (true) {
        const j = _tmp$3;
        const sorted$2 = _tmp$4;
        if (j > 0 && cmp(arr.buf[arr.start + (j - 1 | 0) | 0], arr.buf[arr.start + j | 0]) > 0) {
          _M0MPC15array12MutArrayView4swapGiE(arr, j, j - 1 | 0);
          _tmp$3 = j - 1 | 0;
          _tmp$4 = false;
          continue;
        } else {
          sorted = sorted$2;
          break;
        }
      }
      if (!sorted) {
        const tries$2 = tries + 1 | 0;
        if (tries$2 > 8) {
          return false;
        }
        _tmp = i + 1 | 0;
        _tmp$2 = tries$2;
        continue;
      } else {
        _tmp = i + 1 | 0;
        continue;
      }
    } else {
      return true;
    }
  }
}
function _M0FPB22fixed__quick__sort__byGUiiEE(arr, cmp, pred, limit) {
  let _tmp = limit;
  let _tmp$2 = arr;
  let _tmp$3 = pred;
  let _tmp$4 = true;
  let _tmp$5 = true;
  while (true) {
    const limit$2 = _tmp;
    const arr$2 = _tmp$2;
    const pred$2 = _tmp$3;
    const was_partitioned = _tmp$4;
    const balanced = _tmp$5;
    const len = arr$2.end - arr$2.start | 0;
    if (len <= 16) {
      if (len >= 2) {
        _M0FPB23fixed__bubble__sort__byGUiiEE(arr$2, cmp);
      }
      return undefined;
    }
    if (limit$2 === 0) {
      _M0FPB21fixed__heap__sort__byGUiiEE(arr$2, cmp);
      return undefined;
    }
    const _bind = _M0FPB24fixed__choose__pivot__byGUiiEE(arr$2, cmp);
    const _pivot_index = _bind._0;
    const _likely_sorted = _bind._1;
    if (was_partitioned && (balanced && _likely_sorted)) {
      if (_M0FPB28fixed__try__bubble__sort__byGUiiEE(arr$2, cmp)) {
        return undefined;
      }
    }
    const _bind$2 = _M0FPB20fixed__partition__byGUiiEE(arr$2, cmp, _pivot_index);
    const _pivot = _bind$2._0;
    const _partitioned = _bind$2._1;
    const _p = len - _pivot | 0;
    const balanced$2 = (_pivot > _p ? _p : _pivot) >= (len / 8 | 0);
    const limit$3 = !balanced$2 ? limit$2 - 1 | 0 : limit$2;
    if (pred$2 === undefined) {
    } else {
      const _Some = pred$2;
      const _p$2 = _Some;
      if (cmp(_p$2, arr$2.buf[arr$2.start + _pivot | 0]) === 0) {
        let i;
        let _tmp$6 = _pivot;
        while (true) {
          const i$2 = _tmp$6;
          if (i$2 < len && cmp(_p$2, arr$2.buf[arr$2.start + i$2 | 0]) === 0) {
            _tmp$6 = i$2 + 1 | 0;
            continue;
          } else {
            i = i$2;
            break;
          }
        }
        _tmp = limit$3;
        _tmp$2 = _M0MPC15array12MutArrayView5sliceGUiiEE(arr$2, i, len);
        _tmp$4 = _partitioned;
        _tmp$5 = balanced$2;
        continue;
      }
    }
    const left = _M0MPC15array12MutArrayView5sliceGUiiEE(arr$2, 0, _pivot);
    const right = _M0MPC15array12MutArrayView5sliceGUiiEE(arr$2, _pivot + 1 | 0, len);
    if ((left.end - left.start | 0) < (right.end - right.start | 0)) {
      _M0FPB22fixed__quick__sort__byGUiiEE(left, cmp, pred$2, limit$3);
      _tmp = limit$3;
      _tmp$2 = right;
      _tmp$3 = arr$2.buf[arr$2.start + _pivot | 0];
      _tmp$4 = _partitioned;
      _tmp$5 = balanced$2;
      continue;
    } else {
      _M0FPB22fixed__quick__sort__byGUiiEE(right, cmp, arr$2.buf[arr$2.start + _pivot | 0], limit$3);
      _tmp = limit$3;
      _tmp$2 = left;
      _tmp$4 = _partitioned;
      _tmp$5 = balanced$2;
      continue;
    }
  }
}
function _M0FPB22fixed__quick__sort__byGiE(arr, cmp, pred, limit) {
  let _tmp = limit;
  let _tmp$2 = arr;
  let _tmp$3 = pred;
  let _tmp$4 = true;
  let _tmp$5 = true;
  while (true) {
    const limit$2 = _tmp;
    const arr$2 = _tmp$2;
    const pred$2 = _tmp$3;
    const was_partitioned = _tmp$4;
    const balanced = _tmp$5;
    const len = arr$2.end - arr$2.start | 0;
    if (len <= 16) {
      if (len >= 2) {
        _M0FPB23fixed__bubble__sort__byGiE(arr$2, cmp);
      }
      return undefined;
    }
    if (limit$2 === 0) {
      _M0FPB21fixed__heap__sort__byGiE(arr$2, cmp);
      return undefined;
    }
    const _bind = _M0FPB24fixed__choose__pivot__byGiE(arr$2, cmp);
    const _pivot_index = _bind._0;
    const _likely_sorted = _bind._1;
    if (was_partitioned && (balanced && _likely_sorted)) {
      if (_M0FPB28fixed__try__bubble__sort__byGiE(arr$2, cmp)) {
        return undefined;
      }
    }
    const _bind$2 = _M0FPB20fixed__partition__byGiE(arr$2, cmp, _pivot_index);
    const _pivot = _bind$2._0;
    const _partitioned = _bind$2._1;
    const _p = len - _pivot | 0;
    const balanced$2 = (_pivot > _p ? _p : _pivot) >= (len / 8 | 0);
    const limit$3 = !balanced$2 ? limit$2 - 1 | 0 : limit$2;
    if (pred$2 === undefined) {
    } else {
      const _Some = pred$2;
      const _p$2 = _Some;
      if (cmp(_p$2, arr$2.buf[arr$2.start + _pivot | 0]) === 0) {
        let i;
        let _tmp$6 = _pivot;
        while (true) {
          const i$2 = _tmp$6;
          if (i$2 < len && cmp(_p$2, arr$2.buf[arr$2.start + i$2 | 0]) === 0) {
            _tmp$6 = i$2 + 1 | 0;
            continue;
          } else {
            i = i$2;
            break;
          }
        }
        _tmp = limit$3;
        _tmp$2 = _M0MPC15array12MutArrayView5sliceGiE(arr$2, i, len);
        _tmp$4 = _partitioned;
        _tmp$5 = balanced$2;
        continue;
      }
    }
    const left = _M0MPC15array12MutArrayView5sliceGiE(arr$2, 0, _pivot);
    const right = _M0MPC15array12MutArrayView5sliceGiE(arr$2, _pivot + 1 | 0, len);
    if ((left.end - left.start | 0) < (right.end - right.start | 0)) {
      _M0FPB22fixed__quick__sort__byGiE(left, cmp, pred$2, limit$3);
      _tmp = limit$3;
      _tmp$2 = right;
      _tmp$3 = arr$2.buf[arr$2.start + _pivot | 0];
      _tmp$4 = _partitioned;
      _tmp$5 = balanced$2;
      continue;
    } else {
      _M0FPB22fixed__quick__sort__byGiE(right, cmp, arr$2.buf[arr$2.start + _pivot | 0], limit$3);
      _tmp = limit$3;
      _tmp$2 = left;
      _tmp$4 = _partitioned;
      _tmp$5 = balanced$2;
      continue;
    }
  }
}
function _M0MPC15array12MutArrayView8sort__byGUiiEE(self, cmp) {
  _M0FPB22fixed__quick__sort__byGUiiEE(self, cmp, undefined, _M0FPB17fixed__get__limit(self.end - self.start | 0));
}
function _M0MPC15array12MutArrayView8sort__byGiE(self, cmp) {
  _M0FPB22fixed__quick__sort__byGiE(self, cmp, undefined, _M0FPB17fixed__get__limit(self.end - self.start | 0));
}
function _M0MPC15array5Array8sort__byGUiiEE(self, cmp) {
  const _bind = self.len;
  _M0MPC15array12MutArrayView8sort__byGUiiEE(new _M0TPB12MutArrayViewGUiiEE(self.buf, 0, _bind), cmp);
}
function _M0MPC15array5Array8sort__byGiE(self, cmp) {
  const _bind = self.len;
  _M0MPC15array12MutArrayView8sort__byGiE(new _M0TPB12MutArrayViewGiE(self.buf, 0, _bind), cmp);
}
function _M0MPC15array5Array12unsafe__blitGRP36Gelisi10moonsearch8inverted7PostingE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRPB5ArrayGiEEE(dst.buf, dst_offset, src.buf, src_offset, len);
}
function _M0MPC15array5Array12unsafe__blitGiE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGiEE(dst.buf, dst_offset, src.buf, src_offset, len);
}
function _M0MPC15array5Array12unsafe__blitGdE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGdEE(dst.buf, dst_offset, src.buf, src_offset, len);
}
function _M0MPC15array5Array4makeGiE(len, elem) {
  const arr = _M0MPC15array5Array20unsafe__make__uninitGiE(len);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < len) {
      arr.buf[i] = elem;
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return arr;
}
function _M0MPC15array5Array4makeGdE(len, elem) {
  const arr = _M0MPC15array5Array20unsafe__make__uninitGdE(len);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < len) {
      arr.buf[i] = elem;
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return arr;
}
function _M0MPC15array5Array4makeGbE(len, elem) {
  const arr = _M0MPC15array5Array20unsafe__make__uninitGbE(len);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < len) {
      arr.buf[i] = elem;
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return arr;
}
function _M0MPC15array5Array3popGUisEE(self) {
  const len = self.len;
  if (len === 0) {
    return undefined;
  } else {
    const index = len - 1 | 0;
    const v = self.buf[index];
    self.len = index;
    return v;
  }
}
function _M0MPC15array5Array4copyGRP36Gelisi10moonsearch8inverted7PostingE(self) {
  const len = self.len;
  if (len === 0) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingE([], 0);
  }
  const arr = _M0MPC15array5Array20unsafe__make__uninitGRP36Gelisi10moonsearch8inverted7PostingE(len);
  _M0MPC15array5Array12unsafe__blitGRP36Gelisi10moonsearch8inverted7PostingE(arr, 0, self, 0, len);
  return arr;
}
function _M0MPC15array5Array4copyGiE(self) {
  const len = self.len;
  if (len === 0) {
    return new _M0TPB5ArrayGiE([], 0);
  }
  const arr = _M0MPC15array5Array20unsafe__make__uninitGiE(len);
  _M0MPC15array5Array12unsafe__blitGiE(arr, 0, self, 0, len);
  return arr;
}
function _M0MPC15array5Array4copyGdE(self) {
  const len = self.len;
  if (len === 0) {
    return new _M0TPB5ArrayGdE([], 0);
  }
  const arr = _M0MPC15array5Array20unsafe__make__uninitGdE(len);
  _M0MPC15array5Array12unsafe__blitGdE(arr, 0, self, 0, len);
  return arr;
}
function _M0MPC15array5Array8containsGiE(self, value) {
  const _bind = self.len;
  const _bind$2 = self.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const v = _bind$2[_];
      if (v === value) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return false;
    }
  }
}
function _M0MPC15array5Array8containsGsE(self, value) {
  const _bind = self.len;
  const _bind$2 = self.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const v = _bind$2[_];
      if (v === value) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return false;
    }
  }
}
function _M0MP36Gelisi10moonsearch7chunker13ChunkerConfig11new_2einner(max_chars, overlap_chars, min_chunk_chars, preserve_code_blocks, prepend_headings) {
  const safe_max = max_chars < 16 ? 16 : max_chars;
  const safe_overlap = overlap_chars < 0 ? 0 : overlap_chars >= safe_max ? safe_max / 2 | 0 : overlap_chars;
  return new _M0TP36Gelisi10moonsearch7chunker13ChunkerConfig(safe_max, safe_overlap, min_chunk_chars, preserve_code_blocks, prepend_headings);
}
function _M0FP36Gelisi10moonsearch7chunker24is__sentence__terminator(c) {
  return c === 46 || (c === 33 || (c === 63 || (c === 12290 || (c === 65281 || (c === 65311 || (c === 65307 || c === 59))))));
}
function _M0FP36Gelisi10moonsearch7chunker12slice__chars(chars, start, end) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const safe_start = start < 0 ? 0 : start;
  const safe_end = end > chars.len ? chars.len : end;
  let _tmp = safe_start;
  while (true) {
    const i = _tmp;
    if (i < safe_end) {
      if (i < 0 || i >= chars.len) {
        $panic();
      }
      _M0IPB13StringBuilderPB6Logger11write__char(sb, chars.buf[i]);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return sb.val;
}
function _M0FP36Gelisi10moonsearch7chunker16split__sentences(text) {
  const chars = _M0MPC16string6String9to__array(text);
  const n = chars.len;
  const out = new _M0TPB5ArrayGUsiiEE([], 0);
  let start = 0;
  let i = 0;
  while (true) {
    if (i < n) {
      const _bind = i;
      if (_bind < 0 || _bind >= chars.len) {
        $panic();
      }
      const c = chars.buf[_bind];
      let is_newline_break;
      if (c === 10) {
        let _tmp;
        if ((i + 1 | 0) < n) {
          const _bind$2 = i + 1 | 0;
          if (_bind$2 < 0 || _bind$2 >= chars.len) {
            $panic();
          }
          _tmp = chars.buf[_bind$2] === 10;
        } else {
          _tmp = false;
        }
        is_newline_break = _tmp;
      } else {
        is_newline_break = false;
      }
      if (_M0FP36Gelisi10moonsearch7chunker24is__sentence__terminator(c) || is_newline_break) {
        let end = i + 1 | 0;
        if (is_newline_break) {
          while (true) {
            let _tmp;
            if (end < n) {
              const _bind$2 = end;
              if (_bind$2 < 0 || _bind$2 >= chars.len) {
                $panic();
              }
              _tmp = chars.buf[_bind$2] === 10;
            } else {
              _tmp = false;
            }
            if (_tmp) {
              end = end + 1 | 0;
              continue;
            } else {
              break;
            }
          }
        } else {
          while (true) {
            let _tmp;
            if (end < n) {
              let _tmp$2;
              const _bind$2 = end;
              if (_bind$2 < 0 || _bind$2 >= chars.len) {
                $panic();
              }
              if (chars.buf[_bind$2] === 34) {
                _tmp$2 = true;
              } else {
                let _tmp$3;
                const _bind$3 = end;
                if (_bind$3 < 0 || _bind$3 >= chars.len) {
                  $panic();
                }
                if (chars.buf[_bind$3] === 39) {
                  _tmp$3 = true;
                } else {
                  let _tmp$4;
                  const _bind$4 = end;
                  if (_bind$4 < 0 || _bind$4 >= chars.len) {
                    $panic();
                  }
                  if (chars.buf[_bind$4] === 8221) {
                    _tmp$4 = true;
                  } else {
                    let _tmp$5;
                    const _bind$5 = end;
                    if (_bind$5 < 0 || _bind$5 >= chars.len) {
                      $panic();
                    }
                    if (chars.buf[_bind$5] === 8217) {
                      _tmp$5 = true;
                    } else {
                      let _tmp$6;
                      const _bind$6 = end;
                      if (_bind$6 < 0 || _bind$6 >= chars.len) {
                        $panic();
                      }
                      if (chars.buf[_bind$6] === 41) {
                        _tmp$6 = true;
                      } else {
                        let _tmp$7;
                        const _bind$7 = end;
                        if (_bind$7 < 0 || _bind$7 >= chars.len) {
                          $panic();
                        }
                        if (chars.buf[_bind$7] === 65289) {
                          _tmp$7 = true;
                        } else {
                          const _bind$8 = end;
                          if (_bind$8 < 0 || _bind$8 >= chars.len) {
                            $panic();
                          }
                          _tmp$7 = chars.buf[_bind$8] === 12301;
                        }
                        _tmp$6 = _tmp$7;
                      }
                      _tmp$5 = _tmp$6;
                    }
                    _tmp$4 = _tmp$5;
                  }
                  _tmp$3 = _tmp$4;
                }
                _tmp$2 = _tmp$3;
              }
              _tmp = _tmp$2;
            } else {
              _tmp = false;
            }
            if (_tmp) {
              end = end + 1 | 0;
              continue;
            } else {
              break;
            }
          }
        }
        const seg = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(_M0FP36Gelisi10moonsearch7chunker12slice__chars(chars, start, end), undefined));
        if (seg.length > 0) {
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, { _0: seg, _1: start, _2: end });
        }
        start = end;
        i = end;
      } else {
        i = i + 1 | 0;
      }
      continue;
    } else {
      break;
    }
  }
  if (start < n) {
    const seg = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(_M0FP36Gelisi10moonsearch7chunker12slice__chars(chars, start, n), undefined));
    if (seg.length > 0) {
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, { _0: seg, _1: start, _2: n });
    }
  }
  return out;
}
function _M0FP36Gelisi10moonsearch7chunker19chunk__text_2einner(doc_id, text, config) {
  const sentences = _M0FP36Gelisi10moonsearch7chunker16split__sentences(text);
  if (sentences.len === 0) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch7chunker5ChunkE([], 0);
  }
  const chunks = new _M0TPB5ArrayGRP36Gelisi10moonsearch7chunker5ChunkE([], 0);
  const n = sentences.len;
  let idx = 0;
  let chunk_idx = 0;
  while (true) {
    if (idx < n) {
      const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      let cur_len = 0;
      const start_idx = idx;
      const _bind = idx;
      if (_bind < 0 || _bind >= sentences.len) {
        $panic();
      }
      const chunk_start = sentences.buf[_bind]._1;
      const _bind$2 = idx;
      if (_bind$2 < 0 || _bind$2 >= sentences.len) {
        $panic();
      }
      let chunk_end = sentences.buf[_bind$2]._2;
      while (true) {
        if (idx < n) {
          const _bind$3 = idx;
          if (_bind$3 < 0 || _bind$3 >= sentences.len) {
            $panic();
          }
          const _bind$4 = sentences.buf[_bind$3];
          const _sent = _bind$4._0;
          const _s_end = _bind$4._2;
          const slen = _sent.length;
          if (cur_len > 0 && ((cur_len + 1 | 0) + slen | 0) > config.max_chars) {
            break;
          }
          if (cur_len === 0 && slen > config.max_chars) {
            const sc = _M0MPC16string6String9to__array(_sent);
            let pos = 0;
            const step = (config.max_chars - config.overlap_chars | 0) > 0 ? config.max_chars - config.overlap_chars | 0 : config.max_chars;
            while (true) {
              if (pos < sc.len) {
                const end_p = (pos + config.max_chars | 0) < sc.len ? pos + config.max_chars | 0 : sc.len;
                const piece = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(_M0FP36Gelisi10moonsearch7chunker12slice__chars(sc, pos, end_p), undefined));
                if (piece.length > 0) {
                  const _tmp = chunk_idx;
                  const _tmp$2 = new _M0TPB5ArrayGsE([], 0);
                  const _bind$5 = idx;
                  if (_bind$5 < 0 || _bind$5 >= sentences.len) {
                    $panic();
                  }
                  const _tmp$3 = sentences.buf[_bind$5]._1 + pos | 0;
                  const _bind$6 = idx;
                  if (_bind$6 < 0 || _bind$6 >= sentences.len) {
                    $panic();
                  }
                  _M0MPC15array5Array4pushGRPB5ArrayGdEE(chunks, new _M0TP36Gelisi10moonsearch7chunker5Chunk(doc_id, _tmp, piece, _tmp$2, _tmp$3, sentences.buf[_bind$6]._1 + end_p | 0));
                  chunk_idx = chunk_idx + 1 | 0;
                }
                if (end_p >= sc.len) {
                  break;
                }
                pos = pos + step | 0;
                continue;
              } else {
                break;
              }
            }
            idx = idx + 1 | 0;
            cur_len = -1;
            break;
          }
          if (cur_len > 0) {
            _M0IPB13StringBuilderPB6Logger11write__char(sb, 32);
            cur_len = cur_len + 1 | 0;
          }
          sb.val = `${sb.val}${_sent}`;
          cur_len = cur_len + slen | 0;
          chunk_end = _s_end;
          idx = idx + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (cur_len > 0) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(chunks, new _M0TP36Gelisi10moonsearch7chunker5Chunk(doc_id, chunk_idx, sb.val, new _M0TPB5ArrayGsE([], 0), chunk_start, chunk_end));
        chunk_idx = chunk_idx + 1 | 0;
        if (idx >= n) {
          break;
        }
        if (config.overlap_chars > 0) {
          let back_len = 0;
          let rewind = idx - 1 | 0;
          while (true) {
            let _tmp;
            if (rewind > start_idx) {
              const _tmp$2 = back_len;
              const _bind$3 = rewind;
              if (_bind$3 < 0 || _bind$3 >= sentences.len) {
                $panic();
              }
              _tmp = (_tmp$2 + sentences.buf[_bind$3]._0.length | 0) <= config.overlap_chars;
            } else {
              _tmp = false;
            }
            if (_tmp) {
              const _tmp$2 = back_len;
              const _bind$3 = rewind;
              if (_bind$3 < 0 || _bind$3 >= sentences.len) {
                $panic();
              }
              back_len = _tmp$2 + (sentences.buf[_bind$3]._0.length + 1 | 0) | 0;
              rewind = rewind - 1 | 0;
              continue;
            } else {
              break;
            }
          }
          const next_idx = rewind + 1 | 0;
          if (next_idx > start_idx && next_idx < idx) {
            idx = next_idx;
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return chunks;
}
function _M0FP36Gelisi10moonsearch7chunker20parse__heading__line(line) {
  const chars = _M0MPC16string6String9to__array(line);
  const n = chars.len;
  let level = 0;
  while (true) {
    let _tmp;
    if (level < n) {
      let _tmp$2;
      if (level < 6) {
        const _bind = level;
        if (_bind < 0 || _bind >= chars.len) {
          $panic();
        }
        _tmp$2 = chars.buf[_bind] === 35;
      } else {
        _tmp$2 = false;
      }
      _tmp = _tmp$2;
    } else {
      _tmp = false;
    }
    if (_tmp) {
      level = level + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let _tmp;
  if (level === 0) {
    _tmp = true;
  } else {
    let _tmp$2;
    if (level >= n) {
      _tmp$2 = true;
    } else {
      const _bind = level;
      if (_bind < 0 || _bind >= chars.len) {
        $panic();
      }
      _tmp$2 = chars.buf[_bind] !== 32;
    }
    _tmp = _tmp$2;
  }
  if (_tmp) {
    return undefined;
  }
  const title = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(_M0FP36Gelisi10moonsearch7chunker12slice__chars(chars, level + 1 | 0, n), undefined));
  return title.length === 0 ? undefined : { _0: level, _1: title };
}
function _M0FP36Gelisi10moonsearch7chunker15is__fence__line(line) {
  const trimmed = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(line, undefined));
  return _M0MPC16string6String11has__prefix(trimmed, _M0FP36Gelisi10moonsearch7chunker15is__fence__lineN6recordS4524) || _M0MPC16string6String11has__prefix(trimmed, _M0FP36Gelisi10moonsearch7chunker15is__fence__lineN6recordS4525);
}
function _M0FP36Gelisi10moonsearch7chunker23format__heading__prefix(headings) {
  if (headings.len === 0) {
    return "";
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < headings.len) {
      if (i > 0) {
        const _p = " > ";
        sb.val = `${sb.val}${_p}`;
      }
      if (i < 0 || i >= headings.len) {
        $panic();
      }
      const _p = headings.buf[i];
      sb.val = `${sb.val}${_p}`;
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger11write__char(sb, 10);
  return sb.val;
}
function _M0FP36Gelisi10moonsearch7chunker15clone__headings(stack) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const _bind = stack.len;
  const _bind$2 = stack.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const item = _bind$2[_];
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, item._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP36Gelisi10moonsearch7chunker23chunk__markdown_2einner(doc_id, markdown, config) {
  const raw_lines = new _M0TPB5ArrayGUsiiEE([], 0);
  const chars = _M0MPC16string6String9to__array(markdown);
  const n = chars.len;
  let line_start = 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < n) {
      if (i < 0 || i >= chars.len) {
        $panic();
      }
      if (chars.buf[i] === 10) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(raw_lines, { _0: _M0FP36Gelisi10moonsearch7chunker12slice__chars(chars, line_start, i), _1: line_start, _2: i });
        line_start = i + 1 | 0;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (line_start <= n) {
    _M0MPC15array5Array4pushGRPB5ArrayGdEE(raw_lines, { _0: _M0FP36Gelisi10moonsearch7chunker12slice__chars(chars, line_start, n), _1: line_start, _2: n });
  }
  const sections = new _M0TPB5ArrayGURPB5ArrayGsEsiiEE([], 0);
  const heading_stack = new _M0TPB5ArrayGUisEE([], 0);
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  let sec_start = 0;
  let sec_end = 0;
  let has_content = false;
  let in_code_fence = false;
  const _bind = raw_lines.len;
  const _bind$2 = raw_lines.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind) {
      const entry = _bind$2[_];
      _L: {
        const _line = entry._0;
        const _l_start = entry._1;
        const _l_end = entry._2;
        if (config.preserve_code_blocks && _M0FP36Gelisi10moonsearch7chunker15is__fence__line(_line)) {
          in_code_fence = !in_code_fence;
        }
        if (!in_code_fence) {
          const _bind$3 = _M0FP36Gelisi10moonsearch7chunker20parse__heading__line(_line);
          if (_bind$3 === undefined) {
          } else {
            const _Some = _bind$3;
            const _x = _Some;
            const _lvl = _x._0;
            const _title = _x._1;
            if (has_content) {
              const body = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(buf.val, undefined));
              if (body.length > 0) {
                _M0MPC15array5Array4pushGRPB5ArrayGdEE(sections, { _0: _M0FP36Gelisi10moonsearch7chunker15clone__headings(heading_stack), _1: body, _2: sec_start, _3: sec_end });
              }
              buf.val = "";
              has_content = false;
            }
            while (true) {
              let _tmp$3;
              if (!(heading_stack.len === 0)) {
                const _bind$4 = heading_stack.len - 1 | 0;
                if (_bind$4 < 0 || _bind$4 >= heading_stack.len) {
                  $panic();
                }
                _tmp$3 = heading_stack.buf[_bind$4]._0 >= _lvl;
              } else {
                _tmp$3 = false;
              }
              if (_tmp$3) {
                _M0MPC15array5Array3popGUisEE(heading_stack);
                continue;
              } else {
                break;
              }
            }
            _M0MPC15array5Array4pushGRPB5ArrayGdEE(heading_stack, { _0: _lvl, _1: _title });
            sec_start = _l_start;
            sec_end = _l_end;
            break _L;
          }
        }
        if (!has_content) {
          const _bind$3 = _M0MPC16string6String4trim(_line, undefined);
          if ((_bind$3.end - _bind$3.start | 0) > 0) {
            sec_start = _l_start;
            has_content = true;
          }
        }
        if (has_content) {
          buf.val = `${buf.val}${_line}`;
          _M0IPB13StringBuilderPB6Logger11write__char(buf, 10);
          sec_end = _l_end;
        }
        break _L;
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (has_content) {
    const body = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(buf.val, undefined));
    if (body.length > 0) {
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(sections, { _0: _M0FP36Gelisi10moonsearch7chunker15clone__headings(heading_stack), _1: body, _2: sec_start, _3: sec_end });
    }
  }
  const chunks = new _M0TPB5ArrayGRP36Gelisi10moonsearch7chunker5ChunkE([], 0);
  let chunk_idx = 0;
  const _bind$3 = sections.len;
  const _bind$4 = sections.buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$3) {
      const sec = _bind$4[_];
      const _headings = sec._0;
      const _body = sec._1;
      const _s_start = sec._2;
      const _s_end = sec._3;
      const prefix = config.prepend_headings ? _M0FP36Gelisi10moonsearch7chunker23format__heading__prefix(_headings) : "";
      const full_text = `${prefix}${_body}`;
      if (full_text.length <= config.max_chars || config.preserve_code_blocks && _M0MPC16string6String8contains(_body, _M0FP36Gelisi10moonsearch7chunker23chunk__markdown_2einnerN6recordS4539)) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(chunks, new _M0TP36Gelisi10moonsearch7chunker5Chunk(doc_id, chunk_idx, full_text, _headings, _s_start, _s_end));
        chunk_idx = chunk_idx + 1 | 0;
      } else {
        const inner_budget = (config.max_chars - prefix.length | 0) >= 32 ? config.max_chars - prefix.length | 0 : config.max_chars;
        const sub_cfg = _M0MP36Gelisi10moonsearch7chunker13ChunkerConfig11new_2einner(inner_budget, config.overlap_chars, config.min_chunk_chars, true, true);
        const sub_chunks = _M0FP36Gelisi10moonsearch7chunker19chunk__text_2einner(doc_id, _body, sub_cfg);
        const _bind$5 = sub_chunks.len;
        const _bind$6 = sub_chunks.buf;
        let _tmp$4 = 0;
        while (true) {
          const _$2 = _tmp$4;
          if (_$2 < _bind$5) {
            const sc = _bind$6[_$2];
            _M0MPC15array5Array4pushGRPB5ArrayGdEE(chunks, new _M0TP36Gelisi10moonsearch7chunker5Chunk(doc_id, chunk_idx, `${prefix}${sc.text}`, _headings, _s_start + sc.start_offset | 0, _s_start + sc.end_offset | 0));
            chunk_idx = chunk_idx + 1 | 0;
            _tmp$4 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return chunks;
}
function _M0MP36Gelisi10moonsearch9tokenizer15TokenizerConfig7default() {
  return new _M0TP36Gelisi10moonsearch9tokenizer15TokenizerConfig(true, true, true, true, true, 1, 64, new _M0TPB5ArrayGsE([], 0));
}
function _M0FP36Gelisi10moonsearch9tokenizer13is__cjk__char(c) {
  const code = c;
  return code >= 19968 && code <= 40959 || (code >= 13312 && code <= 19903 || (code >= 63744 && code <= 64255 || (code >= 12352 && code <= 12543 || code >= 44032 && code <= 55215)));
}
function _M0FP36Gelisi10moonsearch9tokenizer14is__word__char(c) {
  return _M0MPC14char4Char21is__ascii__alphabetic(c) || (_M0MPC14char4Char16is__ascii__digit(c) || c === 95);
}
function _M0FP36Gelisi10moonsearch9tokenizer20is__custom__stopword(word, list) {
  const _bind = list.len;
  const _bind$2 = list.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const w = _bind$2[_];
      if (w === word) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP36Gelisi10moonsearch9tokenizer22normalize__ascii__char(c, lowercase) {
  return lowercase && _M0MPC14char4Char20is__ascii__uppercase(c) ? _M0MPC14char4Char20to__ascii__lowercase(c) : c;
}
function _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer11new_2einner(config) {
  return new _M0TP36Gelisi10moonsearch9tokenizer9Tokenizer(config);
}
function _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer3new(config$46$opt) {
  let config;
  if (config$46$opt === undefined) {
    config = _M0MP36Gelisi10moonsearch9tokenizer15TokenizerConfig7default();
  } else {
    const _Some = config$46$opt;
    config = _Some;
  }
  return _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer11new_2einner(config);
}
function _M0FP36Gelisi10moonsearch9tokenizer21is__chinese__stopword(word) {
  switch (word) {
    case "的": {
      return true;
    }
    case "了": {
      return true;
    }
    case "和": {
      return true;
    }
    case "是": {
      return true;
    }
    case "就": {
      return true;
    }
    case "都": {
      return true;
    }
    case "而": {
      return true;
    }
    case "及": {
      return true;
    }
    case "与": {
      return true;
    }
    case "着": {
      return true;
    }
    case "或": {
      return true;
    }
    case "一个": {
      return true;
    }
    case "没有": {
      return true;
    }
    case "我们": {
      return true;
    }
    case "你们": {
      return true;
    }
    case "他们": {
      return true;
    }
    case "它们": {
      return true;
    }
    case "这个": {
      return true;
    }
    case "那个": {
      return true;
    }
    case "这些": {
      return true;
    }
    case "那些": {
      return true;
    }
    case "之": {
      return true;
    }
    case "于": {
      return true;
    }
    case "在": {
      return true;
    }
    case "把": {
      return true;
    }
    case "被": {
      return true;
    }
    case "让": {
      return true;
    }
    case "给": {
      return true;
    }
    case "对": {
      return true;
    }
    case "向": {
      return true;
    }
    case "从": {
      return true;
    }
    case "为": {
      return true;
    }
    case "以": {
      return true;
    }
    case "因": {
      return true;
    }
    case "由": {
      return true;
    }
    case "但": {
      return true;
    }
    case "却": {
      return true;
    }
    case "又": {
      return true;
    }
    case "也": {
      return true;
    }
    case "还": {
      return true;
    }
    case "很": {
      return true;
    }
    case "更": {
      return true;
    }
    case "最": {
      return true;
    }
    case "吗": {
      return true;
    }
    case "呢": {
      return true;
    }
    case "吧": {
      return true;
    }
    case "啊": {
      return true;
    }
    case "呀": {
      return true;
    }
    case "哦": {
      return true;
    }
    case "嘛": {
      return true;
    }
    default: {
      return false;
    }
  }
}
function _M0FP36Gelisi10moonsearch9tokenizer21is__english__stopword(word) {
  switch (word) {
    case "a": {
      return true;
    }
    case "an": {
      return true;
    }
    case "and": {
      return true;
    }
    case "are": {
      return true;
    }
    case "as": {
      return true;
    }
    case "at": {
      return true;
    }
    case "be": {
      return true;
    }
    case "been": {
      return true;
    }
    case "being": {
      return true;
    }
    case "but": {
      return true;
    }
    case "by": {
      return true;
    }
    case "can": {
      return true;
    }
    case "could": {
      return true;
    }
    case "did": {
      return true;
    }
    case "do": {
      return true;
    }
    case "does": {
      return true;
    }
    case "doing": {
      return true;
    }
    case "for": {
      return true;
    }
    case "from": {
      return true;
    }
    case "had": {
      return true;
    }
    case "has": {
      return true;
    }
    case "have": {
      return true;
    }
    case "having": {
      return true;
    }
    case "he": {
      return true;
    }
    case "her": {
      return true;
    }
    case "here": {
      return true;
    }
    case "hers": {
      return true;
    }
    case "him": {
      return true;
    }
    case "his": {
      return true;
    }
    case "how": {
      return true;
    }
    case "i": {
      return true;
    }
    case "if": {
      return true;
    }
    case "in": {
      return true;
    }
    case "into": {
      return true;
    }
    case "is": {
      return true;
    }
    case "it": {
      return true;
    }
    case "its": {
      return true;
    }
    case "me": {
      return true;
    }
    case "more": {
      return true;
    }
    case "most": {
      return true;
    }
    case "my": {
      return true;
    }
    case "no": {
      return true;
    }
    case "nor": {
      return true;
    }
    case "not": {
      return true;
    }
    case "of": {
      return true;
    }
    case "off": {
      return true;
    }
    case "on": {
      return true;
    }
    case "once": {
      return true;
    }
    case "only": {
      return true;
    }
    case "or": {
      return true;
    }
    case "other": {
      return true;
    }
    case "our": {
      return true;
    }
    case "out": {
      return true;
    }
    case "over": {
      return true;
    }
    case "own": {
      return true;
    }
    case "same": {
      return true;
    }
    case "she": {
      return true;
    }
    case "should": {
      return true;
    }
    case "so": {
      return true;
    }
    case "some": {
      return true;
    }
    case "such": {
      return true;
    }
    case "than": {
      return true;
    }
    case "that": {
      return true;
    }
    case "the": {
      return true;
    }
    case "their": {
      return true;
    }
    case "them": {
      return true;
    }
    case "then": {
      return true;
    }
    case "there": {
      return true;
    }
    case "these": {
      return true;
    }
    case "they": {
      return true;
    }
    case "this": {
      return true;
    }
    case "those": {
      return true;
    }
    case "through": {
      return true;
    }
    case "to": {
      return true;
    }
    case "too": {
      return true;
    }
    case "under": {
      return true;
    }
    case "until": {
      return true;
    }
    case "up": {
      return true;
    }
    case "very": {
      return true;
    }
    case "was": {
      return true;
    }
    case "we": {
      return true;
    }
    case "were": {
      return true;
    }
    case "what": {
      return true;
    }
    case "when": {
      return true;
    }
    case "where": {
      return true;
    }
    case "which": {
      return true;
    }
    case "while": {
      return true;
    }
    case "who": {
      return true;
    }
    case "whom": {
      return true;
    }
    case "why": {
      return true;
    }
    case "will": {
      return true;
    }
    case "with": {
      return true;
    }
    case "would": {
      return true;
    }
    case "you": {
      return true;
    }
    case "your": {
      return true;
    }
    default: {
      return false;
    }
  }
}
function _M0FP36Gelisi10moonsearch9tokenizer24chars__slice__to__string(chars, len) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < len) {
      if (i < 0 || i >= chars.len) {
        $panic();
      }
      _M0IPB13StringBuilderPB6Logger11write__char(sb, chars.buf[i]);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return sb.val;
}
function _M0FP36Gelisi10moonsearch9tokenizer16is__ascii__vowel(c) {
  return c === 97 || (c === 101 || (c === 105 || (c === 111 || c === 117)));
}
function _M0FP36Gelisi10moonsearch9tokenizer13is__consonant(chars, idx) {
  if (idx < 0 || idx >= chars.len) {
    $panic();
  }
  const c = chars.buf[idx];
  return _M0FP36Gelisi10moonsearch9tokenizer16is__ascii__vowel(c) ? false : c === 121 ? (idx === 0 ? true : !_M0FP36Gelisi10moonsearch9tokenizer13is__consonant(chars, idx - 1 | 0)) : true;
}
function _M0FP36Gelisi10moonsearch9tokenizer15contains__vowel(chars, len) {
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < len) {
      if (!_M0FP36Gelisi10moonsearch9tokenizer13is__consonant(chars, i)) {
        return true;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP36Gelisi10moonsearch9tokenizer9ends__cvc(chars, len) {
  if (len < 3) {
    return false;
  }
  const _bind = len - 1 | 0;
  if (_bind < 0 || _bind >= chars.len) {
    $panic();
  }
  const last = chars.buf[_bind];
  if (last === 119 || (last === 120 || last === 121)) {
    return false;
  }
  return _M0FP36Gelisi10moonsearch9tokenizer13is__consonant(chars, len - 1 | 0) && (!_M0FP36Gelisi10moonsearch9tokenizer13is__consonant(chars, len - 2 | 0) && _M0FP36Gelisi10moonsearch9tokenizer13is__consonant(chars, len - 3 | 0));
}
function _M0FP36Gelisi10moonsearch9tokenizer23ends__double__consonant(chars, len) {
  if (len < 2) {
    return false;
  }
  const _bind = len - 1 | 0;
  if (_bind < 0 || _bind >= chars.len) {
    $panic();
  }
  const _tmp = chars.buf[_bind];
  const _bind$2 = len - 2 | 0;
  if (_bind$2 < 0 || _bind$2 >= chars.len) {
    $panic();
  }
  if (_tmp === chars.buf[_bind$2]) {
    return _M0FP36Gelisi10moonsearch9tokenizer13is__consonant(chars, len - 1 | 0);
  } else {
    return false;
  }
}
function _M0FP36Gelisi10moonsearch9tokenizer11has__suffix(chars, len, suffix) {
  const slen = suffix.len;
  if (len < slen) {
    return false;
  }
  const offset = len - slen | 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < slen) {
      const _bind = offset + i | 0;
      if (_bind < 0 || _bind >= chars.len) {
        $panic();
      }
      const _tmp$2 = chars.buf[_bind];
      if (i < 0 || i >= suffix.len) {
        $panic();
      }
      if (_tmp$2 !== suffix.buf[i]) {
        return false;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP36Gelisi10moonsearch9tokenizer7measure(chars, len) {
  let m = 0;
  let i = 0;
  while (true) {
    if (i < len && _M0FP36Gelisi10moonsearch9tokenizer13is__consonant(chars, i)) {
      i = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  while (true) {
    if (i < len) {
      while (true) {
        if (i < len && !_M0FP36Gelisi10moonsearch9tokenizer13is__consonant(chars, i)) {
          i = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (i >= len) {
        break;
      }
      m = m + 1 | 0;
      while (true) {
        if (i < len && _M0FP36Gelisi10moonsearch9tokenizer13is__consonant(chars, i)) {
          i = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0FP36Gelisi10moonsearch9tokenizer15replace__suffix(chars, len, suffix_len, rep) {
  const out = new _M0TPB5ArrayGcE([], 0);
  const keep = len - suffix_len | 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < keep) {
      if (i < 0 || i >= chars.len) {
        $panic();
      }
      _M0MPC15array5Array4pushGcE(out, chars.buf[i]);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind = rep.length;
  let _tmp$2 = 0;
  while (true) {
    const _string_index = _tmp$2;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = rep.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = rep.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            const _tmp$3 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$3;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$3 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$3;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$3 = _string_index + 1 | 0;
          const _p = _bind$2;
          _decoded_next_string_index = _tmp$3;
          _decoded_char = _p;
          break _L;
        }
      }
      _M0MPC15array5Array4pushGcE(out, _decoded_char);
      _tmp$2 = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP36Gelisi10moonsearch9tokenizer13stem__english(word) {
  let chars = _M0MPC16string6String9to__array(word);
  let len = chars.len;
  if (len <= 2) {
    return word;
  }
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < len) {
      const _bind = chars;
      if (i < 0 || i >= _bind.len) {
        $panic();
      }
      if (!_M0MPC14char4Char20is__ascii__lowercase(_bind.buf[i])) {
        return word;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (_M0FP36Gelisi10moonsearch9tokenizer11has__suffix(chars, len, new _M0TPB5ArrayGcE([115, 115, 101, 115], 4))) {
    len = len - 2 | 0;
  } else {
    if (_M0FP36Gelisi10moonsearch9tokenizer11has__suffix(chars, len, new _M0TPB5ArrayGcE([105, 101, 115], 3)) && len > 3) {
      len = len - 2 | 0;
    } else {
      if (_M0FP36Gelisi10moonsearch9tokenizer11has__suffix(chars, len, new _M0TPB5ArrayGcE([115, 115], 2))) {
      } else {
        let _tmp$2;
        if (len > 3) {
          let _tmp$3;
          const _bind = chars;
          const _bind$2 = len - 1 | 0;
          if (_bind$2 < 0 || _bind$2 >= _bind.len) {
            $panic();
          }
          if (_bind.buf[_bind$2] === 115) {
            const _bind$3 = chars;
            const _bind$4 = len - 2 | 0;
            if (_bind$4 < 0 || _bind$4 >= _bind$3.len) {
              $panic();
            }
            _tmp$3 = _bind$3.buf[_bind$4] !== 117;
          } else {
            _tmp$3 = false;
          }
          _tmp$2 = _tmp$3;
        } else {
          _tmp$2 = false;
        }
        if (_tmp$2) {
          len = len - 1 | 0;
        }
      }
    }
  }
  let step1b_extra = false;
  if (_M0FP36Gelisi10moonsearch9tokenizer11has__suffix(chars, len, new _M0TPB5ArrayGcE([101, 101, 100], 3))) {
    if (_M0FP36Gelisi10moonsearch9tokenizer7measure(chars, len - 3 | 0) > 0) {
      len = len - 1 | 0;
    }
  } else {
    if (_M0FP36Gelisi10moonsearch9tokenizer11has__suffix(chars, len, new _M0TPB5ArrayGcE([101, 100], 2)) && _M0FP36Gelisi10moonsearch9tokenizer15contains__vowel(chars, len - 2 | 0)) {
      len = len - 2 | 0;
      step1b_extra = true;
    } else {
      if (_M0FP36Gelisi10moonsearch9tokenizer11has__suffix(chars, len, new _M0TPB5ArrayGcE([105, 110, 103], 3)) && _M0FP36Gelisi10moonsearch9tokenizer15contains__vowel(chars, len - 3 | 0)) {
        len = len - 3 | 0;
        step1b_extra = true;
      }
    }
  }
  if (step1b_extra) {
    if (_M0FP36Gelisi10moonsearch9tokenizer11has__suffix(chars, len, new _M0TPB5ArrayGcE([97, 116], 2)) || (_M0FP36Gelisi10moonsearch9tokenizer11has__suffix(chars, len, new _M0TPB5ArrayGcE([98, 108], 2)) || _M0FP36Gelisi10moonsearch9tokenizer11has__suffix(chars, len, new _M0TPB5ArrayGcE([105, 122], 2)))) {
      chars = _M0FP36Gelisi10moonsearch9tokenizer15replace__suffix(chars, len, 0, "e");
      len = chars.len;
    } else {
      let _tmp$2;
      if (_M0FP36Gelisi10moonsearch9tokenizer23ends__double__consonant(chars, len)) {
        let _tmp$3;
        const _bind = chars;
        const _bind$2 = len - 1 | 0;
        if (_bind$2 < 0 || _bind$2 >= _bind.len) {
          $panic();
        }
        if (_bind.buf[_bind$2] !== 108) {
          let _tmp$4;
          const _bind$3 = chars;
          const _bind$4 = len - 1 | 0;
          if (_bind$4 < 0 || _bind$4 >= _bind$3.len) {
            $panic();
          }
          if (_bind$3.buf[_bind$4] !== 115) {
            const _bind$5 = chars;
            const _bind$6 = len - 1 | 0;
            if (_bind$6 < 0 || _bind$6 >= _bind$5.len) {
              $panic();
            }
            _tmp$4 = _bind$5.buf[_bind$6] !== 122;
          } else {
            _tmp$4 = false;
          }
          _tmp$3 = _tmp$4;
        } else {
          _tmp$3 = false;
        }
        _tmp$2 = _tmp$3;
      } else {
        _tmp$2 = false;
      }
      if (_tmp$2) {
        len = len - 1 | 0;
      } else {
        if (_M0FP36Gelisi10moonsearch9tokenizer7measure(chars, len) === 1 && _M0FP36Gelisi10moonsearch9tokenizer9ends__cvc(chars, len)) {
          chars = _M0FP36Gelisi10moonsearch9tokenizer15replace__suffix(chars, len, 0, "e");
          len = chars.len;
        }
      }
    }
  }
  let _tmp$2;
  if (len > 2) {
    let _tmp$3;
    const _bind = chars;
    const _bind$2 = len - 1 | 0;
    if (_bind$2 < 0 || _bind$2 >= _bind.len) {
      $panic();
    }
    if (_bind.buf[_bind$2] === 121) {
      _tmp$3 = _M0FP36Gelisi10moonsearch9tokenizer15contains__vowel(chars, len - 1 | 0);
    } else {
      _tmp$3 = false;
    }
    _tmp$2 = _tmp$3;
  } else {
    _tmp$2 = false;
  }
  if (_tmp$2) {
    chars = _M0FP36Gelisi10moonsearch9tokenizer15replace__suffix(chars, len, 1, "i");
    len = chars.len;
  }
  let step2_rules_buf = [{ _0: new _M0TPB5ArrayGcE([97, 116, 105, 111, 110, 97, 108], 7), _1: "ate" }, { _0: new _M0TPB5ArrayGcE([116, 105, 111, 110, 97, 108], 6), _1: "tion" }, { _0: new _M0TPB5ArrayGcE([97, 116, 105, 111, 110], 5), _1: "ate" }, { _0: new _M0TPB5ArrayGcE([105, 122, 97, 116, 105, 111, 110], 7), _1: "ize" }, { _0: new _M0TPB5ArrayGcE([105, 118, 101, 110, 101, 115, 115], 7), _1: "ive" }, { _0: new _M0TPB5ArrayGcE([102, 117, 108, 110, 101, 115, 115], 7), _1: "ful" }, { _0: new _M0TPB5ArrayGcE([111, 117, 115, 110, 101, 115, 115], 7), _1: "ous" }, { _0: new _M0TPB5ArrayGcE([101, 110, 99, 105], 4), _1: "ence" }, { _0: new _M0TPB5ArrayGcE([97, 110, 99, 105], 4), _1: "ance" }, { _0: new _M0TPB5ArrayGcE([97, 98, 108, 105], 4), _1: "able" }, { _0: new _M0TPB5ArrayGcE([101, 110, 116, 108, 105], 5), _1: "ent" }, { _0: new _M0TPB5ArrayGcE([111, 117, 115, 108, 105], 5), _1: "ous" }, { _0: new _M0TPB5ArrayGcE([97, 108, 105, 116, 105], 5), _1: "al" }, { _0: new _M0TPB5ArrayGcE([105, 118, 105, 116, 105], 5), _1: "ive" }, { _0: new _M0TPB5ArrayGcE([98, 105, 108, 105, 116, 105], 6), _1: "ble" }, { _0: new _M0TPB5ArrayGcE([97, 116, 111, 114], 4), _1: "ate" }];
  let step2_rules_len = 16;
  const _bind = step2_rules_len;
  const _bind$2 = step2_rules_buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind) {
      const rule = _bind$2[_];
      const _suf = rule._0;
      const _rep = rule._1;
      if (_M0FP36Gelisi10moonsearch9tokenizer11has__suffix(chars, len, _suf)) {
        const stem_len = len - _suf.len | 0;
        if (_M0FP36Gelisi10moonsearch9tokenizer7measure(chars, stem_len) > 0) {
          chars = _M0FP36Gelisi10moonsearch9tokenizer15replace__suffix(chars, len, _suf.len, _rep);
          len = chars.len;
        }
        break;
      }
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let step3_rules_buf = [{ _0: new _M0TPB5ArrayGcE([105, 99, 97, 116, 101], 5), _1: "ic" }, { _0: new _M0TPB5ArrayGcE([97, 116, 105, 118, 101], 5), _1: "" }, { _0: new _M0TPB5ArrayGcE([97, 108, 105, 122, 101], 5), _1: "al" }, { _0: new _M0TPB5ArrayGcE([105, 99, 105, 116, 105], 5), _1: "ic" }, { _0: new _M0TPB5ArrayGcE([105, 99, 97, 108], 4), _1: "ic" }, { _0: new _M0TPB5ArrayGcE([110, 101, 115, 115], 4), _1: "" }, { _0: new _M0TPB5ArrayGcE([102, 117, 108], 3), _1: "" }];
  let step3_rules_len = 7;
  const _bind$3 = step3_rules_len;
  const _bind$4 = step3_rules_buf;
  let _tmp$4 = 0;
  while (true) {
    const _ = _tmp$4;
    if (_ < _bind$3) {
      const rule = _bind$4[_];
      const _suf = rule._0;
      const _rep = rule._1;
      if (_M0FP36Gelisi10moonsearch9tokenizer11has__suffix(chars, len, _suf)) {
        const stem_len = len - _suf.len | 0;
        if (_M0FP36Gelisi10moonsearch9tokenizer7measure(chars, stem_len) > 0) {
          chars = _M0FP36Gelisi10moonsearch9tokenizer15replace__suffix(chars, len, _suf.len, _rep);
          len = chars.len;
        }
        break;
      }
      _tmp$4 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let _tmp$5;
  if (len > 2) {
    const _bind$5 = chars;
    const _bind$6 = len - 1 | 0;
    if (_bind$6 < 0 || _bind$6 >= _bind$5.len) {
      $panic();
    }
    _tmp$5 = _bind$5.buf[_bind$6] === 101;
  } else {
    _tmp$5 = false;
  }
  if (_tmp$5) {
    const m = _M0FP36Gelisi10moonsearch9tokenizer7measure(chars, len - 1 | 0);
    if (m > 1 || m === 1 && !_M0FP36Gelisi10moonsearch9tokenizer9ends__cvc(chars, len - 1 | 0)) {
      len = len - 1 | 0;
    }
  }
  return _M0FP36Gelisi10moonsearch9tokenizer24chars__slice__to__string(chars, len);
}
function _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer8tokenize(self, text) {
  const chars = _M0MPC16string6String9to__array(text);
  const n = chars.len;
  const tokens = new _M0TPB5ArrayGRP36Gelisi10moonsearch9tokenizer5TokenE([], 0);
  let pos = 0;
  let i = 0;
  while (true) {
    if (i < n) {
      const _bind = i;
      if (_bind < 0 || _bind >= chars.len) {
        $panic();
      }
      const c = chars.buf[_bind];
      if (_M0FP36Gelisi10moonsearch9tokenizer13is__cjk__char(c)) {
        const run_start = i;
        while (true) {
          let _tmp;
          if (i < n) {
            const _bind$2 = i;
            if (_bind$2 < 0 || _bind$2 >= chars.len) {
              $panic();
            }
            _tmp = _M0FP36Gelisi10moonsearch9tokenizer13is__cjk__char(chars.buf[_bind$2]);
          } else {
            _tmp = false;
          }
          if (_tmp) {
            i = i + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const run_len = i - run_start | 0;
        let _tmp = 0;
        while (true) {
          const k = _tmp;
          if (k < run_len) {
            const ch_idx = run_start + k | 0;
            if (ch_idx < 0 || ch_idx >= chars.len) {
              $panic();
            }
            const uni = _M0IPC14char4CharPB4Show10to__string(chars.buf[ch_idx]);
            let emitted_at_pos = false;
            if (self.config.cjk_unigrams) {
              const skip = self.config.remove_stopwords && (_M0FP36Gelisi10moonsearch9tokenizer21is__chinese__stopword(uni) || _M0FP36Gelisi10moonsearch9tokenizer20is__custom__stopword(uni, self.config.custom_stopwords));
              if (!skip) {
                _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch9tokenizer5Token(uni, pos, ch_idx, ch_idx + 1 | 0, true));
                emitted_at_pos = true;
              }
            }
            if (self.config.cjk_bigrams && (k + 1 | 0) < run_len) {
              const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
              if (ch_idx < 0 || ch_idx >= chars.len) {
                $panic();
              }
              _M0IPB13StringBuilderPB6Logger11write__char(sb, chars.buf[ch_idx]);
              const _bind$2 = ch_idx + 1 | 0;
              if (_bind$2 < 0 || _bind$2 >= chars.len) {
                $panic();
              }
              _M0IPB13StringBuilderPB6Logger11write__char(sb, chars.buf[_bind$2]);
              const bi = sb.val;
              const skip_bi = self.config.remove_stopwords && (_M0FP36Gelisi10moonsearch9tokenizer21is__chinese__stopword(bi) || _M0FP36Gelisi10moonsearch9tokenizer20is__custom__stopword(bi, self.config.custom_stopwords));
              if (!skip_bi) {
                _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch9tokenizer5Token(bi, pos, ch_idx, ch_idx + 2 | 0, true));
                emitted_at_pos = true;
              }
            }
            if (emitted_at_pos) {
              pos = pos + 1 | 0;
            }
            _tmp = k + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      } else {
        if (_M0FP36Gelisi10moonsearch9tokenizer14is__word__char(c)) {
          const start = i;
          const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
          while (true) {
            let _tmp;
            if (i < n) {
              const _bind$2 = i;
              if (_bind$2 < 0 || _bind$2 >= chars.len) {
                $panic();
              }
              _tmp = _M0FP36Gelisi10moonsearch9tokenizer14is__word__char(chars.buf[_bind$2]);
            } else {
              _tmp = false;
            }
            if (_tmp) {
              const _bind$2 = i;
              if (_bind$2 < 0 || _bind$2 >= chars.len) {
                $panic();
              }
              _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0FP36Gelisi10moonsearch9tokenizer22normalize__ascii__char(chars.buf[_bind$2], self.config.lowercase));
              i = i + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          const raw = sb.val;
          const raw_len = raw.length;
          if (raw_len >= self.config.min_token_len && raw_len <= self.config.max_token_len) {
            const skip = self.config.remove_stopwords && (_M0FP36Gelisi10moonsearch9tokenizer21is__english__stopword(raw) || _M0FP36Gelisi10moonsearch9tokenizer20is__custom__stopword(raw, self.config.custom_stopwords));
            if (!skip) {
              const final_term = self.config.stem_english ? _M0FP36Gelisi10moonsearch9tokenizer13stem__english(raw) : raw;
              if (final_term.length >= self.config.min_token_len) {
                _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch9tokenizer5Token(final_term, pos, start, i, false));
                pos = pos + 1 | 0;
              }
            }
          }
        } else {
          i = i + 1 | 0;
        }
      }
      continue;
    } else {
      break;
    }
  }
  return tokens;
}
function _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer5terms(self, text) {
  const toks = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer8tokenize(self, text);
  const out = new _M0TPB5ArrayGsE([], 0);
  const _bind = toks.len;
  const _bind$2 = toks.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const t = _bind$2[_];
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, t.text);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FPC14math2ln(_tmp) {
  return Math.log(_tmp);
}
function _M0MP36Gelisi10moonsearch8inverted8Document11new_2einner(id, title, body, tags, metadata) {
  return new _M0TP36Gelisi10moonsearch8inverted8Document(id, title, body, tags, metadata);
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex11new_2einner(tokenizer, bm25) {
  const _tmp = new _M0TPB5ArrayGORP36Gelisi10moonsearch8inverted8DocumentE([], 0);
  const _bind = [];
  const _tmp$2 = _M0MPB3Map3MapGsiE(new _M0TPB9ArrayViewGUsiEE(_bind, 0, 0), undefined);
  const _tmp$3 = new _M0TPB5ArrayGiE([], 0);
  const _tmp$4 = new _M0TPB5ArrayGiE([], 0);
  const _bind$2 = [];
  return new _M0TP36Gelisi10moonsearch8inverted13InvertedIndex(tokenizer, bm25, _tmp, _tmp$2, _tmp$3, _tmp$4, _M0MPB3Map3MapGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(new _M0TPB9ArrayViewGUsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEEE(_bind$2, 0, 0), undefined), 0, 0, 0);
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex11vocab__size(self) {
  const _p = self.postings;
  return _p.size;
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex13get__document(self, doc_id) {
  const _bind = _M0MPB3Map3getGsiE(self.id_to_slot, doc_id);
  if (_bind === undefined) {
    return undefined;
  } else {
    const _Some = _bind;
    const _slot = _Some;
    const _bind$2 = self.docs;
    if (_slot < 0 || _slot >= _bind$2.len) {
      $panic();
    }
    return _bind$2.buf[_slot];
  }
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex6remove(self, doc_id) {
  const _bind = _M0MPB3Map3getGsiE(self.id_to_slot, doc_id);
  if (_bind === undefined) {
    return false;
  } else {
    const _Some = _bind;
    const _slot = _Some;
    const _bind$2 = self.docs;
    if (_slot < 0 || _slot >= _bind$2.len) {
      $panic();
    }
    const _bind$3 = _bind$2.buf[_slot];
    if (_bind$3 === undefined) {
      return false;
    } else {
      const _bind$4 = self.docs;
      const _bind$5 = undefined;
      if (_slot < 0 || _slot >= _bind$4.len) {
        $panic();
      }
      _bind$4.buf[_slot] = _bind$5;
      _M0MPB3Map6removeGsiE(self.id_to_slot, doc_id);
      self.live_docs = self.live_docs - 1 | 0;
      const _tmp = self.total_title_len;
      const _bind$6 = self.title_lengths;
      if (_slot < 0 || _slot >= _bind$6.len) {
        $panic();
      }
      self.total_title_len = _tmp - _bind$6.buf[_slot] | 0;
      const _tmp$2 = self.total_body_len;
      const _bind$7 = self.body_lengths;
      if (_slot < 0 || _slot >= _bind$7.len) {
        $panic();
      }
      self.total_body_len = _tmp$2 - _bind$7.buf[_slot] | 0;
      const _bind$8 = self.title_lengths;
      if (_slot < 0 || _slot >= _bind$8.len) {
        $panic();
      }
      _bind$8.buf[_slot] = 0;
      const _bind$9 = self.body_lengths;
      if (_slot < 0 || _slot >= _bind$9.len) {
        $panic();
      }
      _bind$9.buf[_slot] = 0;
      return true;
    }
  }
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex6upsert(self, doc) {
  _M0MP36Gelisi10moonsearch8inverted13InvertedIndex6remove(self, doc.id);
  const slot = self.docs.len;
  _M0MPC15array5Array4pushGORP36Gelisi10moonsearch8inverted8DocumentE(self.docs, doc);
  _M0MPB3Map3setGsiE(self.id_to_slot, doc.id, slot);
  const title_tokens = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer8tokenize(self.tokenizer, doc.title);
  const body_tokens = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer8tokenize(self.tokenizer, doc.body);
  const title_len = title_tokens.len;
  const body_len = body_tokens.len;
  _M0MPC15array5Array4pushGiE(self.title_lengths, title_len);
  _M0MPC15array5Array4pushGiE(self.body_lengths, body_len);
  self.live_docs = self.live_docs + 1 | 0;
  self.total_title_len = self.total_title_len + title_len | 0;
  self.total_body_len = self.total_body_len + body_len | 0;
  const _bind = [];
  const title_tf_map = _M0MPB3Map3MapGsiE(new _M0TPB9ArrayViewGUsiEE(_bind, 0, 0), undefined);
  const _bind$2 = [];
  const body_tf_map = _M0MPB3Map3MapGsiE(new _M0TPB9ArrayViewGUsiEE(_bind$2, 0, 0), undefined);
  const _bind$3 = [];
  const pos_map = _M0MPB3Map3MapGsRPB5ArrayGiEE(new _M0TPB9ArrayViewGUsRPB5ArrayGiEEE(_bind$3, 0, 0), undefined);
  const _bind$4 = title_tokens.len;
  const _bind$5 = title_tokens.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$4) {
      const t = _bind$5[_];
      _M0MPB3Map3setGsiE(title_tf_map, t.text, _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(title_tf_map, t.text), 0) + 1 | 0);
      const _bind$6 = _M0MPB3Map3getGsRPB5ArrayGiEE(pos_map, t.text);
      if (_bind$6 === undefined) {
        _M0MPB3Map3setGsRPB5ArrayGiEE(pos_map, t.text, new _M0TPB5ArrayGiE([t.position], 1));
      } else {
        const _Some = _bind$6;
        const _arr = _Some;
        _M0MPC15array5Array4pushGiE(_arr, t.position);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const body_pos_offset = title_len + 10 | 0;
  const _bind$6 = body_tokens.len;
  const _bind$7 = body_tokens.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$6) {
      const t = _bind$7[_];
      _M0MPB3Map3setGsiE(body_tf_map, t.text, _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(body_tf_map, t.text), 0) + 1 | 0);
      const p = body_pos_offset + t.position | 0;
      const _bind$8 = _M0MPB3Map3getGsRPB5ArrayGiEE(pos_map, t.text);
      if (_bind$8 === undefined) {
        _M0MPB3Map3setGsRPB5ArrayGiEE(pos_map, t.text, new _M0TPB5ArrayGiE([p], 1));
      } else {
        const _Some = _bind$8;
        const _arr = _Some;
        _M0MPC15array5Array4pushGiE(_arr, p);
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const tag_offset = (body_pos_offset + body_len | 0) + 10 | 0;
  let tag_pos = 0;
  const _bind$8 = doc.tags;
  const _bind$9 = _bind$8.len;
  const _bind$10 = _bind$8.buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$9) {
      const tag = _bind$10[_];
      const _bind$11 = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer8tokenize(self.tokenizer, tag);
      const _bind$12 = _bind$11.len;
      const _bind$13 = _bind$11.buf;
      let _tmp$4 = 0;
      while (true) {
        const _$2 = _tmp$4;
        if (_$2 < _bind$12) {
          const t = _bind$13[_$2];
          _M0MPB3Map3setGsiE(title_tf_map, t.text, _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(title_tf_map, t.text), 0) + 1 | 0);
          const p = tag_offset + tag_pos | 0;
          const _bind$14 = _M0MPB3Map3getGsRPB5ArrayGiEE(pos_map, t.text);
          if (_bind$14 === undefined) {
            _M0MPB3Map3setGsRPB5ArrayGiEE(pos_map, t.text, new _M0TPB5ArrayGiE([p], 1));
          } else {
            const _Some = _bind$14;
            const _arr = _Some;
            _M0MPC15array5Array4pushGiE(_arr, p);
          }
          tag_pos = tag_pos + 1 | 0;
          _tmp$4 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _it = _M0MPB3Map5iter2GssE(pos_map);
  while (true) {
    const _bind$11 = _M0MPB5Iter24nextGssE(_it);
    if (_bind$11 === undefined) {
      return;
    } else {
      const _Some = _bind$11;
      const _x = _Some;
      const _term = _x._0;
      const _positions = _x._1;
      const posting = new _M0TP36Gelisi10moonsearch8inverted7Posting(slot, _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(title_tf_map, _term), 0), _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(body_tf_map, _term), 0), _positions);
      const _bind$12 = _M0MPB3Map3getGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(self.postings, _term);
      if (_bind$12 === undefined) {
        _M0MPB3Map3setGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(self.postings, _term, new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingE([posting], 1));
      } else {
        const _Some$2 = _bind$12;
        const _list = _Some$2;
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(_list, posting);
      }
      continue;
    }
  }
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex8live__df(self, term) {
  const _bind = _M0MPB3Map3getGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(self.postings, term);
  if (_bind === undefined) {
    return 0;
  } else {
    const _Some = _bind;
    const _list = _Some;
    let df = 0;
    const _bind$2 = _list.len;
    const _bind$3 = _list.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind$2) {
        const p = _bind$3[_];
        const _bind$4 = self.docs;
        const _bind$5 = p.doc_slot;
        if (_bind$5 < 0 || _bind$5 >= _bind$4.len) {
          $panic();
        }
        const _bind$6 = _bind$4.buf[_bind$5];
        if (_bind$6 === undefined) {
        } else {
          df = df + 1 | 0;
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return df;
  }
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex3idf(self, df) {
  const n = self.live_docs + 0;
  const d = df + 0;
  return _M0FPC14math2ln((n - d + 0.5) / (d + 0.5) + 1);
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex14score__posting(self, p, idf, model) {
  const avg_t = self.live_docs > 0 && self.total_title_len > 0 ? (self.total_title_len + 0) / (self.live_docs + 0) : 1;
  const avg_b = self.live_docs > 0 && self.total_body_len > 0 ? (self.total_body_len + 0) / (self.live_docs + 0) : 1;
  const _bind = self.title_lengths;
  const _bind$2 = p.doc_slot;
  if (_bind$2 < 0 || _bind$2 >= _bind.len) {
    $panic();
  }
  const dl_t = _bind.buf[_bind$2] + 0;
  const _bind$3 = self.body_lengths;
  const _bind$4 = p.doc_slot;
  if (_bind$4 < 0 || _bind$4 >= _bind$3.len) {
    $panic();
  }
  const dl_b = _bind$3.buf[_bind$4] + 0;
  let norm_t;
  if (p.title_tf > 0) {
    const denom = 1 - self.bm25.b + self.bm25.b * (dl_t / avg_t);
    norm_t = self.bm25.title_weight * (p.title_tf + 0) / (denom > 0.01 ? denom : 0.01);
  } else {
    norm_t = 0;
  }
  let norm_b;
  if (p.body_tf > 0) {
    const denom = 1 - self.bm25.b + self.bm25.b * (dl_b / avg_b);
    norm_b = self.bm25.body_weight * (p.body_tf + 0) / (denom > 0.01 ? denom : 0.01);
  } else {
    norm_b = 0;
  }
  const pseudo_tf = norm_t + norm_b;
  if (model === 0) {
    const k1 = self.bm25.k1;
    return idf * (pseudo_tf * (k1 + 1)) / (pseudo_tf + k1);
  } else {
    return (1 + _M0FPC14math2ln(pseudo_tf + 1)) * idf;
  }
}
function _M0FP36Gelisi10moonsearch8inverted25sort__and__truncate__hits(hits, limit) {
  _M0MPC15array5Array8sort__byGUiiEE(hits, (a, b) => b.score > a.score ? 1 : b.score < a.score ? -1 : _M0IPC16string6StringPB7Compare7compare(a.doc_id, b.doc_id));
  if (limit > 0 && hits.len > limit) {
    const out = new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < limit) {
        if (i < 0 || i >= hits.len) {
          $panic();
        }
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, hits.buf[i]);
        _tmp = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return out;
  } else {
    return hits;
  }
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex14search_2einner(self, query, limit, model) {
  if (self.live_docs === 0) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
  }
  const q_terms = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer5terms(self.tokenizer, query);
  if (q_terms.len === 0) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
  }
  const _bind = [];
  const q_counts = _M0MPB3Map3MapGsiE(new _M0TPB9ArrayViewGUsiEE(_bind, 0, 0), undefined);
  const _bind$2 = q_terms.len;
  const _bind$3 = q_terms.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const t = _bind$3[_];
      _M0MPB3Map3setGsiE(q_counts, t, _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(q_counts, t), 0) + 1 | 0);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$4 = [];
  const scores = _M0MPB3Map3MapGidE(new _M0TPB9ArrayViewGUidEE(_bind$4, 0, 0), undefined);
  const _bind$5 = [];
  const matched = _M0MPB3Map3MapGiRPB5ArrayGsEE(new _M0TPB9ArrayViewGUiRPB5ArrayGsEEE(_bind$5, 0, 0), undefined);
  const _it = _M0MPB3Map5iter2GsiE(q_counts);
  while (true) {
    const _bind$6 = _M0MPB5Iter24nextGsiE(_it);
    if (_bind$6 === undefined) {
      break;
    } else {
      const _Some = _bind$6;
      const _x = _Some;
      const _term = _x._0;
      const _q_mult = _x._1;
      const _bind$7 = _M0MPB3Map3getGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(self.postings, _term);
      if (_bind$7 === undefined) {
      } else {
        const _Some$2 = _bind$7;
        const _list = _Some$2;
        const df = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex8live__df(self, _term);
        if (df === 0) {
          continue;
        }
        const idf = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex3idf(self, df);
        const q_weight = 1 + _M0FPC14math2ln(_q_mult + 0);
        const _bind$8 = _list.len;
        const _bind$9 = _list.buf;
        let _tmp$2 = 0;
        while (true) {
          const _ = _tmp$2;
          if (_ < _bind$8) {
            const p = _bind$9[_];
            _L: {
              const _bind$10 = self.docs;
              const _bind$11 = p.doc_slot;
              if (_bind$11 < 0 || _bind$11 >= _bind$10.len) {
                $panic();
              }
              const _bind$12 = _bind$10.buf[_bind$11];
              if (_bind$12 === undefined) {
                break _L;
              }
              const s = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex14score__posting(self, p, idf, model) * q_weight;
              _M0MPB3Map3setGidE(scores, p.doc_slot, _M0MPC16option6Option10unwrap__orGdE(_M0MPB3Map3getGidE(scores, p.doc_slot), 0) + s);
              const _bind$13 = _M0MPB3Map3getGiRPB5ArrayGsEE(matched, p.doc_slot);
              if (_bind$13 === undefined) {
                _M0MPB3Map3setGiRPB5ArrayGsEE(matched, p.doc_slot, new _M0TPB5ArrayGsE([_term], 1));
              } else {
                const _Some$3 = _bind$13;
                const _arr = _Some$3;
                _M0MPC15array5Array4pushGRPB5ArrayGdEE(_arr, _term);
              }
              break _L;
            }
            _tmp$2 = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      continue;
    }
  }
  const hits = new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
  const _it$2 = _M0MPB3Map5iter2GidE(scores);
  while (true) {
    const _bind$6 = _M0MPB5Iter24nextGidE(_it$2);
    if (_bind$6 === undefined) {
      break;
    } else {
      const _Some = _bind$6;
      const _x = _Some;
      const _slot = _x._0;
      const _score = _x._1;
      const _bind$7 = self.docs;
      if (_slot < 0 || _slot >= _bind$7.len) {
        $panic();
      }
      const _bind$8 = _bind$7.buf[_slot];
      if (_bind$8 === undefined) {
      } else {
        const _Some$2 = _bind$8;
        const _doc = _Some$2;
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(hits, new _M0TP36Gelisi10moonsearch8inverted9SearchHit(_doc.id, _score, _M0MPC16option6Option10unwrap__orGRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(_M0MPB3Map3getGiRPB5ArrayGsEE(matched, _slot), new _M0TPB5ArrayGsE([], 0))));
      }
      continue;
    }
  }
  return _M0FP36Gelisi10moonsearch8inverted25sort__and__truncate__hits(hits, limit);
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex6search(self, query, limit$46$opt, model$46$opt) {
  let limit;
  if (limit$46$opt === undefined) {
    limit = 10;
  } else {
    const _Some = limit$46$opt;
    limit = _Some;
  }
  let model;
  if (model$46$opt === undefined) {
    model = 0;
  } else {
    const _Some = model$46$opt;
    model = _Some;
  }
  return _M0MP36Gelisi10moonsearch8inverted13InvertedIndex14search_2einner(self, query, limit, model);
}
function _M0FP36Gelisi10moonsearch8inverted26matches__phrase__positions(term_positions, slop) {
  const k = term_positions.len;
  if (k === 0) {
    return false;
  }
  if (k === 1) {
    if (0 >= term_positions.len) {
      $panic();
    }
    const _p = term_positions.buf[0];
    return !(_p.len === 0);
  }
  if (0 >= term_positions.len) {
    $panic();
  }
  const _bind = term_positions.buf[0];
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const start_pos = _bind$3[_];
      let prev = start_pos;
      let ok = true;
      let _tmp$2 = 1;
      while (true) {
        const i = _tmp$2;
        if (i < k) {
          let found = false;
          if (i < 0 || i >= term_positions.len) {
            $panic();
          }
          const _bind$4 = term_positions.buf[i];
          const _bind$5 = _bind$4.len;
          const _bind$6 = _bind$4.buf;
          let _tmp$3 = 0;
          while (true) {
            const _$2 = _tmp$3;
            if (_$2 < _bind$5) {
              const cand = _bind$6[_$2];
              const delta = cand - prev | 0;
              if (delta >= 1 && delta <= (1 + slop | 0)) {
                prev = cand;
                found = true;
                break;
              }
              _tmp$3 = _$2 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          if (!found) {
            ok = false;
            break;
          }
          _tmp$2 = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (ok) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex22search__phrase_2einner(self, phrase, slop, limit) {
  if (self.live_docs === 0) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
  }
  const toks = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer8tokenize(self.tokenizer, phrase);
  if (toks.len === 0) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
  }
  const ordered_terms = new _M0TPB5ArrayGsE([], 0);
  let last_pos = -1;
  const _bind = toks.len;
  const _bind$2 = toks.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const t = _bind$2[_];
      if (t.position !== last_pos) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(ordered_terms, t.text);
        last_pos = t.position;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (ordered_terms.len === 0) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
  }
  const term_slot_maps = new _M0TPB5ArrayGRPB3MapGiRP36Gelisi10moonsearch8inverted7PostingEE([], 0);
  const idfs = new _M0TPB5ArrayGdE([], 0);
  const _bind$3 = ordered_terms.len;
  const _bind$4 = ordered_terms.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const term = _bind$4[_];
      const _bind$5 = _M0MPB3Map3getGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(self.postings, term);
      if (_bind$5 === undefined) {
        return new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
      } else {
        const _Some = _bind$5;
        const _list = _Some;
        const _bind$6 = [];
        const m = _M0MPB3Map3MapGiRP36Gelisi10moonsearch8inverted7PostingE(new _M0TPB9ArrayViewGUiRP36Gelisi10moonsearch8inverted7PostingEE(_bind$6, 0, 0), undefined);
        const _bind$7 = _list.len;
        const _bind$8 = _list.buf;
        let _tmp$3 = 0;
        while (true) {
          const _$2 = _tmp$3;
          if (_$2 < _bind$7) {
            const p = _bind$8[_$2];
            const _bind$9 = self.docs;
            const _bind$10 = p.doc_slot;
            if (_bind$10 < 0 || _bind$10 >= _bind$9.len) {
              $panic();
            }
            const _bind$11 = _bind$9.buf[_bind$10];
            if (_bind$11 === undefined) {
            } else {
              _M0MPB3Map3setGiRP36Gelisi10moonsearch8inverted7PostingE(m, p.doc_slot, p);
            }
            _tmp$3 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (m.size === 0) {
          return new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
        }
        _M0MPC15array5Array4pushGdE(idfs, _M0MP36Gelisi10moonsearch8inverted13InvertedIndex3idf(self, m.size));
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(term_slot_maps, m);
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const hits = new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
  if (0 >= term_slot_maps.len) {
    $panic();
  }
  const _it = _M0MPB3Map5iter2GiRP36Gelisi10moonsearch8inverted7PostingE(term_slot_maps.buf[0]);
  while (true) {
    const _bind$5 = _M0MPB5Iter24nextGiRP36Gelisi10moonsearch8inverted7PostingE(_it);
    if (_bind$5 === undefined) {
      break;
    } else {
      const _Some = _bind$5;
      const _x = _Some;
      const _slot = _x._0;
      const _first_posting = _x._1;
      const pos_lists = new _M0TPB5ArrayGRPB5ArrayGiEE([_first_posting.positions], 1);
      const postings_for_doc = new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingE([_first_posting], 1);
      let all_present = true;
      let _tmp$3 = 1;
      while (true) {
        const i = _tmp$3;
        if (i < term_slot_maps.len) {
          if (i < 0 || i >= term_slot_maps.len) {
            $panic();
          }
          const _bind$6 = _M0MPB3Map3getGiRP36Gelisi10moonsearch8inverted7PostingE(term_slot_maps.buf[i], _slot);
          if (_bind$6 === undefined) {
            all_present = false;
            break;
          } else {
            const _Some$2 = _bind$6;
            const _p = _Some$2;
            _M0MPC15array5Array4pushGRPB5ArrayGdEE(pos_lists, _p.positions);
            _M0MPC15array5Array4pushGRPB5ArrayGdEE(postings_for_doc, _p);
          }
          _tmp$3 = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (all_present && _M0FP36Gelisi10moonsearch8inverted26matches__phrase__positions(pos_lists, slop)) {
        let score = 0;
        let _tmp$4 = 0;
        while (true) {
          const i = _tmp$4;
          if (i < postings_for_doc.len) {
            const _tmp$5 = score;
            if (i < 0 || i >= postings_for_doc.len) {
              $panic();
            }
            const _tmp$6 = postings_for_doc.buf[i];
            if (i < 0 || i >= idfs.len) {
              $panic();
            }
            score = _tmp$5 + _M0MP36Gelisi10moonsearch8inverted13InvertedIndex14score__posting(self, _tmp$6, idfs.buf[i], 0);
            _tmp$4 = i + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const _bind$6 = self.docs;
        if (_slot < 0 || _slot >= _bind$6.len) {
          $panic();
        }
        const _bind$7 = _bind$6.buf[_slot];
        if (_bind$7 === undefined) {
        } else {
          const _Some$2 = _bind$7;
          const _doc = _Some$2;
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(hits, new _M0TP36Gelisi10moonsearch8inverted9SearchHit(_doc.id, score * 1.25, ordered_terms));
        }
      }
      continue;
    }
  }
  return _M0FP36Gelisi10moonsearch8inverted25sort__and__truncate__hits(hits, limit);
}
function _M0FP36Gelisi10moonsearch8inverted20damerau__levenshtein(a, b) {
  const ac = _M0MPC16string6String9to__array(a);
  const bc = _M0MPC16string6String9to__array(b);
  const m = ac.len;
  const n = bc.len;
  if (m === 0) {
    return n;
  }
  if (n === 0) {
    return m;
  }
  const cols = n + 1 | 0;
  const dp = _M0MPC15array5Array4makeGiE(Math.imul(m + 1 | 0, cols) | 0, 0);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i <= m) {
      const _bind = Math.imul(i, cols) | 0;
      if (_bind < 0 || _bind >= dp.len) {
        $panic();
      }
      dp.buf[_bind] = i;
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let _tmp$2 = 0;
  while (true) {
    const j = _tmp$2;
    if (j <= n) {
      if (j < 0 || j >= dp.len) {
        $panic();
      }
      dp.buf[j] = j;
      _tmp$2 = j + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let _tmp$3 = 1;
  while (true) {
    const i = _tmp$3;
    if (i <= m) {
      let _tmp$4 = 1;
      while (true) {
        const j = _tmp$4;
        if (j <= n) {
          let cost;
          const _bind = i - 1 | 0;
          if (_bind < 0 || _bind >= ac.len) {
            $panic();
          }
          const _tmp$5 = ac.buf[_bind];
          const _bind$2 = j - 1 | 0;
          if (_bind$2 < 0 || _bind$2 >= bc.len) {
            $panic();
          }
          if (_tmp$5 === bc.buf[_bind$2]) {
            cost = 0;
          } else {
            cost = 1;
          }
          const _bind$3 = (Math.imul(i - 1 | 0, cols) | 0) + j | 0;
          if (_bind$3 < 0 || _bind$3 >= dp.len) {
            $panic();
          }
          const del = dp.buf[_bind$3] + 1 | 0;
          const _bind$4 = (Math.imul(i, cols) | 0) + (j - 1 | 0) | 0;
          if (_bind$4 < 0 || _bind$4 >= dp.len) {
            $panic();
          }
          const ins = dp.buf[_bind$4] + 1 | 0;
          const _bind$5 = (Math.imul(i - 1 | 0, cols) | 0) + (j - 1 | 0) | 0;
          if (_bind$5 < 0 || _bind$5 >= dp.len) {
            $panic();
          }
          const sub = dp.buf[_bind$5] + cost | 0;
          let best = del < ins ? del : ins;
          if (sub < best) {
            best = sub;
          }
          let _tmp$6;
          if (i > 1) {
            let _tmp$7;
            if (j > 1) {
              let _tmp$8;
              const _bind$6 = i - 1 | 0;
              if (_bind$6 < 0 || _bind$6 >= ac.len) {
                $panic();
              }
              const _tmp$9 = ac.buf[_bind$6];
              const _bind$7 = j - 2 | 0;
              if (_bind$7 < 0 || _bind$7 >= bc.len) {
                $panic();
              }
              if (_tmp$9 === bc.buf[_bind$7]) {
                const _bind$8 = i - 2 | 0;
                if (_bind$8 < 0 || _bind$8 >= ac.len) {
                  $panic();
                }
                const _tmp$10 = ac.buf[_bind$8];
                const _bind$9 = j - 1 | 0;
                if (_bind$9 < 0 || _bind$9 >= bc.len) {
                  $panic();
                }
                _tmp$8 = _tmp$10 === bc.buf[_bind$9];
              } else {
                _tmp$8 = false;
              }
              _tmp$7 = _tmp$8;
            } else {
              _tmp$7 = false;
            }
            _tmp$6 = _tmp$7;
          } else {
            _tmp$6 = false;
          }
          if (_tmp$6) {
            const _bind$6 = (Math.imul(i - 2 | 0, cols) | 0) + (j - 2 | 0) | 0;
            if (_bind$6 < 0 || _bind$6 >= dp.len) {
              $panic();
            }
            const trans = dp.buf[_bind$6] + 1 | 0;
            if (trans < best) {
              best = trans;
            }
          }
          const _bind$6 = (Math.imul(i, cols) | 0) + j | 0;
          const _bind$7 = best;
          if (_bind$6 < 0 || _bind$6 >= dp.len) {
            $panic();
          }
          dp.buf[_bind$6] = _bind$7;
          _tmp$4 = j + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$3 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind = (Math.imul(m, cols) | 0) + n | 0;
  if (_bind < 0 || _bind >= dp.len) {
    $panic();
  }
  return dp.buf[_bind];
}
function _M0FP36Gelisi10moonsearch8inverted24fuzzy__distance__bounded(a, b, max_dist) {
  if (max_dist < 0) {
    return undefined;
  }
  const diff = a.length - b.length | 0;
  const abs_diff = diff < 0 ? -diff | 0 : diff;
  if (abs_diff > max_dist) {
    return undefined;
  }
  const d = _M0FP36Gelisi10moonsearch8inverted20damerau__levenshtein(a, b);
  return d <= max_dist ? d : undefined;
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex21search__fuzzy_2einner(self, query, max_edits, limit) {
  if (self.live_docs === 0) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
  }
  const q_terms = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer5terms(self.tokenizer, query);
  if (q_terms.len === 0) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
  }
  const _bind = [];
  const scores = _M0MPB3Map3MapGidE(new _M0TPB9ArrayViewGUidEE(_bind, 0, 0), undefined);
  const _bind$2 = [];
  const matched = _M0MPB3Map3MapGiRPB5ArrayGsEE(new _M0TPB9ArrayViewGUiRPB5ArrayGsEEE(_bind$2, 0, 0), undefined);
  const _bind$3 = q_terms.len;
  const _bind$4 = q_terms.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$3) {
      const qt = _bind$4[_];
      const _it = _M0MPB3Map5iter2GssE(self.postings);
      while (true) {
        const _bind$5 = _M0MPB5Iter24nextGssE(_it);
        if (_bind$5 === undefined) {
          break;
        } else {
          const _Some = _bind$5;
          const _x = _Some;
          const _vocab_term = _x._0;
          const _list = _x._1;
          const allowed = qt.length <= 3 ? 0 : max_edits;
          const _bind$6 = _M0FP36Gelisi10moonsearch8inverted24fuzzy__distance__bounded(qt, _vocab_term, allowed);
          if (_bind$6 === undefined) {
          } else {
            const _Some$2 = _bind$6;
            const _dist = _Some$2;
            const df = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex8live__df(self, _vocab_term);
            if (df === 0) {
              continue;
            }
            const idf = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex3idf(self, df);
            const decay = 1 / (1 + (_dist + 0) * 0.65);
            const _bind$7 = _list.len;
            const _bind$8 = _list.buf;
            let _tmp$2 = 0;
            while (true) {
              const _$2 = _tmp$2;
              if (_$2 < _bind$7) {
                const p = _bind$8[_$2];
                _L: {
                  const _bind$9 = self.docs;
                  const _bind$10 = p.doc_slot;
                  if (_bind$10 < 0 || _bind$10 >= _bind$9.len) {
                    $panic();
                  }
                  const _bind$11 = _bind$9.buf[_bind$10];
                  if (_bind$11 === undefined) {
                    break _L;
                  }
                  const s = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex14score__posting(self, p, idf, 0) * decay;
                  _M0MPB3Map3setGidE(scores, p.doc_slot, _M0MPC16option6Option10unwrap__orGdE(_M0MPB3Map3getGidE(scores, p.doc_slot), 0) + s);
                  const _bind$12 = _M0MPB3Map3getGiRPB5ArrayGsEE(matched, p.doc_slot);
                  if (_bind$12 === undefined) {
                    _M0MPB3Map3setGiRPB5ArrayGsEE(matched, p.doc_slot, new _M0TPB5ArrayGsE([_vocab_term], 1));
                  } else {
                    const _Some$3 = _bind$12;
                    const _arr = _Some$3;
                    if (!_M0MPC15array5Array8containsGsE(_arr, _vocab_term)) {
                      _M0MPC15array5Array4pushGRPB5ArrayGdEE(_arr, _vocab_term);
                    }
                  }
                  break _L;
                }
                _tmp$2 = _$2 + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          }
          continue;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const hits = new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
  const _it = _M0MPB3Map5iter2GidE(scores);
  while (true) {
    const _bind$5 = _M0MPB5Iter24nextGidE(_it);
    if (_bind$5 === undefined) {
      break;
    } else {
      const _Some = _bind$5;
      const _x = _Some;
      const _slot = _x._0;
      const _score = _x._1;
      const _bind$6 = self.docs;
      if (_slot < 0 || _slot >= _bind$6.len) {
        $panic();
      }
      const _bind$7 = _bind$6.buf[_slot];
      if (_bind$7 === undefined) {
      } else {
        const _Some$2 = _bind$7;
        const _doc = _Some$2;
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(hits, new _M0TP36Gelisi10moonsearch8inverted9SearchHit(_doc.id, _score, _M0MPC16option6Option10unwrap__orGRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(_M0MPB3Map3getGiRPB5ArrayGsEE(matched, _slot), new _M0TPB5ArrayGsE([], 0))));
      }
      continue;
    }
  }
  return _M0FP36Gelisi10moonsearch8inverted25sort__and__truncate__hits(hits, limit);
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex15suggest_2einner(self, prefix, limit) {
  const norm = _M0MPC16string6String9to__lower(_M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(prefix, undefined)));
  if (norm.length === 0) {
    return new _M0TPB5ArrayGsE([], 0);
  }
  const candidates = new _M0TPB5ArrayGUsiEE([], 0);
  const _it = _M0MPB3Map5iter2GssE(self.postings);
  while (true) {
    const _bind = _M0MPB5Iter24nextGssE(_it);
    if (_bind === undefined) {
      break;
    } else {
      const _Some = _bind;
      const _x = _Some;
      const _term = _x._0;
      if (_M0MPC16string6String11has__prefix(_term, new _M0TPC16string10StringView(norm, 0, norm.length))) {
        const df = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex8live__df(self, _term);
        if (df > 0) {
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(candidates, { _0: _term, _1: df });
        }
      }
      continue;
    }
  }
  _M0MPC15array5Array8sort__byGUiiEE(candidates, (a, b) => b._1 !== a._1 ? b._1 - a._1 | 0 : _M0IPC16string6StringPB7Compare7compare(a._0, b._0));
  const out = new _M0TPB5ArrayGsE([], 0);
  const max_n = limit > 0 && limit < candidates.len ? limit : candidates.len;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < max_n) {
      if (i < 0 || i >= candidates.len) {
        $panic();
      }
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, candidates.buf[i]._0);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex16all__live__slots(self) {
  const out = new _M0TPB5ArrayGiE([], 0);
  let _tmp = 0;
  while (true) {
    const slot = _tmp;
    if (slot < self.docs.len) {
      const _bind = self.docs;
      if (slot < 0 || slot >= _bind.len) {
        $panic();
      }
      const _bind$2 = _bind.buf[slot];
      if (_bind$2 === undefined) {
      } else {
        _M0MPC15array5Array4pushGiE(out, slot);
      }
      _tmp = slot + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex15live__documents(self) {
  const out = new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentE([], 0);
  const _bind = self.docs;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const item = _bind$3[_];
      if (item === undefined) {
      } else {
        const _Some = item;
        const _doc = _Some;
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, _doc);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex10all__terms(self) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const _it = _M0MPB3Map5iter2GssE(self.postings);
  while (true) {
    const _bind = _M0MPB5Iter24nextGssE(_it);
    if (_bind === undefined) {
      break;
    } else {
      const _Some = _bind;
      const _x = _Some;
      const _term = _x._0;
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, _term);
      continue;
    }
  }
  _M0MPC15array5Array8sort__byGUiiEE(out, (a, b) => _M0IPC16string6StringPB7Compare7compare(a, b));
  return out;
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex13postings__for(self, term) {
  const _bind = _M0MPB3Map3getGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(self.postings, term);
  if (_bind === undefined) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingE([], 0);
  } else {
    const _Some = _bind;
    const _list = _Some;
    const out = new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingE([], 0);
    const _bind$2 = _list.len;
    const _bind$3 = _list.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind$2) {
        const p = _bind$3[_];
        const _bind$4 = self.docs;
        const _bind$5 = p.doc_slot;
        if (_bind$5 < 0 || _bind$5 >= _bind$4.len) {
          $panic();
        }
        const _bind$6 = _bind$4.buf[_bind$5];
        if (_bind$6 === undefined) {
        } else {
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, p);
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return out;
  }
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex21score__posting__field(self, p, idf, field, model) {
  if (field === undefined) {
    return _M0MP36Gelisi10moonsearch8inverted13InvertedIndex14score__posting(self, p, idf, model);
  } else {
    const _Some = field;
    const _f = _Some;
    const fl = _M0MPC16string6String9to__lower(_f);
    if (fl === "title") {
      if (p.title_tf <= 0) {
        return 0;
      }
      const avg_t = self.live_docs > 0 && self.total_title_len > 0 ? (self.total_title_len + 0) / (self.live_docs + 0) : 1;
      const _bind = self.title_lengths;
      const _bind$2 = p.doc_slot;
      if (_bind$2 < 0 || _bind$2 >= _bind.len) {
        $panic();
      }
      const dl_t = _bind.buf[_bind$2] + 0;
      const denom = 1 - self.bm25.b + self.bm25.b * (dl_t / avg_t);
      const pseudo_tf = self.bm25.title_weight * (p.title_tf + 0) / (denom > 0.01 ? denom : 0.01);
      if (model === 0) {
        return idf * (pseudo_tf * (self.bm25.k1 + 1)) / (pseudo_tf + self.bm25.k1);
      } else {
        return (1 + _M0FPC14math2ln(pseudo_tf + 1)) * idf;
      }
    } else {
      if (fl === "body") {
        if (p.body_tf <= 0) {
          return 0;
        }
        const avg_b = self.live_docs > 0 && self.total_body_len > 0 ? (self.total_body_len + 0) / (self.live_docs + 0) : 1;
        const _bind = self.body_lengths;
        const _bind$2 = p.doc_slot;
        if (_bind$2 < 0 || _bind$2 >= _bind.len) {
          $panic();
        }
        const dl_b = _bind.buf[_bind$2] + 0;
        const denom = 1 - self.bm25.b + self.bm25.b * (dl_b / avg_b);
        const pseudo_tf = self.bm25.body_weight * (p.body_tf + 0) / (denom > 0.01 ? denom : 0.01);
        if (model === 0) {
          return idf * (pseudo_tf * (self.bm25.k1 + 1)) / (pseudo_tf + self.bm25.k1);
        } else {
          return (1 + _M0FPC14math2ln(pseudo_tf + 1)) * idf;
        }
      } else {
        return _M0MP36Gelisi10moonsearch8inverted13InvertedIndex14score__posting(self, p, idf, model);
      }
    }
  }
}
function _M0FP36Gelisi10moonsearch8inverted21doc__title__has__term(tok, doc, term) {
  const _p = doc.tags;
  if (_p.len === 0) {
    return true;
  }
  const _bind = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer5terms(tok, doc.title);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const t = _bind$3[_];
      if (t === term) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP36Gelisi10moonsearch8inverted16merge__slot__hit(acc, slot, delta, term) {
  const _bind = _M0MPB3Map3getGiUdRPB5ArrayGsEEE(acc, slot);
  if (_bind === undefined) {
    _M0MPB3Map3setGiUdRPB5ArrayGsEEE(acc, slot, { _0: delta, _1: new _M0TPB5ArrayGsE([term], 1) });
    return;
  } else {
    const _Some = _bind;
    const _x = _Some;
    const _old_s = _x._0;
    const _terms = _x._1;
    if (!_M0MPC15array5Array8containsGsE(_terms, term)) {
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(_terms, term);
    }
    _M0MPB3Map3setGiUdRPB5ArrayGsEEE(acc, slot, { _0: _old_s + delta, _1: _terms });
    return;
  }
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex26term__slot__scores_2einner(self, raw_term, field, model) {
  const _bind = [];
  const out = _M0MPB3Map3MapGiUdRPB5ArrayGsEEE(new _M0TPB9ArrayViewGUiUdRPB5ArrayGsEEEE(_bind, 0, 0), undefined);
  if (self.live_docs === 0) {
    return out;
  }
  if (field === undefined) {
  } else {
    const _Some = field;
    const _f = _Some;
    const fl = _M0MPC16string6String9to__lower(_f);
    const needle = _M0MPC16string6String9to__lower(_M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(raw_term, undefined)));
    if (needle.length === 0) {
      return out;
    }
    if (fl === "id") {
      let _tmp = 0;
      while (true) {
        const slot = _tmp;
        if (slot < self.docs.len) {
          const _bind$2 = self.docs;
          if (slot < 0 || slot >= _bind$2.len) {
            $panic();
          }
          const _bind$3 = _bind$2.buf[slot];
          if (_bind$3 === undefined) {
          } else {
            const _Some$2 = _bind$3;
            const _doc = _Some$2;
            if (_M0MPC16string6String9to__lower(_doc.id) === needle) {
              const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
              const _p = "id:";
              _string_builder.val = `${_string_builder.val}${_p}`;
              _M0MPB13StringBuilder13write__objectGsE(_string_builder, _doc.id);
              _M0FP36Gelisi10moonsearch8inverted16merge__slot__hit(out, slot, 2, _string_builder.val);
            }
          }
          _tmp = slot + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return out;
    }
    if (fl === "tag" || fl === "tags") {
      const q_terms = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer5terms(self.tokenizer, raw_term);
      let _tmp = 0;
      while (true) {
        const slot = _tmp;
        if (slot < self.docs.len) {
          const _bind$2 = self.docs;
          if (slot < 0 || slot >= _bind$2.len) {
            $panic();
          }
          const _bind$3 = _bind$2.buf[slot];
          if (_bind$3 === undefined) {
          } else {
            const _Some$2 = _bind$3;
            const _doc = _Some$2;
            let matched = false;
            const _bind$4 = _doc.tags;
            const _bind$5 = _bind$4.len;
            const _bind$6 = _bind$4.buf;
            let _tmp$2 = 0;
            while (true) {
              const _ = _tmp$2;
              if (_ < _bind$5) {
                const tag = _bind$6[_];
                if (_M0MPC16string6String9to__lower(tag) === needle) {
                  matched = true;
                  break;
                }
                const _bind$7 = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer5terms(self.tokenizer, tag);
                const _bind$8 = _bind$7.len;
                const _bind$9 = _bind$7.buf;
                let _tmp$3 = 0;
                while (true) {
                  const _$2 = _tmp$3;
                  if (_$2 < _bind$8) {
                    const tt = _bind$9[_$2];
                    if (_M0MPC15array5Array8containsGsE(q_terms, tt)) {
                      matched = true;
                      break;
                    }
                    _tmp$3 = _$2 + 1 | 0;
                    continue;
                  } else {
                    break;
                  }
                }
                if (matched) {
                  break;
                }
                _tmp$2 = _ + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            if (matched) {
              const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
              const _p = "tag:";
              _string_builder.val = `${_string_builder.val}${_p}`;
              _M0MPB13StringBuilder13write__objectGsE(_string_builder, needle);
              _M0FP36Gelisi10moonsearch8inverted16merge__slot__hit(out, slot, 1.5, _string_builder.val);
            }
          }
          _tmp = slot + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return out;
    }
    let _tmp;
    const _p = "title";
    if (!(fl === _p)) {
      const _p$2 = "body";
      _tmp = !(fl === _p$2);
    } else {
      _tmp = false;
    }
    if (_tmp) {
      let _tmp$2 = 0;
      while (true) {
        const slot = _tmp$2;
        if (slot < self.docs.len) {
          const _bind$2 = self.docs;
          if (slot < 0 || slot >= _bind$2.len) {
            $panic();
          }
          const _bind$3 = _bind$2.buf[slot];
          if (_bind$3 === undefined) {
          } else {
            const _Some$2 = _bind$3;
            const _doc = _Some$2;
            const _bind$4 = _M0MPB3Map3getGssE(_doc.metadata, _f);
            if (_bind$4 === undefined) {
              const _bind$5 = _M0MPB3Map3getGssE(_doc.metadata, fl);
              if (_bind$5 === undefined) {
              } else {
                const _Some$3 = _bind$5;
                const _v = _Some$3;
                if (_M0MPC16string6String9to__lower(_v) === needle) {
                  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
                  _M0MPB13StringBuilder13write__objectGsE(_string_builder, fl);
                  const _p$2 = ":";
                  _string_builder.val = `${_string_builder.val}${_p$2}`;
                  _M0MPB13StringBuilder13write__objectGsE(_string_builder, _v);
                  _M0FP36Gelisi10moonsearch8inverted16merge__slot__hit(out, slot, 1.5, _string_builder.val);
                }
              }
            } else {
              const _Some$3 = _bind$4;
              const _v = _Some$3;
              if (_M0MPC16string6String9to__lower(_v) === needle) {
                const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
                _M0MPB13StringBuilder13write__objectGsE(_string_builder, _f);
                const _p$2 = ":";
                _string_builder.val = `${_string_builder.val}${_p$2}`;
                _M0MPB13StringBuilder13write__objectGsE(_string_builder, _v);
                _M0FP36Gelisi10moonsearch8inverted16merge__slot__hit(out, slot, 1.5, _string_builder.val);
              }
            }
          }
          _tmp$2 = slot + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return out;
    }
  }
  const q_terms = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer5terms(self.tokenizer, raw_term);
  if (q_terms.len === 0) {
    return out;
  }
  let is_title_only;
  if (field === undefined) {
    is_title_only = false;
  } else {
    const _Some = field;
    const _f = _Some;
    is_title_only = _M0MPC16string6String9to__lower(_f) === "title";
  }
  const _bind$2 = q_terms.len;
  const _bind$3 = q_terms.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const term = _bind$3[_];
      _L: {
        const _bind$4 = _M0MPB3Map3getGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(self.postings, term);
        if (_bind$4 === undefined) {
        } else {
          const _Some = _bind$4;
          const _list = _Some;
          const df = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex8live__df(self, term);
          if (df === 0) {
            break _L;
          }
          const idf = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex3idf(self, df);
          const _bind$5 = _list.len;
          const _bind$6 = _list.buf;
          let _tmp$2 = 0;
          while (true) {
            const _$2 = _tmp$2;
            if (_$2 < _bind$5) {
              const p = _bind$6[_$2];
              _L$2: {
                const _bind$7 = self.docs;
                const _bind$8 = p.doc_slot;
                if (_bind$8 < 0 || _bind$8 >= _bind$7.len) {
                  $panic();
                }
                const _bind$9 = _bind$7.buf[_bind$8];
                if (_bind$9 === undefined) {
                } else {
                  const _Some$2 = _bind$9;
                  const _doc = _Some$2;
                  if (is_title_only && !_M0FP36Gelisi10moonsearch8inverted21doc__title__has__term(self.tokenizer, _doc, term)) {
                    break _L$2;
                  }
                  const s = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex21score__posting__field(self, p, idf, field, model);
                  if (s > 0) {
                    _M0FP36Gelisi10moonsearch8inverted16merge__slot__hit(out, p.doc_slot, s, term);
                  }
                }
                break _L$2;
              }
              _tmp$2 = _$2 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
        }
        break _L;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex28phrase__slot__scores_2einner(self, phrase, field, slop) {
  const _bind = [];
  const out = _M0MPB3Map3MapGiUdRPB5ArrayGsEEE(new _M0TPB9ArrayViewGUiUdRPB5ArrayGsEEEE(_bind, 0, 0), undefined);
  if (self.live_docs === 0) {
    return out;
  }
  const toks = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer8tokenize(self.tokenizer, phrase);
  if (toks.len === 0) {
    return out;
  }
  const ordered_terms = new _M0TPB5ArrayGsE([], 0);
  let last_pos = -1;
  const _bind$2 = toks.len;
  const _bind$3 = toks.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const t = _bind$3[_];
      if (t.position !== last_pos) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(ordered_terms, t.text);
        last_pos = t.position;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (ordered_terms.len === 0) {
    return out;
  }
  const term_slot_maps = new _M0TPB5ArrayGRPB3MapGiRP36Gelisi10moonsearch8inverted7PostingEE([], 0);
  const idfs = new _M0TPB5ArrayGdE([], 0);
  const _bind$4 = ordered_terms.len;
  const _bind$5 = ordered_terms.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const term = _bind$5[_];
      const _bind$6 = _M0MPB3Map3getGsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEE(self.postings, term);
      if (_bind$6 === undefined) {
        return out;
      } else {
        const _Some = _bind$6;
        const _list = _Some;
        const _bind$7 = [];
        const m = _M0MPB3Map3MapGiRP36Gelisi10moonsearch8inverted7PostingE(new _M0TPB9ArrayViewGUiRP36Gelisi10moonsearch8inverted7PostingEE(_bind$7, 0, 0), undefined);
        const _bind$8 = _list.len;
        const _bind$9 = _list.buf;
        let _tmp$3 = 0;
        while (true) {
          const _$2 = _tmp$3;
          if (_$2 < _bind$8) {
            const p = _bind$9[_$2];
            const _bind$10 = self.docs;
            const _bind$11 = p.doc_slot;
            if (_bind$11 < 0 || _bind$11 >= _bind$10.len) {
              $panic();
            }
            const _bind$12 = _bind$10.buf[_bind$11];
            if (_bind$12 === undefined) {
            } else {
              _M0MPB3Map3setGiRP36Gelisi10moonsearch8inverted7PostingE(m, p.doc_slot, p);
            }
            _tmp$3 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (m.size === 0) {
          return out;
        }
        _M0MPC15array5Array4pushGdE(idfs, _M0MP36Gelisi10moonsearch8inverted13InvertedIndex3idf(self, m.size));
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(term_slot_maps, m);
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let fl;
  if (field === undefined) {
    fl = "";
  } else {
    const _Some = field;
    const _f = _Some;
    fl = _M0MPC16string6String9to__lower(_f);
  }
  if (0 >= term_slot_maps.len) {
    $panic();
  }
  const _it = _M0MPB3Map5iter2GiRP36Gelisi10moonsearch8inverted7PostingE(term_slot_maps.buf[0]);
  while (true) {
    const _bind$6 = _M0MPB5Iter24nextGiRP36Gelisi10moonsearch8inverted7PostingE(_it);
    if (_bind$6 === undefined) {
      break;
    } else {
      const _Some = _bind$6;
      const _x = _Some;
      const _slot = _x._0;
      const _first_posting = _x._1;
      const _bind$7 = self.title_lengths;
      if (_slot < 0 || _slot >= _bind$7.len) {
        $panic();
      }
      const title_len = _bind$7.buf[_slot];
      const body_start = title_len + 10 | 0;
      const _bind$8 = self.body_lengths;
      if (_slot < 0 || _slot >= _bind$8.len) {
        $panic();
      }
      const body_end = body_start + _bind$8.buf[_slot] | 0;
      const pos_lists = new _M0TPB5ArrayGRPB5ArrayGiEE([], 0);
      const postings_for_doc = new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingE([], 0);
      let all_present = true;
      let _tmp$3 = 0;
      while (true) {
        const i = _tmp$3;
        if (i < term_slot_maps.len) {
          let maybe_p;
          if (i === 0) {
            maybe_p = _first_posting;
          } else {
            if (i < 0 || i >= term_slot_maps.len) {
              $panic();
            }
            maybe_p = _M0MPB3Map3getGiRP36Gelisi10moonsearch8inverted7PostingE(term_slot_maps.buf[i], _slot);
          }
          if (maybe_p === undefined) {
            all_present = false;
            break;
          } else {
            const _Some$2 = maybe_p;
            const _p = _Some$2;
            const filtered = new _M0TPB5ArrayGiE([], 0);
            const _bind$9 = _p.positions;
            const _bind$10 = _bind$9.len;
            const _bind$11 = _bind$9.buf;
            let _tmp$4 = 0;
            while (true) {
              const _ = _tmp$4;
              if (_ < _bind$10) {
                const pos = _bind$11[_];
                if (fl === "title") {
                  if (pos < title_len) {
                    _M0MPC15array5Array4pushGiE(filtered, pos);
                  }
                } else {
                  if (fl === "body") {
                    if (pos >= body_start && pos < body_end) {
                      _M0MPC15array5Array4pushGiE(filtered, pos);
                    }
                  } else {
                    _M0MPC15array5Array4pushGiE(filtered, pos);
                  }
                }
                _tmp$4 = _ + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            if (filtered.len === 0) {
              all_present = false;
              break;
            }
            _M0MPC15array5Array4pushGRPB5ArrayGdEE(pos_lists, filtered);
            _M0MPC15array5Array4pushGRPB5ArrayGdEE(postings_for_doc, _p);
          }
          _tmp$3 = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (all_present && _M0FP36Gelisi10moonsearch8inverted26matches__phrase__positions(pos_lists, slop)) {
        let score = 0;
        let _tmp$4 = 0;
        while (true) {
          const i = _tmp$4;
          if (i < postings_for_doc.len) {
            const _tmp$5 = score;
            if (i < 0 || i >= postings_for_doc.len) {
              $panic();
            }
            const _tmp$6 = postings_for_doc.buf[i];
            if (i < 0 || i >= idfs.len) {
              $panic();
            }
            score = _tmp$5 + _M0MP36Gelisi10moonsearch8inverted13InvertedIndex21score__posting__field(self, _tmp$6, idfs.buf[i], field, 0);
            _tmp$4 = i + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (score > 0) {
          _M0MPB3Map3setGiUdRPB5ArrayGsEEE(out, _slot, { _0: score * 1.25, _1: _M0MPC15array5Array4copyGRP36Gelisi10moonsearch8inverted7PostingE(ordered_terms) });
        }
      }
      continue;
    }
  }
  return out;
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex28prefix__slot__scores_2einner(self, prefix, field, model) {
  const _bind = [];
  const out = _M0MPB3Map3MapGiUdRPB5ArrayGsEEE(new _M0TPB9ArrayViewGUiUdRPB5ArrayGsEEEE(_bind, 0, 0), undefined);
  if (self.live_docs === 0) {
    return out;
  }
  const norm = _M0MPC16string6String9to__lower(_M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(prefix, undefined)));
  if (norm.length === 0) {
    return out;
  }
  let is_title_only;
  if (field === undefined) {
    is_title_only = false;
  } else {
    const _Some = field;
    const _f = _Some;
    is_title_only = _M0MPC16string6String9to__lower(_f) === "title";
  }
  if (field === undefined) {
  } else {
    const _Some = field;
    const _f = _Some;
    const fl = _M0MPC16string6String9to__lower(_f);
    if (fl === "id") {
      let _tmp = 0;
      while (true) {
        const slot = _tmp;
        if (slot < self.docs.len) {
          const _bind$2 = self.docs;
          if (slot < 0 || slot >= _bind$2.len) {
            $panic();
          }
          const _bind$3 = _bind$2.buf[slot];
          if (_bind$3 === undefined) {
          } else {
            const _Some$2 = _bind$3;
            const _doc = _Some$2;
            if (_M0MPC16string6String11has__prefix(_M0MPC16string6String9to__lower(_doc.id), new _M0TPC16string10StringView(norm, 0, norm.length))) {
              const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
              const _p = "id:";
              _string_builder.val = `${_string_builder.val}${_p}`;
              _M0MPB13StringBuilder13write__objectGsE(_string_builder, _doc.id);
              _M0FP36Gelisi10moonsearch8inverted16merge__slot__hit(out, slot, 1.5, _string_builder.val);
            }
          }
          _tmp = slot + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return out;
    }
    if (fl === "tag" || fl === "tags") {
      let _tmp = 0;
      while (true) {
        const slot = _tmp;
        if (slot < self.docs.len) {
          const _bind$2 = self.docs;
          if (slot < 0 || slot >= _bind$2.len) {
            $panic();
          }
          const _bind$3 = _bind$2.buf[slot];
          if (_bind$3 === undefined) {
          } else {
            const _Some$2 = _bind$3;
            const _doc = _Some$2;
            const _bind$4 = _doc.tags;
            const _bind$5 = _bind$4.len;
            const _bind$6 = _bind$4.buf;
            let _tmp$2 = 0;
            while (true) {
              const _ = _tmp$2;
              if (_ < _bind$5) {
                const tag = _bind$6[_];
                if (_M0MPC16string6String11has__prefix(_M0MPC16string6String9to__lower(tag), new _M0TPC16string10StringView(norm, 0, norm.length))) {
                  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
                  const _p = "tag:";
                  _string_builder.val = `${_string_builder.val}${_p}`;
                  _M0MPB13StringBuilder13write__objectGsE(_string_builder, tag);
                  _M0FP36Gelisi10moonsearch8inverted16merge__slot__hit(out, slot, 1.4, _string_builder.val);
                  break;
                }
                _tmp$2 = _ + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          }
          _tmp = slot + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return out;
    }
    let _tmp;
    const _p = "title";
    if (!(fl === _p)) {
      const _p$2 = "body";
      _tmp = !(fl === _p$2);
    } else {
      _tmp = false;
    }
    if (_tmp) {
      let _tmp$2 = 0;
      while (true) {
        const slot = _tmp$2;
        if (slot < self.docs.len) {
          const _bind$2 = self.docs;
          if (slot < 0 || slot >= _bind$2.len) {
            $panic();
          }
          const _bind$3 = _bind$2.buf[slot];
          if (_bind$3 === undefined) {
          } else {
            const _Some$2 = _bind$3;
            const _doc = _Some$2;
            const _bind$4 = _M0MPB3Map3getGssE(_doc.metadata, _f);
            if (_bind$4 === undefined) {
            } else {
              const _Some$3 = _bind$4;
              const _v = _Some$3;
              if (_M0MPC16string6String11has__prefix(_M0MPC16string6String9to__lower(_v), new _M0TPC16string10StringView(norm, 0, norm.length))) {
                const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
                _M0MPB13StringBuilder13write__objectGsE(_string_builder, _f);
                const _p$2 = ":";
                _string_builder.val = `${_string_builder.val}${_p$2}`;
                _M0MPB13StringBuilder13write__objectGsE(_string_builder, _v);
                _M0FP36Gelisi10moonsearch8inverted16merge__slot__hit(out, slot, 1.4, _string_builder.val);
              }
            }
          }
          _tmp$2 = slot + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return out;
    }
  }
  const _it = _M0MPB3Map5iter2GssE(self.postings);
  while (true) {
    const _bind$2 = _M0MPB5Iter24nextGssE(_it);
    if (_bind$2 === undefined) {
      break;
    } else {
      const _Some = _bind$2;
      const _x = _Some;
      const _vocab_term = _x._0;
      const _list = _x._1;
      if (_M0MPC16string6String11has__prefix(_vocab_term, new _M0TPC16string10StringView(norm, 0, norm.length))) {
        const df = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex8live__df(self, _vocab_term);
        if (df === 0) {
          continue;
        }
        const idf = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex3idf(self, df);
        const _bind$3 = _list.len;
        const _bind$4 = _list.buf;
        let _tmp = 0;
        while (true) {
          const _ = _tmp;
          if (_ < _bind$3) {
            const p = _bind$4[_];
            _L: {
              const _bind$5 = self.docs;
              const _bind$6 = p.doc_slot;
              if (_bind$6 < 0 || _bind$6 >= _bind$5.len) {
                $panic();
              }
              const _bind$7 = _bind$5.buf[_bind$6];
              if (_bind$7 === undefined) {
              } else {
                const _Some$2 = _bind$7;
                const _doc = _Some$2;
                if (is_title_only && !_M0FP36Gelisi10moonsearch8inverted21doc__title__has__term(self.tokenizer, _doc, _vocab_term)) {
                  break _L;
                }
                const s = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex21score__posting__field(self, p, idf, field, model);
                if (s > 0) {
                  _M0FP36Gelisi10moonsearch8inverted16merge__slot__hit(out, p.doc_slot, s, _vocab_term);
                }
              }
              break _L;
            }
            _tmp = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      continue;
    }
  }
  return out;
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex27fuzzy__slot__scores_2einner(self, raw_term, field, max_edits) {
  const _bind = [];
  const out = _M0MPB3Map3MapGiUdRPB5ArrayGsEEE(new _M0TPB9ArrayViewGUiUdRPB5ArrayGsEEEE(_bind, 0, 0), undefined);
  if (self.live_docs === 0) {
    return out;
  }
  const q_terms = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer5terms(self.tokenizer, raw_term);
  if (q_terms.len === 0) {
    return out;
  }
  let is_title_only;
  if (field === undefined) {
    is_title_only = false;
  } else {
    const _Some = field;
    const _f = _Some;
    is_title_only = _M0MPC16string6String9to__lower(_f) === "title";
  }
  const _bind$2 = q_terms.len;
  const _bind$3 = q_terms.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const qt = _bind$3[_];
      const _it = _M0MPB3Map5iter2GssE(self.postings);
      while (true) {
        const _bind$4 = _M0MPB5Iter24nextGssE(_it);
        if (_bind$4 === undefined) {
          break;
        } else {
          const _Some = _bind$4;
          const _x = _Some;
          const _vocab_term = _x._0;
          const _list = _x._1;
          const allowed = qt.length <= 2 ? 0 : max_edits;
          const _bind$5 = _M0FP36Gelisi10moonsearch8inverted24fuzzy__distance__bounded(qt, _vocab_term, allowed);
          if (_bind$5 === undefined) {
          } else {
            const _Some$2 = _bind$5;
            const _dist = _Some$2;
            const df = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex8live__df(self, _vocab_term);
            if (df === 0) {
              continue;
            }
            const idf = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex3idf(self, df);
            const decay = 1 / (1 + (_dist + 0) * 0.65);
            const _bind$6 = _list.len;
            const _bind$7 = _list.buf;
            let _tmp$2 = 0;
            while (true) {
              const _$2 = _tmp$2;
              if (_$2 < _bind$6) {
                const p = _bind$7[_$2];
                _L: {
                  const _bind$8 = self.docs;
                  const _bind$9 = p.doc_slot;
                  if (_bind$9 < 0 || _bind$9 >= _bind$8.len) {
                    $panic();
                  }
                  const _bind$10 = _bind$8.buf[_bind$9];
                  if (_bind$10 === undefined) {
                  } else {
                    const _Some$3 = _bind$10;
                    const _doc = _Some$3;
                    if (is_title_only && !_M0FP36Gelisi10moonsearch8inverted21doc__title__has__term(self.tokenizer, _doc, _vocab_term)) {
                      break _L;
                    }
                    const s = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex21score__posting__field(self, p, idf, field, 0) * decay;
                    if (s > 0) {
                      _M0FP36Gelisi10moonsearch8inverted16merge__slot__hit(out, p.doc_slot, s, _vocab_term);
                    }
                  }
                  break _L;
                }
                _tmp$2 = _$2 + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          }
          continue;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0MP36Gelisi10moonsearch8inverted13InvertedIndex32hits__from__slot__scores_2einner(self, scores, limit) {
  const hits = new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
  const _it = _M0MPB3Map5iter2GiUdRPB5ArrayGsEEE(scores);
  while (true) {
    const _bind = _M0MPB5Iter24nextGiUdRPB5ArrayGsEEE(_it);
    if (_bind === undefined) {
      break;
    } else {
      const _Some = _bind;
      const _x = _Some;
      const _slot = _x._0;
      const _pair = _x._1;
      const _bind$2 = self.docs;
      if (_slot < 0 || _slot >= _bind$2.len) {
        $panic();
      }
      const _bind$3 = _bind$2.buf[_slot];
      if (_bind$3 === undefined) {
      } else {
        const _Some$2 = _bind$3;
        const _doc = _Some$2;
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(hits, new _M0TP36Gelisi10moonsearch8inverted9SearchHit(_doc.id, _pair._0, _pair._1));
      }
      continue;
    }
  }
  return _M0FP36Gelisi10moonsearch8inverted25sort__and__truncate__hits(hits, limit);
}
function _M0FP36Gelisi10moonsearch6vector12l1__distance(a, b) {
  const n = a.len < b.len ? a.len : b.len;
  let acc = 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < n) {
      const _tmp$2 = acc;
      if (i < 0 || i >= a.len) {
        $panic();
      }
      const _tmp$3 = a.buf[i];
      if (i < 0 || i >= b.len) {
        $panic();
      }
      acc = _tmp$2 + Math.abs(_tmp$3 - b.buf[i]);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return acc;
}
function _M0FP36Gelisi10moonsearch6vector16l2__distance__sq(a, b) {
  const n = a.len < b.len ? a.len : b.len;
  let acc = 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < n) {
      if (i < 0 || i >= a.len) {
        $panic();
      }
      const _tmp$2 = a.buf[i];
      if (i < 0 || i >= b.len) {
        $panic();
      }
      const d = _tmp$2 - b.buf[i];
      acc = acc + d * d;
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return acc;
}
function _M0FP36Gelisi10moonsearch6vector12l2__distance(a, b) {
  return Math.sqrt(_M0FP36Gelisi10moonsearch6vector16l2__distance__sq(a, b));
}
function _M0FP36Gelisi10moonsearch6vector8l2__norm(v) {
  let acc = 0;
  const _bind = v.len;
  const _bind$2 = v.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const x = _bind$2[_];
      acc = acc + x * x;
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return Math.sqrt(acc);
}
function _M0FP36Gelisi10moonsearch6vector9normalize(v) {
  const norm = _M0FP36Gelisi10moonsearch6vector8l2__norm(v);
  const out = _M0MPC15array5Array4makeGdE(v.len, 0);
  if (norm <= 1e-12) {
    return out;
  }
  const inv = 1 / norm;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < v.len) {
      if (i < 0 || i >= v.len) {
        $panic();
      }
      const _bind = v.buf[i] * inv;
      if (i < 0 || i >= out.len) {
        $panic();
      }
      out.buf[i] = _bind;
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP36Gelisi10moonsearch6vector24distance__to__similarity(dist, metric) {
  _L: {
    switch (metric) {
      case 0: {
        return 1 - dist;
      }
      case 1: {
        return -dist;
      }
      case 2: {
        break _L;
      }
      default: {
        break _L;
      }
    }
  }
  return 1 / (1 + (dist < 0 ? 0 : dist));
}
function _M0FP36Gelisi10moonsearch6vector33sort__and__truncate__vector__hits(hits, k) {
  _M0MPC15array5Array8sort__byGUiiEE(hits, (a, b) => a.distance < b.distance ? -1 : a.distance > b.distance ? 1 : _M0IPC16string6StringPB7Compare7compare(a.id, b.id));
  if (k > 0 && hits.len > k) {
    const out = new _M0TPB5ArrayGRP36Gelisi10moonsearch6vector9VectorHitE([], 0);
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < k) {
        if (i < 0 || i >= hits.len) {
          $panic();
        }
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, hits.buf[i]);
        _tmp = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return out;
  } else {
    return hits;
  }
}
function _M0FP36Gelisi10moonsearch6vector3dot(a, b) {
  const n = a.len < b.len ? a.len : b.len;
  let acc = 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < n) {
      const _tmp$2 = acc;
      if (i < 0 || i >= a.len) {
        $panic();
      }
      const _tmp$3 = a.buf[i];
      if (i < 0 || i >= b.len) {
        $panic();
      }
      acc = _tmp$2 + _tmp$3 * b.buf[i];
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return acc;
}
function _M0FP36Gelisi10moonsearch6vector18cosine__similarity(a, b) {
  const n = a.len < b.len ? a.len : b.len;
  let ab = 0;
  let aa = 0;
  let bb = 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < n) {
      if (i < 0 || i >= a.len) {
        $panic();
      }
      const x = a.buf[i];
      if (i < 0 || i >= b.len) {
        $panic();
      }
      const y = b.buf[i];
      ab = ab + x * y;
      aa = aa + x * x;
      bb = bb + y * y;
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const denom = Math.sqrt(aa * bb);
  if (denom <= 1e-12) {
    return 0;
  } else {
    const c = ab / denom;
    return c > 1 ? 1 : c < -1 ? -1 : c;
  }
}
function _M0MP36Gelisi10moonsearch6vector9HnswIndex11new_2einner(config) {
  const init_seed = BigInt.asUintN(64, config.seed) === BigInt.asUintN(64, 0n) ? 11400714819323198485n : config.seed;
  const _tmp = new _M0TPB5ArrayGsE([], 0);
  const _tmp$2 = new _M0TPB5ArrayGRPB5ArrayGdEE([], 0);
  const _tmp$3 = new _M0TPB5ArrayGbE([], 0);
  const _bind = [];
  return new _M0TP36Gelisi10moonsearch6vector9HnswIndex(config, _tmp, _tmp$2, _tmp$3, _M0MPB3Map3MapGsiE(new _M0TPB9ArrayViewGUsiEE(_bind, 0, 0), undefined), new _M0TPB5ArrayGRPB5ArrayGRPB5ArrayGiEEE([], 0), -1, -1, 0, init_seed);
}
function _M0MP36Gelisi10moonsearch6vector9HnswIndex11get__vector(self, id) {
  const _bind = _M0MPB3Map3getGsiE(self.id_to_slot, id);
  if (_bind === undefined) {
    return undefined;
  } else {
    const _Some = _bind;
    const _slot = _Some;
    const _bind$2 = self.deleted;
    if (_slot < 0 || _slot >= _bind$2.len) {
      $panic();
    }
    if (_bind$2.buf[_slot]) {
      return undefined;
    } else {
      const _bind$3 = self.vectors;
      if (_slot < 0 || _slot >= _bind$3.len) {
        $panic();
      }
      return _bind$3.buf[_slot];
    }
  }
}
function _M0MP36Gelisi10moonsearch6vector9HnswIndex13live__entries(self) {
  const out = new _M0TPB5ArrayGUsRPB5ArrayGdEEE([], 0);
  let _tmp = 0;
  while (true) {
    const slot = _tmp;
    if (slot < self.ids.len) {
      const _bind = self.deleted;
      if (slot < 0 || slot >= _bind.len) {
        $panic();
      }
      if (!_bind.buf[slot]) {
        const _bind$2 = self.ids;
        if (slot < 0 || slot >= _bind$2.len) {
          $panic();
        }
        const _tmp$2 = _bind$2.buf[slot];
        const _bind$3 = self.vectors;
        if (slot < 0 || slot >= _bind$3.len) {
          $panic();
        }
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, { _0: _tmp$2, _1: _bind$3.buf[slot] });
      }
      _tmp = slot + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0MP36Gelisi10moonsearch6vector9HnswIndex9next__u64(self) {
  let x = self.rng_state;
  x = BigInt.asUintN(64, x ^ BigInt.asUintN(64, x << BigInt(13 & 63)));
  x = BigInt.asUintN(64, x ^ BigInt.asUintN(64, BigInt.asUintN(64, x) >> BigInt(7 & 63)));
  x = BigInt.asUintN(64, x ^ BigInt.asUintN(64, x << BigInt(17 & 63)));
  self.rng_state = x;
  return x;
}
function _M0MP36Gelisi10moonsearch6vector9HnswIndex13random__level(self) {
  const bits = BigInt.asUintN(64, BigInt.asUintN(64, _M0MP36Gelisi10moonsearch6vector9HnswIndex9next__u64(self)) >> BigInt(11 & 63));
  const u = ($f64_convert_i64_u(BigInt.asUintN(64, bits)) + 1) / 9007199254740992;
  const m_f = self.config.m > 2 ? self.config.m + 0 : 2;
  const inv_ln_m = 1 / _M0FPC14math2ln(m_f);
  const lvl = _M0MPC16double6Double7to__int(_M0MPC16double6Double5floor(-_M0FPC14math2ln(u) * inv_ln_m));
  return lvl < 0 ? 0 : lvl > 16 ? 16 : lvl;
}
function _M0MP36Gelisi10moonsearch6vector9HnswIndex9prep__vec(self, v) {
  const _bind = self.config.metric;
  if (_bind === 0) {
    return _M0FP36Gelisi10moonsearch6vector9normalize(v);
  } else {
    return _M0MPC15array5Array4copyGdE(v);
  }
}
function _M0MP36Gelisi10moonsearch6vector9HnswIndex14dist__to__slot(self, query_prepped, slot) {
  const _bind = self.vectors;
  if (slot < 0 || slot >= _bind.len) {
    $panic();
  }
  const target = _bind.buf[slot];
  const _bind$2 = self.config.metric;
  switch (_bind$2) {
    case 0: {
      return 1 - _M0FP36Gelisi10moonsearch6vector3dot(query_prepped, target);
    }
    case 1: {
      return -_M0FP36Gelisi10moonsearch6vector3dot(query_prepped, target);
    }
    case 2: {
      return _M0FP36Gelisi10moonsearch6vector12l2__distance(query_prepped, target);
    }
    default: {
      return _M0FP36Gelisi10moonsearch6vector12l1__distance(query_prepped, target);
    }
  }
}
function _M0FP36Gelisi10moonsearch6vector20insert__sorted__pair(arr, slot, dist, max_len) {
  _M0MPC15array5Array4pushGRPB5ArrayGdEE(arr, { _0: slot, _1: dist });
  let j = arr.len - 1 | 0;
  while (true) {
    let _tmp;
    if (j > 0) {
      const _bind = j;
      if (_bind < 0 || _bind >= arr.len) {
        $panic();
      }
      const _tmp$2 = arr.buf[_bind]._1;
      const _bind$2 = j - 1 | 0;
      if (_bind$2 < 0 || _bind$2 >= arr.len) {
        $panic();
      }
      _tmp = _tmp$2 < arr.buf[_bind$2]._1;
    } else {
      _tmp = false;
    }
    if (_tmp) {
      const _bind = j - 1 | 0;
      if (_bind < 0 || _bind >= arr.len) {
        $panic();
      }
      const tmp = arr.buf[_bind];
      const _bind$2 = j - 1 | 0;
      const _bind$3 = j;
      if (_bind$3 < 0 || _bind$3 >= arr.len) {
        $panic();
      }
      const _bind$4 = arr.buf[_bind$3];
      if (_bind$2 < 0 || _bind$2 >= arr.len) {
        $panic();
      }
      arr.buf[_bind$2] = _bind$4;
      const _bind$5 = j;
      if (_bind$5 < 0 || _bind$5 >= arr.len) {
        $panic();
      }
      arr.buf[_bind$5] = tmp;
      j = j - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (max_len > 0 && arr.len > max_len) {
    _M0MPC15array5Array3popGUisEE(arr);
    return;
  } else {
    return;
  }
}
function _M0MP36Gelisi10moonsearch6vector9HnswIndex22greedy__descent__layer(self, query, ep, layer) {
  let curr = ep;
  let curr_d = _M0MP36Gelisi10moonsearch6vector9HnswIndex14dist__to__slot(self, query, curr);
  let improved = true;
  while (true) {
    if (improved) {
      improved = false;
      const _bind = self.neighbors;
      const _bind$2 = curr;
      if (_bind$2 < 0 || _bind$2 >= _bind.len) {
        $panic();
      }
      if (layer < _bind.buf[_bind$2].len) {
        const _bind$3 = self.neighbors;
        const _bind$4 = curr;
        if (_bind$4 < 0 || _bind$4 >= _bind$3.len) {
          $panic();
        }
        const _bind$5 = _bind$3.buf[_bind$4];
        if (layer < 0 || layer >= _bind$5.len) {
          $panic();
        }
        const _bind$6 = _bind$5.buf[layer];
        const _bind$7 = _bind$6.len;
        const _bind$8 = _bind$6.buf;
        let _tmp = 0;
        while (true) {
          const _ = _tmp;
          if (_ < _bind$7) {
            const nb = _bind$8[_];
            const d = _M0MP36Gelisi10moonsearch6vector9HnswIndex14dist__to__slot(self, query, nb);
            if (d < curr_d) {
              curr = nb;
              curr_d = d;
              improved = true;
            }
            _tmp = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return { _0: curr, _1: curr_d };
}
function _M0MP36Gelisi10moonsearch6vector9HnswIndex13search__layer(self, query, ep, ef, layer) {
  const _bind = [];
  const visited = _M0MPB3Map3MapGibE(new _M0TPB9ArrayViewGUibEE(_bind, 0, 0), undefined);
  const ep_d = _M0MP36Gelisi10moonsearch6vector9HnswIndex14dist__to__slot(self, query, ep);
  _M0MPB3Map3setGibE(visited, ep, true);
  const candidates = new _M0TPB5ArrayGUidEE([{ _0: ep, _1: ep_d }], 1);
  const results = new _M0TPB5ArrayGUidEE([{ _0: ep, _1: ep_d }], 1);
  while (true) {
    if (!(candidates.len === 0)) {
      const curr = _M0MPC15array5Array6removeGUidEE(candidates, 0);
      const _bind$2 = results.len - 1 | 0;
      if (_bind$2 < 0 || _bind$2 >= results.len) {
        $panic();
      }
      const worst_d = results.buf[_bind$2]._1;
      if (curr._1 > worst_d && results.len >= ef) {
        break;
      }
      const _bind$3 = self.neighbors;
      const _bind$4 = curr._0;
      if (_bind$4 < 0 || _bind$4 >= _bind$3.len) {
        $panic();
      }
      if (layer < _bind$3.buf[_bind$4].len) {
        const _bind$5 = self.neighbors;
        const _bind$6 = curr._0;
        if (_bind$6 < 0 || _bind$6 >= _bind$5.len) {
          $panic();
        }
        const _bind$7 = _bind$5.buf[_bind$6];
        if (layer < 0 || layer >= _bind$7.len) {
          $panic();
        }
        const _bind$8 = _bind$7.buf[layer];
        const _bind$9 = _bind$8.len;
        const _bind$10 = _bind$8.buf;
        let _tmp = 0;
        while (true) {
          const _ = _tmp;
          if (_ < _bind$9) {
            const nb = _bind$10[_];
            _L: {
              const _bind$11 = _M0MPB3Map3getGibE(visited, nb);
              if (_bind$11 === -1) {
              } else {
                break _L;
              }
              _M0MPB3Map3setGibE(visited, nb, true);
              const d = _M0MP36Gelisi10moonsearch6vector9HnswIndex14dist__to__slot(self, query, nb);
              const _bind$12 = results.len - 1 | 0;
              if (_bind$12 < 0 || _bind$12 >= results.len) {
                $panic();
              }
              const cur_worst = results.buf[_bind$12]._1;
              if (results.len < ef || d < cur_worst) {
                _M0FP36Gelisi10moonsearch6vector20insert__sorted__pair(candidates, nb, d, 0);
                _M0FP36Gelisi10moonsearch6vector20insert__sorted__pair(results, nb, d, ef);
              }
              break _L;
            }
            _tmp = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return results;
}
function _M0MP36Gelisi10moonsearch6vector9HnswIndex6remove(self, id) {
  const _bind = _M0MPB3Map3getGsiE(self.id_to_slot, id);
  if (_bind === undefined) {
    return false;
  } else {
    const _Some = _bind;
    const _slot = _Some;
    const _bind$2 = self.deleted;
    if (_slot < 0 || _slot >= _bind$2.len) {
      $panic();
    }
    if (!_bind$2.buf[_slot]) {
      const _bind$3 = self.deleted;
      if (_slot < 0 || _slot >= _bind$3.len) {
        $panic();
      }
      _bind$3.buf[_slot] = true;
      _M0MPB3Map6removeGsiE(self.id_to_slot, id);
      self.live_count = self.live_count - 1 | 0;
      return true;
    } else {
      return false;
    }
  }
}
function _M0MP36Gelisi10moonsearch6vector9HnswIndex6upsert(self, id, vector) {
  _M0MP36Gelisi10moonsearch6vector9HnswIndex6remove(self, id);
  const prepped = _M0MP36Gelisi10moonsearch6vector9HnswIndex9prep__vec(self, vector);
  const slot = self.ids.len;
  const level = _M0MP36Gelisi10moonsearch6vector9HnswIndex13random__level(self);
  const node_layers = new _M0TPB5ArrayGRPB5ArrayGiEE([], 0);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i <= level) {
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(node_layers, new _M0TPB5ArrayGiE([], 0));
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGRPB5ArrayGdEE(self.ids, id);
  _M0MPC15array5Array4pushGRPB5ArrayGdEE(self.vectors, prepped);
  _M0MPC15array5Array4pushGbE(self.deleted, false);
  _M0MPB3Map3setGsiE(self.id_to_slot, id, slot);
  _M0MPC15array5Array4pushGRPB5ArrayGdEE(self.neighbors, node_layers);
  self.live_count = self.live_count + 1 | 0;
  if (self.entry_point < 0) {
    self.entry_point = slot;
    self.max_level = level;
    return undefined;
  }
  let curr_ep = self.entry_point;
  const top_lvl = self.max_level;
  let l = top_lvl;
  while (true) {
    if (l > level) {
      const _bind = _M0MP36Gelisi10moonsearch6vector9HnswIndex22greedy__descent__layer(self, prepped, curr_ep, l);
      const _next_ep = _bind._0;
      curr_ep = _next_ep;
      l = l - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const start_l = level < top_lvl ? level : top_lvl;
  let layer = start_l;
  while (true) {
    if (layer >= 0) {
      const candidates = _M0MP36Gelisi10moonsearch6vector9HnswIndex13search__layer(self, prepped, curr_ep, self.config.ef_construction, layer);
      if (!(candidates.len === 0)) {
        if (0 >= candidates.len) {
          $panic();
        }
        curr_ep = candidates.buf[0]._0;
      }
      const m_cap = layer === 0 ? self.config.m_max0 : self.config.m;
      const selected = new _M0TPB5ArrayGiE([], 0);
      const _bind = candidates.len;
      const _bind$2 = candidates.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind) {
          const pair = _bind$2[_];
          _L: {
            if (pair._0 === slot) {
              break _L;
            }
            _M0MPC15array5Array4pushGiE(selected, pair._0);
            if (selected.len >= m_cap) {
              break;
            }
            break _L;
          }
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$3 = self.neighbors;
      if (slot < 0 || slot >= _bind$3.len) {
        $panic();
      }
      const _bind$4 = _bind$3.buf[slot];
      const _bind$5 = layer;
      if (_bind$5 < 0 || _bind$5 >= _bind$4.len) {
        $panic();
      }
      _bind$4.buf[_bind$5] = selected;
      const _bind$6 = selected.len;
      const _bind$7 = selected.buf;
      let _tmp$3 = 0;
      while (true) {
        const _ = _tmp$3;
        if (_ < _bind$6) {
          const nb = _bind$7[_];
          _L: {
            const _tmp$4 = layer;
            const _bind$8 = self.neighbors;
            if (nb < 0 || nb >= _bind$8.len) {
              $panic();
            }
            if (_tmp$4 >= _bind$8.buf[nb].len) {
              break _L;
            }
            const _bind$9 = self.neighbors;
            if (nb < 0 || nb >= _bind$9.len) {
              $panic();
            }
            const _bind$10 = _bind$9.buf[nb];
            const _bind$11 = layer;
            if (_bind$11 < 0 || _bind$11 >= _bind$10.len) {
              $panic();
            }
            const nb_list = _bind$10.buf[_bind$11];
            if (!_M0MPC15array5Array8containsGiE(nb_list, slot)) {
              _M0MPC15array5Array4pushGiE(nb_list, slot);
            }
            if (nb_list.len > m_cap) {
              const _bind$12 = self.vectors;
              if (nb < 0 || nb >= _bind$12.len) {
                $panic();
              }
              const nb_vec = _bind$12.buf[nb];
              const scored = new _M0TPB5ArrayGUidEE([], 0);
              const _bind$13 = nb_list.len;
              const _bind$14 = nb_list.buf;
              let _tmp$5 = 0;
              while (true) {
                const _$2 = _tmp$5;
                if (_$2 < _bind$13) {
                  const other = _bind$14[_$2];
                  _M0MPC15array5Array4pushGRPB5ArrayGdEE(scored, { _0: other, _1: _M0MP36Gelisi10moonsearch6vector9HnswIndex14dist__to__slot(self, nb_vec, other) });
                  _tmp$5 = _$2 + 1 | 0;
                  continue;
                } else {
                  break;
                }
              }
              _M0MPC15array5Array8sort__byGUiiEE(scored, (a, b) => a._1 < b._1 ? -1 : a._1 > b._1 ? 1 : a._0 - b._0 | 0);
              const pruned = new _M0TPB5ArrayGiE([], 0);
              let _tmp$6 = 0;
              while (true) {
                const i = _tmp$6;
                if (i < m_cap && i < scored.len) {
                  if (i < 0 || i >= scored.len) {
                    $panic();
                  }
                  _M0MPC15array5Array4pushGiE(pruned, scored.buf[i]._0);
                  _tmp$6 = i + 1 | 0;
                  continue;
                } else {
                  break;
                }
              }
              const _bind$15 = self.neighbors;
              if (nb < 0 || nb >= _bind$15.len) {
                $panic();
              }
              const _bind$16 = _bind$15.buf[nb];
              const _bind$17 = layer;
              if (_bind$17 < 0 || _bind$17 >= _bind$16.len) {
                $panic();
              }
              _bind$16.buf[_bind$17] = pruned;
            }
            break _L;
          }
          _tmp$3 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      layer = layer - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (level > self.max_level) {
    self.entry_point = slot;
    self.max_level = level;
    return;
  } else {
    return;
  }
}
function _M0MP36Gelisi10moonsearch6vector9HnswIndex14search_2einner(self, query, k, ef) {
  if (self.live_count === 0 || (self.entry_point < 0 || k <= 0)) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch6vector9VectorHitE([], 0);
  }
  const q = _M0MP36Gelisi10moonsearch6vector9HnswIndex9prep__vec(self, query);
  let curr_ep = self.entry_point;
  let l = self.max_level;
  while (true) {
    if (l > 0) {
      const _bind = _M0MP36Gelisi10moonsearch6vector9HnswIndex22greedy__descent__layer(self, q, curr_ep, l);
      const _next_ep = _bind._0;
      curr_ep = _next_ep;
      l = l - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const eff_ef_base = ef > 0 ? ef : self.config.ef_search;
  const dead_count = self.ids.len - self.live_count | 0;
  const min_ef = k + dead_count | 0;
  const eff_ef = eff_ef_base > min_ef ? eff_ef_base : min_ef;
  const cands = _M0MP36Gelisi10moonsearch6vector9HnswIndex13search__layer(self, q, curr_ep, eff_ef, 0);
  const hits = new _M0TPB5ArrayGRP36Gelisi10moonsearch6vector9VectorHitE([], 0);
  const _bind = cands.len;
  const _bind$2 = cands.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const pair = _bind$2[_];
      const _bind$3 = self.deleted;
      const _bind$4 = pair._0;
      if (_bind$4 < 0 || _bind$4 >= _bind$3.len) {
        $panic();
      }
      if (!_bind$3.buf[_bind$4]) {
        const _bind$5 = self.ids;
        const _bind$6 = pair._0;
        if (_bind$6 < 0 || _bind$6 >= _bind$5.len) {
          $panic();
        }
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(hits, new _M0TP36Gelisi10moonsearch6vector9VectorHit(_bind$5.buf[_bind$6], _M0FP36Gelisi10moonsearch6vector24distance__to__similarity(pair._1, self.config.metric), pair._1));
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FP36Gelisi10moonsearch6vector33sort__and__truncate__vector__hits(hits, k);
}
function _M0MP36Gelisi10moonsearch6vector12HashEmbedder11new_2einner(dim, tokenizer) {
  const eff_dim = dim < 16 ? 16 : dim;
  return new _M0TP36Gelisi10moonsearch6vector12HashEmbedder(eff_dim, tokenizer);
}
function _M0FP36Gelisi10moonsearch6vector9fnv1a__64(s, salt) {
  let h = BigInt.asUintN(64, 14695981039346656037n ^ salt);
  const _bind = s.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = s.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = s.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p = _bind$2;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p;
          break _L;
        }
      }
      const _p = _decoded_char;
      const code = BigInt.asUintN(64, BigInt(_p));
      h = BigInt.asUintN(64, BigInt.asUintN(64, h ^ BigInt.asUintN(64, code & 255n)) * 1099511628211n);
      const hi = BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, code) >> BigInt(8 & 63)) & 255n);
      if (BigInt.asUintN(64, hi) !== BigInt.asUintN(64, 0n)) {
        h = BigInt.asUintN(64, BigInt.asUintN(64, h ^ hi) * 1099511628211n);
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return h;
}
function _M0FP36Gelisi10moonsearch6vector20add__hashed__feature(vec, dim, feature, weight) {
  const h1 = _M0FP36Gelisi10moonsearch6vector9fnv1a__64(feature, 11936128518282651045n);
  const h2 = _M0FP36Gelisi10moonsearch6vector9fnv1a__64(feature, 6510615555426900570n);
  const _tmp = BigInt.asUintN(64, BigInt(dim));
  if (_tmp === 0n) {
    $panic();
  }
  const bucket = Number(BigInt.asIntN(32, BigInt.asUintN(64, BigInt.asUintN(64, h1) % BigInt.asUintN(64, _tmp)))) | 0;
  const sign = BigInt.asUintN(64, BigInt.asUintN(64, h2 & 1n)) === BigInt.asUintN(64, 0n) ? 1 : -1;
  if (bucket < 0 || bucket >= vec.len) {
    $panic();
  }
  const _bind = vec.buf[bucket] + sign * weight;
  if (bucket < 0 || bucket >= vec.len) {
    $panic();
  }
  vec.buf[bucket] = _bind;
}
function _M0FP36Gelisi10moonsearch6vector26accumulate__text__features(embedder, vec, text, field_weight) {
  const tokens = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer8tokenize(embedder.tokenizer, text);
  const _bind = tokens.len;
  const _bind$2 = tokens.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const tok = _bind$2[_];
      const t = tok.text;
      const base_w = tok.is_cjk ? (t.length >= 2 ? 1.6 * field_weight : 0.9 * field_weight) : 1.5 * field_weight;
      _M0FP36Gelisi10moonsearch6vector20add__hashed__feature(vec, embedder.dim, `T:${t}`, base_w);
      if (!tok.is_cjk) {
        const chars = _M0MPC16string6String9to__array(t);
        if (chars.len >= 3) {
          const padded = new _M0TPB5ArrayGcE([60], 1);
          const _bind$3 = chars.len;
          const _bind$4 = chars.buf;
          let _tmp$2 = 0;
          while (true) {
            const _$2 = _tmp$2;
            if (_$2 < _bind$3) {
              const ch = _bind$4[_$2];
              _M0MPC15array5Array4pushGcE(padded, ch);
              _tmp$2 = _$2 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          _M0MPC15array5Array4pushGcE(padded, 62);
          let _tmp$3 = 0;
          while (true) {
            const i = _tmp$3;
            if ((i + 2 | 0) < padded.len) {
              const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
              _M0IPB13StringBuilderPB6Logger11write__char(sb, 71);
              _M0IPB13StringBuilderPB6Logger11write__char(sb, 58);
              if (i < 0 || i >= padded.len) {
                $panic();
              }
              _M0IPB13StringBuilderPB6Logger11write__char(sb, padded.buf[i]);
              const _bind$5 = i + 1 | 0;
              if (_bind$5 < 0 || _bind$5 >= padded.len) {
                $panic();
              }
              _M0IPB13StringBuilderPB6Logger11write__char(sb, padded.buf[_bind$5]);
              const _bind$6 = i + 2 | 0;
              if (_bind$6 < 0 || _bind$6 >= padded.len) {
                $panic();
              }
              _M0IPB13StringBuilderPB6Logger11write__char(sb, padded.buf[_bind$6]);
              _M0FP36Gelisi10moonsearch6vector20add__hashed__feature(vec, embedder.dim, sb.val, 0.7 * field_weight);
              _tmp$3 = i + 1 | 0;
              continue;
            } else {
              break;
            }
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0MP36Gelisi10moonsearch6vector12HashEmbedder5embed(self, text) {
  const vec = _M0MPC15array5Array4makeGdE(self.dim, 0);
  _M0FP36Gelisi10moonsearch6vector26accumulate__text__features(self, vec, text, 1);
  return _M0FP36Gelisi10moonsearch6vector9normalize(vec);
}
function _M0MP36Gelisi10moonsearch6vector12HashEmbedder23embed__document_2einner(self, title, body, tags) {
  const vec = _M0MPC15array5Array4makeGdE(self.dim, 0);
  _M0FP36Gelisi10moonsearch6vector26accumulate__text__features(self, vec, title, 2);
  _M0FP36Gelisi10moonsearch6vector26accumulate__text__features(self, vec, body, 1);
  const _bind = tags.len;
  const _bind$2 = tags.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const tag = _bind$2[_];
      _M0FP36Gelisi10moonsearch6vector26accumulate__text__features(self, vec, tag, 1.8);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FP36Gelisi10moonsearch6vector9normalize(vec);
}
function _M0FP36Gelisi10moonsearch5codec14encode__varint(buf, value) {
  let v = value;
  while (true) {
    const low = Number(BigInt.asIntN(32, BigInt.asUintN(64, v & 127n))) | 0;
    v = BigInt.asUintN(64, BigInt.asUintN(64, v) >> BigInt(7 & 63));
    if (BigInt.asUintN(64, v) === BigInt.asUintN(64, 0n)) {
      _M0MPC15array5Array4pushGyE(buf, low & 255);
      return;
    } else {
      _M0MPC15array5Array4pushGyE(buf, (low | 128) & 255);
    }
    continue;
  }
}
function _M0FP36Gelisi10moonsearch5codec14decode__varint(bytes, offset) {
  const n = bytes.len;
  let pos = offset;
  let shift = 0;
  let result = 0n;
  while (true) {
    if (pos >= n) {
      return new _M0DTPB6ResultGUmiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError14TruncatedInput__);
    }
    const _bind = pos;
    if (_bind < 0 || _bind >= bytes.len) {
      $panic();
    }
    const b = bytes.buf[_bind];
    pos = pos + 1 | 0;
    if (shift >= 64) {
      return new _M0DTPB6ResultGUmiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError15MalformedVarint__);
    }
    const _tmp = result;
    const _p = b & 127;
    result = BigInt.asUintN(64, _tmp | BigInt.asUintN(64, BigInt.asUintN(64, BigInt(_p)) << BigInt(shift & 63)));
    if ((b & 128) === 0) {
      return new _M0DTPB6ResultGUmiERP36Gelisi10moonsearch5codec10CodecErrorE2Ok({ _0: result, _1: pos });
    }
    shift = shift + 7 | 0;
    continue;
  }
}
function _M0FP36Gelisi10moonsearch5codec19encode__delta__ints(buf, values) {
  const _p = values.len;
  _M0FP36Gelisi10moonsearch5codec14encode__varint(buf, BigInt.asUintN(64, BigInt(_p)));
  let prev = 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < values.len) {
      if (i < 0 || i >= values.len) {
        $panic();
      }
      const cur = values.buf[i];
      const delta = i === 0 ? cur : cur - prev | 0;
      const _p$2 = delta < 0 ? 0 : delta;
      _M0FP36Gelisi10moonsearch5codec14encode__varint(buf, BigInt.asUintN(64, BigInt(_p$2)));
      prev = cur;
      _tmp = i + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP36Gelisi10moonsearch5codec14encode__string(buf, s) {
  const utf8 = new _M0TPB5ArrayGyE(new Uint8Array([]), 0);
  const _bind = s.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = s.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = s.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p = _bind$2;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p;
          break _L;
        }
      }
      const cp = _decoded_char;
      if (cp <= 127) {
        _M0MPC15array5Array4pushGyE(utf8, cp & 255);
      } else {
        if (cp <= 2047) {
          _M0MPC15array5Array4pushGyE(utf8, (192 | cp >> 6) & 255);
          _M0MPC15array5Array4pushGyE(utf8, (128 | cp & 63) & 255);
        } else {
          if (cp <= 65535) {
            _M0MPC15array5Array4pushGyE(utf8, (224 | cp >> 12) & 255);
            _M0MPC15array5Array4pushGyE(utf8, (128 | cp >> 6 & 63) & 255);
            _M0MPC15array5Array4pushGyE(utf8, (128 | cp & 63) & 255);
          } else {
            _M0MPC15array5Array4pushGyE(utf8, (240 | cp >> 18) & 255);
            _M0MPC15array5Array4pushGyE(utf8, (128 | cp >> 12 & 63) & 255);
            _M0MPC15array5Array4pushGyE(utf8, (128 | cp >> 6 & 63) & 255);
            _M0MPC15array5Array4pushGyE(utf8, (128 | cp & 63) & 255);
          }
        }
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  const _p = utf8.len;
  _M0FP36Gelisi10moonsearch5codec14encode__varint(buf, BigInt.asUintN(64, BigInt(_p)));
  const _bind$2 = utf8.len;
  const _bind$3 = utf8.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$2) {
      const b = _bind$3[_];
      _M0MPC15array5Array4pushGyE(buf, b);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP36Gelisi10moonsearch5codec14decode__string(bytes, offset) {
  const _bind = _M0FP36Gelisi10moonsearch5codec14decode__varint(bytes, offset);
  let _bind$2;
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    _bind$2 = _Ok._0;
  } else {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
  }
  const _len_u = _bind$2._0;
  const _start = _bind$2._1;
  const byte_len = Number(BigInt.asIntN(32, _len_u)) | 0;
  const end = _start + byte_len | 0;
  if (byte_len < 0 || end > bytes.len) {
    return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError14TruncatedInput__);
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  let i = _start;
  while (true) {
    if (i < end) {
      const _bind$3 = i;
      if (_bind$3 < 0 || _bind$3 >= bytes.len) {
        $panic();
      }
      const b0 = bytes.buf[_bind$3];
      if (b0 < 128) {
        const _bind$4 = _M0MPC13int3Int8to__char(b0);
        if (_bind$4 === -1) {
          return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8__);
        } else {
          const _Some = _bind$4;
          const _ch = _Some;
          _M0IPB13StringBuilderPB6Logger11write__char(sb, _ch);
        }
        i = i + 1 | 0;
      } else {
        if ((b0 & 224) === 192) {
          if ((i + 1 | 0) >= end) {
            return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8__);
          }
          const _bind$4 = i + 1 | 0;
          if (_bind$4 < 0 || _bind$4 >= bytes.len) {
            $panic();
          }
          const b1 = bytes.buf[_bind$4];
          if ((b1 & 192) !== 128) {
            return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8__);
          }
          const cp = (b0 & 31) << 6 | b1 & 63;
          const _bind$5 = _M0MPC13int3Int8to__char(cp);
          if (_bind$5 === -1) {
            return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8__);
          } else {
            const _Some = _bind$5;
            const _ch = _Some;
            _M0IPB13StringBuilderPB6Logger11write__char(sb, _ch);
          }
          i = i + 2 | 0;
        } else {
          if ((b0 & 240) === 224) {
            if ((i + 2 | 0) >= end) {
              return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8__);
            }
            const _bind$4 = i + 1 | 0;
            if (_bind$4 < 0 || _bind$4 >= bytes.len) {
              $panic();
            }
            const b1 = bytes.buf[_bind$4];
            const _bind$5 = i + 2 | 0;
            if (_bind$5 < 0 || _bind$5 >= bytes.len) {
              $panic();
            }
            const b2 = bytes.buf[_bind$5];
            if ((b1 & 192) !== 128 || (b2 & 192) !== 128) {
              return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8__);
            }
            const cp = (b0 & 15) << 12 | (b1 & 63) << 6 | b2 & 63;
            const _bind$6 = _M0MPC13int3Int8to__char(cp);
            if (_bind$6 === -1) {
              return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8__);
            } else {
              const _Some = _bind$6;
              const _ch = _Some;
              _M0IPB13StringBuilderPB6Logger11write__char(sb, _ch);
            }
            i = i + 3 | 0;
          } else {
            if ((b0 & 248) === 240) {
              if ((i + 3 | 0) >= end) {
                return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8__);
              }
              const _bind$4 = i + 1 | 0;
              if (_bind$4 < 0 || _bind$4 >= bytes.len) {
                $panic();
              }
              const b1 = bytes.buf[_bind$4];
              const _bind$5 = i + 2 | 0;
              if (_bind$5 < 0 || _bind$5 >= bytes.len) {
                $panic();
              }
              const b2 = bytes.buf[_bind$5];
              const _bind$6 = i + 3 | 0;
              if (_bind$6 < 0 || _bind$6 >= bytes.len) {
                $panic();
              }
              const b3 = bytes.buf[_bind$6];
              if ((b1 & 192) !== 128 || ((b2 & 192) !== 128 || (b3 & 192) !== 128)) {
                return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8__);
              }
              const cp = (b0 & 7) << 18 | (b1 & 63) << 12 | (b2 & 63) << 6 | b3 & 63;
              const _bind$7 = _M0MPC13int3Int8to__char(cp);
              if (_bind$7 === -1) {
                return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8__);
              } else {
                const _Some = _bind$7;
                const _ch = _Some;
                _M0IPB13StringBuilderPB6Logger11write__char(sb, _ch);
              }
              i = i + 4 | 0;
            } else {
              return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedUtf8__);
            }
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPB6ResultGUsiERP36Gelisi10moonsearch5codec10CodecErrorE2Ok({ _0: sb.val, _1: end });
}
function _M0FP36Gelisi10moonsearch5codec15encode__f64__le(buf, value) {
  const bits = $f64_reinterpret_i64(value);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < 8) {
      _M0MPC15array5Array4pushGyE(buf, (Number(BigInt.asIntN(32, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, bits) >> BigInt(Math.imul(i, 8) & 63)) & 255n))) | 0) & 255);
      _tmp = i + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP36Gelisi10moonsearch5codec15decode__f64__le(bytes, offset) {
  if ((offset + 8 | 0) > bytes.len) {
    return new _M0DTPB6ResultGUdiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError14TruncatedInput__);
  }
  let bits = 0n;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < 8) {
      const _tmp$2 = bits;
      const _bind = offset + i | 0;
      if (_bind < 0 || _bind >= bytes.len) {
        $panic();
      }
      const _p = bytes.buf[_bind];
      bits = BigInt.asUintN(64, _tmp$2 | BigInt.asUintN(64, BigInt.asUintN(64, BigInt(_p)) << BigInt(Math.imul(i, 8) & 63)));
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPB6ResultGUdiERP36Gelisi10moonsearch5codec10CodecErrorE2Ok({ _0: $i64_reinterpret_f64(bits), _1: offset + 8 | 0 });
}
function _M0FP36Gelisi10moonsearch5codec15encode__u32__le(buf, value) {
  _M0MPC15array5Array4pushGyE(buf, value & 255);
  _M0MPC15array5Array4pushGyE(buf, value >>> 8 & 255);
  _M0MPC15array5Array4pushGyE(buf, value >>> 16 & 255);
  _M0MPC15array5Array4pushGyE(buf, value >>> 24 & 255);
}
function _M0FP36Gelisi10moonsearch5codec15decode__u32__le(bytes, offset) {
  if ((offset + 4 | 0) > bytes.len) {
    return new _M0DTPB6ResultGUjiERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError14TruncatedInput__);
  }
  if (offset < 0 || offset >= bytes.len) {
    $panic();
  }
  const b0 = bytes.buf[offset];
  const _bind = offset + 1 | 0;
  if (_bind < 0 || _bind >= bytes.len) {
    $panic();
  }
  const b1 = bytes.buf[_bind];
  const _bind$2 = offset + 2 | 0;
  if (_bind$2 < 0 || _bind$2 >= bytes.len) {
    $panic();
  }
  const b2 = bytes.buf[_bind$2];
  const _bind$3 = offset + 3 | 0;
  if (_bind$3 < 0 || _bind$3 >= bytes.len) {
    $panic();
  }
  const b3 = bytes.buf[_bind$3];
  return new _M0DTPB6ResultGUjiERP36Gelisi10moonsearch5codec10CodecErrorE2Ok({ _0: b0 | b1 << 8 | b2 << 16 | b3 << 24, _1: offset + 4 | 0 });
}
function _M0FP36Gelisi10moonsearch5codec13crc32_2einner(bytes, start, end) {
  const hi = end < 0 || end > bytes.len ? bytes.len : end;
  const lo = start < 0 ? 0 : start;
  let crc = -1;
  let _tmp = lo;
  while (true) {
    const i = _tmp;
    if (i < hi) {
      if (i < 0 || i >= bytes.len) {
        $panic();
      }
      const b = bytes.buf[i];
      crc = crc ^ b;
      let _tmp$2 = 0;
      while (true) {
        const bit = _tmp$2;
        if (bit < 8) {
          if ((crc & 1) !== 0) {
            crc = crc >>> 1 ^ -306674912;
          } else {
            crc = crc >>> 1 | 0;
          }
          _tmp$2 = bit + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return crc ^ -1;
}
function _M0FP36Gelisi10moonsearch5codec14encode__base64(bytes) {
  const n = bytes.len;
  if (n === 0) {
    return "";
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  let i = 0;
  while (true) {
    if (i < n) {
      const _bind = i;
      if (_bind < 0 || _bind >= bytes.len) {
        $panic();
      }
      const b0 = bytes.buf[_bind];
      const has1 = (i + 1 | 0) < n;
      const has2 = (i + 2 | 0) < n;
      let b1;
      if (has1) {
        const _bind$2 = i + 1 | 0;
        if (_bind$2 < 0 || _bind$2 >= bytes.len) {
          $panic();
        }
        b1 = bytes.buf[_bind$2];
      } else {
        b1 = 0;
      }
      let b2;
      if (has2) {
        const _bind$2 = i + 2 | 0;
        if (_bind$2 < 0 || _bind$2 >= bytes.len) {
          $panic();
        }
        b2 = bytes.buf[_bind$2];
      } else {
        b2 = 0;
      }
      const triple = b0 << 16 | b1 << 8 | b2;
      const _bind$2 = triple >> 18 & 63;
      if (_bind$2 < 0 || _bind$2 >= _M0FP36Gelisi10moonsearch5codec13b64__alphabet.len) {
        $panic();
      }
      _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0FP36Gelisi10moonsearch5codec13b64__alphabet.buf[_bind$2]);
      const _bind$3 = triple >> 12 & 63;
      if (_bind$3 < 0 || _bind$3 >= _M0FP36Gelisi10moonsearch5codec13b64__alphabet.len) {
        $panic();
      }
      _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0FP36Gelisi10moonsearch5codec13b64__alphabet.buf[_bind$3]);
      if (has1) {
        const _bind$4 = triple >> 6 & 63;
        if (_bind$4 < 0 || _bind$4 >= _M0FP36Gelisi10moonsearch5codec13b64__alphabet.len) {
          $panic();
        }
        _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0FP36Gelisi10moonsearch5codec13b64__alphabet.buf[_bind$4]);
      } else {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, 61);
      }
      if (has2) {
        const _bind$4 = triple & 63;
        if (_bind$4 < 0 || _bind$4 >= _M0FP36Gelisi10moonsearch5codec13b64__alphabet.len) {
          $panic();
        }
        _M0IPB13StringBuilderPB6Logger11write__char(sb, _M0FP36Gelisi10moonsearch5codec13b64__alphabet.buf[_bind$4]);
      } else {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, 61);
      }
      i = i + 3 | 0;
      continue;
    } else {
      break;
    }
  }
  return sb.val;
}
function _M0FP36Gelisi10moonsearch5codec8b64__val(c) {
  const code = c;
  return code >= 65 && code <= 90 ? code - 65 | 0 : code >= 97 && code <= 122 ? (code - 97 | 0) + 26 | 0 : code >= 48 && code <= 57 ? (code - 48 | 0) + 52 | 0 : c === 43 ? 62 : c === 47 ? 63 : -1;
}
function _M0FP36Gelisi10moonsearch5codec14decode__base64(input) {
  const clean = new _M0TPB5ArrayGcE([], 0);
  const _bind = input.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = input.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = input.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p = _bind$2;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p;
          break _L;
        }
      }
      _L$2: {
        if (_decoded_char === 32 || (_decoded_char === 10 || (_decoded_char === 13 || _decoded_char === 9))) {
          break _L$2;
        }
        _M0MPC15array5Array4pushGcE(clean, _decoded_char);
        break _L$2;
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  if (clean.len === 0) {
    return new _M0DTPB6ResultGRPB5ArrayGyERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(new _M0TPB5ArrayGyE(new Uint8Array([]), 0));
  }
  if ((clean.len % 4 | 0) !== 0) {
    return new _M0DTPB6ResultGRPB5ArrayGyERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError15MalformedBase64__);
  }
  const out = new _M0TPB5ArrayGyE(new Uint8Array([]), 0);
  let i = 0;
  while (true) {
    if (i < clean.len) {
      const _bind$2 = i;
      if (_bind$2 < 0 || _bind$2 >= clean.len) {
        $panic();
      }
      const c0 = clean.buf[_bind$2];
      const _bind$3 = i + 1 | 0;
      if (_bind$3 < 0 || _bind$3 >= clean.len) {
        $panic();
      }
      const c1 = clean.buf[_bind$3];
      const _bind$4 = i + 2 | 0;
      if (_bind$4 < 0 || _bind$4 >= clean.len) {
        $panic();
      }
      const c2 = clean.buf[_bind$4];
      const _bind$5 = i + 3 | 0;
      if (_bind$5 < 0 || _bind$5 >= clean.len) {
        $panic();
      }
      const c3 = clean.buf[_bind$5];
      const v0 = _M0FP36Gelisi10moonsearch5codec8b64__val(c0);
      const v1 = _M0FP36Gelisi10moonsearch5codec8b64__val(c1);
      if (v0 < 0 || v1 < 0) {
        return new _M0DTPB6ResultGRPB5ArrayGyERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError15MalformedBase64__);
      }
      const pad2 = c2 === 61;
      const pad3 = c3 === 61;
      if (pad2 && !pad3) {
        return new _M0DTPB6ResultGRPB5ArrayGyERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError15MalformedBase64__);
      }
      const v2 = pad2 ? 0 : _M0FP36Gelisi10moonsearch5codec8b64__val(c2);
      const v3 = pad3 ? 0 : _M0FP36Gelisi10moonsearch5codec8b64__val(c3);
      if (!pad2 && v2 < 0 || !pad3 && v3 < 0) {
        return new _M0DTPB6ResultGRPB5ArrayGyERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError15MalformedBase64__);
      }
      const triple = v0 << 18 | v1 << 12 | v2 << 6 | v3;
      _M0MPC15array5Array4pushGyE(out, triple >> 16 & 255);
      if (!pad2) {
        _M0MPC15array5Array4pushGyE(out, triple >> 8 & 255);
      }
      if (!pad3) {
        _M0MPC15array5Array4pushGyE(out, triple & 255);
      }
      i = i + 4 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPB6ResultGRPB5ArrayGyERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(out);
}
function _M0FP36Gelisi10moonsearch5codec28encode__compressed__postings(index) {
  const pbuf = new _M0TPB5ArrayGyE(new Uint8Array([]), 0);
  const terms = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex10all__terms(index);
  const live_slots = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex16all__live__slots(index);
  const _bind = [];
  const slot_remap = _M0MPB3Map3MapGiiE(new _M0TPB9ArrayViewGUiiEE(_bind, 0, 0), undefined);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < live_slots.len) {
      if (i < 0 || i >= live_slots.len) {
        $panic();
      }
      _M0MPB3Map3setGiiE(slot_remap, live_slots.buf[i], i);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const live_terms = new _M0TPB5ArrayGUsRPB5ArrayGRP36Gelisi10moonsearch8inverted7PostingEEE([], 0);
  const _bind$2 = terms.len;
  const _bind$3 = terms.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$2) {
      const t = _bind$3[_];
      const ps = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex13postings__for(index, t);
      if (!(ps.len === 0)) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(live_terms, { _0: t, _1: ps });
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _p = live_terms.len;
  _M0FP36Gelisi10moonsearch5codec14encode__varint(pbuf, BigInt.asUintN(64, BigInt(_p)));
  const _bind$4 = live_terms.len;
  const _bind$5 = live_terms.buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$4) {
      const entry = _bind$5[_];
      const _term = entry._0;
      const _ps = entry._1;
      _M0FP36Gelisi10moonsearch5codec14encode__string(pbuf, _term);
      const sorted = _M0MPC15array5Array4copyGRP36Gelisi10moonsearch8inverted7PostingE(_ps);
      _M0MPC15array5Array8sort__byGUiiEE(sorted, (a, b) => {
        const da = _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGiiE(slot_remap, a.doc_slot), a.doc_slot);
        const db = _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGiiE(slot_remap, b.doc_slot), b.doc_slot);
        return da - db | 0;
      });
      const doc_ids = new _M0TPB5ArrayGiE([], 0);
      const _bind$6 = sorted.len;
      const _bind$7 = sorted.buf;
      let _tmp$4 = 0;
      while (true) {
        const _$2 = _tmp$4;
        if (_$2 < _bind$6) {
          const p = _bind$7[_$2];
          _M0MPC15array5Array4pushGiE(doc_ids, _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGiiE(slot_remap, p.doc_slot), p.doc_slot));
          _tmp$4 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0FP36Gelisi10moonsearch5codec19encode__delta__ints(pbuf, doc_ids);
      const _bind$8 = sorted.len;
      const _bind$9 = sorted.buf;
      let _tmp$5 = 0;
      while (true) {
        const _$2 = _tmp$5;
        if (_$2 < _bind$8) {
          const p = _bind$9[_$2];
          const _p$2 = p.title_tf;
          _M0FP36Gelisi10moonsearch5codec14encode__varint(pbuf, BigInt.asUintN(64, BigInt(_p$2)));
          const _p$3 = p.body_tf;
          _M0FP36Gelisi10moonsearch5codec14encode__varint(pbuf, BigInt.asUintN(64, BigInt(_p$3)));
          const pos_sorted = _M0MPC15array5Array4copyGiE(p.positions);
          _M0MPC15array5Array8sort__byGiE(pos_sorted, (a, b) => a - b | 0);
          _M0FP36Gelisi10moonsearch5codec19encode__delta__ints(pbuf, pos_sorted);
          _tmp$5 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: pbuf, _1: live_terms.len };
}
function _M0FP36Gelisi10moonsearch5codec24encode__snapshot_2einner(index, vectors) {
  const buf = new _M0TPB5ArrayGyE(new Uint8Array([]), 0);
  _M0MPC15array5Array4pushGyE(buf, 77);
  _M0MPC15array5Array4pushGyE(buf, 83);
  _M0MPC15array5Array4pushGyE(buf, 67);
  _M0MPC15array5Array4pushGyE(buf, 72);
  _M0MPC15array5Array4pushGyE(buf, 1 & 255);
  let vec_entries;
  if (vectors === undefined) {
    vec_entries = new _M0TPB5ArrayGUsRPB5ArrayGdEEE([], 0);
  } else {
    const _Some = vectors;
    const _vidx = _Some;
    vec_entries = _M0MP36Gelisi10moonsearch6vector9HnswIndex13live__entries(_vidx);
  }
  const has_vecs = !(vec_entries.len === 0);
  const flags = (has_vecs ? 1 : 0) | 2;
  _M0MPC15array5Array4pushGyE(buf, flags & 255);
  const docs = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex15live__documents(index);
  const _p = docs.len;
  _M0FP36Gelisi10moonsearch5codec14encode__varint(buf, BigInt.asUintN(64, BigInt(_p)));
  const _bind = docs.len;
  const _bind$2 = docs.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const doc = _bind$2[_];
      _M0FP36Gelisi10moonsearch5codec14encode__string(buf, doc.id);
      _M0FP36Gelisi10moonsearch5codec14encode__string(buf, doc.title);
      _M0FP36Gelisi10moonsearch5codec14encode__string(buf, doc.body);
      const _p$2 = doc.tags.len;
      _M0FP36Gelisi10moonsearch5codec14encode__varint(buf, BigInt.asUintN(64, BigInt(_p$2)));
      const _bind$3 = doc.tags;
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _$2 = _tmp$2;
        if (_$2 < _bind$4) {
          const tag = _bind$5[_$2];
          _M0FP36Gelisi10moonsearch5codec14encode__string(buf, tag);
          _tmp$2 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const mkeys = new _M0TPB5ArrayGsE([], 0);
      const _it = _M0MPB3Map5iter2GssE(doc.metadata);
      while (true) {
        const _bind$6 = _M0MPB5Iter24nextGssE(_it);
        if (_bind$6 === undefined) {
          break;
        } else {
          const _Some = _bind$6;
          const _x = _Some;
          const _k = _x._0;
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(mkeys, _k);
          continue;
        }
      }
      _M0MPC15array5Array8sort__byGUiiEE(mkeys, (a, b) => _M0IPC16string6StringPB7Compare7compare(a, b));
      const _p$3 = mkeys.len;
      _M0FP36Gelisi10moonsearch5codec14encode__varint(buf, BigInt.asUintN(64, BigInt(_p$3)));
      const _bind$6 = mkeys.len;
      const _bind$7 = mkeys.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$6) {
          const k = _bind$7[_$2];
          _M0FP36Gelisi10moonsearch5codec14encode__string(buf, k);
          _M0FP36Gelisi10moonsearch5codec14encode__string(buf, _M0MPC16option6Option10unwrap__orGRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(_M0MPB3Map3getGssE(doc.metadata, k), ""));
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$3 = _M0FP36Gelisi10moonsearch5codec28encode__compressed__postings(index);
  const _pbuf = _bind$3._0;
  const _vocab_n = _bind$3._1;
  _M0FP36Gelisi10moonsearch5codec14encode__varint(buf, BigInt.asUintN(64, BigInt(_vocab_n)));
  const _p$2 = _pbuf.len;
  _M0FP36Gelisi10moonsearch5codec14encode__varint(buf, BigInt.asUintN(64, BigInt(_p$2)));
  const _bind$4 = _pbuf.len;
  const _bind$5 = _pbuf.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const b = _bind$5[_];
      _M0MPC15array5Array4pushGyE(buf, b);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (has_vecs) {
    if (0 >= vec_entries.len) {
      $panic();
    }
    const dim = vec_entries.buf[0]._1.len;
    const _p$3 = vec_entries.len;
    _M0FP36Gelisi10moonsearch5codec14encode__varint(buf, BigInt.asUintN(64, BigInt(_p$3)));
    _M0FP36Gelisi10moonsearch5codec14encode__varint(buf, BigInt.asUintN(64, BigInt(dim)));
    const _bind$6 = vec_entries.len;
    const _bind$7 = vec_entries.buf;
    let _tmp$3 = 0;
    while (true) {
      const _ = _tmp$3;
      if (_ < _bind$6) {
        const pair = _bind$7[_];
        _M0FP36Gelisi10moonsearch5codec14encode__string(buf, pair._0);
        const v = pair._1;
        let _tmp$4 = 0;
        while (true) {
          const d = _tmp$4;
          if (d < dim) {
            let val;
            if (d < v.len) {
              if (d < 0 || d >= v.len) {
                $panic();
              }
              val = v.buf[d];
            } else {
              val = 0;
            }
            _M0FP36Gelisi10moonsearch5codec15encode__f64__le(buf, val);
            _tmp$4 = d + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        _tmp$3 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  }
  const checksum = _M0FP36Gelisi10moonsearch5codec13crc32_2einner(buf, 0, -1);
  _M0FP36Gelisi10moonsearch5codec15encode__u32__le(buf, checksum);
  return buf;
}
function _M0FP36Gelisi10moonsearch5codec16decode__snapshot(bytes) {
  if (bytes.len < 10) {
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError14TruncatedInput__);
  }
  let _tmp;
  if (0 >= bytes.len) {
    $panic();
  }
  if (bytes.buf[0] !== 77) {
    _tmp = true;
  } else {
    let _tmp$2;
    if (1 >= bytes.len) {
      $panic();
    }
    if (bytes.buf[1] !== 83) {
      _tmp$2 = true;
    } else {
      let _tmp$3;
      if (2 >= bytes.len) {
        $panic();
      }
      if (bytes.buf[2] !== 67) {
        _tmp$3 = true;
      } else {
        if (3 >= bytes.len) {
          $panic();
        }
        _tmp$3 = bytes.buf[3] !== 72;
      }
      _tmp$2 = _tmp$3;
    }
    _tmp = _tmp$2;
  }
  if (_tmp) {
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError12InvalidMagic__);
  }
  if (4 >= bytes.len) {
    $panic();
  }
  const ver = bytes.buf[4];
  if (ver !== 1) {
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(new _M0DTP36Gelisi10moonsearch5codec10CodecError18UnsupportedVersion(ver));
  }
  const payload_end = bytes.len - 4 | 0;
  const _bind = _M0FP36Gelisi10moonsearch5codec15decode__u32__le(bytes, payload_end);
  let expected_crc;
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    const _x = _Ok._0;
    expected_crc = _x._0;
  } else {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
  }
  const actual_crc = _M0FP36Gelisi10moonsearch5codec13crc32_2einner(bytes, 0, payload_end);
  if (expected_crc !== actual_crc) {
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(new _M0DTP36Gelisi10moonsearch5codec10CodecError16ChecksumMismatch(expected_crc, actual_crc));
  }
  if (5 >= bytes.len) {
    $panic();
  }
  const flags = bytes.buf[5];
  const has_vecs = (flags & 1) !== 0;
  const has_postings = (flags & 2) !== 0;
  let pos = 6;
  const _bind$2 = _M0FP36Gelisi10moonsearch5codec14decode__varint(bytes, pos);
  let _bind$3;
  if (_bind$2.$tag === 1) {
    const _Ok = _bind$2;
    _bind$3 = _Ok._0;
  } else {
    const _Err = _bind$2;
    const _e = _Err._0;
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
  }
  const _doc_count_u = _bind$3._0;
  const _pos1 = _bind$3._1;
  pos = _pos1;
  const doc_count = Number(BigInt.asIntN(32, _doc_count_u)) | 0;
  const documents = new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentE([], 0);
  let _tmp$2 = 0;
  while (true) {
    const di = _tmp$2;
    if (di < doc_count) {
      const _bind$4 = _M0FP36Gelisi10moonsearch5codec14decode__string(bytes, pos);
      let _bind$5;
      if (_bind$4.$tag === 1) {
        const _Ok = _bind$4;
        _bind$5 = _Ok._0;
      } else {
        const _Err = _bind$4;
        const _e = _Err._0;
        return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
      }
      const _id = _bind$5._0;
      const _p1 = _bind$5._1;
      const _bind$6 = _M0FP36Gelisi10moonsearch5codec14decode__string(bytes, _p1);
      let _bind$7;
      if (_bind$6.$tag === 1) {
        const _Ok = _bind$6;
        _bind$7 = _Ok._0;
      } else {
        const _Err = _bind$6;
        const _e = _Err._0;
        return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
      }
      const _title = _bind$7._0;
      const _p2 = _bind$7._1;
      const _bind$8 = _M0FP36Gelisi10moonsearch5codec14decode__string(bytes, _p2);
      let _bind$9;
      if (_bind$8.$tag === 1) {
        const _Ok = _bind$8;
        _bind$9 = _Ok._0;
      } else {
        const _Err = _bind$8;
        const _e = _Err._0;
        return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
      }
      const _body = _bind$9._0;
      const _p3 = _bind$9._1;
      const _bind$10 = _M0FP36Gelisi10moonsearch5codec14decode__varint(bytes, _p3);
      let _bind$11;
      if (_bind$10.$tag === 1) {
        const _Ok = _bind$10;
        _bind$11 = _Ok._0;
      } else {
        const _Err = _bind$10;
        const _e = _Err._0;
        return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
      }
      const _tag_n_u = _bind$11._0;
      const _p4 = _bind$11._1;
      let cur = _p4;
      const tags = new _M0TPB5ArrayGsE([], 0);
      let _tmp$3 = 0;
      while (true) {
        const ti = _tmp$3;
        if (ti < (Number(BigInt.asIntN(32, _tag_n_u)) | 0)) {
          const _bind$12 = _M0FP36Gelisi10moonsearch5codec14decode__string(bytes, cur);
          let _bind$13;
          if (_bind$12.$tag === 1) {
            const _Ok = _bind$12;
            _bind$13 = _Ok._0;
          } else {
            const _Err = _bind$12;
            const _e = _Err._0;
            return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
          }
          const _tag = _bind$13._0;
          const _next_p = _bind$13._1;
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(tags, _tag);
          cur = _next_p;
          _tmp$3 = ti + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$12 = _M0FP36Gelisi10moonsearch5codec14decode__varint(bytes, cur);
      let _bind$13;
      if (_bind$12.$tag === 1) {
        const _Ok = _bind$12;
        _bind$13 = _Ok._0;
      } else {
        const _Err = _bind$12;
        const _e = _Err._0;
        return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
      }
      const _meta_n_u = _bind$13._0;
      const _p5 = _bind$13._1;
      cur = _p5;
      const _bind$14 = [];
      const metadata = _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind$14, 0, 0), undefined);
      let _tmp$4 = 0;
      while (true) {
        const mi = _tmp$4;
        if (mi < (Number(BigInt.asIntN(32, _meta_n_u)) | 0)) {
          const _bind$15 = _M0FP36Gelisi10moonsearch5codec14decode__string(bytes, cur);
          let _bind$16;
          if (_bind$15.$tag === 1) {
            const _Ok = _bind$15;
            _bind$16 = _Ok._0;
          } else {
            const _Err = _bind$15;
            const _e = _Err._0;
            return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
          }
          const _mk = _bind$16._0;
          const _mp1 = _bind$16._1;
          const _bind$17 = _M0FP36Gelisi10moonsearch5codec14decode__string(bytes, _mp1);
          let _bind$18;
          if (_bind$17.$tag === 1) {
            const _Ok = _bind$17;
            _bind$18 = _Ok._0;
          } else {
            const _Err = _bind$17;
            const _e = _Err._0;
            return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
          }
          const _mv = _bind$18._0;
          const _mp2 = _bind$18._1;
          _M0MPB3Map3setGssE(metadata, _mk, _mv);
          cur = _mp2;
          _tmp$4 = mi + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(documents, _M0MP36Gelisi10moonsearch8inverted8Document11new_2einner(_id, _title, _body, tags, metadata));
      pos = cur;
      _tmp$2 = di + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let vocab_count = 0;
  let posting_bytes = 0;
  if (has_postings) {
    const _bind$4 = _M0FP36Gelisi10moonsearch5codec14decode__varint(bytes, pos);
    let _bind$5;
    if (_bind$4.$tag === 1) {
      const _Ok = _bind$4;
      _bind$5 = _Ok._0;
    } else {
      const _Err = _bind$4;
      const _e = _Err._0;
      return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
    }
    const _vc_u = _bind$5._0;
    const _pv1 = _bind$5._1;
    const _bind$6 = _M0FP36Gelisi10moonsearch5codec14decode__varint(bytes, _pv1);
    let _bind$7;
    if (_bind$6.$tag === 1) {
      const _Ok = _bind$6;
      _bind$7 = _Ok._0;
    } else {
      const _Err = _bind$6;
      const _e = _Err._0;
      return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
    }
    const _pb_u = _bind$7._0;
    const _pv2 = _bind$7._1;
    vocab_count = Number(BigInt.asIntN(32, _vc_u)) | 0;
    posting_bytes = Number(BigInt.asIntN(32, _pb_u)) | 0;
    if ((_pv2 + posting_bytes | 0) > payload_end) {
      return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_M0DTP36Gelisi10moonsearch5codec10CodecError14TruncatedInput__);
    }
    pos = _pv2 + posting_bytes | 0;
  }
  const vectors = new _M0TPB5ArrayGUsRPB5ArrayGdEEE([], 0);
  if (has_vecs) {
    const _bind$4 = _M0FP36Gelisi10moonsearch5codec14decode__varint(bytes, pos);
    let _bind$5;
    if (_bind$4.$tag === 1) {
      const _Ok = _bind$4;
      _bind$5 = _Ok._0;
    } else {
      const _Err = _bind$4;
      const _e = _Err._0;
      return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
    }
    const _vec_n_u = _bind$5._0;
    const _vp1 = _bind$5._1;
    const _bind$6 = _M0FP36Gelisi10moonsearch5codec14decode__varint(bytes, _vp1);
    let _bind$7;
    if (_bind$6.$tag === 1) {
      const _Ok = _bind$6;
      _bind$7 = _Ok._0;
    } else {
      const _Err = _bind$6;
      const _e = _Err._0;
      return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
    }
    const _dim_u = _bind$7._0;
    const _vp2 = _bind$7._1;
    pos = _vp2;
    const vec_n = Number(BigInt.asIntN(32, _vec_n_u)) | 0;
    const dim = Number(BigInt.asIntN(32, _dim_u)) | 0;
    let _tmp$3 = 0;
    while (true) {
      const vi = _tmp$3;
      if (vi < vec_n) {
        const _bind$8 = _M0FP36Gelisi10moonsearch5codec14decode__string(bytes, pos);
        let _bind$9;
        if (_bind$8.$tag === 1) {
          const _Ok = _bind$8;
          _bind$9 = _Ok._0;
        } else {
          const _Err = _bind$8;
          const _e = _Err._0;
          return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
        }
        const _vid = _bind$9._0;
        const _next_p = _bind$9._1;
        let cur = _next_p;
        const vals = _M0MPC15array5Array4makeGdE(dim, 0);
        let _tmp$4 = 0;
        while (true) {
          const d = _tmp$4;
          if (d < dim) {
            const _bind$10 = _M0FP36Gelisi10moonsearch5codec15decode__f64__le(bytes, cur);
            let _bind$11;
            if (_bind$10.$tag === 1) {
              const _Ok = _bind$10;
              _bind$11 = _Ok._0;
            } else {
              const _Err = _bind$10;
              const _e = _Err._0;
              return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
            }
            const _f = _bind$11._0;
            const _fp = _bind$11._1;
            if (d < 0 || d >= vals.len) {
              $panic();
            }
            vals.buf[d] = _f;
            cur = _fp;
            _tmp$4 = d + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(vectors, { _0: _vid, _1: vals });
        pos = cur;
        _tmp$3 = vi + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  }
  return new _M0DTPB6ResultGRP36Gelisi10moonsearch5codec12SnapshotDataRP36Gelisi10moonsearch5codec10CodecErrorE2Ok(new _M0TP36Gelisi10moonsearch5codec12SnapshotData(documents, vectors, vocab_count, posting_bytes));
}
function _M0FP36Gelisi10moonsearch5codec27posting__compression__ratio(index) {
  const _bind = _M0FP36Gelisi10moonsearch5codec28encode__compressed__postings(index);
  const _compressed = _bind._0;
  if (_compressed.len === 0) {
    return 1;
  }
  let raw_bytes = 4;
  const _bind$2 = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex10all__terms(index);
  const _bind$3 = _bind$2.len;
  const _bind$4 = _bind$2.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$3) {
      const term = _bind$4[_];
      _L: {
        const ps = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex13postings__for(index, term);
        if (ps.len === 0) {
          break _L;
        }
        raw_bytes = raw_bytes + (8 + term.length | 0) | 0;
        const _bind$5 = ps.len;
        const _bind$6 = ps.buf;
        let _tmp$2 = 0;
        while (true) {
          const _$2 = _tmp$2;
          if (_$2 < _bind$5) {
            const p = _bind$6[_$2];
            raw_bytes = raw_bytes + (16 + (Math.imul(p.positions.len, 4) | 0) | 0) | 0;
            _tmp$2 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        break _L;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return (raw_bytes + 0) / (_compressed.len + 0);
}
function _M0FP36Gelisi10moonsearch5codec20write__json__escaped(sb, s) {
  _M0IPB13StringBuilderPB6Logger11write__char(sb, 34);
  const _bind = s.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = s.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = s.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p = _bind$2;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p;
          break _L;
        }
      }
      if (_decoded_char === 34) {
        const _p = "\\\"";
        sb.val = `${sb.val}${_p}`;
      } else {
        if (_decoded_char === 92) {
          const _p = "\\\\";
          sb.val = `${sb.val}${_p}`;
        } else {
          if (_decoded_char === 10) {
            const _p = "\\n";
            sb.val = `${sb.val}${_p}`;
          } else {
            if (_decoded_char === 13) {
              const _p = "\\r";
              sb.val = `${sb.val}${_p}`;
            } else {
              if (_decoded_char === 9) {
                const _p = "\\t";
                sb.val = `${sb.val}${_p}`;
              } else {
                if (_decoded_char < 32) {
                  const _p = "\\u00";
                  sb.val = `${sb.val}${_p}`;
                  const code = _decoded_char;
                  const hex = _M0MPC16string6String9to__array("0123456789abcdef");
                  const _bind$2 = code >> 4 & 15;
                  if (_bind$2 < 0 || _bind$2 >= hex.len) {
                    $panic();
                  }
                  _M0IPB13StringBuilderPB6Logger11write__char(sb, hex.buf[_bind$2]);
                  const _bind$3 = code & 15;
                  if (_bind$3 < 0 || _bind$3 >= hex.len) {
                    $panic();
                  }
                  _M0IPB13StringBuilderPB6Logger11write__char(sb, hex.buf[_bind$3]);
                } else {
                  _M0IPB13StringBuilderPB6Logger11write__char(sb, _decoded_char);
                }
              }
            }
          }
        }
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger11write__char(sb, 34);
}
function _M0FP36Gelisi10moonsearch5codec23export__documents__json(docs) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(sb, 91);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < docs.len) {
      if (i > 0) {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, 44);
      }
      if (i < 0 || i >= docs.len) {
        $panic();
      }
      const doc = docs.buf[i];
      const _p = "{\"id\":";
      sb.val = `${sb.val}${_p}`;
      _M0FP36Gelisi10moonsearch5codec20write__json__escaped(sb, doc.id);
      const _p$2 = ",\"title\":";
      sb.val = `${sb.val}${_p$2}`;
      _M0FP36Gelisi10moonsearch5codec20write__json__escaped(sb, doc.title);
      const _p$3 = ",\"body\":";
      sb.val = `${sb.val}${_p$3}`;
      _M0FP36Gelisi10moonsearch5codec20write__json__escaped(sb, doc.body);
      const _p$4 = ",\"tags\":[";
      sb.val = `${sb.val}${_p$4}`;
      let _tmp$2 = 0;
      while (true) {
        const ti = _tmp$2;
        if (ti < doc.tags.len) {
          if (ti > 0) {
            _M0IPB13StringBuilderPB6Logger11write__char(sb, 44);
          }
          const _bind = doc.tags;
          if (ti < 0 || ti >= _bind.len) {
            $panic();
          }
          _M0FP36Gelisi10moonsearch5codec20write__json__escaped(sb, _bind.buf[ti]);
          _tmp$2 = ti + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _p$5 = "],\"metadata\":{";
      sb.val = `${sb.val}${_p$5}`;
      const mkeys = new _M0TPB5ArrayGsE([], 0);
      const _it = _M0MPB3Map5iter2GssE(doc.metadata);
      while (true) {
        const _bind = _M0MPB5Iter24nextGssE(_it);
        if (_bind === undefined) {
          break;
        } else {
          const _Some = _bind;
          const _x = _Some;
          const _k = _x._0;
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(mkeys, _k);
          continue;
        }
      }
      _M0MPC15array5Array8sort__byGUiiEE(mkeys, (a, b) => _M0IPC16string6StringPB7Compare7compare(a, b));
      let _tmp$3 = 0;
      while (true) {
        const mi = _tmp$3;
        if (mi < mkeys.len) {
          if (mi > 0) {
            _M0IPB13StringBuilderPB6Logger11write__char(sb, 44);
          }
          if (mi < 0 || mi >= mkeys.len) {
            $panic();
          }
          const mk = mkeys.buf[mi];
          _M0FP36Gelisi10moonsearch5codec20write__json__escaped(sb, mk);
          _M0IPB13StringBuilderPB6Logger11write__char(sb, 58);
          _M0FP36Gelisi10moonsearch5codec20write__json__escaped(sb, _M0MPC16option6Option10unwrap__orGRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(_M0MPB3Map3getGssE(doc.metadata, mk), ""));
          _tmp$3 = mi + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _p$6 = "}}";
      sb.val = `${sb.val}${_p$6}`;
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger11write__char(sb, 93);
  return sb.val;
}
function _M0MP36Gelisi10moonsearch5codec10JsonReader8skip__ws(self) {
  while (true) {
    if (self.pos < self.chars.len) {
      const _bind = self.chars;
      const _bind$2 = self.pos;
      if (_bind$2 < 0 || _bind$2 >= _bind.len) {
        $panic();
      }
      const c = _bind.buf[_bind$2];
      if (c === 32 || (c === 9 || (c === 10 || c === 13))) {
        self.pos = self.pos + 1 | 0;
      } else {
        return;
      }
      continue;
    } else {
      return;
    }
  }
}
function _M0MP36Gelisi10moonsearch5codec10JsonReader4peek(self) {
  _M0MP36Gelisi10moonsearch5codec10JsonReader8skip__ws(self);
  if (self.pos < self.chars.len) {
    const _bind = self.chars;
    const _bind$2 = self.pos;
    if (_bind$2 < 0 || _bind$2 >= _bind.len) {
      $panic();
    }
    return _bind.buf[_bind$2];
  } else {
    return -1;
  }
}
function _M0MP36Gelisi10moonsearch5codec10JsonReader12expect__char(self, expected) {
  _M0MP36Gelisi10moonsearch5codec10JsonReader8skip__ws(self);
  if (self.pos >= self.chars.len) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "unexpected EOF, expected '";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGcE(_string_builder, expected);
    const _p$2 = "'";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    return new _M0DTPB6ResultGuRP36Gelisi10moonsearch5codec10CodecErrorE3Err(new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson(_string_builder.val));
  }
  const _bind = self.chars;
  const _bind$2 = self.pos;
  if (_bind$2 < 0 || _bind$2 >= _bind.len) {
    $panic();
  }
  if (_bind.buf[_bind$2] !== expected) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "expected '";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGcE(_string_builder, expected);
    const _p$2 = "' at offset ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, self.pos);
    const _p$3 = ", got '";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    const _bind$3 = self.chars;
    const _bind$4 = self.pos;
    if (_bind$4 < 0 || _bind$4 >= _bind$3.len) {
      $panic();
    }
    _M0MPB13StringBuilder13write__objectGcE(_string_builder, _bind$3.buf[_bind$4]);
    const _p$4 = "'";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    return new _M0DTPB6ResultGuRP36Gelisi10moonsearch5codec10CodecErrorE3Err(new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson(_string_builder.val));
  }
  self.pos = self.pos + 1 | 0;
  return new _M0DTPB6ResultGuRP36Gelisi10moonsearch5codec10CodecErrorE2Ok(undefined);
}
function _M0FP36Gelisi10moonsearch5codec10hex__digit(c) {
  const code = c;
  return code >= 48 && code <= 57 ? code - 48 | 0 : code >= 97 && code <= 102 ? (code - 97 | 0) + 10 | 0 : code >= 65 && code <= 70 ? (code - 65 | 0) + 10 | 0 : -1;
}
function _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__string(self) {
  const _bind = _M0MP36Gelisi10moonsearch5codec10JsonReader12expect__char(self, 34);
  if (_bind.$tag === 0) {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGsRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  while (true) {
    if (self.pos < self.chars.len) {
      const _bind$2 = self.chars;
      const _bind$3 = self.pos;
      if (_bind$3 < 0 || _bind$3 >= _bind$2.len) {
        $panic();
      }
      const c = _bind$2.buf[_bind$3];
      self.pos = self.pos + 1 | 0;
      if (c === 34) {
        return new _M0DTPB6ResultGsRP36Gelisi10moonsearch5codec10CodecErrorE2Ok(sb.val);
      }
      if (c === 92) {
        if (self.pos >= self.chars.len) {
          return _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6257;
        }
        const _bind$4 = self.chars;
        const _bind$5 = self.pos;
        if (_bind$5 < 0 || _bind$5 >= _bind$4.len) {
          $panic();
        }
        const esc = _bind$4.buf[_bind$5];
        self.pos = self.pos + 1 | 0;
        if (esc === 34) {
          _M0IPB13StringBuilderPB6Logger11write__char(sb, 34);
        } else {
          if (esc === 92) {
            _M0IPB13StringBuilderPB6Logger11write__char(sb, 92);
          } else {
            if (esc === 47) {
              _M0IPB13StringBuilderPB6Logger11write__char(sb, 47);
            } else {
              if (esc === 110) {
                _M0IPB13StringBuilderPB6Logger11write__char(sb, 10);
              } else {
                if (esc === 114) {
                  _M0IPB13StringBuilderPB6Logger11write__char(sb, 13);
                } else {
                  if (esc === 116) {
                    _M0IPB13StringBuilderPB6Logger11write__char(sb, 9);
                  } else {
                    if (esc === 98) {
                      _M0IPB13StringBuilderPB6Logger11write__char(sb, 8);
                    } else {
                      if (esc === 102) {
                        _M0IPB13StringBuilderPB6Logger11write__char(sb, 12);
                      } else {
                        if (esc === 117) {
                          if ((self.pos + 4 | 0) > self.chars.len) {
                            return _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6259;
                          }
                          let val = 0;
                          let _tmp = 0;
                          while (true) {
                            const k = _tmp;
                            if (k < 4) {
                              const _bind$6 = self.chars;
                              const _bind$7 = self.pos + k | 0;
                              if (_bind$7 < 0 || _bind$7 >= _bind$6.len) {
                                $panic();
                              }
                              const d = _M0FP36Gelisi10moonsearch5codec10hex__digit(_bind$6.buf[_bind$7]);
                              if (d < 0) {
                                return _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6261;
                              }
                              val = val << 4 | d;
                              _tmp = k + 1 | 0;
                              continue;
                            } else {
                              break;
                            }
                          }
                          self.pos = self.pos + 4 | 0;
                          const _bind$6 = _M0MPC13int3Int8to__char(val);
                          if (_bind$6 === -1) {
                            return _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6263;
                          } else {
                            const _Some = _bind$6;
                            const _ch = _Some;
                            _M0IPB13StringBuilderPB6Logger11write__char(sb, _ch);
                          }
                        } else {
                          const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
                          const _p = "invalid JSON escape '\\";
                          _string_builder.val = `${_string_builder.val}${_p}`;
                          _M0MPB13StringBuilder13write__objectGcE(_string_builder, esc);
                          const _p$2 = "'";
                          _string_builder.val = `${_string_builder.val}${_p$2}`;
                          return new _M0DTPB6ResultGsRP36Gelisi10moonsearch5codec10CodecErrorE3Err(new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson(_string_builder.val));
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      } else {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, c);
      }
      continue;
    } else {
      break;
    }
  }
  return _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__stringN6constrS6265;
}
function _M0MP36Gelisi10moonsearch5codec10JsonReader20parse__string__array(self) {
  const _bind = _M0MP36Gelisi10moonsearch5codec10JsonReader12expect__char(self, 91);
  if (_bind.$tag === 0) {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGRPB5ArrayGsERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
  }
  const out = new _M0TPB5ArrayGsE([], 0);
  if (_M0IPC16option6OptionPB2Eq5equalGcE(_M0MP36Gelisi10moonsearch5codec10JsonReader4peek(self), _M0MP36Gelisi10moonsearch5codec10JsonReader20parse__string__arrayN6constrS6288)) {
    self.pos = self.pos + 1 | 0;
    return new _M0DTPB6ResultGRPB5ArrayGsERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(out);
  }
  while (true) {
    const _bind$2 = _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__string(self);
    if (_bind$2.$tag === 1) {
      const _Ok = _bind$2;
      const _s = _Ok._0;
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, _s);
    } else {
      const _Err = _bind$2;
      const _e = _Err._0;
      return new _M0DTPB6ResultGRPB5ArrayGsERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
    }
    _L: {
      _L$2: {
        const _bind$3 = _M0MP36Gelisi10moonsearch5codec10JsonReader4peek(self);
        if (_bind$3 === -1) {
          break _L$2;
        } else {
          const _Some = _bind$3;
          const _x = _Some;
          switch (_x) {
            case 44: {
              self.pos = self.pos + 1 | 0;
              break;
            }
            case 93: {
              self.pos = self.pos + 1 | 0;
              return new _M0DTPB6ResultGRPB5ArrayGsERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(out);
            }
            default: {
              break _L$2;
            }
          }
        }
        break _L;
      }
      return _M0MP36Gelisi10moonsearch5codec10JsonReader20parse__string__arrayN6constrS6290;
    }
    continue;
  }
}
function _M0MP36Gelisi10moonsearch5codec10JsonReader18parse__string__map(self) {
  const _bind = _M0MP36Gelisi10moonsearch5codec10JsonReader12expect__char(self, 123);
  if (_bind.$tag === 0) {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGRPB3MapGssERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
  }
  const _bind$2 = [];
  const out = _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind$2, 0, 0), undefined);
  if (_M0IPC16option6OptionPB2Eq5equalGcE(_M0MP36Gelisi10moonsearch5codec10JsonReader4peek(self), _M0MP36Gelisi10moonsearch5codec10JsonReader18parse__string__mapN6constrS6306)) {
    self.pos = self.pos + 1 | 0;
    return new _M0DTPB6ResultGRPB3MapGssERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(out);
  }
  while (true) {
    const _bind$3 = _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__string(self);
    let k;
    if (_bind$3.$tag === 1) {
      const _Ok = _bind$3;
      k = _Ok._0;
    } else {
      const _Err = _bind$3;
      const _e = _Err._0;
      return new _M0DTPB6ResultGRPB3MapGssERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
    }
    const _bind$4 = _M0MP36Gelisi10moonsearch5codec10JsonReader12expect__char(self, 58);
    if (_bind$4.$tag === 0) {
      const _Err = _bind$4;
      const _e = _Err._0;
      return new _M0DTPB6ResultGRPB3MapGssERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
    }
    const _bind$5 = _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__string(self);
    let v;
    if (_bind$5.$tag === 1) {
      const _Ok = _bind$5;
      v = _Ok._0;
    } else {
      const _Err = _bind$5;
      const _e = _Err._0;
      return new _M0DTPB6ResultGRPB3MapGssERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
    }
    _M0MPB3Map3setGssE(out, k, v);
    _L: {
      _L$2: {
        const _bind$6 = _M0MP36Gelisi10moonsearch5codec10JsonReader4peek(self);
        if (_bind$6 === -1) {
          break _L$2;
        } else {
          const _Some = _bind$6;
          const _x = _Some;
          switch (_x) {
            case 44: {
              self.pos = self.pos + 1 | 0;
              break;
            }
            case 125: {
              self.pos = self.pos + 1 | 0;
              return new _M0DTPB6ResultGRPB3MapGssERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(out);
            }
            default: {
              break _L$2;
            }
          }
        }
        break _L;
      }
      return _M0MP36Gelisi10moonsearch5codec10JsonReader18parse__string__mapN6constrS6308;
    }
    continue;
  }
}
function _M0MP36Gelisi10moonsearch5codec10JsonReader15parse__document(self) {
  const _bind = _M0MP36Gelisi10moonsearch5codec10JsonReader12expect__char(self, 123);
  if (_bind.$tag === 0) {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
  }
  let id = "";
  let title = "";
  let body = "";
  let tags = new _M0TPB5ArrayGsE([], 0);
  const _bind$2 = [];
  let metadata = _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind$2, 0, 0), undefined);
  let seen_id = false;
  if (_M0IPC16option6OptionPB2Eq5equalGcE(_M0MP36Gelisi10moonsearch5codec10JsonReader4peek(self), _M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6333)) {
    return _M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6335;
  }
  _L: while (true) {
    const _bind$3 = _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__string(self);
    let key;
    if (_bind$3.$tag === 1) {
      const _Ok = _bind$3;
      key = _Ok._0;
    } else {
      const _Err = _bind$3;
      const _e = _Err._0;
      return new _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
    }
    const _bind$4 = _M0MP36Gelisi10moonsearch5codec10JsonReader12expect__char(self, 58);
    if (_bind$4.$tag === 0) {
      const _Err = _bind$4;
      const _e = _Err._0;
      return new _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
    }
    if (key === "id") {
      const _bind$5 = _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__string(self);
      if (_bind$5.$tag === 1) {
        const _Ok = _bind$5;
        const _v = _Ok._0;
        id = _v;
        seen_id = true;
      } else {
        const _Err = _bind$5;
        const _e = _Err._0;
        return new _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
      }
    } else {
      if (key === "title") {
        const _bind$5 = _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__string(self);
        if (_bind$5.$tag === 1) {
          const _Ok = _bind$5;
          const _v = _Ok._0;
          title = _v;
        } else {
          const _Err = _bind$5;
          const _e = _Err._0;
          return new _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
        }
      } else {
        if (key === "body") {
          const _bind$5 = _M0MP36Gelisi10moonsearch5codec10JsonReader13parse__string(self);
          if (_bind$5.$tag === 1) {
            const _Ok = _bind$5;
            const _v = _Ok._0;
            body = _v;
          } else {
            const _Err = _bind$5;
            const _e = _Err._0;
            return new _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
          }
        } else {
          if (key === "tags") {
            const _bind$5 = _M0MP36Gelisi10moonsearch5codec10JsonReader20parse__string__array(self);
            if (_bind$5.$tag === 1) {
              const _Ok = _bind$5;
              const _v = _Ok._0;
              tags = _v;
            } else {
              const _Err = _bind$5;
              const _e = _Err._0;
              return new _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
            }
          } else {
            if (key === "metadata") {
              const _bind$5 = _M0MP36Gelisi10moonsearch5codec10JsonReader18parse__string__map(self);
              if (_bind$5.$tag === 1) {
                const _Ok = _bind$5;
                const _v = _Ok._0;
                metadata = _v;
              } else {
                const _Err = _bind$5;
                const _e = _Err._0;
                return new _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
              }
            } else {
              const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
              const _p = "unknown document field '";
              _string_builder.val = `${_string_builder.val}${_p}`;
              _M0MPB13StringBuilder13write__objectGsE(_string_builder, key);
              const _p$2 = "'";
              _string_builder.val = `${_string_builder.val}${_p$2}`;
              return new _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE3Err(new _M0DTP36Gelisi10moonsearch5codec10CodecError13MalformedJson(_string_builder.val));
            }
          }
        }
      }
    }
    _L$2: {
      _L$3: {
        const _bind$5 = _M0MP36Gelisi10moonsearch5codec10JsonReader4peek(self);
        if (_bind$5 === -1) {
          break _L$3;
        } else {
          const _Some = _bind$5;
          const _x = _Some;
          switch (_x) {
            case 44: {
              self.pos = self.pos + 1 | 0;
              break;
            }
            case 125: {
              self.pos = self.pos + 1 | 0;
              break _L;
            }
            default: {
              break _L$3;
            }
          }
        }
        break _L$2;
      }
      return _M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6337;
    }
    continue;
  }
  if (!seen_id) {
    return _M0MP36Gelisi10moonsearch5codec10JsonReader15parse__documentN6constrS6339;
  }
  return new _M0DTPB6ResultGRP36Gelisi10moonsearch8inverted8DocumentRP36Gelisi10moonsearch5codec10CodecErrorE2Ok(_M0MP36Gelisi10moonsearch8inverted8Document11new_2einner(id, title, body, tags, metadata));
}
function _M0FP36Gelisi10moonsearch5codec23import__documents__json(json) {
  const reader = new _M0TP36Gelisi10moonsearch5codec10JsonReader(_M0MPC16string6String9to__array(json), 0);
  const _bind = _M0MP36Gelisi10moonsearch5codec10JsonReader12expect__char(reader, 91);
  if (_bind.$tag === 0) {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
  }
  const docs = new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentE([], 0);
  if (_M0IPC16option6OptionPB2Eq5equalGcE(_M0MP36Gelisi10moonsearch5codec10JsonReader4peek(reader), _M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6390)) {
    reader.pos = reader.pos + 1 | 0;
    const _bind$2 = _M0MP36Gelisi10moonsearch5codec10JsonReader4peek(reader);
    if (_bind$2 === -1) {
    } else {
      return _M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6392;
    }
    return new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(docs);
  }
  _L: while (true) {
    const _bind$2 = _M0MP36Gelisi10moonsearch5codec10JsonReader15parse__document(reader);
    if (_bind$2.$tag === 1) {
      const _Ok = _bind$2;
      const _d = _Ok._0;
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(docs, _d);
    } else {
      const _Err = _bind$2;
      const _e = _Err._0;
      return new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentERP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
    }
    _L$2: {
      _L$3: {
        const _bind$3 = _M0MP36Gelisi10moonsearch5codec10JsonReader4peek(reader);
        if (_bind$3 === -1) {
          break _L$3;
        } else {
          const _Some = _bind$3;
          const _x = _Some;
          switch (_x) {
            case 44: {
              reader.pos = reader.pos + 1 | 0;
              break;
            }
            case 93: {
              reader.pos = reader.pos + 1 | 0;
              break _L;
            }
            default: {
              break _L$3;
            }
          }
        }
        break _L$2;
      }
      return _M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6394;
    }
    continue;
  }
  const _bind$2 = _M0MP36Gelisi10moonsearch5codec10JsonReader4peek(reader);
  if (_bind$2 === -1) {
  } else {
    return _M0FP36Gelisi10moonsearch5codec23import__documents__jsonN6constrS6396;
  }
  return new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentERP36Gelisi10moonsearch5codec10CodecErrorE2Ok(docs);
}
function _M0FP36Gelisi10moonsearch6hybrid19rerank__mmr_2einner(hits, vectors, lambda, limit) {
  const n = hits.len;
  if (n === 0 || limit <= 0) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch6hybrid9HybridHitE([], 0);
  }
  const clamped_lambda = lambda < 0 ? 0 : lambda > 1 ? 1 : lambda;
  const target = limit < n ? limit : n;
  if (clamped_lambda >= 0.999999999) {
    const out = new _M0TPB5ArrayGRP36Gelisi10moonsearch6hybrid9HybridHitE([], 0);
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < target) {
        if (i < 0 || i >= hits.len) {
          $panic();
        }
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, hits.buf[i]);
        _tmp = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return out;
  }
  if (0 >= hits.len) {
    $panic();
  }
  let min_s = hits.buf[0].score;
  if (0 >= hits.len) {
    $panic();
  }
  let max_s = hits.buf[0].score;
  const _bind = hits.len;
  const _bind$2 = hits.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const h = _bind$2[_];
      if (h.score < min_s) {
        min_s = h.score;
      }
      if (h.score > max_s) {
        max_s = h.score;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const norm_rel = _M0MPC15array5Array4makeGdE(n, 1);
  if (min_s >= 0 && max_s > 1e-12) {
    let _tmp$2 = 0;
    while (true) {
      const i = _tmp$2;
      if (i < n) {
        if (i < 0 || i >= hits.len) {
          $panic();
        }
        const _bind$3 = hits.buf[i].score / max_s;
        if (i < 0 || i >= norm_rel.len) {
          $panic();
        }
        norm_rel.buf[i] = _bind$3;
        _tmp$2 = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  } else {
    const span = max_s - min_s;
    let _tmp$2 = 0;
    while (true) {
      const i = _tmp$2;
      if (i < n) {
        let _bind$3;
        if (span <= 1e-12) {
          _bind$3 = 1;
        } else {
          if (i < 0 || i >= hits.len) {
            $panic();
          }
          _bind$3 = (hits.buf[i].score - min_s) / span;
        }
        if (i < 0 || i >= norm_rel.len) {
          $panic();
        }
        norm_rel.buf[i] = _bind$3;
        _tmp$2 = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  }
  const selected_indices = new _M0TPB5ArrayGiE([], 0);
  const chosen = _M0MPC15array5Array4makeGbE(n, false);
  _M0MPC15array5Array4pushGiE(selected_indices, 0);
  if (0 >= chosen.len) {
    $panic();
  }
  chosen.buf[0] = true;
  while (true) {
    if (selected_indices.len < target) {
      let best_idx = -1;
      let best_mmr = -1e+300;
      let _tmp$2 = 0;
      while (true) {
        const i = _tmp$2;
        if (i < n) {
          _L: {
            if (i < 0 || i >= chosen.len) {
              $panic();
            }
            if (chosen.buf[i]) {
              break _L;
            }
            let max_sim = 0;
            if (i < 0 || i >= hits.len) {
              $panic();
            }
            const _bind$3 = _M0MPB3Map3getGsRPB5ArrayGdEE(vectors, hits.buf[i].doc_id);
            if (_bind$3 === undefined) {
            } else {
              const _Some = _bind$3;
              const _vi = _Some;
              const _bind$4 = selected_indices.len;
              const _bind$5 = selected_indices.buf;
              let _tmp$3 = 0;
              while (true) {
                const _ = _tmp$3;
                if (_ < _bind$4) {
                  const sel = _bind$5[_];
                  if (sel < 0 || sel >= hits.len) {
                    $panic();
                  }
                  const _bind$6 = _M0MPB3Map3getGsRPB5ArrayGdEE(vectors, hits.buf[sel].doc_id);
                  if (_bind$6 === undefined) {
                  } else {
                    const _Some$2 = _bind$6;
                    const _vs = _Some$2;
                    const sim = _M0FP36Gelisi10moonsearch6vector18cosine__similarity(_vi, _vs);
                    if (sim > max_sim) {
                      max_sim = sim;
                    }
                  }
                  _tmp$3 = _ + 1 | 0;
                  continue;
                } else {
                  break;
                }
              }
            }
            if (i < 0 || i >= norm_rel.len) {
              $panic();
            }
            const mmr = clamped_lambda * norm_rel.buf[i] - (1 - clamped_lambda) * max_sim;
            if (mmr > best_mmr) {
              best_mmr = mmr;
              best_idx = i;
            }
            break _L;
          }
          _tmp$2 = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if (best_idx < 0) {
        break;
      }
      _M0MPC15array5Array4pushGiE(selected_indices, best_idx);
      const _bind$3 = best_idx;
      if (_bind$3 < 0 || _bind$3 >= chosen.len) {
        $panic();
      }
      chosen.buf[_bind$3] = true;
      continue;
    } else {
      break;
    }
  }
  const out = new _M0TPB5ArrayGRP36Gelisi10moonsearch6hybrid9HybridHitE([], 0);
  const _bind$3 = selected_indices.len;
  const _bind$4 = selected_indices.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const idx = _bind$4[_];
      if (idx < 0 || idx >= hits.len) {
        $panic();
      }
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, hits.buf[idx]);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP36Gelisi10moonsearch6hybrid12merge__spans(spans) {
  if (spans.len === 0) {
    return new _M0TPB5ArrayGUiiEE([], 0);
  }
  _M0MPC15array5Array8sort__byGUiiEE(spans, (a, b) => a._0 !== b._0 ? a._0 - b._0 | 0 : a._1 - b._1 | 0);
  if (0 >= spans.len) {
    $panic();
  }
  const merged = new _M0TPB5ArrayGUiiEE([spans.buf[0]], 1);
  let _tmp = 1;
  while (true) {
    const i = _tmp;
    if (i < spans.len) {
      if (i < 0 || i >= spans.len) {
        $panic();
      }
      const cur = spans.buf[i];
      const last_idx = merged.len - 1 | 0;
      if (last_idx < 0 || last_idx >= merged.len) {
        $panic();
      }
      const last = merged.buf[last_idx];
      if (cur._0 <= last._1) {
        const new_end = cur._1 > last._1 ? cur._1 : last._1;
        const _bind = { _0: last._0, _1: new_end };
        if (last_idx < 0 || last_idx >= merged.len) {
          $panic();
        }
        merged.buf[last_idx] = _bind;
      } else {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(merged, cur);
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return merged;
}
function _M0FP36Gelisi10moonsearch6hybrid18is__boundary__char(c) {
  return c === 32 || (c === 9 || (c === 10 || (c === 13 || (c === 65292 || (c === 12290 || (c === 44 || c === 46))))));
}
function _M0FP36Gelisi10moonsearch6hybrid12slice__chars(chars, start, end) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const lo = start < 0 ? 0 : start;
  const hi = end > chars.len ? chars.len : end;
  let _tmp = lo;
  while (true) {
    const i = _tmp;
    if (i < hi) {
      if (i < 0 || i >= chars.len) {
        $panic();
      }
      _M0IPB13StringBuilderPB6Logger11write__char(sb, chars.buf[i]);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return sb.val;
}
function _M0FP36Gelisi10moonsearch6hybrid26highlight__snippet_2einner(text, query_terms, tokenizer, config) {
  const chars = _M0MPC16string6String9to__array(text);
  const n = chars.len;
  if (n === 0) {
    return "";
  }
  const max_c = config.max_chars < 20 ? 20 : config.max_chars;
  const _bind = [];
  const target_terms = _M0MPB3Map3MapGsbE(new _M0TPB9ArrayViewGUsbEE(_bind, 0, 0), undefined);
  const _bind$2 = query_terms.len;
  const _bind$3 = query_terms.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const raw = _bind$3[_];
      const norm_raw = _M0MPC16string6String9to__lower(_M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(raw, undefined)));
      if (norm_raw.length > 0) {
        _M0MPB3Map3setGsbE(target_terms, norm_raw, true);
      }
      const _bind$4 = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer5terms(tokenizer, raw);
      const _bind$5 = _bind$4.len;
      const _bind$6 = _bind$4.buf;
      let _tmp$2 = 0;
      while (true) {
        const _$2 = _tmp$2;
        if (_$2 < _bind$5) {
          const t = _bind$6[_$2];
          _M0MPB3Map3setGsbE(target_terms, t, true);
          _tmp$2 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const raw_spans = new _M0TPB5ArrayGUiiEE([], 0);
  if (!(target_terms.size === 0)) {
    const doc_tokens = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer8tokenize(tokenizer, text);
    const _bind$4 = doc_tokens.len;
    const _bind$5 = doc_tokens.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const tok = _bind$5[_];
        const _bind$6 = _M0MPB3Map3getGsbE(target_terms, tok.text);
        if (_bind$6 === -1) {
        } else {
          if (tok.start_offset >= 0 && (tok.end_offset <= n && tok.start_offset < tok.end_offset)) {
            _M0MPC15array5Array4pushGRPB5ArrayGdEE(raw_spans, { _0: tok.start_offset, _1: tok.end_offset });
          }
        }
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  }
  const spans = _M0FP36Gelisi10moonsearch6hybrid12merge__spans(raw_spans);
  if (spans.len === 0) {
    if (n <= max_c) {
      return text;
    }
    let end = max_c;
    while (true) {
      let _tmp$2;
      if (end > (max_c / 2 | 0)) {
        const _bind$4 = end - 1 | 0;
        if (_bind$4 < 0 || _bind$4 >= chars.len) {
          $panic();
        }
        _tmp$2 = !_M0FP36Gelisi10moonsearch6hybrid18is__boundary__char(chars.buf[_bind$4]);
      } else {
        _tmp$2 = false;
      }
      if (_tmp$2) {
        end = end - 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (end <= (max_c / 2 | 0)) {
      end = max_c;
    }
    return `${_M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(_M0FP36Gelisi10moonsearch6hybrid12slice__chars(chars, 0, end), undefined))}${config.ellipsis}`;
  }
  let win_start = 0;
  let win_end = n;
  if (n > max_c) {
    let best_count = -1;
    let best_start = 0;
    const _bind$4 = spans.len;
    const _bind$5 = spans.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const s = _bind$5[_];
        const cand_start_raw = s._0 - (max_c / 4 | 0) | 0;
        const cand_start = cand_start_raw < 0 ? 0 : (cand_start_raw + max_c | 0) > n ? n - max_c | 0 : cand_start_raw;
        const cand_end = cand_start + max_c | 0;
        let cnt = 0;
        const _bind$6 = spans.len;
        const _bind$7 = spans.buf;
        let _tmp$3 = 0;
        while (true) {
          const _$2 = _tmp$3;
          if (_$2 < _bind$6) {
            const sp = _bind$7[_$2];
            if (sp._0 >= cand_start && sp._1 <= cand_end) {
              cnt = cnt + 1 | 0;
            }
            _tmp$3 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        if (cnt > best_count) {
          best_count = cnt;
          best_start = cand_start;
        }
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    win_start = best_start;
    win_end = (best_start + max_c | 0) > n ? n : best_start + max_c | 0;
    if (win_start > 0) {
      if (0 >= spans.len) {
        $panic();
      }
      const first_span_in = spans.buf[0]._0;
      let s_adj = win_start;
      const limit_adj = (win_start + 16 | 0) < first_span_in ? win_start + 16 | 0 : first_span_in;
      while (true) {
        let _tmp$3;
        if (s_adj < limit_adj) {
          const _bind$6 = s_adj;
          if (_bind$6 < 0 || _bind$6 >= chars.len) {
            $panic();
          }
          _tmp$3 = !_M0FP36Gelisi10moonsearch6hybrid18is__boundary__char(chars.buf[_bind$6]);
        } else {
          _tmp$3 = false;
        }
        if (_tmp$3) {
          s_adj = s_adj + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      let _tmp$3;
      if (s_adj < limit_adj) {
        const _bind$6 = s_adj;
        if (_bind$6 < 0 || _bind$6 >= chars.len) {
          $panic();
        }
        _tmp$3 = _M0FP36Gelisi10moonsearch6hybrid18is__boundary__char(chars.buf[_bind$6]);
      } else {
        _tmp$3 = false;
      }
      if (_tmp$3) {
        win_start = s_adj + 1 | 0;
      }
    }
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  if (win_start > 0) {
    const _p = config.ellipsis;
    sb.val = `${sb.val}${_p}`;
  }
  let cursor = win_start;
  const _bind$4 = spans.len;
  const _bind$5 = spans.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const sp = _bind$5[_];
      _L: {
        if (sp._1 <= win_start || sp._0 >= win_end) {
          break _L;
        }
        const lo = sp._0 < win_start ? win_start : sp._0;
        const hi = sp._1 > win_end ? win_end : sp._1;
        if (lo > cursor) {
          const _p = _M0FP36Gelisi10moonsearch6hybrid12slice__chars(chars, cursor, lo);
          sb.val = `${sb.val}${_p}`;
        }
        const _p = config.open_tag;
        sb.val = `${sb.val}${_p}`;
        const _p$2 = _M0FP36Gelisi10moonsearch6hybrid12slice__chars(chars, lo, hi);
        sb.val = `${sb.val}${_p$2}`;
        const _p$3 = config.close_tag;
        sb.val = `${sb.val}${_p$3}`;
        cursor = hi;
        break _L;
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (cursor < win_end) {
    const _p = _M0FP36Gelisi10moonsearch6hybrid12slice__chars(chars, cursor, win_end);
    sb.val = `${sb.val}${_p}`;
  }
  if (win_end < n) {
    const _p = config.ellipsis;
    sb.val = `${sb.val}${_p}`;
  }
  return sb.val;
}
function _M0FP36Gelisi10moonsearch6hybrid18highlight__snippet(text, query_terms, tokenizer$46$opt, config$46$opt) {
  let tokenizer;
  if (tokenizer$46$opt === undefined) {
    tokenizer = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer3new(undefined);
  } else {
    const _Some = tokenizer$46$opt;
    tokenizer = _Some;
  }
  let config;
  if (config$46$opt === undefined) {
    config = _M0MP36Gelisi10moonsearch6hybrid15HighlightConfig7defaultN6recordS6469;
  } else {
    const _Some = config$46$opt;
    config = _Some;
  }
  return _M0FP36Gelisi10moonsearch6hybrid26highlight__snippet_2einner(text, query_terms, tokenizer, config);
}
function _M0FP36Gelisi10moonsearch6hybrid17normalize__minmax(values) {
  const _bind = [];
  const out = _M0MPB3Map3MapGsdE(new _M0TPB9ArrayViewGUsdEE(_bind, 0, 0), undefined);
  if (values.size === 0) {
    return out;
  }
  let min_v = 1e+300;
  let max_v = -1e+300;
  const _it = _M0MPB3Map5iter2GsdE(values);
  while (true) {
    const _bind$2 = _M0MPB5Iter24nextGsdE(_it);
    if (_bind$2 === undefined) {
      break;
    } else {
      const _Some = _bind$2;
      const _x = _Some;
      const _v = _x._1;
      if (_v < min_v) {
        min_v = _v;
      }
      if (_v > max_v) {
        max_v = _v;
      }
      continue;
    }
  }
  const span = max_v - min_v;
  const _it$2 = _M0MPB3Map5iter2GsdE(values);
  while (true) {
    const _bind$2 = _M0MPB5Iter24nextGsdE(_it$2);
    if (_bind$2 === undefined) {
      break;
    } else {
      const _Some = _bind$2;
      const _x = _Some;
      const _k = _x._0;
      const _v = _x._1;
      if (span <= 1e-12) {
        _M0MPB3Map3setGsdE(out, _k, _v > 0 ? 1 : 0);
      } else {
        _M0MPB3Map3setGsdE(out, _k, (_v - min_v) / span);
      }
      continue;
    }
  }
  return out;
}
function _M0FP36Gelisi10moonsearch6hybrid17normalize__zscore(values) {
  const _bind = [];
  const out = _M0MPB3Map3MapGsdE(new _M0TPB9ArrayViewGUsdEE(_bind, 0, 0), undefined);
  const n = values.size;
  if (n === 0) {
    return out;
  }
  let sum = 0;
  const _it = _M0MPB3Map5iter2GsdE(values);
  while (true) {
    const _bind$2 = _M0MPB5Iter24nextGsdE(_it);
    if (_bind$2 === undefined) {
      break;
    } else {
      const _Some = _bind$2;
      const _x = _Some;
      const _v = _x._1;
      sum = sum + _v;
      continue;
    }
  }
  const mean = sum / (n + 0);
  let var_acc = 0;
  const _it$2 = _M0MPB3Map5iter2GsdE(values);
  while (true) {
    const _bind$2 = _M0MPB5Iter24nextGsdE(_it$2);
    if (_bind$2 === undefined) {
      break;
    } else {
      const _Some = _bind$2;
      const _x = _Some;
      const _v = _x._1;
      const d = _v - mean;
      var_acc = var_acc + d * d;
      continue;
    }
  }
  const std = Math.sqrt(var_acc / (n + 0));
  const _it$3 = _M0MPB3Map5iter2GsdE(values);
  while (true) {
    const _bind$2 = _M0MPB5Iter24nextGsdE(_it$3);
    if (_bind$2 === undefined) {
      break;
    } else {
      const _Some = _bind$2;
      const _x = _Some;
      const _k = _x._0;
      const _v = _x._1;
      if (std <= 1e-12) {
        _M0MPB3Map3setGsdE(out, _k, 0.5);
      } else {
        const z = (_v - mean) / std + 3;
        _M0MPB3Map3setGsdE(out, _k, z > 0 ? z : 0);
      }
      continue;
    }
  }
  return out;
}
function _M0FP36Gelisi10moonsearch6hybrid18fuse__hits_2einner(lexical, vector, strategy, limit) {
  const _bind = [];
  const lex_score_map = _M0MPB3Map3MapGsdE(new _M0TPB9ArrayViewGUsdEE(_bind, 0, 0), undefined);
  const _bind$2 = [];
  const lex_rank_map = _M0MPB3Map3MapGsiE(new _M0TPB9ArrayViewGUsiEE(_bind$2, 0, 0), undefined);
  const _bind$3 = [];
  const lex_terms_map = _M0MPB3Map3MapGsRPB5ArrayGsEE(new _M0TPB9ArrayViewGUsRPB5ArrayGsEEE(_bind$3, 0, 0), undefined);
  const all_ids = new _M0TPB5ArrayGsE([], 0);
  const _bind$4 = [];
  const seen = _M0MPB3Map3MapGsbE(new _M0TPB9ArrayViewGUsbEE(_bind$4, 0, 0), undefined);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < lexical.len) {
      if (i < 0 || i >= lexical.len) {
        $panic();
      }
      const h = lexical.buf[i];
      _M0MPB3Map3setGsdE(lex_score_map, h.doc_id, h.score);
      _M0MPB3Map3setGsiE(lex_rank_map, h.doc_id, i + 1 | 0);
      _M0MPB3Map3setGsRPB5ArrayGsEE(lex_terms_map, h.doc_id, h.matched_terms);
      const _bind$5 = _M0MPB3Map3getGsbE(seen, h.doc_id);
      if (_bind$5 === -1) {
        _M0MPB3Map3setGsbE(seen, h.doc_id, true);
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(all_ids, h.doc_id);
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$5 = [];
  const vec_score_map = _M0MPB3Map3MapGsdE(new _M0TPB9ArrayViewGUsdEE(_bind$5, 0, 0), undefined);
  const _bind$6 = [];
  const vec_rank_map = _M0MPB3Map3MapGsiE(new _M0TPB9ArrayViewGUsiEE(_bind$6, 0, 0), undefined);
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < vector.len) {
      if (i < 0 || i >= vector.len) {
        $panic();
      }
      const h = vector.buf[i];
      _M0MPB3Map3setGsdE(vec_score_map, h.id, h.score);
      _M0MPB3Map3setGsiE(vec_rank_map, h.id, i + 1 | 0);
      const _bind$7 = _M0MPB3Map3getGsbE(seen, h.id);
      if (_bind$7 === -1) {
        _M0MPB3Map3setGsbE(seen, h.id, true);
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(all_ids, h.id);
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const fused = new _M0TPB5ArrayGRP36Gelisi10moonsearch6hybrid9HybridHitE([], 0);
  switch (strategy.$tag) {
    case 0: {
      const _Rrf = strategy;
      const _k = _Rrf._0;
      const _lexical_weight = _Rrf._1;
      const _vector_weight = _Rrf._2;
      const eff_k = _k > 0 ? _k : 60;
      const _bind$7 = all_ids.len;
      const _bind$8 = all_ids.buf;
      let _tmp$3 = 0;
      while (true) {
        const _ = _tmp$3;
        if (_ < _bind$7) {
          const id = _bind$8[_];
          const lr = _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(lex_rank_map, id), -1);
          const vr = _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(vec_rank_map, id), -1);
          let s = 0;
          if (lr > 0) {
            s = s + _lexical_weight / (eff_k + (lr + 0));
          }
          if (vr > 0) {
            s = s + _vector_weight / (eff_k + (vr + 0));
          }
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(fused, new _M0TP36Gelisi10moonsearch6hybrid9HybridHit(id, s, _M0MPC16option6Option10unwrap__orGdE(_M0MPB3Map3getGsdE(lex_score_map, id), 0), _M0MPC16option6Option10unwrap__orGdE(_M0MPB3Map3getGsdE(vec_score_map, id), 0), lr, vr, _M0MPC16option6Option10unwrap__orGRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(_M0MPB3Map3getGsRPB5ArrayGsEE(lex_terms_map, id), new _M0TPB5ArrayGsE([], 0)), ""));
          _tmp$3 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      break;
    }
    case 1: {
      const _Linear = strategy;
      const _lexical_weight$2 = _Linear._0;
      const _vector_weight$2 = _Linear._1;
      const norm_l = _M0FP36Gelisi10moonsearch6hybrid17normalize__minmax(lex_score_map);
      const norm_v = _M0FP36Gelisi10moonsearch6hybrid17normalize__minmax(vec_score_map);
      const _bind$9 = all_ids.len;
      const _bind$10 = all_ids.buf;
      let _tmp$4 = 0;
      while (true) {
        const _ = _tmp$4;
        if (_ < _bind$9) {
          const id = _bind$10[_];
          const s = _lexical_weight$2 * _M0MPC16option6Option10unwrap__orGdE(_M0MPB3Map3getGsdE(norm_l, id), 0) + _vector_weight$2 * _M0MPC16option6Option10unwrap__orGdE(_M0MPB3Map3getGsdE(norm_v, id), 0);
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(fused, new _M0TP36Gelisi10moonsearch6hybrid9HybridHit(id, s, _M0MPC16option6Option10unwrap__orGdE(_M0MPB3Map3getGsdE(lex_score_map, id), 0), _M0MPC16option6Option10unwrap__orGdE(_M0MPB3Map3getGsdE(vec_score_map, id), 0), _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(lex_rank_map, id), -1), _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(vec_rank_map, id), -1), _M0MPC16option6Option10unwrap__orGRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(_M0MPB3Map3getGsRPB5ArrayGsEE(lex_terms_map, id), new _M0TPB5ArrayGsE([], 0)), ""));
          _tmp$4 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      break;
    }
    default: {
      const _ZScore = strategy;
      const _lexical_weight$3 = _ZScore._0;
      const _vector_weight$3 = _ZScore._1;
      const norm_l$2 = _M0FP36Gelisi10moonsearch6hybrid17normalize__zscore(lex_score_map);
      const norm_v$2 = _M0FP36Gelisi10moonsearch6hybrid17normalize__zscore(vec_score_map);
      const _bind$11 = all_ids.len;
      const _bind$12 = all_ids.buf;
      let _tmp$5 = 0;
      while (true) {
        const _ = _tmp$5;
        if (_ < _bind$11) {
          const id = _bind$12[_];
          const s = _lexical_weight$3 * _M0MPC16option6Option10unwrap__orGdE(_M0MPB3Map3getGsdE(norm_l$2, id), 0) + _vector_weight$3 * _M0MPC16option6Option10unwrap__orGdE(_M0MPB3Map3getGsdE(norm_v$2, id), 0);
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(fused, new _M0TP36Gelisi10moonsearch6hybrid9HybridHit(id, s, _M0MPC16option6Option10unwrap__orGdE(_M0MPB3Map3getGsdE(lex_score_map, id), 0), _M0MPC16option6Option10unwrap__orGdE(_M0MPB3Map3getGsdE(vec_score_map, id), 0), _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(lex_rank_map, id), -1), _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(vec_rank_map, id), -1), _M0MPC16option6Option10unwrap__orGRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(_M0MPB3Map3getGsRPB5ArrayGsEE(lex_terms_map, id), new _M0TPB5ArrayGsE([], 0)), ""));
          _tmp$5 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
    }
  }
  _M0MPC15array5Array8sort__byGUiiEE(fused, (a, b) => b.score > a.score ? 1 : b.score < a.score ? -1 : _M0IPC16string6StringPB7Compare7compare(a.doc_id, b.doc_id));
  if (limit > 0 && fused.len > limit) {
    const out = new _M0TPB5ArrayGRP36Gelisi10moonsearch6hybrid9HybridHitE([], 0);
    let _tmp$6 = 0;
    while (true) {
      const i = _tmp$6;
      if (i < limit) {
        if (i < 0 || i >= fused.len) {
          $panic();
        }
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, fused.buf[i]);
        _tmp$6 = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return out;
  } else {
    return fused;
  }
}
function _M0FP36Gelisi10moonsearch6hybrid21parse__signed__double(s) {
  const trimmed = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(s, undefined));
  const chars = _M0MPC16string6String9to__array(trimmed);
  if (chars.len === 0) {
    return _M0DTPC16option6OptionGdE4None__;
  }
  let idx = 0;
  let sign = 1;
  if (0 >= chars.len) {
    $panic();
  }
  if (chars.buf[0] === 45) {
    sign = -1;
    idx = 1;
  } else {
    if (0 >= chars.len) {
      $panic();
    }
    if (chars.buf[0] === 43) {
      idx = 1;
    }
  }
  let int_part = 0;
  let frac_part = 0;
  let frac_scale = 0.1;
  let seen_dot = false;
  let digits = 0;
  while (true) {
    if (idx < chars.len) {
      const _bind = idx;
      if (_bind < 0 || _bind >= chars.len) {
        $panic();
      }
      const c = chars.buf[_bind];
      if (c === 46) {
        if (seen_dot) {
          return _M0DTPC16option6OptionGdE4None__;
        }
        seen_dot = true;
      } else {
        if (_M0MPC14char4Char16is__ascii__digit(c)) {
          digits = digits + 1 | 0;
          const d = (c - 48 | 0) + 0;
          if (!seen_dot) {
            int_part = int_part * 10 + d;
          } else {
            frac_part = frac_part + d * frac_scale;
            frac_scale = frac_scale * 0.1;
          }
        } else {
          return _M0DTPC16option6OptionGdE4None__;
        }
      }
      idx = idx + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return digits === 0 ? _M0DTPC16option6OptionGdE4None__ : new _M0DTPC16option6OptionGdE4Some(sign * (int_part + frac_part));
}
function _M0FP36Gelisi10moonsearch6hybrid13lookup__field(doc, key) {
  return key === "id" ? doc.id : key === "title" ? doc.title : _M0MPB3Map3getGssE(doc.metadata, key);
}
function _M0MP36Gelisi10moonsearch6hybrid6Filter7matches(self, doc) {
  switch (self.$tag) {
    case 0: {
      return true;
    }
    case 1: {
      const _Eq = self;
      const _key = _Eq._0;
      const _expected = _Eq._1;
      const _bind = _M0FP36Gelisi10moonsearch6hybrid13lookup__field(doc, _key);
      if (_bind === undefined) {
        return false;
      } else {
        const _Some = _bind;
        const _v = _Some;
        return _v === _expected;
      }
    }
    case 2: {
      const _Ne = self;
      const _key$2 = _Ne._0;
      const _forbidden = _Ne._1;
      const _bind$2 = _M0FP36Gelisi10moonsearch6hybrid13lookup__field(doc, _key$2);
      if (_bind$2 === undefined) {
        return true;
      } else {
        const _Some = _bind$2;
        const _v = _Some;
        return !(_v === _forbidden);
      }
    }
    case 3: {
      const _In = self;
      const _key$3 = _In._0;
      const _allowed = _In._1;
      const _bind$3 = _M0FP36Gelisi10moonsearch6hybrid13lookup__field(doc, _key$3);
      if (_bind$3 === undefined) {
        return false;
      } else {
        const _Some = _bind$3;
        const _v = _Some;
        return _M0MPC15array5Array8containsGsE(_allowed, _v);
      }
    }
    case 4: {
      const _Prefix = self;
      const _key$4 = _Prefix._0;
      const _pref = _Prefix._1;
      const _bind$4 = _M0FP36Gelisi10moonsearch6hybrid13lookup__field(doc, _key$4);
      if (_bind$4 === undefined) {
        return false;
      } else {
        const _Some = _bind$4;
        const _v = _Some;
        return _M0MPC16string6String11has__prefix(_v, new _M0TPC16string10StringView(_pref, 0, _pref.length));
      }
    }
    case 5: {
      const _ContainsTag = self;
      const _tag = _ContainsTag._0;
      const target = _M0MPC16string6String9to__lower(_tag);
      const _bind$5 = doc.tags;
      const _bind$6 = _bind$5.len;
      const _bind$7 = _bind$5.buf;
      let _tmp = 0;
      while (true) {
        const _ = _tmp;
        if (_ < _bind$6) {
          const t = _bind$7[_];
          if (_M0MPC16string6String9to__lower(t) === target) {
            return true;
          }
          _tmp = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return false;
    }
    case 6: {
      const _Range = self;
      const _key$5 = _Range._0;
      const _min = _Range._1;
      const _max = _Range._2;
      const _bind$8 = _M0FP36Gelisi10moonsearch6hybrid13lookup__field(doc, _key$5);
      if (_bind$8 === undefined) {
        return false;
      } else {
        const _Some = _bind$8;
        const _raw = _Some;
        const _bind$9 = _M0FP36Gelisi10moonsearch6hybrid21parse__signed__double(_raw);
        if (_bind$9.$tag === 0) {
          return false;
        } else {
          const _Some$2 = _bind$9;
          const _v = _Some$2._0;
          let ok_min;
          if (_min.$tag === 1) {
            const _Some$3 = _min;
            const _lo = _Some$3._0;
            ok_min = _v >= _lo;
          } else {
            ok_min = true;
          }
          let ok_max;
          if (_max.$tag === 1) {
            const _Some$3 = _max;
            const _hi = _Some$3._0;
            ok_max = _v <= _hi;
          } else {
            ok_max = true;
          }
          return ok_min && ok_max;
        }
      }
    }
    case 7: {
      const _And = self;
      const _children = _And._0;
      const _bind$9 = _children.len;
      const _bind$10 = _children.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$9) {
          const child = _bind$10[_];
          if (!_M0MP36Gelisi10moonsearch6hybrid6Filter7matches(child, doc)) {
            return false;
          }
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return true;
    }
    case 8: {
      const _Or = self;
      const _children$2 = _Or._0;
      if (_children$2.len === 0) {
        return false;
      }
      const _bind$11 = _children$2.len;
      const _bind$12 = _children$2.buf;
      let _tmp$3 = 0;
      while (true) {
        const _ = _tmp$3;
        if (_ < _bind$11) {
          const child = _bind$12[_];
          if (_M0MP36Gelisi10moonsearch6hybrid6Filter7matches(child, doc)) {
            return true;
          }
          _tmp$3 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return false;
    }
    default: {
      const _Not = self;
      const _inner = _Not._0;
      return !_M0MP36Gelisi10moonsearch6hybrid6Filter7matches(_inner, doc);
    }
  }
}
function _M0FP36Gelisi10moonsearch6hybrid17filter__documents(docs, filter) {
  const out = new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted8DocumentE([], 0);
  const _bind = docs.len;
  const _bind$2 = docs.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const d = _bind$2[_];
      if (_M0MP36Gelisi10moonsearch6hybrid6Filter7matches(filter, d)) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, d);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP36Gelisi10moonsearch6hybrid12lex__compare(a, b) {
  const ca = _M0MPC16string6String9to__array(a);
  const cb = _M0MPC16string6String9to__array(b);
  const n = ca.len < cb.len ? ca.len : cb.len;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < n) {
      if (i < 0 || i >= ca.len) {
        $panic();
      }
      const da = ca.buf[i];
      if (i < 0 || i >= cb.len) {
        $panic();
      }
      const db = cb.buf[i];
      if (da !== db) {
        return da - db | 0;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return ca.len - cb.len | 0;
}
function _M0FP36Gelisi10moonsearch6hybrid15compute__facets(docs, keys) {
  const _bind = [];
  const result = _M0MPB3Map3MapGsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(new _M0TPB9ArrayViewGUsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEEE(_bind, 0, 0), undefined);
  const _bind$2 = keys.len;
  const _bind$3 = keys.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const key = _bind$3[_];
      const _bind$4 = [];
      const counts = _M0MPB3Map3MapGsiE(new _M0TPB9ArrayViewGUsiEE(_bind$4, 0, 0), undefined);
      if (key === "tags") {
        const _bind$5 = docs.len;
        const _bind$6 = docs.buf;
        let _tmp$2 = 0;
        while (true) {
          const _$2 = _tmp$2;
          if (_$2 < _bind$5) {
            const doc = _bind$6[_$2];
            const _bind$7 = [];
            const seen_doc_tag = _M0MPB3Map3MapGsbE(new _M0TPB9ArrayViewGUsbEE(_bind$7, 0, 0), undefined);
            const _bind$8 = doc.tags;
            const _bind$9 = _bind$8.len;
            const _bind$10 = _bind$8.buf;
            let _tmp$3 = 0;
            while (true) {
              const _$3 = _tmp$3;
              if (_$3 < _bind$9) {
                const tag = _bind$10[_$3];
                const _bind$11 = _M0MPB3Map3getGsbE(seen_doc_tag, tag);
                if (_bind$11 === -1) {
                  _M0MPB3Map3setGsbE(seen_doc_tag, tag, true);
                  _M0MPB3Map3setGsiE(counts, tag, _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(counts, tag), 0) + 1 | 0);
                }
                _tmp$3 = _$3 + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            _tmp$2 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      } else {
        const _bind$5 = docs.len;
        const _bind$6 = docs.buf;
        let _tmp$2 = 0;
        while (true) {
          const _$2 = _tmp$2;
          if (_$2 < _bind$5) {
            const doc = _bind$6[_$2];
            const _bind$7 = _M0MPB3Map3getGssE(doc.metadata, key);
            if (_bind$7 === undefined) {
            } else {
              const _Some = _bind$7;
              const _v = _Some;
              _M0MPB3Map3setGsiE(counts, _v, _M0MPC16option6Option10unwrap__orGiE(_M0MPB3Map3getGsiE(counts, _v), 0) + 1 | 0);
            }
            _tmp$2 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      const buckets = new _M0TPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketE([], 0);
      const _it = _M0MPB3Map5iter2GsiE(counts);
      while (true) {
        const _bind$5 = _M0MPB5Iter24nextGsiE(_it);
        if (_bind$5 === undefined) {
          break;
        } else {
          const _Some = _bind$5;
          const _x = _Some;
          const _val = _x._0;
          const _cnt = _x._1;
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(buckets, new _M0TP36Gelisi10moonsearch6hybrid11FacetBucket(_val, _cnt));
          continue;
        }
      }
      _M0MPC15array5Array8sort__byGUiiEE(buckets, (a, b) => b.count !== a.count ? b.count - a.count | 0 : _M0FP36Gelisi10moonsearch6hybrid12lex__compare(a.value, b.value));
      _M0MPB3Map3setGsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(result, key, buckets);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return result;
}
function _M0IP36Gelisi10moonsearch5query12LexTokenKindPB2Eq5equal(_x_313, _x_314) {
  switch (_x_313.$tag) {
    case 0: {
      const _Word = _x_313;
      const _$42$x0_315 = _Word._0;
      if (_x_314.$tag === 0) {
        const _Word$2 = _x_314;
        const _$42$y0_316 = _Word$2._0;
        return _$42$x0_315 === _$42$y0_316;
      } else {
        return false;
      }
    }
    case 1: {
      const _Phrase = _x_313;
      const _$42$x0_317 = _Phrase._0;
      if (_x_314.$tag === 1) {
        const _Phrase$2 = _x_314;
        const _$42$y0_318 = _Phrase$2._0;
        return _$42$x0_317 === _$42$y0_318;
      } else {
        return false;
      }
    }
    case 2: {
      if (_x_314.$tag === 2) {
        return true;
      } else {
        return false;
      }
    }
    case 3: {
      if (_x_314.$tag === 3) {
        return true;
      } else {
        return false;
      }
    }
    case 4: {
      if (_x_314.$tag === 4) {
        return true;
      } else {
        return false;
      }
    }
    case 5: {
      if (_x_314.$tag === 5) {
        return true;
      } else {
        return false;
      }
    }
    case 6: {
      if (_x_314.$tag === 6) {
        return true;
      } else {
        return false;
      }
    }
    case 7: {
      if (_x_314.$tag === 7) {
        return true;
      } else {
        return false;
      }
    }
    case 8: {
      if (_x_314.$tag === 8) {
        return true;
      } else {
        return false;
      }
    }
    case 9: {
      if (_x_314.$tag === 9) {
        return true;
      } else {
        return false;
      }
    }
    case 10: {
      if (_x_314.$tag === 10) {
        return true;
      } else {
        return false;
      }
    }
    case 11: {
      if (_x_314.$tag === 11) {
        return true;
      } else {
        return false;
      }
    }
    case 12: {
      if (_x_314.$tag === 12) {
        return true;
      } else {
        return false;
      }
    }
    default: {
      if (_x_314.$tag === 13) {
        return true;
      } else {
        return false;
      }
    }
  }
}
function _M0IP36Gelisi10moonsearch5query15DefaultOperatorPB2Eq5equal(_x_297, _x_298) {
  if (_x_297 === 0) {
    if (_x_298 === 0) {
      return true;
    } else {
      return false;
    }
  } else {
    if (_x_298 === 1) {
      return true;
    } else {
      return false;
    }
  }
}
function _M0MP36Gelisi10moonsearch5query6Parser4peek(self) {
  if (self.pos < self.tokens.len) {
    const _bind = self.tokens;
    const _bind$2 = self.pos;
    if (_bind$2 < 0 || _bind$2 >= _bind.len) {
      $panic();
    }
    return _bind.buf[_bind$2];
  } else {
    const _bind = self.tokens;
    const _bind$2 = self.tokens.len - 1 | 0;
    if (_bind$2 < 0 || _bind$2 >= _bind.len) {
      $panic();
    }
    return _bind.buf[_bind$2];
  }
}
function _M0MP36Gelisi10moonsearch5query6Parser8peek__at(self, offset) {
  const idx = self.pos + offset | 0;
  if (idx >= 0 && idx < self.tokens.len) {
    const _bind = self.tokens;
    if (idx < 0 || idx >= _bind.len) {
      $panic();
    }
    return _bind.buf[idx];
  } else {
    const _bind = self.tokens;
    const _bind$2 = self.tokens.len - 1 | 0;
    if (_bind$2 < 0 || _bind$2 >= _bind.len) {
      $panic();
    }
    return _bind.buf[_bind$2];
  }
}
function _M0MP36Gelisi10moonsearch5query6Parser7advance(self) {
  const tok = _M0MP36Gelisi10moonsearch5query6Parser4peek(self);
  if ((self.pos + 1 | 0) < self.tokens.len) {
    self.pos = self.pos + 1 | 0;
  }
  return tok;
}
function _M0FP36Gelisi10moonsearch5query18parse__nonneg__int(s) {
  const chars = _M0MPC16string6String9to__array(s);
  if (chars.len === 0) {
    return undefined;
  }
  let val = 0;
  const _bind = chars.len;
  const _bind$2 = chars.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = _bind$2[_];
      if (!_M0MPC14char4Char16is__ascii__digit(c)) {
        return undefined;
      }
      val = (Math.imul(val, 10) | 0) + (c - 48 | 0) | 0;
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return val;
}
function _M0FP36Gelisi10moonsearch5query18parse__pos__double(s) {
  const chars = _M0MPC16string6String9to__array(s);
  if (chars.len === 0) {
    return _M0DTPC16option6OptionGdE4None__;
  }
  let int_part = 0;
  let frac_part = 0;
  let frac_scale = 0.1;
  let seen_dot = false;
  let digits = 0;
  const _bind = chars.len;
  const _bind$2 = chars.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = _bind$2[_];
      if (c === 46) {
        if (seen_dot) {
          return _M0DTPC16option6OptionGdE4None__;
        }
        seen_dot = true;
      } else {
        if (_M0MPC14char4Char16is__ascii__digit(c)) {
          digits = digits + 1 | 0;
          const d = (c - 48 | 0) + 0;
          if (!seen_dot) {
            int_part = int_part * 10 + d;
          } else {
            frac_part = frac_part + d * frac_scale;
            frac_scale = frac_scale * 0.1;
          }
        } else {
          return _M0DTPC16option6OptionGdE4None__;
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (digits === 0) {
    return _M0DTPC16option6OptionGdE4None__;
  }
  const v = int_part + frac_part;
  return v <= 0 ? _M0DTPC16option6OptionGdE4None__ : new _M0DTPC16option6OptionGdE4Some(v);
}
function _M0FP36Gelisi10moonsearch5query14starts__clause(kind) {
  switch (kind.$tag) {
    case 0: {
      return true;
    }
    case 1: {
      return true;
    }
    case 2: {
      return true;
    }
    case 6: {
      return true;
    }
    case 7: {
      return true;
    }
    case 8: {
      return true;
    }
    case 10: {
      return true;
    }
    default: {
      return false;
    }
  }
}
function _M0MP36Gelisi10moonsearch5query10ParseError3new(message, position) {
  return new _M0TP36Gelisi10moonsearch5query10ParseError(message, position);
}
function _M0MP36Gelisi10moonsearch5query6Parser22parse__optional__boost(self) {
  const _bind = _M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind;
  if (_bind.$tag === 12) {
    const caret_tok = _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
    const _bind$2 = _M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind;
    if (_bind$2.$tag === 0) {
      const _Word = _bind$2;
      const _num_str = _Word._0;
      const num_tok = _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
      const _bind$3 = _M0FP36Gelisi10moonsearch5query18parse__pos__double(_num_str);
      if (_bind$3.$tag === 1) {
        const _Some = _bind$3;
        const _v = _Some._0;
        return new _M0DTPB6ResultGdRP36Gelisi10moonsearch5query10ParseErrorE2Ok(_v);
      } else {
        const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
        const _p = "invalid positive boost value '";
        _string_builder.val = `${_string_builder.val}${_p}`;
        _M0MPB13StringBuilder13write__objectGsE(_string_builder, _num_str);
        const _p$2 = "'";
        _string_builder.val = `${_string_builder.val}${_p$2}`;
        return new _M0DTPB6ResultGdRP36Gelisi10moonsearch5query10ParseErrorE3Err(_M0MP36Gelisi10moonsearch5query10ParseError3new(_string_builder.val, num_tok.start));
      }
    } else {
      return new _M0DTPB6ResultGdRP36Gelisi10moonsearch5query10ParseErrorE3Err(_M0MP36Gelisi10moonsearch5query10ParseError3new("expected positive numeric boost after '^'", caret_tok.end));
    }
  } else {
    return _M0MP36Gelisi10moonsearch5query6Parser22parse__optional__boostN6constrS6873;
  }
}
function _M0FP36Gelisi10moonsearch5query21apply__default__field(node, field_name) {
  switch (node.$tag) {
    case 0: {
      return _M0DTP36Gelisi10moonsearch5query9QueryNode5Empty__;
    }
    case 1: {
      return _M0DTP36Gelisi10moonsearch5query9QueryNode8MatchAll__;
    }
    case 2: {
      const _Term = node;
      const _field = _Term._0;
      const _text = _Term._1;
      const _boost = _Term._2;
      let _tmp;
      if (_field === undefined) {
        _tmp = field_name;
      } else {
        const _Some = _field;
        const _f = _Some;
        _tmp = _f;
      }
      return new _M0DTP36Gelisi10moonsearch5query9QueryNode4Term(_tmp, _text, _boost);
    }
    case 3: {
      const _Phrase = node;
      const _field$2 = _Phrase._0;
      const _text$2 = _Phrase._1;
      const _slop = _Phrase._2;
      const _boost$2 = _Phrase._3;
      let _tmp$2;
      if (_field$2 === undefined) {
        _tmp$2 = field_name;
      } else {
        const _Some = _field$2;
        const _f = _Some;
        _tmp$2 = _f;
      }
      return new _M0DTP36Gelisi10moonsearch5query9QueryNode6Phrase(_tmp$2, _text$2, _slop, _boost$2);
    }
    case 4: {
      const _Prefix = node;
      const _field$3 = _Prefix._0;
      const _prefix = _Prefix._1;
      const _boost$3 = _Prefix._2;
      let _tmp$3;
      if (_field$3 === undefined) {
        _tmp$3 = field_name;
      } else {
        const _Some = _field$3;
        const _f = _Some;
        _tmp$3 = _f;
      }
      return new _M0DTP36Gelisi10moonsearch5query9QueryNode6Prefix(_tmp$3, _prefix, _boost$3);
    }
    case 5: {
      const _Fuzzy = node;
      const _field$4 = _Fuzzy._0;
      const _text$3 = _Fuzzy._1;
      const _max_edits = _Fuzzy._2;
      const _boost$4 = _Fuzzy._3;
      let _tmp$4;
      if (_field$4 === undefined) {
        _tmp$4 = field_name;
      } else {
        const _Some = _field$4;
        const _f = _Some;
        _tmp$4 = _f;
      }
      return new _M0DTP36Gelisi10moonsearch5query9QueryNode5Fuzzy(_tmp$4, _text$3, _max_edits, _boost$4);
    }
    case 6: {
      const _Boost = node;
      const _inner = _Boost._0;
      const _b = _Boost._1;
      return new _M0DTP36Gelisi10moonsearch5query9QueryNode5Boost(_M0FP36Gelisi10moonsearch5query21apply__default__field(_inner, field_name), _b);
    }
    case 7: {
      const _Not = node;
      const _inner$2 = _Not._0;
      return new _M0DTP36Gelisi10moonsearch5query9QueryNode3Not(_M0FP36Gelisi10moonsearch5query21apply__default__field(_inner$2, field_name));
    }
    case 8: {
      const _And = node;
      const _a = _And._0;
      const _b$2 = _And._1;
      return new _M0DTP36Gelisi10moonsearch5query9QueryNode3And(_M0FP36Gelisi10moonsearch5query21apply__default__field(_a, field_name), _M0FP36Gelisi10moonsearch5query21apply__default__field(_b$2, field_name));
    }
    default: {
      const _Or = node;
      const _a$2 = _Or._0;
      const _b$3 = _Or._1;
      return new _M0DTP36Gelisi10moonsearch5query9QueryNode2Or(_M0FP36Gelisi10moonsearch5query21apply__default__field(_a$2, field_name), _M0FP36Gelisi10moonsearch5query21apply__default__field(_b$3, field_name));
    }
  }
}
function _M0MP36Gelisi10moonsearch5query6Parser24parse__atom__with__field(self, field) {
  const tok = _M0MP36Gelisi10moonsearch5query6Parser4peek(self);
  const _bind = tok.kind;
  switch (_bind.$tag) {
    case 1: {
      const _Phrase = _bind;
      const _text = _Phrase._0;
      _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
      let slop = 0;
      if (_M0IP36Gelisi10moonsearch5query12LexTokenKindPB2Eq5equal(_M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind, _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Tilde__)) {
        const tilde_tok = _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
        const _bind$2 = _M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind;
        if (_bind$2.$tag === 0) {
          const _Word = _bind$2;
          const _num_str = _Word._0;
          const _bind$3 = _M0FP36Gelisi10moonsearch5query18parse__nonneg__int(_num_str);
          if (_bind$3 === undefined) {
            const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
            const _p = "invalid phrase slop '";
            _string_builder.val = `${_string_builder.val}${_p}`;
            _M0MPB13StringBuilder13write__objectGsE(_string_builder, _num_str);
            const _p$2 = "' after '~'";
            _string_builder.val = `${_string_builder.val}${_p$2}`;
            return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_M0MP36Gelisi10moonsearch5query10ParseError3new(_string_builder.val, tilde_tok.end));
          } else {
            const _Some = _bind$3;
            const _v = _Some;
            _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
            slop = _v;
          }
        } else {
          slop = 1;
        }
      }
      const _bind$2 = _M0MP36Gelisi10moonsearch5query6Parser22parse__optional__boost(self);
      let boost;
      if (_bind$2.$tag === 1) {
        const _Ok = _bind$2;
        boost = _Ok._0;
      } else {
        const _Err = _bind$2;
        const _e = _Err._0;
        return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
      }
      return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(new _M0DTP36Gelisi10moonsearch5query9QueryNode6Phrase(field, _text, slop, boost));
    }
    case 0: {
      const _Word = _bind;
      const _text$2 = _Word._0;
      _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
      const _bind$3 = _M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind;
      switch (_bind$3.$tag) {
        case 10: {
          _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
          const _bind$4 = _M0MP36Gelisi10moonsearch5query6Parser22parse__optional__boost(self);
          let boost$2;
          if (_bind$4.$tag === 1) {
            const _Ok = _bind$4;
            boost$2 = _Ok._0;
          } else {
            const _Err = _bind$4;
            const _e = _Err._0;
            return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
          }
          return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(new _M0DTP36Gelisi10moonsearch5query9QueryNode6Prefix(field, _text$2, boost$2));
        }
        case 11: {
          const tilde_tok = _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
          let edits = self.options.default_fuzzy_edits;
          if (_M0MP36Gelisi10moonsearch5query6Parser4peek(self).start === tilde_tok.end) {
            const _bind$5 = _M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind;
            if (_bind$5.$tag === 0) {
              const _Word$2 = _bind$5;
              const _num_str = _Word$2._0;
              const _bind$6 = _M0FP36Gelisi10moonsearch5query18parse__nonneg__int(_num_str);
              if (_bind$6 === undefined) {
                const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
                const _p = "invalid fuzzy edit distance '";
                _string_builder.val = `${_string_builder.val}${_p}`;
                _M0MPB13StringBuilder13write__objectGsE(_string_builder, _num_str);
                const _p$2 = "' after '~'";
                _string_builder.val = `${_string_builder.val}${_p$2}`;
                return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_M0MP36Gelisi10moonsearch5query10ParseError3new(_string_builder.val, tilde_tok.end));
              } else {
                const _Some = _bind$6;
                const _v = _Some;
                _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
                edits = _v > 3 ? 3 : _v;
              }
            }
          }
          const _bind$5 = _M0MP36Gelisi10moonsearch5query6Parser22parse__optional__boost(self);
          let boost$3;
          if (_bind$5.$tag === 1) {
            const _Ok = _bind$5;
            boost$3 = _Ok._0;
          } else {
            const _Err = _bind$5;
            const _e = _Err._0;
            return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
          }
          return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(new _M0DTP36Gelisi10moonsearch5query9QueryNode5Fuzzy(field, _text$2, edits, boost$3));
        }
        default: {
          const _bind$6 = _M0MP36Gelisi10moonsearch5query6Parser22parse__optional__boost(self);
          let boost$4;
          if (_bind$6.$tag === 1) {
            const _Ok = _bind$6;
            boost$4 = _Ok._0;
          } else {
            const _Err = _bind$6;
            const _e = _Err._0;
            return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
          }
          return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(new _M0DTP36Gelisi10moonsearch5query9QueryNode4Term(field, _text$2, boost$4));
        }
      }
    }
    default: {
      return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_M0MP36Gelisi10moonsearch5query10ParseError3new("expected term or quoted phrase after field selector", tok.start));
    }
  }
}
function _M0MP36Gelisi10moonsearch5query6Parser9parse__or(self) {
  const _bind = _M0MP36Gelisi10moonsearch5query6Parser10parse__and(self);
  let left;
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    left = _Ok._0;
  } else {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
  }
  while (true) {
    const _bind$2 = _M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind;
    if (_bind$2.$tag === 5) {
      _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
      const _bind$3 = _M0MP36Gelisi10moonsearch5query6Parser10parse__and(self);
      let right;
      if (_bind$3.$tag === 1) {
        const _Ok = _bind$3;
        right = _Ok._0;
      } else {
        const _Err = _bind$3;
        const _e = _Err._0;
        return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
      }
      left = new _M0DTP36Gelisi10moonsearch5query9QueryNode2Or(left, right);
    } else {
      if (_M0IP36Gelisi10moonsearch5query15DefaultOperatorPB2Eq5equal(self.options.default_op, 1) && (_M0FP36Gelisi10moonsearch5query14starts__clause(_M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind) && (_M0IP016_24default__implPB2Eq10not__equalGRP36Gelisi10moonsearch5query12LexTokenKindE(_M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind, _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Minus__) && _M0IP016_24default__implPB2Eq10not__equalGRP36Gelisi10moonsearch5query12LexTokenKindE(_M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind, _M0DTP36Gelisi10moonsearch5query12LexTokenKind4Plus__)))) {
        const _bind$3 = _M0MP36Gelisi10moonsearch5query6Parser10parse__and(self);
        let right;
        if (_bind$3.$tag === 1) {
          const _Ok = _bind$3;
          right = _Ok._0;
        } else {
          const _Err = _bind$3;
          const _e = _Err._0;
          return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
        }
        left = new _M0DTP36Gelisi10moonsearch5query9QueryNode2Or(left, right);
      } else {
        break;
      }
    }
    continue;
  }
  return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(left);
}
function _M0MP36Gelisi10moonsearch5query6Parser10parse__and(self) {
  const _bind = _M0MP36Gelisi10moonsearch5query6Parser12parse__unary(self);
  let left;
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    left = _Ok._0;
  } else {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
  }
  _L: while (true) {
    _L$2: {
      _L$3: {
        const _bind$2 = _M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind;
        switch (_bind$2.$tag) {
          case 4: {
            _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
            const _bind$3 = _M0MP36Gelisi10moonsearch5query6Parser12parse__unary(self);
            let right;
            if (_bind$3.$tag === 1) {
              const _Ok = _bind$3;
              right = _Ok._0;
            } else {
              const _Err = _bind$3;
              const _e = _Err._0;
              return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
            }
            left = new _M0DTP36Gelisi10moonsearch5query9QueryNode3And(left, right);
            break;
          }
          case 7: {
            break _L$3;
          }
          case 8: {
            break _L$3;
          }
          default: {
            if (_M0IP36Gelisi10moonsearch5query15DefaultOperatorPB2Eq5equal(self.options.default_op, 0) && _M0FP36Gelisi10moonsearch5query14starts__clause(_M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind)) {
              const _bind$4 = _M0MP36Gelisi10moonsearch5query6Parser12parse__unary(self);
              let right$2;
              if (_bind$4.$tag === 1) {
                const _Ok = _bind$4;
                right$2 = _Ok._0;
              } else {
                const _Err = _bind$4;
                const _e = _Err._0;
                return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
              }
              left = new _M0DTP36Gelisi10moonsearch5query9QueryNode3And(left, right$2);
            } else {
              break _L;
            }
          }
        }
        break _L$2;
      }
      const _bind$2 = _M0MP36Gelisi10moonsearch5query6Parser12parse__unary(self);
      let right;
      if (_bind$2.$tag === 1) {
        const _Ok = _bind$2;
        right = _Ok._0;
      } else {
        const _Err = _bind$2;
        const _e = _Err._0;
        return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
      }
      left = new _M0DTP36Gelisi10moonsearch5query9QueryNode3And(left, right);
    }
    continue;
  }
  return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(left);
}
function _M0MP36Gelisi10moonsearch5query6Parser12parse__unary(self) {
  _L: while (true) {
    _L$2: {
      const _bind = _M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind;
      switch (_bind.$tag) {
        case 6: {
          break _L$2;
        }
        case 8: {
          break _L$2;
        }
        case 7: {
          _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
          continue _L;
        }
        default: {
          return _M0MP36Gelisi10moonsearch5query6Parser14parse__primary(self);
        }
      }
    }
    _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
    const _bind = _M0MP36Gelisi10moonsearch5query6Parser12parse__unary(self);
    let inner;
    if (_bind.$tag === 1) {
      const _Ok = _bind;
      inner = _Ok._0;
    } else {
      const _Err = _bind;
      const _e = _Err._0;
      return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
    }
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(new _M0DTP36Gelisi10moonsearch5query9QueryNode3Not(inner));
  }
}
function _M0MP36Gelisi10moonsearch5query6Parser14parse__primary(self) {
  const tok = _M0MP36Gelisi10moonsearch5query6Parser4peek(self);
  const _bind = tok.kind;
  switch (_bind.$tag) {
    case 2: {
      const open_tok = _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
      const _bind$2 = _M0MP36Gelisi10moonsearch5query6Parser9parse__or(self);
      let inner;
      if (_bind$2.$tag === 1) {
        const _Ok = _bind$2;
        inner = _Ok._0;
      } else {
        const _Err = _bind$2;
        const _e = _Err._0;
        return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
      }
      if (_M0IP016_24default__implPB2Eq10not__equalGRP36Gelisi10moonsearch5query12LexTokenKindE(_M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind, _M0DTP36Gelisi10moonsearch5query12LexTokenKind6RParen__)) {
        const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
        const _p = "missing closing ')' for group opened at offset ";
        _string_builder.val = `${_string_builder.val}${_p}`;
        _M0MPB13StringBuilder13write__objectGiE(_string_builder, open_tok.start);
        return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_M0MP36Gelisi10moonsearch5query10ParseError3new(_string_builder.val, _M0MP36Gelisi10moonsearch5query6Parser4peek(self).start));
      }
      _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
      const _bind$3 = _M0MP36Gelisi10moonsearch5query6Parser22parse__optional__boost(self);
      let boost;
      if (_bind$3.$tag === 1) {
        const _Ok = _bind$3;
        boost = _Ok._0;
      } else {
        const _Err = _bind$3;
        const _e = _Err._0;
        return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
      }
      return boost === 1 ? new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(inner) : new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(new _M0DTP36Gelisi10moonsearch5query9QueryNode5Boost(inner, boost));
    }
    case 10: {
      _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
      return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(_M0DTP36Gelisi10moonsearch5query9QueryNode8MatchAll__);
    }
    case 0: {
      const _Word = _bind;
      const _field_name = _Word._0;
      if (_M0IP36Gelisi10moonsearch5query12LexTokenKindPB2Eq5equal(_M0MP36Gelisi10moonsearch5query6Parser8peek__at(self, 1).kind, _M0DTP36Gelisi10moonsearch5query12LexTokenKind5Colon__)) {
        _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
        _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
        if (_M0IP36Gelisi10moonsearch5query12LexTokenKindPB2Eq5equal(_M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind, _M0DTP36Gelisi10moonsearch5query12LexTokenKind6LParen__)) {
          _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
          const _bind$4 = _M0MP36Gelisi10moonsearch5query6Parser9parse__or(self);
          let inner$2;
          if (_bind$4.$tag === 1) {
            const _Ok = _bind$4;
            inner$2 = _Ok._0;
          } else {
            const _Err = _bind$4;
            const _e = _Err._0;
            return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
          }
          if (_M0IP016_24default__implPB2Eq10not__equalGRP36Gelisi10moonsearch5query12LexTokenKindE(_M0MP36Gelisi10moonsearch5query6Parser4peek(self).kind, _M0DTP36Gelisi10moonsearch5query12LexTokenKind6RParen__)) {
            return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_M0MP36Gelisi10moonsearch5query10ParseError3new("missing closing ')' after field group", _M0MP36Gelisi10moonsearch5query6Parser4peek(self).start));
          }
          _M0MP36Gelisi10moonsearch5query6Parser7advance(self);
          const _bind$5 = _M0MP36Gelisi10moonsearch5query6Parser22parse__optional__boost(self);
          let boost$2;
          if (_bind$5.$tag === 1) {
            const _Ok = _bind$5;
            boost$2 = _Ok._0;
          } else {
            const _Err = _bind$5;
            const _e = _Err._0;
            return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
          }
          const scoped = _M0FP36Gelisi10moonsearch5query21apply__default__field(inner$2, _field_name);
          return boost$2 === 1 ? new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(scoped) : new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(new _M0DTP36Gelisi10moonsearch5query9QueryNode5Boost(scoped, boost$2));
        } else {
          return _M0MP36Gelisi10moonsearch5query6Parser24parse__atom__with__field(self, _field_name);
        }
      } else {
        return _M0MP36Gelisi10moonsearch5query6Parser24parse__atom__with__field(self, undefined);
      }
    }
    case 1: {
      return _M0MP36Gelisi10moonsearch5query6Parser24parse__atom__with__field(self, undefined);
    }
    default: {
      const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p = "unexpected token at offset ";
      _string_builder.val = `${_string_builder.val}${_p}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder, tok.start);
      return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_M0MP36Gelisi10moonsearch5query10ParseError3new(_string_builder.val, tok.start));
    }
  }
}
function _M0FP36Gelisi10moonsearch5query6is__ws(c) {
  return c === 32 || (c === 9 || (c === 10 || (c === 13 || c === 12288)));
}
function _M0FP36Gelisi10moonsearch5query9is__delim(c) {
  return _M0FP36Gelisi10moonsearch5query6is__ws(c) || (c === 40 || (c === 41 || (c === 58 || (c === 34 || (c === 42 || (c === 126 || (c === 94 || (c === 33 || (c === 38 || c === 124)))))))));
}
function _M0FP36Gelisi10moonsearch5query10lex__query(input) {
  const chars = _M0MPC16string6String9to__array(input);
  const n = chars.len;
  const tokens = new _M0TPB5ArrayGRP36Gelisi10moonsearch5query8LexTokenE([], 0);
  let i = 0;
  while (true) {
    if (i < n) {
      const _bind = i;
      if (_bind < 0 || _bind >= chars.len) {
        $panic();
      }
      const c = chars.buf[_bind];
      if (_M0FP36Gelisi10moonsearch5query6is__ws(c)) {
        i = i + 1 | 0;
        continue;
      }
      const start = i;
      if (c === 40) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(_M0DTP36Gelisi10moonsearch5query12LexTokenKind6LParen__, start, i + 1 | 0));
        i = i + 1 | 0;
        continue;
      }
      if (c === 41) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(_M0DTP36Gelisi10moonsearch5query12LexTokenKind6RParen__, start, i + 1 | 0));
        i = i + 1 | 0;
        continue;
      }
      if (c === 58) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(_M0DTP36Gelisi10moonsearch5query12LexTokenKind5Colon__, start, i + 1 | 0));
        i = i + 1 | 0;
        continue;
      }
      if (c === 42) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(_M0DTP36Gelisi10moonsearch5query12LexTokenKind4Star__, start, i + 1 | 0));
        i = i + 1 | 0;
        continue;
      }
      if (c === 126) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(_M0DTP36Gelisi10moonsearch5query12LexTokenKind5Tilde__, start, i + 1 | 0));
        i = i + 1 | 0;
        continue;
      }
      if (c === 94) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(_M0DTP36Gelisi10moonsearch5query12LexTokenKind5Caret__, start, i + 1 | 0));
        i = i + 1 | 0;
        continue;
      }
      if (c === 43) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(_M0DTP36Gelisi10moonsearch5query12LexTokenKind4Plus__, start, i + 1 | 0));
        i = i + 1 | 0;
        continue;
      }
      if (c === 45) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(_M0DTP36Gelisi10moonsearch5query12LexTokenKind5Minus__, start, i + 1 | 0));
        i = i + 1 | 0;
        continue;
      }
      if (c === 33) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(_M0DTP36Gelisi10moonsearch5query12LexTokenKind3Not__, start, i + 1 | 0));
        i = i + 1 | 0;
        continue;
      }
      if (c === 38) {
        let _tmp;
        if ((i + 1 | 0) < n) {
          const _bind$2 = i + 1 | 0;
          if (_bind$2 < 0 || _bind$2 >= chars.len) {
            $panic();
          }
          _tmp = chars.buf[_bind$2] === 38;
        } else {
          _tmp = false;
        }
        if (_tmp) {
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(_M0DTP36Gelisi10moonsearch5query12LexTokenKind3And__, start, i + 2 | 0));
          i = i + 2 | 0;
          continue;
        } else {
          return new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch5query8LexTokenERP36Gelisi10moonsearch5query10ParseErrorE3Err(_M0MP36Gelisi10moonsearch5query10ParseError3new("unexpected '&'; did you mean '&&' or 'AND'?", start));
        }
      }
      if (c === 124) {
        let _tmp;
        if ((i + 1 | 0) < n) {
          const _bind$2 = i + 1 | 0;
          if (_bind$2 < 0 || _bind$2 >= chars.len) {
            $panic();
          }
          _tmp = chars.buf[_bind$2] === 124;
        } else {
          _tmp = false;
        }
        if (_tmp) {
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(_M0DTP36Gelisi10moonsearch5query12LexTokenKind2Or__, start, i + 2 | 0));
          i = i + 2 | 0;
          continue;
        } else {
          return new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch5query8LexTokenERP36Gelisi10moonsearch5query10ParseErrorE3Err(_M0MP36Gelisi10moonsearch5query10ParseError3new("unexpected '|'; did you mean '||' or 'OR'?", start));
        }
      }
      if (c === 34) {
        i = i + 1 | 0;
        const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
        let closed = false;
        while (true) {
          if (i < n) {
            const _bind$2 = i;
            if (_bind$2 < 0 || _bind$2 >= chars.len) {
              $panic();
            }
            const ch = chars.buf[_bind$2];
            if (ch === 92) {
              if ((i + 1 | 0) < n) {
                const _bind$3 = i + 1 | 0;
                if (_bind$3 < 0 || _bind$3 >= chars.len) {
                  $panic();
                }
                _M0IPB13StringBuilderPB6Logger11write__char(sb, chars.buf[_bind$3]);
                i = i + 2 | 0;
              } else {
                return new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch5query8LexTokenERP36Gelisi10moonsearch5query10ParseErrorE3Err(_M0MP36Gelisi10moonsearch5query10ParseError3new("dangling escape inside quoted phrase", i));
              }
            } else {
              if (ch === 34) {
                closed = true;
                i = i + 1 | 0;
                break;
              } else {
                _M0IPB13StringBuilderPB6Logger11write__char(sb, ch);
                i = i + 1 | 0;
              }
            }
            continue;
          } else {
            break;
          }
        }
        if (!closed) {
          return new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch5query8LexTokenERP36Gelisi10moonsearch5query10ParseErrorE3Err(_M0MP36Gelisi10moonsearch5query10ParseError3new("unterminated quoted phrase", start));
        }
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(new _M0DTP36Gelisi10moonsearch5query12LexTokenKind6Phrase(sb.val), start, i));
        continue;
      }
      const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      while (true) {
        let _tmp;
        if (i < n) {
          const _bind$2 = i;
          if (_bind$2 < 0 || _bind$2 >= chars.len) {
            $panic();
          }
          _tmp = !_M0FP36Gelisi10moonsearch5query9is__delim(chars.buf[_bind$2]);
        } else {
          _tmp = false;
        }
        if (_tmp) {
          let _tmp$2;
          const _bind$2 = i;
          if (_bind$2 < 0 || _bind$2 >= chars.len) {
            $panic();
          }
          if (chars.buf[_bind$2] === 92) {
            _tmp$2 = (i + 1 | 0) < n;
          } else {
            _tmp$2 = false;
          }
          if (_tmp$2) {
            const _bind$3 = i + 1 | 0;
            if (_bind$3 < 0 || _bind$3 >= chars.len) {
              $panic();
            }
            _M0IPB13StringBuilderPB6Logger11write__char(sb, chars.buf[_bind$3]);
            i = i + 2 | 0;
          } else {
            const _bind$3 = i;
            if (_bind$3 < 0 || _bind$3 >= chars.len) {
              $panic();
            }
            _M0IPB13StringBuilderPB6Logger11write__char(sb, chars.buf[_bind$3]);
            i = i + 1 | 0;
          }
          continue;
        } else {
          break;
        }
      }
      const word = sb.val;
      const kind = word === "AND" ? _M0DTP36Gelisi10moonsearch5query12LexTokenKind3And__ : word === "OR" ? _M0DTP36Gelisi10moonsearch5query12LexTokenKind2Or__ : word === "NOT" ? _M0DTP36Gelisi10moonsearch5query12LexTokenKind3Not__ : new _M0DTP36Gelisi10moonsearch5query12LexTokenKind4Word(word);
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(kind, start, i));
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGRPB5ArrayGdEE(tokens, new _M0TP36Gelisi10moonsearch5query8LexToken(_M0DTP36Gelisi10moonsearch5query12LexTokenKind3Eof__, n, n));
  return new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch5query8LexTokenERP36Gelisi10moonsearch5query10ParseErrorE2Ok(tokens);
}
function _M0FP36Gelisi10moonsearch5query20parse__query_2einner(input, options) {
  const _bind = _M0FP36Gelisi10moonsearch5query10lex__query(input);
  let tokens;
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    tokens = _Ok._0;
  } else {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
  }
  if (tokens.len <= 1) {
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(_M0DTP36Gelisi10moonsearch5query9QueryNode5Empty__);
  }
  const parser = new _M0TP36Gelisi10moonsearch5query6Parser(tokens, 0, options);
  const _bind$2 = _M0MP36Gelisi10moonsearch5query6Parser9parse__or(parser);
  let ast;
  if (_bind$2.$tag === 1) {
    const _Ok = _bind$2;
    ast = _Ok._0;
  } else {
    const _Err = _bind$2;
    const _e = _Err._0;
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
  }
  if (_M0IP016_24default__implPB2Eq10not__equalGRP36Gelisi10moonsearch5query12LexTokenKindE(_M0MP36Gelisi10moonsearch5query6Parser4peek(parser).kind, _M0DTP36Gelisi10moonsearch5query12LexTokenKind3Eof__)) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "unexpected trailing token at offset ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, _M0MP36Gelisi10moonsearch5query6Parser4peek(parser).start);
    return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE3Err(_M0MP36Gelisi10moonsearch5query10ParseError3new(_string_builder.val, _M0MP36Gelisi10moonsearch5query6Parser4peek(parser).start));
  }
  return new _M0DTPB6ResultGRP36Gelisi10moonsearch5query9QueryNodeRP36Gelisi10moonsearch5query10ParseErrorE2Ok(ast);
}
function _M0FP36Gelisi10moonsearch5query13scale__scores(scores, factor) {
  if (factor === 1) {
    return scores;
  }
  const _bind = [];
  const out = _M0MPB3Map3MapGiUdRPB5ArrayGsEEE(new _M0TPB9ArrayViewGUiUdRPB5ArrayGsEEEE(_bind, 0, 0), undefined);
  const _it = _M0MPB3Map5iter2GiUdRPB5ArrayGsEEE(scores);
  while (true) {
    const _bind$2 = _M0MPB5Iter24nextGiUdRPB5ArrayGsEEE(_it);
    if (_bind$2 === undefined) {
      break;
    } else {
      const _Some = _bind$2;
      const _x = _Some;
      const _slot = _x._0;
      const _pair = _x._1;
      _M0MPB3Map3setGiUdRPB5ArrayGsEEE(out, _slot, { _0: _pair._0 * factor, _1: _pair._1 });
      continue;
    }
  }
  return out;
}
function _M0FP36Gelisi10moonsearch5query12merge__terms(a, b) {
  const out = _M0MPC15array5Array4copyGRP36Gelisi10moonsearch8inverted7PostingE(a);
  const _bind = b.len;
  const _bind$2 = b.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const t = _bind$2[_];
      if (!_M0MPC15array5Array8containsGsE(out, t)) {
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, t);
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP36Gelisi10moonsearch5query17intersect__scores(left, right) {
  const _bind = [];
  const out = _M0MPB3Map3MapGiUdRPB5ArrayGsEEE(new _M0TPB9ArrayViewGUiUdRPB5ArrayGsEEEE(_bind, 0, 0), undefined);
  const _it = _M0MPB3Map5iter2GiUdRPB5ArrayGsEEE(left);
  while (true) {
    const _bind$2 = _M0MPB5Iter24nextGiUdRPB5ArrayGsEEE(_it);
    if (_bind$2 === undefined) {
      break;
    } else {
      const _Some = _bind$2;
      const _x = _Some;
      const _slot = _x._0;
      const _lp = _x._1;
      const _bind$3 = _M0MPB3Map3getGiUdRPB5ArrayGsEEE(right, _slot);
      if (_bind$3 === undefined) {
      } else {
        const _Some$2 = _bind$3;
        const _rp = _Some$2;
        _M0MPB3Map3setGiUdRPB5ArrayGsEEE(out, _slot, { _0: _lp._0 + _rp._0, _1: _M0FP36Gelisi10moonsearch5query12merge__terms(_lp._1, _rp._1) });
      }
      continue;
    }
  }
  return out;
}
function _M0FP36Gelisi10moonsearch5query16subtract__scores(positive, excluded) {
  const _bind = [];
  const out = _M0MPB3Map3MapGiUdRPB5ArrayGsEEE(new _M0TPB9ArrayViewGUiUdRPB5ArrayGsEEEE(_bind, 0, 0), undefined);
  const _it = _M0MPB3Map5iter2GiUdRPB5ArrayGsEEE(positive);
  while (true) {
    const _bind$2 = _M0MPB5Iter24nextGiUdRPB5ArrayGsEEE(_it);
    if (_bind$2 === undefined) {
      break;
    } else {
      const _Some = _bind$2;
      const _x = _Some;
      const _slot = _x._0;
      const _pair = _x._1;
      const _bind$3 = _M0MPB3Map3getGiUdRPB5ArrayGsEEE(excluded, _slot);
      if (_bind$3 === undefined) {
        _M0MPB3Map3setGiUdRPB5ArrayGsEEE(out, _slot, _pair);
      }
      continue;
    }
  }
  return out;
}
function _M0FP36Gelisi10moonsearch5query13union__scores(left, right) {
  const _bind = [];
  const out = _M0MPB3Map3MapGiUdRPB5ArrayGsEEE(new _M0TPB9ArrayViewGUiUdRPB5ArrayGsEEEE(_bind, 0, 0), undefined);
  const _it = _M0MPB3Map5iter2GiUdRPB5ArrayGsEEE(left);
  while (true) {
    const _bind$2 = _M0MPB5Iter24nextGiUdRPB5ArrayGsEEE(_it);
    if (_bind$2 === undefined) {
      break;
    } else {
      const _Some = _bind$2;
      const _x = _Some;
      const _slot = _x._0;
      const _lp = _x._1;
      _M0MPB3Map3setGiUdRPB5ArrayGsEEE(out, _slot, { _0: _lp._0, _1: _M0MPC15array5Array4copyGRP36Gelisi10moonsearch8inverted7PostingE(_lp._1) });
      continue;
    }
  }
  const _it$2 = _M0MPB3Map5iter2GiUdRPB5ArrayGsEEE(right);
  while (true) {
    const _bind$2 = _M0MPB5Iter24nextGiUdRPB5ArrayGsEEE(_it$2);
    if (_bind$2 === undefined) {
      break;
    } else {
      const _Some = _bind$2;
      const _x = _Some;
      const _slot = _x._0;
      const _rp = _x._1;
      const _bind$3 = _M0MPB3Map3getGiUdRPB5ArrayGsEEE(out, _slot);
      if (_bind$3 === undefined) {
        _M0MPB3Map3setGiUdRPB5ArrayGsEEE(out, _slot, { _0: _rp._0, _1: _M0MPC15array5Array4copyGRP36Gelisi10moonsearch8inverted7PostingE(_rp._1) });
      } else {
        const _Some$2 = _bind$3;
        const _ep = _Some$2;
        _M0MPB3Map3setGiUdRPB5ArrayGsEEE(out, _slot, { _0: _ep._0 + _rp._0, _1: _M0FP36Gelisi10moonsearch5query12merge__terms(_ep._1, _rp._1) });
      }
      continue;
    }
  }
  return out;
}
function _M0FP36Gelisi10moonsearch5query18eval__node__scores(index, node, model) {
  switch (node.$tag) {
    case 0: {
      const _bind = [];
      return _M0MPB3Map3MapGiUdRPB5ArrayGsEEE(new _M0TPB9ArrayViewGUiUdRPB5ArrayGsEEEE(_bind, 0, 0), undefined);
    }
    case 1: {
      const _bind$2 = [];
      const out = _M0MPB3Map3MapGiUdRPB5ArrayGsEEE(new _M0TPB9ArrayViewGUiUdRPB5ArrayGsEEEE(_bind$2, 0, 0), undefined);
      const _bind$3 = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex16all__live__slots(index);
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp = 0;
      while (true) {
        const _ = _tmp;
        if (_ < _bind$4) {
          const slot = _bind$5[_];
          _M0MPB3Map3setGiUdRPB5ArrayGsEEE(out, slot, { _0: 1, _1: new _M0TPB5ArrayGsE([], 0) });
          _tmp = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return out;
    }
    case 2: {
      const _Term = node;
      const _field = _Term._0;
      const _text = _Term._1;
      const _boost = _Term._2;
      return _M0FP36Gelisi10moonsearch5query13scale__scores(_M0MP36Gelisi10moonsearch8inverted13InvertedIndex26term__slot__scores_2einner(index, _text, _field, model), _boost);
    }
    case 3: {
      const _Phrase = node;
      const _field$2 = _Phrase._0;
      const _text$2 = _Phrase._1;
      const _slop = _Phrase._2;
      const _boost$2 = _Phrase._3;
      return _M0FP36Gelisi10moonsearch5query13scale__scores(_M0MP36Gelisi10moonsearch8inverted13InvertedIndex28phrase__slot__scores_2einner(index, _text$2, _field$2, _slop), _boost$2);
    }
    case 4: {
      const _Prefix = node;
      const _field$3 = _Prefix._0;
      const _prefix = _Prefix._1;
      const _boost$3 = _Prefix._2;
      return _M0FP36Gelisi10moonsearch5query13scale__scores(_M0MP36Gelisi10moonsearch8inverted13InvertedIndex28prefix__slot__scores_2einner(index, _prefix, _field$3, model), _boost$3);
    }
    case 5: {
      const _Fuzzy = node;
      const _field$4 = _Fuzzy._0;
      const _text$3 = _Fuzzy._1;
      const _max_edits = _Fuzzy._2;
      const _boost$4 = _Fuzzy._3;
      return _M0FP36Gelisi10moonsearch5query13scale__scores(_M0MP36Gelisi10moonsearch8inverted13InvertedIndex27fuzzy__slot__scores_2einner(index, _text$3, _field$4, _max_edits), _boost$4);
    }
    case 6: {
      const _Boost = node;
      const _inner = _Boost._0;
      const _factor = _Boost._1;
      return _M0FP36Gelisi10moonsearch5query13scale__scores(_M0FP36Gelisi10moonsearch5query18eval__node__scores(index, _inner, model), _factor);
    }
    case 7: {
      const _Not = node;
      const _inner$2 = _Not._0;
      const excluded = _M0FP36Gelisi10moonsearch5query18eval__node__scores(index, _inner$2, model);
      const _bind$6 = [];
      const out$2 = _M0MPB3Map3MapGiUdRPB5ArrayGsEEE(new _M0TPB9ArrayViewGUiUdRPB5ArrayGsEEEE(_bind$6, 0, 0), undefined);
      const _bind$7 = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex16all__live__slots(index);
      const _bind$8 = _bind$7.len;
      const _bind$9 = _bind$7.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$8) {
          const slot = _bind$9[_];
          const _bind$10 = _M0MPB3Map3getGiUdRPB5ArrayGsEEE(excluded, slot);
          if (_bind$10 === undefined) {
            _M0MPB3Map3setGiUdRPB5ArrayGsEEE(out$2, slot, { _0: 1, _1: new _M0TPB5ArrayGsE([], 0) });
          }
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return out$2;
    }
    case 8: {
      const _And = node;
      const _lhs = _And._0;
      const _rhs = _And._1;
      if (_rhs.$tag === 7) {
        const _Not$2 = _rhs;
        const _neg = _Not$2._0;
        const p_scores = _M0FP36Gelisi10moonsearch5query18eval__node__scores(index, _lhs, model);
        if (p_scores.size === 0) {
          return p_scores;
        } else {
          const n_scores = _M0FP36Gelisi10moonsearch5query18eval__node__scores(index, _neg, model);
          return _M0FP36Gelisi10moonsearch5query16subtract__scores(p_scores, n_scores);
        }
      } else {
        if (_lhs.$tag === 7) {
          const _Not$2 = _lhs;
          const _neg = _Not$2._0;
          const p_scores = _M0FP36Gelisi10moonsearch5query18eval__node__scores(index, _rhs, model);
          if (p_scores.size === 0) {
            return p_scores;
          } else {
            const n_scores = _M0FP36Gelisi10moonsearch5query18eval__node__scores(index, _neg, model);
            return _M0FP36Gelisi10moonsearch5query16subtract__scores(p_scores, n_scores);
          }
        } else {
          const ls = _M0FP36Gelisi10moonsearch5query18eval__node__scores(index, _lhs, model);
          if (ls.size === 0) {
            return ls;
          } else {
            const rs = _M0FP36Gelisi10moonsearch5query18eval__node__scores(index, _rhs, model);
            return _M0FP36Gelisi10moonsearch5query17intersect__scores(ls, rs);
          }
        }
      }
    }
    default: {
      const _Or = node;
      const _lhs$2 = _Or._0;
      const _rhs$2 = _Or._1;
      const ls = _M0FP36Gelisi10moonsearch5query18eval__node__scores(index, _lhs$2, model);
      const rs = _M0FP36Gelisi10moonsearch5query18eval__node__scores(index, _rhs$2, model);
      return _M0FP36Gelisi10moonsearch5query13union__scores(ls, rs);
    }
  }
}
function _M0FP36Gelisi10moonsearch5query21execute__node_2einner(index, node, limit, model) {
  if (index.live_docs === 0) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
  }
  const scores = _M0FP36Gelisi10moonsearch5query18eval__node__scores(index, node, model);
  return _M0MP36Gelisi10moonsearch8inverted13InvertedIndex32hits__from__slot__scores_2einner(index, scores, limit);
}
function _M0FP36Gelisi10moonsearch5query22execute__query_2einner(index, dsl, limit, options, model) {
  const _bind = _M0FP36Gelisi10moonsearch5query20parse__query_2einner(dsl, options);
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    const _node = _Ok._0;
    return new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitERP36Gelisi10moonsearch5query10ParseErrorE2Ok(_M0FP36Gelisi10moonsearch5query21execute__node_2einner(index, _node, limit, model));
  } else {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGRPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitERP36Gelisi10moonsearch5query10ParseErrorE3Err(_e);
  }
}
function _M0MP26Gelisi10moonsearch12SearchEngine11new_2einner(tokenizer_config, bm25_config, chunker_config, vector_dim, hnsw_config) {
  const tok = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer11new_2einner(tokenizer_config);
  return new _M0TP26Gelisi10moonsearch12SearchEngine(_M0MP36Gelisi10moonsearch8inverted13InvertedIndex11new_2einner(tok, bm25_config), chunker_config, _M0MP36Gelisi10moonsearch6vector9HnswIndex11new_2einner(hnsw_config), _M0MP36Gelisi10moonsearch6vector12HashEmbedder11new_2einner(vector_dim, tok));
}
function _M0MP26Gelisi10moonsearch12SearchEngine3new(tokenizer_config$46$opt, bm25_config$46$opt, chunker_config$46$opt, vector_dim$46$opt, hnsw_config$46$opt) {
  let tokenizer_config;
  if (tokenizer_config$46$opt === undefined) {
    tokenizer_config = _M0MP36Gelisi10moonsearch9tokenizer15TokenizerConfig7default();
  } else {
    const _Some = tokenizer_config$46$opt;
    tokenizer_config = _Some;
  }
  let bm25_config;
  if (bm25_config$46$opt === undefined) {
    bm25_config = _M0MP36Gelisi10moonsearch8inverted10Bm25Config7defaultN6recordS4751;
  } else {
    const _Some = bm25_config$46$opt;
    bm25_config = _Some;
  }
  let chunker_config;
  if (chunker_config$46$opt === undefined) {
    chunker_config = _M0MP36Gelisi10moonsearch7chunker13ChunkerConfig7defaultN6recordS4439;
  } else {
    const _Some = chunker_config$46$opt;
    chunker_config = _Some;
  }
  let vector_dim;
  if (vector_dim$46$opt === undefined) {
    vector_dim = 128;
  } else {
    const _Some = vector_dim$46$opt;
    vector_dim = _Some;
  }
  let hnsw_config;
  if (hnsw_config$46$opt === undefined) {
    hnsw_config = _M0MP36Gelisi10moonsearch6vector10HnswConfig7defaultN6recordS5537;
  } else {
    const _Some = hnsw_config$46$opt;
    hnsw_config = _Some;
  }
  return _M0MP26Gelisi10moonsearch12SearchEngine11new_2einner(tokenizer_config, bm25_config, chunker_config, vector_dim, hnsw_config);
}
function _M0MP26Gelisi10moonsearch12SearchEngine21add__document_2einner(self, id, title, body, tags, metadata) {
  _M0MP36Gelisi10moonsearch8inverted13InvertedIndex6upsert(self.index, _M0MP36Gelisi10moonsearch8inverted8Document11new_2einner(id, title, body, tags, metadata));
  const vec = _M0MP36Gelisi10moonsearch6vector12HashEmbedder23embed__document_2einner(self.embedder, title, body, tags);
  _M0MP36Gelisi10moonsearch6vector9HnswIndex6upsert(self.vector_index, id, vec);
}
function _M0MP26Gelisi10moonsearch12SearchEngine35add__document__with__vector_2einner(self, id, title, body, embedding, tags, metadata) {
  _M0MP36Gelisi10moonsearch8inverted13InvertedIndex6upsert(self.index, _M0MP36Gelisi10moonsearch8inverted8Document11new_2einner(id, title, body, tags, metadata));
  _M0MP36Gelisi10moonsearch6vector9HnswIndex6upsert(self.vector_index, id, embedding);
}
function _M0MP26Gelisi10moonsearch12SearchEngine21add__markdown_2einner(self, doc_id, markdown, tags) {
  const chunks = _M0FP36Gelisi10moonsearch7chunker23chunk__markdown_2einner(doc_id, markdown, self.chunker_config);
  const _bind = chunks.len;
  const _bind$2 = chunks.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const c = _bind$2[_];
      const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      _M0MPB13StringBuilder13write__objectGsE(_string_builder, doc_id);
      const _p = "#";
      _string_builder.val = `${_string_builder.val}${_p}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder, c.chunk_index);
      const cid = _string_builder.val;
      let title;
      const _p$2 = c.headings;
      if (_p$2.len === 0) {
        title = doc_id;
      } else {
        const _bind$3 = c.headings;
        const _bind$4 = c.headings.len - 1 | 0;
        if (_bind$4 < 0 || _bind$4 >= _bind$3.len) {
          $panic();
        }
        title = _bind$3.buf[_bind$4];
      }
      const _bind$3 = [];
      const meta = _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind$3, 0, 0), undefined);
      _M0MPB3Map3setGssE(meta, "parent_doc", doc_id);
      _M0MPB3Map3setGssE(meta, "chunk_index", _M0MPC13int3Int18to__string_2einner(c.chunk_index, 10));
      _M0MP36Gelisi10moonsearch8inverted13InvertedIndex6upsert(self.index, _M0MP36Gelisi10moonsearch8inverted8Document11new_2einner(cid, title, c.text, tags, meta));
      const vec = _M0MP36Gelisi10moonsearch6vector12HashEmbedder23embed__document_2einner(self.embedder, title, c.text, tags);
      _M0MP36Gelisi10moonsearch6vector9HnswIndex6upsert(self.vector_index, cid, vec);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return chunks;
}
function _M0MP26Gelisi10moonsearch12SearchEngine14search_2einner(self, query, limit, model) {
  return _M0MP36Gelisi10moonsearch8inverted13InvertedIndex14search_2einner(self.index, query, limit, model);
}
function _M0MP26Gelisi10moonsearch12SearchEngine6search(self, query, limit$46$opt, model$46$opt) {
  let limit;
  if (limit$46$opt === undefined) {
    limit = 10;
  } else {
    const _Some = limit$46$opt;
    limit = _Some;
  }
  let model;
  if (model$46$opt === undefined) {
    model = 0;
  } else {
    const _Some = model$46$opt;
    model = _Some;
  }
  return _M0MP26Gelisi10moonsearch12SearchEngine14search_2einner(self, query, limit, model);
}
function _M0MP26Gelisi10moonsearch12SearchEngine22search__phrase_2einner(self, phrase, slop, limit) {
  return _M0MP36Gelisi10moonsearch8inverted13InvertedIndex22search__phrase_2einner(self.index, phrase, slop, limit);
}
function _M0MP26Gelisi10moonsearch12SearchEngine21search__fuzzy_2einner(self, query, max_edits, limit) {
  return _M0MP36Gelisi10moonsearch8inverted13InvertedIndex21search__fuzzy_2einner(self.index, query, max_edits, limit);
}
function _M0MP26Gelisi10moonsearch12SearchEngine19search__dsl_2einner(self, dsl, limit, options, model) {
  return _M0FP36Gelisi10moonsearch5query22execute__query_2einner(self.index, dsl, limit, options, model);
}
function _M0MP26Gelisi10moonsearch12SearchEngine11search__dsl(self, dsl, limit$46$opt, options$46$opt, model$46$opt) {
  let limit;
  if (limit$46$opt === undefined) {
    limit = 10;
  } else {
    const _Some = limit$46$opt;
    limit = _Some;
  }
  let options;
  if (options$46$opt === undefined) {
    options = _M0MP36Gelisi10moonsearch5query12ParseOptions7defaultN6recordS7078;
  } else {
    const _Some = options$46$opt;
    options = _Some;
  }
  let model;
  if (model$46$opt === undefined) {
    model = 0;
  } else {
    const _Some = model$46$opt;
    model = _Some;
  }
  return _M0MP26Gelisi10moonsearch12SearchEngine19search__dsl_2einner(self, dsl, limit, options, model);
}
function _M0MP26Gelisi10moonsearch12SearchEngine15suggest_2einner(self, prefix, limit) {
  return _M0MP36Gelisi10moonsearch8inverted13InvertedIndex15suggest_2einner(self.index, prefix, limit);
}
function _M0MP26Gelisi10moonsearch12SearchEngine24search__semantic_2einner(self, query, limit, ef) {
  const qvec = _M0MP36Gelisi10moonsearch6vector12HashEmbedder5embed(self.embedder, query);
  return _M0MP36Gelisi10moonsearch6vector9HnswIndex14search_2einner(self.vector_index, qvec, limit, ef);
}
function _M0MP26Gelisi10moonsearch12SearchEngine10doc__count(self) {
  const _p = self.index;
  return _p.live_docs;
}
function _M0MP26Gelisi10moonsearch12SearchEngine22search__hybrid_2einner(self, query, limit, strategy, filter, mmr_lambda, highlight, highlight_config, query_vector) {
  if (limit <= 0 || _M0MP26Gelisi10moonsearch12SearchEngine10doc__count(self) === 0) {
    return new _M0TPB5ArrayGRP36Gelisi10moonsearch6hybrid9HybridHitE([], 0);
  }
  const cand_k = (Math.imul(limit, 4) | 0) > 40 ? Math.imul(limit, 4) | 0 : 40;
  const raw_lex = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex6search(self.index, query, cand_k, undefined);
  let qvec;
  if (query_vector === undefined) {
    qvec = _M0MP36Gelisi10moonsearch6vector12HashEmbedder5embed(self.embedder, query);
  } else {
    const _Some = query_vector;
    qvec = _Some;
  }
  const raw_vec = _M0MP36Gelisi10moonsearch6vector9HnswIndex14search_2einner(self.vector_index, qvec, cand_k, 0);
  let filtered_lex;
  if (filter === undefined) {
    filtered_lex = raw_lex;
  } else {
    const _Some = filter;
    const _f = _Some;
    const acc = new _M0TPB5ArrayGRP36Gelisi10moonsearch8inverted9SearchHitE([], 0);
    const _bind = raw_lex.len;
    const _bind$2 = raw_lex.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const h = _bind$2[_];
        const _bind$3 = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex13get__document(self.index, h.doc_id);
        if (_bind$3 === undefined) {
        } else {
          const _Some$2 = _bind$3;
          const _doc = _Some$2;
          if (_M0MP36Gelisi10moonsearch6hybrid6Filter7matches(_f, _doc)) {
            _M0MPC15array5Array4pushGRPB5ArrayGdEE(acc, h);
          }
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    filtered_lex = acc;
  }
  let filtered_vec;
  if (filter === undefined) {
    filtered_vec = raw_vec;
  } else {
    const _Some = filter;
    const _f = _Some;
    const acc = new _M0TPB5ArrayGRP36Gelisi10moonsearch6vector9VectorHitE([], 0);
    const _bind = raw_vec.len;
    const _bind$2 = raw_vec.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const h = _bind$2[_];
        const _bind$3 = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex13get__document(self.index, h.id);
        if (_bind$3 === undefined) {
        } else {
          const _Some$2 = _bind$3;
          const _doc = _Some$2;
          if (_M0MP36Gelisi10moonsearch6hybrid6Filter7matches(_f, _doc)) {
            _M0MPC15array5Array4pushGRPB5ArrayGdEE(acc, h);
          }
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    filtered_vec = acc;
  }
  let pool_limit;
  if (mmr_lambda.$tag === 1) {
    pool_limit = cand_k;
  } else {
    pool_limit = limit;
  }
  const fused = _M0FP36Gelisi10moonsearch6hybrid18fuse__hits_2einner(filtered_lex, filtered_vec, strategy, pool_limit);
  let ranked;
  if (mmr_lambda.$tag === 0) {
    ranked = fused;
  } else {
    const _Some = mmr_lambda;
    const _lam = _Some._0;
    const _bind = [];
    const vec_map = _M0MPB3Map3MapGsRPB5ArrayGdEE(new _M0TPB9ArrayViewGUsRPB5ArrayGdEEE(_bind, 0, 0), undefined);
    const _bind$2 = fused.len;
    const _bind$3 = fused.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind$2) {
        const h = _bind$3[_];
        const _bind$4 = _M0MP36Gelisi10moonsearch6vector9HnswIndex11get__vector(self.vector_index, h.doc_id);
        if (_bind$4 === undefined) {
        } else {
          const _Some$2 = _bind$4;
          const _v = _Some$2;
          _M0MPB3Map3setGsRPB5ArrayGdEE(vec_map, h.doc_id, _v);
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    ranked = _M0FP36Gelisi10moonsearch6hybrid19rerank__mmr_2einner(fused, vec_map, _lam, limit);
  }
  if (!highlight) {
    return ranked;
  }
  const q_terms = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer5terms(self.index.tokenizer, query);
  const out = new _M0TPB5ArrayGRP36Gelisi10moonsearch6hybrid9HybridHitE([], 0);
  const _bind = ranked.len;
  const _bind$2 = ranked.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const h = _bind$2[_];
      const _bind$3 = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex13get__document(self.index, h.doc_id);
      let snippet;
      if (_bind$3 === undefined) {
        snippet = "";
      } else {
        const _Some = _bind$3;
        const _doc = _Some;
        snippet = _M0FP36Gelisi10moonsearch6hybrid26highlight__snippet_2einner(_doc.body, q_terms, self.index.tokenizer, highlight_config);
      }
      _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, new _M0TP36Gelisi10moonsearch6hybrid9HybridHit(h.doc_id, h.score, h.lexical_score, h.vector_score, h.lexical_rank, h.vector_rank, h.matched_terms, snippet));
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0MP26Gelisi10moonsearch12SearchEngine14search__hybrid(self, query, limit$46$opt, strategy$46$opt, filter$46$opt, mmr_lambda$46$opt, highlight$46$opt, highlight_config$46$opt, query_vector$46$opt) {
  let limit;
  if (limit$46$opt === undefined) {
    limit = 10;
  } else {
    const _Some = limit$46$opt;
    limit = _Some;
  }
  let strategy;
  if (strategy$46$opt === undefined) {
    strategy = _M0MP36Gelisi10moonsearch6hybrid14FusionStrategy12default__rrfN6constrS6565;
  } else {
    const _Some = strategy$46$opt;
    strategy = _Some;
  }
  let filter;
  if (filter$46$opt.$tag === 1) {
    const _Some = filter$46$opt;
    filter = _Some._0;
  } else {
    filter = undefined;
  }
  let mmr_lambda;
  if (mmr_lambda$46$opt === undefined) {
    mmr_lambda = _M0DTPC16option6OptionGdE4None__;
  } else {
    const _Some = mmr_lambda$46$opt;
    mmr_lambda = _Some;
  }
  const highlight = highlight$46$opt === -1 ? true : highlight$46$opt;
  let highlight_config;
  if (highlight_config$46$opt === undefined) {
    highlight_config = _M0MP36Gelisi10moonsearch6hybrid15HighlightConfig7defaultN6recordS6469;
  } else {
    const _Some = highlight_config$46$opt;
    highlight_config = _Some;
  }
  let query_vector;
  if (query_vector$46$opt.$tag === 1) {
    const _Some = query_vector$46$opt;
    query_vector = _Some._0;
  } else {
    query_vector = undefined;
  }
  return _M0MP26Gelisi10moonsearch12SearchEngine22search__hybrid_2einner(self, query, limit, strategy, filter, mmr_lambda, highlight, highlight_config, query_vector);
}
function _M0MP26Gelisi10moonsearch12SearchEngine14facets_2einner(self, keys, filter) {
  const docs = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex15live__documents(self.index);
  let active;
  if (filter === undefined) {
    active = docs;
  } else {
    const _Some = filter;
    const _f = _Some;
    active = _M0FP36Gelisi10moonsearch6hybrid17filter__documents(docs, _f);
  }
  return _M0FP36Gelisi10moonsearch6hybrid15compute__facets(active, keys);
}
function _M0MP26Gelisi10moonsearch12SearchEngine6remove(self, doc_id) {
  const r1 = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex6remove(self.index, doc_id);
  const r2 = _M0MP36Gelisi10moonsearch6vector9HnswIndex6remove(self.vector_index, doc_id);
  return r1 || r2;
}
function _M0MP26Gelisi10moonsearch12SearchEngine13vector__count(self) {
  const _p = self.vector_index;
  return _p.live_count;
}
function _M0MP26Gelisi10moonsearch12SearchEngine11vocab__size(self) {
  return _M0MP36Gelisi10moonsearch8inverted13InvertedIndex11vocab__size(self.index);
}
function _M0MP26Gelisi10moonsearch12SearchEngine19to__snapshot__bytes(self) {
  return _M0FP36Gelisi10moonsearch5codec24encode__snapshot_2einner(self.index, self.vector_index);
}
function _M0MP26Gelisi10moonsearch12SearchEngine20to__snapshot__base64(self) {
  return _M0FP36Gelisi10moonsearch5codec14encode__base64(_M0MP26Gelisi10moonsearch12SearchEngine19to__snapshot__bytes(self));
}
function _M0MP26Gelisi10moonsearch12SearchEngine29from__snapshot__bytes_2einner(bytes, tokenizer_config, bm25_config, chunker_config, vector_dim, hnsw_config) {
  const _bind = _M0FP36Gelisi10moonsearch5codec16decode__snapshot(bytes);
  let snap;
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    snap = _Ok._0;
  } else {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGRP26Gelisi10moonsearch12SearchEngineRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
  }
  let eff_dim;
  let _tmp;
  const _p = snap.vectors;
  if (!(_p.len === 0)) {
    const _bind$2 = snap.vectors;
    if (0 >= _bind$2.len) {
      $panic();
    }
    const _p$2 = _bind$2.buf[0]._1;
    _tmp = !(_p$2.len === 0);
  } else {
    _tmp = false;
  }
  if (_tmp) {
    const _bind$2 = snap.vectors;
    if (0 >= _bind$2.len) {
      $panic();
    }
    eff_dim = _bind$2.buf[0]._1.len;
  } else {
    eff_dim = vector_dim;
  }
  const engine = _M0MP26Gelisi10moonsearch12SearchEngine11new_2einner(tokenizer_config, bm25_config, chunker_config, eff_dim, hnsw_config);
  const _bind$2 = [];
  const vec_map = _M0MPB3Map3MapGsRPB5ArrayGdEE(new _M0TPB9ArrayViewGUsRPB5ArrayGdEEE(_bind$2, 0, 0), undefined);
  const _bind$3 = snap.vectors;
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const pair = _bind$5[_];
      _M0MPB3Map3setGsRPB5ArrayGdEE(vec_map, pair._0, pair._1);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$6 = snap.documents;
  const _bind$7 = _bind$6.len;
  const _bind$8 = _bind$6.buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$7) {
      const doc = _bind$8[_];
      const _bind$9 = _M0MPB3Map3getGsRPB5ArrayGdEE(vec_map, doc.id);
      if (_bind$9 === undefined) {
        _M0MP26Gelisi10moonsearch12SearchEngine21add__document_2einner(engine, doc.id, doc.title, doc.body, doc.tags, doc.metadata);
      } else {
        const _Some = _bind$9;
        const _v = _Some;
        _M0MP26Gelisi10moonsearch12SearchEngine35add__document__with__vector_2einner(engine, doc.id, doc.title, doc.body, _v, doc.tags, doc.metadata);
      }
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPB6ResultGRP26Gelisi10moonsearch12SearchEngineRP36Gelisi10moonsearch5codec10CodecErrorE2Ok(engine);
}
function _M0MP26Gelisi10moonsearch12SearchEngine30from__snapshot__base64_2einner(b64, tokenizer_config, bm25_config, chunker_config, vector_dim, hnsw_config) {
  const _bind = _M0FP36Gelisi10moonsearch5codec14decode__base64(b64);
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    const _bytes = _Ok._0;
    return _M0MP26Gelisi10moonsearch12SearchEngine29from__snapshot__bytes_2einner(_bytes, tokenizer_config, bm25_config, chunker_config, vector_dim, hnsw_config);
  } else {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGRP26Gelisi10moonsearch12SearchEngineRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
  }
}
function _M0MP26Gelisi10moonsearch12SearchEngine22from__snapshot__base64(b64, tokenizer_config$46$opt, bm25_config$46$opt, chunker_config$46$opt, vector_dim$46$opt, hnsw_config$46$opt) {
  let tokenizer_config;
  if (tokenizer_config$46$opt === undefined) {
    tokenizer_config = _M0MP36Gelisi10moonsearch9tokenizer15TokenizerConfig7default();
  } else {
    const _Some = tokenizer_config$46$opt;
    tokenizer_config = _Some;
  }
  let bm25_config;
  if (bm25_config$46$opt === undefined) {
    bm25_config = _M0MP36Gelisi10moonsearch8inverted10Bm25Config7defaultN6recordS4751;
  } else {
    const _Some = bm25_config$46$opt;
    bm25_config = _Some;
  }
  let chunker_config;
  if (chunker_config$46$opt === undefined) {
    chunker_config = _M0MP36Gelisi10moonsearch7chunker13ChunkerConfig7defaultN6recordS4439;
  } else {
    const _Some = chunker_config$46$opt;
    chunker_config = _Some;
  }
  let vector_dim;
  if (vector_dim$46$opt === undefined) {
    vector_dim = 128;
  } else {
    const _Some = vector_dim$46$opt;
    vector_dim = _Some;
  }
  let hnsw_config;
  if (hnsw_config$46$opt === undefined) {
    hnsw_config = _M0MP36Gelisi10moonsearch6vector10HnswConfig7defaultN6recordS5537;
  } else {
    const _Some = hnsw_config$46$opt;
    hnsw_config = _Some;
  }
  return _M0MP26Gelisi10moonsearch12SearchEngine30from__snapshot__base64_2einner(b64, tokenizer_config, bm25_config, chunker_config, vector_dim, hnsw_config);
}
function _M0MP26Gelisi10moonsearch12SearchEngine12export__json(self) {
  return _M0FP36Gelisi10moonsearch5codec23export__documents__json(_M0MP36Gelisi10moonsearch8inverted13InvertedIndex15live__documents(self.index));
}
function _M0MP26Gelisi10moonsearch12SearchEngine12import__json(self, json) {
  const _bind = _M0FP36Gelisi10moonsearch5codec23import__documents__json(json);
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    const _docs = _Ok._0;
    const _bind$2 = _docs.len;
    const _bind$3 = _docs.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind$2) {
        const doc = _bind$3[_];
        _M0MP26Gelisi10moonsearch12SearchEngine21add__document_2einner(self, doc.id, doc.title, doc.body, doc.tags, doc.metadata);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return new _M0DTPB6ResultGiRP36Gelisi10moonsearch5codec10CodecErrorE2Ok(_docs.len);
  } else {
    const _Err = _bind;
    const _e = _Err._0;
    return new _M0DTPB6ResultGiRP36Gelisi10moonsearch5codec10CodecErrorE3Err(_e);
  }
}
function _M0FP36Gelisi10moonsearch3web12json__escape(s) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(sb, 34);
  const _bind = s.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = s.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = s.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p = _bind$2;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p;
          break _L;
        }
      }
      if (_decoded_char === 34) {
        const _p = "\\\"";
        sb.val = `${sb.val}${_p}`;
      } else {
        if (_decoded_char === 92) {
          const _p = "\\\\";
          sb.val = `${sb.val}${_p}`;
        } else {
          if (_decoded_char === 10) {
            const _p = "\\n";
            sb.val = `${sb.val}${_p}`;
          } else {
            if (_decoded_char === 13) {
              const _p = "\\r";
              sb.val = `${sb.val}${_p}`;
            } else {
              if (_decoded_char === 9) {
                const _p = "\\t";
                sb.val = `${sb.val}${_p}`;
              } else {
                _M0IPB13StringBuilderPB6Logger11write__char(sb, _decoded_char);
              }
            }
          }
        }
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger11write__char(sb, 34);
  return sb.val;
}
function _M0FP36Gelisi10moonsearch3web10split__csv(csv) {
  const out = new _M0TPB5ArrayGsE([], 0);
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _bind = csv.length;
  let _tmp = 0;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$2 = csv.charCodeAt(_string_index);
        if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
          const _bind$3 = csv.charCodeAt(_string_index + 1 | 0);
          if (_bind$3 >= 56320 && _bind$3 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p = _bind$2;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p;
          break _L;
        }
      }
      if (_decoded_char === 44 || _decoded_char === 65292) {
        const item = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(sb.val, undefined));
        if (item.length > 0) {
          _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, item);
        }
        sb.val = "";
      } else {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, _decoded_char);
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  const tail = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(sb.val, undefined));
  if (tail.length > 0) {
    _M0MPC15array5Array4pushGRPB5ArrayGdEE(out, tail);
  }
  return out;
}
function _M0FP36Gelisi10moonsearch3web13build__filter(lang_filter, tier_filter) {
  const clauses = new _M0TPB5ArrayGRP36Gelisi10moonsearch6hybrid6FilterE([], 0);
  const lf = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(lang_filter, undefined));
  const tf = _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(tier_filter, undefined));
  let _tmp;
  if (lf.length > 0) {
    const _p = "all";
    _tmp = !(lf === _p);
  } else {
    _tmp = false;
  }
  if (_tmp) {
    _M0MPC15array5Array4pushGRPB5ArrayGdEE(clauses, new _M0DTP36Gelisi10moonsearch6hybrid6Filter2Eq("lang", lf));
  }
  let _tmp$2;
  if (tf.length > 0) {
    const _p = "all";
    _tmp$2 = !(tf === _p);
  } else {
    _tmp$2 = false;
  }
  if (_tmp$2) {
    _M0MPC15array5Array4pushGRPB5ArrayGdEE(clauses, new _M0DTP36Gelisi10moonsearch6hybrid6Filter2Eq("tier", tf));
  }
  if (clauses.len === 0) {
    return undefined;
  } else {
    if (clauses.len === 1) {
      if (0 >= clauses.len) {
        $panic();
      }
      return clauses.buf[0];
    } else {
      return new _M0DTP36Gelisi10moonsearch6hybrid6Filter3And(clauses);
    }
  }
}
function _M0FP36Gelisi10moonsearch3web21format__string__array(arr) {
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(sb, 91);
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < arr.len) {
      if (i > 0) {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, 44);
      }
      if (i < 0 || i >= arr.len) {
        $panic();
      }
      const _p = _M0FP36Gelisi10moonsearch3web12json__escape(arr.buf[i]);
      sb.val = `${sb.val}${_p}`;
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger11write__char(sb, 93);
  return sb.val;
}
function _M0FP36Gelisi10moonsearch3web17format__hit__json(doc_id, score, lexical_score, vector_score, lexical_rank, vector_rank, matched_terms, snippet) {
  let title;
  let tags;
  let lang;
  let tier;
  _L: {
    const _bind = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex13get__document(_M0FP36Gelisi10moonsearch3web5state.engine.index, doc_id);
    if (_bind === undefined) {
      title = doc_id;
      tags = new _M0TPB5ArrayGsE([], 0);
      lang = "";
      tier = "";
      break _L;
    } else {
      const _Some = _bind;
      const _doc = _Some;
      title = _doc.title;
      tags = _doc.tags;
      lang = _M0MPC16option6Option10unwrap__orGRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(_M0MPB3Map3getGssE(_doc.metadata, "lang"), "");
      tier = _M0MPC16option6Option10unwrap__orGRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(_M0MPB3Map3getGssE(_doc.metadata, "tier"), "");
      break _L;
    }
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p = "{\"doc_id\":";
  sb.val = `${sb.val}${_p}`;
  const _p$2 = _M0FP36Gelisi10moonsearch3web12json__escape(doc_id);
  sb.val = `${sb.val}${_p$2}`;
  const _p$3 = ",\"title\":";
  sb.val = `${sb.val}${_p$3}`;
  const _p$4 = _M0FP36Gelisi10moonsearch3web12json__escape(title);
  sb.val = `${sb.val}${_p$4}`;
  const _p$5 = ",\"score\":";
  sb.val = `${sb.val}${_p$5}`;
  const _p$6 = String(score);
  sb.val = `${sb.val}${_p$6}`;
  const _p$7 = ",\"lexical_score\":";
  sb.val = `${sb.val}${_p$7}`;
  const _p$8 = String(lexical_score);
  sb.val = `${sb.val}${_p$8}`;
  const _p$9 = ",\"vector_score\":";
  sb.val = `${sb.val}${_p$9}`;
  const _p$10 = String(vector_score);
  sb.val = `${sb.val}${_p$10}`;
  const _p$11 = ",\"lexical_rank\":";
  sb.val = `${sb.val}${_p$11}`;
  const _p$12 = _M0MPC13int3Int18to__string_2einner(lexical_rank, 10);
  sb.val = `${sb.val}${_p$12}`;
  const _p$13 = ",\"vector_rank\":";
  sb.val = `${sb.val}${_p$13}`;
  const _p$14 = _M0MPC13int3Int18to__string_2einner(vector_rank, 10);
  sb.val = `${sb.val}${_p$14}`;
  const _p$15 = ",\"lang\":";
  sb.val = `${sb.val}${_p$15}`;
  const _p$16 = _M0FP36Gelisi10moonsearch3web12json__escape(lang);
  sb.val = `${sb.val}${_p$16}`;
  const _p$17 = ",\"tier\":";
  sb.val = `${sb.val}${_p$17}`;
  const _p$18 = _M0FP36Gelisi10moonsearch3web12json__escape(tier);
  sb.val = `${sb.val}${_p$18}`;
  const _p$19 = ",\"tags\":";
  sb.val = `${sb.val}${_p$19}`;
  const _p$20 = _M0FP36Gelisi10moonsearch3web21format__string__array(tags);
  sb.val = `${sb.val}${_p$20}`;
  const _p$21 = ",\"matched_terms\":";
  sb.val = `${sb.val}${_p$21}`;
  const _p$22 = _M0FP36Gelisi10moonsearch3web21format__string__array(matched_terms);
  sb.val = `${sb.val}${_p$22}`;
  const _p$23 = ",\"snippet\":";
  sb.val = `${sb.val}${_p$23}`;
  const _p$24 = _M0FP36Gelisi10moonsearch3web12json__escape(snippet);
  sb.val = `${sb.val}${_p$24}`;
  _M0IPB13StringBuilderPB6Logger11write__char(sb, 125);
  return sb.val;
}
function _M0FP36Gelisi10moonsearch3web15ms__stats__json() {
  const ratio = _M0FP36Gelisi10moonsearch5codec27posting__compression__ratio(_M0FP36Gelisi10moonsearch3web5state.engine.index);
  const snap_len = _M0MP26Gelisi10moonsearch12SearchEngine19to__snapshot__bytes(_M0FP36Gelisi10moonsearch3web5state.engine).len;
  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p = "{\"doc_count\":";
  _string_builder.val = `${_string_builder.val}${_p}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, _M0MP26Gelisi10moonsearch12SearchEngine10doc__count(_M0FP36Gelisi10moonsearch3web5state.engine));
  const _p$2 = ",\"vector_count\":";
  _string_builder.val = `${_string_builder.val}${_p$2}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, _M0MP26Gelisi10moonsearch12SearchEngine13vector__count(_M0FP36Gelisi10moonsearch3web5state.engine));
  const _p$3 = ",\"vocab_size\":";
  _string_builder.val = `${_string_builder.val}${_p$3}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, _M0MP26Gelisi10moonsearch12SearchEngine11vocab__size(_M0FP36Gelisi10moonsearch3web5state.engine));
  const _p$4 = ",\"posting_compression_ratio\":";
  _string_builder.val = `${_string_builder.val}${_p$4}`;
  _M0MPB13StringBuilder13write__objectGdE(_string_builder, ratio);
  const _p$5 = ",\"snapshot_bytes\":";
  _string_builder.val = `${_string_builder.val}${_p$5}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, snap_len);
  const _p$6 = "}";
  _string_builder.val = `${_string_builder.val}${_p$6}`;
  return _string_builder.val;
}
function _M0FP36Gelisi10moonsearch3web9ms__reset() {
  _M0FP36Gelisi10moonsearch3web5state.engine = _M0MP26Gelisi10moonsearch12SearchEngine3new(undefined, undefined, undefined, undefined, undefined);
  return _M0FP36Gelisi10moonsearch3web15ms__stats__json();
}
function _M0FP36Gelisi10moonsearch3web14ms__init__demo() {
  _M0FP36Gelisi10moonsearch3web5state.engine = _M0MP26Gelisi10moonsearch12SearchEngine3new(undefined, undefined, undefined, undefined, undefined);
  let seed_buf = [{ _0: "moonsearch-arch", _1: "MoonSearch Hybrid Retrieval Architecture", _2: "MoonSearch is a pure zero-dependency MoonBit embedded search and RAG engine combining BM25F inverted indexing, Query DSL parsing, HNSW-lite vector search, Reciprocal Rank Fusion, and MMR diversity reranking.", _3: new _M0TPB5ArrayGsE(["moonbit", "rag", "wasm", "hybrid"], 4), _4: "en", _5: "core" }, { _0: "bm25f-ranking", _1: "Multi-Field BM25F and Positional Phrase Search", _2: "Okapi BM25F applies field-level length normalization and weights title hits higher than body occurrences. Positional posting lists enable exact phrase queries and bounded proximity slop matching.", _3: new _M0TPB5ArrayGsE(["bm25", "inverted-index", "search"], 3), _4: "en", _5: "core" }, { _0: "query-dsl-guide", _1: "Boolean Query DSL, Wildcards, and Fuzzy Matching", _2: "The recursive-descent parser supports AND, OR, NOT precedence, field selectors like title:wasm or lang:zh, prefix wildcards (tok*), Damerau-Levenshtein fuzzy edits (retrival~1), and term boosts (^2.5).", _3: new _M0TPB5ArrayGsE(["dsl", "parser", "fuzzy"], 3), _4: "en", _5: "guide" }, { _0: "vector-hnsw-vptree", _1: "Pure MoonBit HNSW-Lite, Exact VP-Tree, and SQ8 Quantization", _2: "Dense retrieval supports Cosine, Dot, L2, and L1 metrics. VP-Tree guarantees 100% exact Recall@K with triangle-inequality pruning, HNSW-lite accelerates high-dimensional ANN search, and SQ8 compresses float64 vectors by 8x.", _3: new _M0TPB5ArrayGsE(["vector", "hnsw", "vptree", "sq8"], 4), _4: "en", _5: "core" }, { _0: "rag-mmr-diversity", _1: "Preventing Redundant RAG Context Windows with MMR", _2: "Maximal Marginal Relevance (MMR) balances query relevance against pairwise cosine similarity across already-selected chunks so LLM context windows avoid repeating near-duplicate passages.", _3: new _M0TPB5ArrayGsE(["rag", "mmr", "rerank"], 3), _4: "en", _5: "guide" }, { _0: "binary-codec-msch", _1: "Compact MSCH Binary Snapshots with Varint, Delta, and CRC32", _2: "Index persistence uses LEB128 varints and sorted DocID/position delta compression inside a versioned MSCH binary envelope protected by an IEEE 802.3 CRC32 integrity checksum and Base64 transport.", _3: new _M0TPB5ArrayGsE(["codec", "persistence", "crc32"], 3), _4: "en", _5: "core" }, { _0: "zh-hybrid-engine", _1: "纯 MoonBit 中英双语混合搜索引擎设计", _2: "MoonSearch 零外部依赖，内置中英双语分词器（支持中文单字与二元语法滑动窗口、英文 Porter 词干提取与停用词表），可直接编译为极小体积的 WASM 与 JS 模块在浏览器完全离线运行。", _3: new _M0TPB5ArrayGsE(["中文", "moonbit", "wasm", "混合检索"], 4), _4: "zh", _5: "core" }, { _0: "zh-rag-chunker", _1: "Markdown 标题感知 RAG 文档切片与高亮摘要", _2: "面向大模型知识库的文档分块器自动识别 Markdown 多级标题面包屑，保护代码块不被截断，按中英文句界进行滑动重叠切分，并在召回后生成无标签冲突的上下文高亮摘要。", _3: new _M0TPB5ArrayGsE(["中文", "rag", "切片", "高亮"], 4), _4: "zh", _5: "guide" }, { _0: "zh-vector-quantize", _1: "浏览器离线向量检索：VP-Tree、HNSW 与 SQ8 标量量化", _2: "无需后端向量数据库即可在客户端执行语义召回。内置确定性字符 N-gram 哈希向量化器，并支持导入外部 BGE 或 OpenAI 向量进行余弦相似度检索与混合排序。", _3: new _M0TPB5ArrayGsE(["中文", "向量", "hnsw", "离线"], 4), _4: "zh", _5: "core" }, { _0: "zh-snapshot-storage", _1: "索引持久化与防篡改校验：MSCH 快照与 JSON 互操作", _2: "通过 LEB128 变长整数与差值编码压缩倒排表，结合 CRC32 校验和与 Base64 编码，一键存入浏览器 LocalStorage 或 IndexedDB，刷新页面毫秒级无损恢复全部文档与向量。", _3: new _M0TPB5ArrayGsE(["中文", "持久化", "快照"], 3), _4: "zh", _5: "guide" }];
  let seed_len = 10;
  const _bind = seed_len;
  const _bind$2 = seed_buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const item = _bind$2[_];
      const _bind$3 = [];
      const meta = _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind$3, 0, 0), undefined);
      _M0MPB3Map3setGssE(meta, "lang", item._4);
      _M0MPB3Map3setGssE(meta, "tier", item._5);
      _M0MP26Gelisi10moonsearch12SearchEngine21add__document_2einner(_M0FP36Gelisi10moonsearch3web5state.engine, item._0, item._1, item._2, item._3, meta);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FP36Gelisi10moonsearch3web15ms__stats__json();
}
function _M0FP36Gelisi10moonsearch3web17ms__add__document(id, title, body, tags_csv, lang, tier) {
  const _bind = [];
  const meta = _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind, 0, 0), undefined);
  if (_M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(lang, undefined)).length > 0) {
    _M0MPB3Map3setGssE(meta, "lang", _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(lang, undefined)));
  }
  if (_M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(tier, undefined)).length > 0) {
    _M0MPB3Map3setGssE(meta, "tier", _M0MPC16string10StringView9to__owned(_M0MPC16string6String4trim(tier, undefined)));
  }
  _M0MP26Gelisi10moonsearch12SearchEngine21add__document_2einner(_M0FP36Gelisi10moonsearch3web5state.engine, id, title, body, _M0FP36Gelisi10moonsearch3web10split__csv(tags_csv), meta);
  return _M0FP36Gelisi10moonsearch3web15ms__stats__json();
}
function _M0FP36Gelisi10moonsearch3web17ms__add__markdown(doc_id, markdown, tags_csv) {
  const chunks = _M0MP26Gelisi10moonsearch12SearchEngine21add__markdown_2einner(_M0FP36Gelisi10moonsearch3web5state.engine, doc_id, markdown, _M0FP36Gelisi10moonsearch3web10split__csv(tags_csv));
  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p = "{\"chunks\":";
  _string_builder.val = `${_string_builder.val}${_p}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, chunks.len);
  const _p$2 = ",\"stats\":";
  _string_builder.val = `${_string_builder.val}${_p$2}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, _M0FP36Gelisi10moonsearch3web15ms__stats__json());
  const _p$3 = "}";
  _string_builder.val = `${_string_builder.val}${_p$3}`;
  return _string_builder.val;
}
function _M0FP36Gelisi10moonsearch3web20ms__remove__document(id) {
  const removed = _M0MP26Gelisi10moonsearch12SearchEngine6remove(_M0FP36Gelisi10moonsearch3web5state.engine, id);
  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p = "{\"removed\":";
  _string_builder.val = `${_string_builder.val}${_p}`;
  _M0MPB13StringBuilder13write__objectGbE(_string_builder, removed);
  const _p$2 = ",\"stats\":";
  _string_builder.val = `${_string_builder.val}${_p$2}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, _M0FP36Gelisi10moonsearch3web15ms__stats__json());
  const _p$3 = "}";
  _string_builder.val = `${_string_builder.val}${_p$3}`;
  return _string_builder.val;
}
function _M0FP36Gelisi10moonsearch3web16ms__search__json(query, mode, limit, lang_filter, tier_filter, mmr_lambda_x100) {
  const eff_limit = limit <= 0 ? 10 : limit;
  const filter = _M0FP36Gelisi10moonsearch3web13build__filter(lang_filter, tier_filter);
  const mmr = mmr_lambda_x100 >= 0 && mmr_lambda_x100 < 100 ? new _M0DTPC16option6OptionGdE4Some((mmr_lambda_x100 + 0) / 100) : _M0DTPC16option6OptionGdE4None__;
  const q_terms = _M0MP36Gelisi10moonsearch9tokenizer9Tokenizer5terms(_M0FP36Gelisi10moonsearch3web5state.engine.index.tokenizer, query);
  const items = new _M0TPB5ArrayGsE([], 0);
  let err_msg = "";
  if (mode === "hybrid_rrf" || (mode === "hybrid_linear" || mode === "hybrid_zscore")) {
    const strategy = mode === "hybrid_linear" ? _M0FP36Gelisi10moonsearch3web16ms__search__jsonN6constrS7586 : mode === "hybrid_zscore" ? _M0FP36Gelisi10moonsearch3web16ms__search__jsonN6constrS7587 : _M0MP36Gelisi10moonsearch6hybrid14FusionStrategy12default__rrfN6constrS6565;
    const hits = _M0MP26Gelisi10moonsearch12SearchEngine14search__hybrid(_M0FP36Gelisi10moonsearch3web5state.engine, query, eff_limit, strategy, new _M0DTPC16option6OptionGORP36Gelisi10moonsearch6hybrid6FilterE4Some(filter), mmr, _M0FP36Gelisi10moonsearch3web16ms__search__jsonN6constrS7588, undefined, _M0DTPC16option6OptionGORPB5ArrayGdEE4None__);
    const _bind = hits.len;
    const _bind$2 = hits.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const h = _bind$2[_];
        _M0MPC15array5Array4pushGRPB5ArrayGdEE(items, _M0FP36Gelisi10moonsearch3web17format__hit__json(h.doc_id, h.score, h.lexical_score, h.vector_score, h.lexical_rank, h.vector_rank, h.matched_terms, h.snippet));
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  } else {
    if (mode === "dsl") {
      const _bind = _M0MP26Gelisi10moonsearch12SearchEngine11search__dsl(_M0FP36Gelisi10moonsearch3web5state.engine, query, Math.imul(eff_limit, 2) | 0, undefined, undefined);
      if (_bind.$tag === 0) {
        const _Err = _bind;
        const _e = _Err._0;
        const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
        _M0MPB13StringBuilder13write__objectGsE(_string_builder, _e.message);
        const _p = " (at offset ";
        _string_builder.val = `${_string_builder.val}${_p}`;
        _M0MPB13StringBuilder13write__objectGiE(_string_builder, _e.position);
        const _p$2 = ")";
        _string_builder.val = `${_string_builder.val}${_p$2}`;
        err_msg = _string_builder.val;
      } else {
        const _Ok = _bind;
        const _raw = _Ok._0;
        let rank = 0;
        const _bind$2 = _raw.len;
        const _bind$3 = _raw.buf;
        let _tmp = 0;
        while (true) {
          const _ = _tmp;
          if (_ < _bind$2) {
            const h = _bind$3[_];
            _L: {
              const _bind$4 = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex13get__document(_M0FP36Gelisi10moonsearch3web5state.engine.index, h.doc_id);
              if (_bind$4 === undefined) {
              } else {
                const _Some = _bind$4;
                const _doc = _Some;
                let pass;
                if (filter === undefined) {
                  pass = true;
                } else {
                  const _Some$2 = filter;
                  const _f = _Some$2;
                  pass = _M0MP36Gelisi10moonsearch6hybrid6Filter7matches(_f, _doc);
                }
                if (!pass) {
                  break _L;
                }
                rank = rank + 1 | 0;
                const _tmp$2 = _doc.body;
                let _tmp$3;
                const _p = h.matched_terms;
                if (_p.len === 0) {
                  _tmp$3 = q_terms;
                } else {
                  _tmp$3 = h.matched_terms;
                }
                const snip = _M0FP36Gelisi10moonsearch6hybrid18highlight__snippet(_tmp$2, _tmp$3, _M0FP36Gelisi10moonsearch3web5state.engine.index.tokenizer, undefined);
                _M0MPC15array5Array4pushGRPB5ArrayGdEE(items, _M0FP36Gelisi10moonsearch3web17format__hit__json(h.doc_id, h.score, h.score, 0, rank, -1, h.matched_terms, snip));
                if (items.len >= eff_limit) {
                  break;
                }
              }
              break _L;
            }
            _tmp = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
    } else {
      if (mode === "semantic") {
        const raw = _M0MP26Gelisi10moonsearch12SearchEngine24search__semantic_2einner(_M0FP36Gelisi10moonsearch3web5state.engine, query, Math.imul(eff_limit, 2) | 0, 0);
        let rank = 0;
        const _bind = raw.len;
        const _bind$2 = raw.buf;
        let _tmp = 0;
        while (true) {
          const _ = _tmp;
          if (_ < _bind) {
            const h = _bind$2[_];
            _L: {
              const _bind$3 = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex13get__document(_M0FP36Gelisi10moonsearch3web5state.engine.index, h.id);
              if (_bind$3 === undefined) {
              } else {
                const _Some = _bind$3;
                const _doc = _Some;
                let pass;
                if (filter === undefined) {
                  pass = true;
                } else {
                  const _Some$2 = filter;
                  const _f = _Some$2;
                  pass = _M0MP36Gelisi10moonsearch6hybrid6Filter7matches(_f, _doc);
                }
                if (!pass) {
                  break _L;
                }
                rank = rank + 1 | 0;
                const snip = _M0FP36Gelisi10moonsearch6hybrid18highlight__snippet(_doc.body, q_terms, _M0FP36Gelisi10moonsearch3web5state.engine.index.tokenizer, undefined);
                _M0MPC15array5Array4pushGRPB5ArrayGdEE(items, _M0FP36Gelisi10moonsearch3web17format__hit__json(h.id, h.score, 0, h.score, -1, rank, new _M0TPB5ArrayGsE([], 0), snip));
                if (items.len >= eff_limit) {
                  break;
                }
              }
              break _L;
            }
            _tmp = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      } else {
        const raw = mode === "tfidf" ? _M0MP26Gelisi10moonsearch12SearchEngine14search_2einner(_M0FP36Gelisi10moonsearch3web5state.engine, query, Math.imul(eff_limit, 2) | 0, 1) : mode === "fuzzy" ? _M0MP26Gelisi10moonsearch12SearchEngine21search__fuzzy_2einner(_M0FP36Gelisi10moonsearch3web5state.engine, query, 1, Math.imul(eff_limit, 2) | 0) : mode === "phrase" ? _M0MP26Gelisi10moonsearch12SearchEngine22search__phrase_2einner(_M0FP36Gelisi10moonsearch3web5state.engine, query, 1, Math.imul(eff_limit, 2) | 0) : _M0MP26Gelisi10moonsearch12SearchEngine6search(_M0FP36Gelisi10moonsearch3web5state.engine, query, Math.imul(eff_limit, 2) | 0, undefined);
        let rank = 0;
        const _bind = raw.len;
        const _bind$2 = raw.buf;
        let _tmp = 0;
        while (true) {
          const _ = _tmp;
          if (_ < _bind) {
            const h = _bind$2[_];
            _L: {
              const _bind$3 = _M0MP36Gelisi10moonsearch8inverted13InvertedIndex13get__document(_M0FP36Gelisi10moonsearch3web5state.engine.index, h.doc_id);
              if (_bind$3 === undefined) {
              } else {
                const _Some = _bind$3;
                const _doc = _Some;
                let pass;
                if (filter === undefined) {
                  pass = true;
                } else {
                  const _Some$2 = filter;
                  const _f = _Some$2;
                  pass = _M0MP36Gelisi10moonsearch6hybrid6Filter7matches(_f, _doc);
                }
                if (!pass) {
                  break _L;
                }
                rank = rank + 1 | 0;
                const _tmp$2 = _doc.body;
                let _tmp$3;
                const _p = h.matched_terms;
                if (_p.len === 0) {
                  _tmp$3 = q_terms;
                } else {
                  _tmp$3 = h.matched_terms;
                }
                const snip = _M0FP36Gelisi10moonsearch6hybrid18highlight__snippet(_tmp$2, _tmp$3, _M0FP36Gelisi10moonsearch3web5state.engine.index.tokenizer, undefined);
                _M0MPC15array5Array4pushGRPB5ArrayGdEE(items, _M0FP36Gelisi10moonsearch3web17format__hit__json(h.doc_id, h.score, h.score, 0, rank, -1, h.matched_terms, snip));
                if (items.len >= eff_limit) {
                  break;
                }
              }
              break _L;
            }
            _tmp = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
    }
  }
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p = "{\"error\":";
  sb.val = `${sb.val}${_p}`;
  const _p$2 = _M0FP36Gelisi10moonsearch3web12json__escape(err_msg);
  sb.val = `${sb.val}${_p$2}`;
  const _p$3 = ",\"mode\":";
  sb.val = `${sb.val}${_p$3}`;
  const _p$4 = _M0FP36Gelisi10moonsearch3web12json__escape(mode);
  sb.val = `${sb.val}${_p$4}`;
  const _p$5 = ",\"hits\":[";
  sb.val = `${sb.val}${_p$5}`;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < items.len) {
      if (i > 0) {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, 44);
      }
      if (i < 0 || i >= items.len) {
        $panic();
      }
      const _p$6 = items.buf[i];
      sb.val = `${sb.val}${_p$6}`;
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _p$6 = "]}";
  sb.val = `${sb.val}${_p$6}`;
  return sb.val;
}
function _M0FP36Gelisi10moonsearch3web17ms__suggest__json(prefix, limit) {
  return _M0FP36Gelisi10moonsearch3web21format__string__array(_M0MP26Gelisi10moonsearch12SearchEngine15suggest_2einner(_M0FP36Gelisi10moonsearch3web5state.engine, prefix, limit));
}
function _M0FP36Gelisi10moonsearch3web16ms__facets__json(lang_filter, tier_filter) {
  const filter = _M0FP36Gelisi10moonsearch3web13build__filter(lang_filter, tier_filter);
  const facets = _M0MP26Gelisi10moonsearch12SearchEngine14facets_2einner(_M0FP36Gelisi10moonsearch3web5state.engine, new _M0TPB5ArrayGsE(["lang", "tier", "tags"], 3), filter);
  const sb = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(sb, 123);
  let keys_buf = ["lang", "tier", "tags"];
  let keys_len = 3;
  let _tmp = 0;
  while (true) {
    const ki = _tmp;
    if (ki < keys_len) {
      if (ki > 0) {
        _M0IPB13StringBuilderPB6Logger11write__char(sb, 44);
      }
      if (ki < 0 || ki >= keys_len) {
        $panic();
      }
      const k = keys_buf[ki];
      const _p = _M0FP36Gelisi10moonsearch3web12json__escape(k);
      sb.val = `${sb.val}${_p}`;
      const _p$2 = ":[";
      sb.val = `${sb.val}${_p$2}`;
      const buckets = _M0MPC16option6Option10unwrap__orGRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(_M0MPB3Map3getGsRPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketEE(facets, k), new _M0TPB5ArrayGRP36Gelisi10moonsearch6hybrid11FacetBucketE([], 0));
      let _tmp$2 = 0;
      while (true) {
        const bi = _tmp$2;
        if (bi < buckets.len) {
          if (bi > 0) {
            _M0IPB13StringBuilderPB6Logger11write__char(sb, 44);
          }
          const _p$3 = "{\"value\":";
          sb.val = `${sb.val}${_p$3}`;
          if (bi < 0 || bi >= buckets.len) {
            $panic();
          }
          const _p$4 = _M0FP36Gelisi10moonsearch3web12json__escape(buckets.buf[bi].value);
          sb.val = `${sb.val}${_p$4}`;
          const _p$5 = ",\"count\":";
          sb.val = `${sb.val}${_p$5}`;
          if (bi < 0 || bi >= buckets.len) {
            $panic();
          }
          const _p$6 = _M0MPC13int3Int18to__string_2einner(buckets.buf[bi].count, 10);
          sb.val = `${sb.val}${_p$6}`;
          _M0IPB13StringBuilderPB6Logger11write__char(sb, 125);
          _tmp$2 = bi + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _M0IPB13StringBuilderPB6Logger11write__char(sb, 93);
      _tmp = ki + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0IPB13StringBuilderPB6Logger11write__char(sb, 125);
  return sb.val;
}
function _M0FP36Gelisi10moonsearch3web25ms__export__snapshot__b64() {
  return _M0MP26Gelisi10moonsearch12SearchEngine20to__snapshot__base64(_M0FP36Gelisi10moonsearch3web5state.engine);
}
function _M0FP36Gelisi10moonsearch3web21codec__error__message(err) {
  switch (err.$tag) {
    case 0: {
      return "Invalid snapshot magic header (expected MSCH)";
    }
    case 1: {
      const _UnsupportedVersion = err;
      const _v = _UnsupportedVersion._0;
      const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p = "Unsupported snapshot version: ";
      _string_builder.val = `${_string_builder.val}${_p}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder, _v);
      return _string_builder.val;
    }
    case 2: {
      return "Truncated binary snapshot payload";
    }
    case 3: {
      const _ChecksumMismatch = err;
      const _expected = _ChecksumMismatch._0;
      const _actual = _ChecksumMismatch._1;
      const _string_builder$2 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$2 = "CRC32 checksum mismatch (expected ";
      _string_builder$2.val = `${_string_builder$2.val}${_p$2}`;
      _M0MPB13StringBuilder13write__objectGjE(_string_builder$2, _expected);
      const _p$3 = ", got ";
      _string_builder$2.val = `${_string_builder$2.val}${_p$3}`;
      _M0MPB13StringBuilder13write__objectGjE(_string_builder$2, _actual);
      const _p$4 = ")";
      _string_builder$2.val = `${_string_builder$2.val}${_p$4}`;
      return _string_builder$2.val;
    }
    case 4: {
      return "Malformed LEB128 varint in snapshot";
    }
    case 5: {
      return "Malformed UTF-8 byte sequence";
    }
    case 6: {
      return "Malformed Base64 string";
    }
    default: {
      const _MalformedJson = err;
      const _msg = _MalformedJson._0;
      const _string_builder$3 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$5 = "JSON parse error: ";
      _string_builder$3.val = `${_string_builder$3.val}${_p$5}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$3, _msg);
      return _string_builder$3.val;
    }
  }
}
function _M0FP36Gelisi10moonsearch3web25ms__import__snapshot__b64(b64) {
  const _bind = _M0MP26Gelisi10moonsearch12SearchEngine22from__snapshot__base64(b64, undefined, undefined, undefined, undefined, undefined);
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    const _restored = _Ok._0;
    _M0FP36Gelisi10moonsearch3web5state.engine = _restored;
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "{\"ok\":true,\"error\":\"\",\"stats\":";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, _M0FP36Gelisi10moonsearch3web15ms__stats__json());
    const _p$2 = "}";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    return _string_builder.val;
  } else {
    const _Err = _bind;
    const _e = _Err._0;
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "{\"ok\":false,\"error\":";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, _M0FP36Gelisi10moonsearch3web12json__escape(_M0FP36Gelisi10moonsearch3web21codec__error__message(_e)));
    const _p$2 = ",\"stats\":";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, _M0FP36Gelisi10moonsearch3web15ms__stats__json());
    const _p$3 = "}";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    return _string_builder.val;
  }
}
function _M0FP36Gelisi10moonsearch3web24ms__export__corpus__json() {
  return _M0MP26Gelisi10moonsearch12SearchEngine12export__json(_M0FP36Gelisi10moonsearch3web5state.engine);
}
function _M0FP36Gelisi10moonsearch3web24ms__import__corpus__json(json) {
  const _bind = _M0MP26Gelisi10moonsearch12SearchEngine12import__json(_M0FP36Gelisi10moonsearch3web5state.engine, json);
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    const _n = _Ok._0;
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "{\"ok\":true,\"imported\":";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, _n);
    const _p$2 = ",\"error\":\"\",\"stats\":";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, _M0FP36Gelisi10moonsearch3web15ms__stats__json());
    const _p$3 = "}";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    return _string_builder.val;
  } else {
    const _Err = _bind;
    const _e = _Err._0;
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "{\"ok\":false,\"imported\":0,\"error\":";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, _M0FP36Gelisi10moonsearch3web12json__escape(_M0FP36Gelisi10moonsearch3web21codec__error__message(_e)));
    const _p$2 = ",\"stats\":";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, _M0FP36Gelisi10moonsearch3web15ms__stats__json());
    const _p$3 = "}";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    return _string_builder.val;
  }
}
export { _M0FP36Gelisi10moonsearch3web15ms__stats__json as ms_stats_json, _M0FP36Gelisi10moonsearch3web9ms__reset as ms_reset, _M0FP36Gelisi10moonsearch3web14ms__init__demo as ms_init_demo, _M0FP36Gelisi10moonsearch3web17ms__add__document as ms_add_document, _M0FP36Gelisi10moonsearch3web17ms__add__markdown as ms_add_markdown, _M0FP36Gelisi10moonsearch3web20ms__remove__document as ms_remove_document, _M0FP36Gelisi10moonsearch3web16ms__search__json as ms_search_json, _M0FP36Gelisi10moonsearch3web17ms__suggest__json as ms_suggest_json, _M0FP36Gelisi10moonsearch3web16ms__facets__json as ms_facets_json, _M0FP36Gelisi10moonsearch3web25ms__export__snapshot__b64 as ms_export_snapshot_b64, _M0FP36Gelisi10moonsearch3web25ms__import__snapshot__b64 as ms_import_snapshot_b64, _M0FP36Gelisi10moonsearch3web24ms__export__corpus__json as ms_export_corpus_json, _M0FP36Gelisi10moonsearch3web24ms__import__corpus__json as ms_import_corpus_json }
