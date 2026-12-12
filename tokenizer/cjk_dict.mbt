///|
/// Pure MoonBit Chinese word dictionary supporting Forward Maximum Matching (FMM),
/// Backward Maximum Matching (BMM), and Bidirectional Maximum Matching with
/// frequency-aware disambiguation.
#derive(Eq, Debug)
pub struct CjkDict {
  words : Map[String, Int32]
  mut max_len : Int32
}

///|
pub fn CjkDict::new() -> CjkDict {
  { words: Map([]), max_len: 1, }
}

///|
/// Register a word with an optional positive frequency weight (`freq >= 1`)
/// used for FMM/BMM ambiguity resolution.
pub fn CjkDict::add_word(
  self : CjkDict,
  word : String,
  freq~ : Int32 = 1,
) -> Unit {
  let clean = word.trim().to_owned()
  let clen = clean.to_array().length()
  if clen == 0 {
    return
  }
  let eff_freq = if freq > 0 { freq } else { 1 }
  self.words.set(clean, eff_freq)
  if clen > self.max_len {
    self.max_len = clen
  }
}

///|
/// Batch-register an array of words with the same frequency weight.
pub fn CjkDict::add_words(
  self : CjkDict,
  words : Array[String],
  freq~ : Int32 = 1,
) -> Unit {
  for w in words {
    self.add_word(w, freq~)
  }
}

///|
pub fn CjkDict::contains(self : CjkDict, word : String) -> Bool {
  self.words.get(word) is Some(_)
}

///|
pub fn CjkDict::word_freq(self : CjkDict, word : String) -> Int32 {
  self.words.get(word).unwrap_or(0)
}

///|
pub fn CjkDict::len(self : CjkDict) -> Int32 {
  self.words.length()
}

///|
pub fn CjkDict::max_word_len(self : CjkDict) -> Int32 {
  self.max_len
}

///|
fn slice_chars_string(
  chars : Array[Char],
  start : Int32,
  end : Int32,
) -> String {
  let sb = StringBuilder()
  for i = start; i < end; i = i + 1 {
    sb.write_char(chars[i])
  }
  sb.to_string()
}

///|
/// Forward Maximum Matching (FMM) over `chars[start .. start + length)`.
/// Returns `(word, absolute_start_char_offset, absolute_end_char_offset)`.
pub fn CjkDict::segment_forward_chars(
  self : CjkDict,
  chars : Array[Char],
  start : Int32,
  length : Int32,
) -> Array[(String, Int32, Int32)] {
  let out : Array[(String, Int32, Int32)] = []
  let end = start + length
  let mut i = start
  while i < end {
    let remaining = end - i
    let max_try = if self.max_len < remaining {
      self.max_len
    } else {
      remaining
    }
    let mut matched = false
    let mut l = max_try
    while l >= 2 {
      let cand = slice_chars_string(chars, i, i + l)
      if self.words.get(cand) is Some(_) {
        out.push((cand, i, i + l))
        i += l
        matched = true
        break
      }
      l -= 1
    }
    if !matched {
      out.push((chars[i].to_string(), i, i + 1))
      i += 1
    }
  }
  out
}

///|
/// Backward Maximum Matching (BMM) over `chars[start .. start + length)`.
/// Returns `(word, absolute_start_char_offset, absolute_end_char_offset)` in left-to-right order.
pub fn CjkDict::segment_backward_chars(
  self : CjkDict,
  chars : Array[Char],
  start : Int32,
  length : Int32,
) -> Array[(String, Int32, Int32)] {
  let rev : Array[(String, Int32, Int32)] = []
  let mut i = start + length
  while i > start {
    let remaining = i - start
    let max_try = if self.max_len < remaining {
      self.max_len
    } else {
      remaining
    }
    let mut matched = false
    let mut l = max_try
    while l >= 2 {
      let cand = slice_chars_string(chars, i - l, i)
      if self.words.get(cand) is Some(_) {
        rev.push((cand, i - l, i))
        i -= l
        matched = true
        break
      }
      l -= 1
    }
    if !matched {
      rev.push((chars[i - 1].to_string(), i - 1, i))
      i -= 1
    }
  }
  let out : Array[(String, Int32, Int32)] = []
  let mut k = rev.length() - 1
  while k >= 0 {
    out.push(rev[k])
    k -= 1
  }
  out
}

///|
fn count_single_char_tokens(segs : Array[(String, Int32, Int32)]) -> Int32 {
  let mut cnt = 0
  for s in segs {
    if s.2 - s.1 == 1 {
      cnt += 1
    }
  }
  cnt
}

///|
fn sum_dict_freq(dict : CjkDict, segs : Array[(String, Int32, Int32)]) -> Int32 {
  let mut total = 0
  for s in segs {
    total += dict.word_freq(s.0)
  }
  total
}

///|
/// Bidirectional Maximum Matching over `chars[start .. start + length)`:
/// runs both FMM and BMM and selects the segmentation with:
/// 1. Fewer total tokens;
/// 2. Fewer single-character fallback tokens;
/// 3. Higher total dictionary frequency weight;
/// 4. BMM fallback on exact tie (empirical Mandarin right-branching preference).
pub fn CjkDict::segment_bidirectional_chars(
  self : CjkDict,
  chars : Array[Char],
  start : Int32,
  length : Int32,
) -> Array[(String, Int32, Int32)] {
  let fmm = self.segment_forward_chars(chars, start, length)
  let bmm = self.segment_backward_chars(chars, start, length)
  if fmm.length() != bmm.length() {
    return if fmm.length() < bmm.length() { fmm } else { bmm }
  }
  let f_singles = count_single_char_tokens(fmm)
  let b_singles = count_single_char_tokens(bmm)
  if f_singles != b_singles {
    return if f_singles < b_singles { fmm } else { bmm }
  }
  let f_freq = sum_dict_freq(self, fmm)
  let b_freq = sum_dict_freq(self, bmm)
  if f_freq != b_freq {
    return if f_freq > b_freq { fmm } else { bmm }
  }
  bmm
}

///|
/// Segment a string with Forward Maximum Matching (FMM).
pub fn CjkDict::segment_forward(
  self : CjkDict,
  text : String,
) -> Array[(String, Int32, Int32)] {
  let chars = text.to_array()
  self.segment_forward_chars(chars, 0, chars.length())
}

///|
/// Segment a string with Backward Maximum Matching (BMM).
pub fn CjkDict::segment_backward(
  self : CjkDict,
  text : String,
) -> Array[(String, Int32, Int32)] {
  let chars = text.to_array()
  self.segment_backward_chars(chars, 0, chars.length())
}

///|
/// Segment a string with Bidirectional Maximum Matching.
pub fn CjkDict::segment_bidirectional(
  self : CjkDict,
  text : String,
) -> Array[(String, Int32, Int32)] {
  let chars = text.to_array()
  self.segment_bidirectional_chars(chars, 0, chars.length())
}

///|
/// Built-in zero-dependency Chinese CS / Search / Vector / AI RAG domain dictionary.
pub fn CjkDict::default_tech() -> CjkDict {
  let d = CjkDict::new()
  // High-priority multi-character domain compounds
  d.add_words(
    [
      "检索增强生成", "大语言模型", "余弦相似度", "三角不等式",
      "上下文窗口", "搜索引擎", "混合检索", "倒排索引", "向量检索",
      "语义检索", "全文检索", "向量索引", "向量数据库", "标量量化",
      "欧氏距离", "曼哈顿距离", "文档分块", "标题层级", "滑动窗口",
      "词干提取", "自动补全", "拼写纠错", "模糊匹配", "短语查询",
      "布尔查询", "范围查询", "融合排序", "高亮摘要", "分面统计",
      "差值编码", "变长整数", "静态站点", "边缘计算", "离线运行",
      "人工智能", "机器学习", "深度学习", "自然语言", "信息检索",
      "嵌入向量", "数据结构", "反序列化", "重排序",
    ],
    freq=20,
  )
  // Core 2-3 character technical terms
  d.add_words(
    [
      "大模型", "知识库", "分词器", "停用词", "同义词", "邻近度",
      "多样性", "元数据", "二进制", "持久化", "序列化", "校验和",
      "防篡改", "压缩率", "浏览器", "零依赖", "代码块", "数据库",
      "编译器", "客户端", "服务端", "快照", "重排", "索引", "检索",
      "搜索", "向量", "分块", "切片", "算法", "开源", "性能", "本地",
      "离线", "在线", "中英", "双语", "中文", "英文", "模型", "文档",
      "文本", "语料", "查询", "过滤", "排序", "打分", "权重", "压缩",
      "恢复", "校验", "接口", "模块", "生态", "架构", "支持", "实现",
      "语言", "系统", "引擎", "数据", "缓存", "内存", "磁盘", "网络",
      "安全",
    ],
    freq=10,
  )
  d
}
