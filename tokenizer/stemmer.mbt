///|
fn is_ascii_vowel(c : Char) -> Bool {
  c == 'a' || c == 'e' || c == 'i' || c == 'o' || c == 'u'
}

///|
fn is_consonant(chars : Array[Char], idx : Int32) -> Bool {
  let c = chars[idx]
  if is_ascii_vowel(c) {
    false
  } else if c == 'y' {
    if idx == 0 {
      true
    } else {
      !is_consonant(chars, idx - 1)
    }
  } else {
    true
  }
}

///|
/// Compute the Porter stemmer "measure" (number of VC sequences) of `chars[0..len)`.
fn measure(chars : Array[Char], len : Int32) -> Int32 {
  let mut m = 0
  let mut i = 0
  while i < len && is_consonant(chars, i) {
    i += 1
  }
  while i < len {
    while i < len && !is_consonant(chars, i) {
      i += 1
    }
    if i >= len {
      break
    }
    m += 1
    while i < len && is_consonant(chars, i) {
      i += 1
    }
  }
  m
}

///|
fn contains_vowel(chars : Array[Char], len : Int32) -> Bool {
  for i = 0; i < len; i = i + 1 {
    if !is_consonant(chars, i) {
      return true
    }
  }
  false
}

///|
fn ends_double_consonant(chars : Array[Char], len : Int32) -> Bool {
  if len < 2 {
    return false
  }
  chars[len - 1] == chars[len - 2] && is_consonant(chars, len - 1)
}

///|
fn ends_cvc(chars : Array[Char], len : Int32) -> Bool {
  if len < 3 {
    return false
  }
  let last = chars[len - 1]
  if last == 'w' || last == 'x' || last == 'y' {
    return false
  }
  is_consonant(chars, len - 1) &&
  !is_consonant(chars, len - 2) &&
  is_consonant(chars, len - 3)
}

///|
fn has_suffix(chars : Array[Char], len : Int32, suffix : Array[Char]) -> Bool {
  let slen = suffix.length()
  if len < slen {
    return false
  }
  let offset = len - slen
  for i = 0; i < slen; i = i + 1 {
    if chars[offset + i] != suffix[i] {
      return false
    }
  }
  true
}

///|
fn chars_slice_to_string(chars : Array[Char], len : Int32) -> String {
  let sb = StringBuilder()
  for i = 0; i < len; i = i + 1 {
    sb.write_char(chars[i])
  }
  sb.to_string()
}

///|
fn replace_suffix(
  chars : Array[Char],
  len : Int32,
  suffix_len : Int32,
  rep : String,
) -> Array[Char] {
  let out : Array[Char] = []
  let keep = len - suffix_len
  for i = 0; i < keep; i = i + 1 {
    out.push(chars[i])
  }
  for c in rep {
    out.push(c)
  }
  out
}

///|
/// Lightweight Porter-inspired English stemmer for search recall normalization.
/// Expects lowercase ASCII alphabetic input; non-ASCII tokens are returned unchanged.
pub fn stem_english(word : String) -> String {
  let mut chars = word.to_array()
  let mut len = chars.length()
  if len <= 2 {
    return word
  }
  for i = 0; i < len; i = i + 1 {
    if !chars[i].is_ascii_lowercase() {
      return word
    }
  }

  // Step 1a: Plurals
  if has_suffix(chars, len, ['s', 's', 'e', 's']) {
    len -= 2
  } else if has_suffix(chars, len, ['i', 'e', 's']) && len > 3 {
    len -= 2
  } else if has_suffix(chars, len, ['s', 's']) {
    // keep ss
  } else if len > 3 && chars[len - 1] == 's' && chars[len - 2] != 'u' {
    len -= 1
  }

  // Step 1b: Past tense / gerunds (-eed, -ed, -ing)
  let mut step1b_extra = false
  if has_suffix(chars, len, ['e', 'e', 'd']) {
    if measure(chars, len - 3) > 0 {
      len -= 1
    }
  } else if has_suffix(chars, len, ['e', 'd']) && contains_vowel(chars, len - 2) {
    len -= 2
    step1b_extra = true
  } else if has_suffix(chars, len, ['i', 'n', 'g']) &&
    contains_vowel(chars, len - 3) {
    len -= 3
    step1b_extra = true
  }

  if step1b_extra {
    if has_suffix(chars, len, ['a', 't']) ||
      has_suffix(chars, len, ['b', 'l']) ||
      has_suffix(chars, len, ['i', 'z']) {
      chars = replace_suffix(chars, len, 0, "e")
      len = chars.length()
    } else if ends_double_consonant(chars, len) &&
      chars[len - 1] != 'l' &&
      chars[len - 1] != 's' &&
      chars[len - 1] != 'z' {
      len -= 1
    } else if measure(chars, len) == 1 && ends_cvc(chars, len) {
      chars = replace_suffix(chars, len, 0, "e")
      len = chars.length()
    }
  }

  // Step 1c: trailing y -> i when stem has vowel
  if len > 2 && chars[len - 1] == 'y' && contains_vowel(chars, len - 1) {
    chars = replace_suffix(chars, len, 1, "i")
    len = chars.length()
  }

  // Step 2: Common derivational suffixes
  let step2_rules : Array[(Array[Char], String)] = [
    (['a', 't', 'i', 'o', 'n', 'a', 'l'], "ate"),
    (['t', 'i', 'o', 'n', 'a', 'l'], "tion"),
    (['a', 't', 'i', 'o', 'n'], "ate"),
    (['i', 'z', 'a', 't', 'i', 'o', 'n'], "ize"),
    (['i', 'v', 'e', 'n', 'e', 's', 's'], "ive"),
    (['f', 'u', 'l', 'n', 'e', 's', 's'], "ful"),
    (['o', 'u', 's', 'n', 'e', 's', 's'], "ous"),
    (['e', 'n', 'c', 'i'], "ence"),
    (['a', 'n', 'c', 'i'], "ance"),
    (['a', 'b', 'l', 'i'], "able"),
    (['e', 'n', 't', 'l', 'i'], "ent"),
    (['o', 'u', 's', 'l', 'i'], "ous"),
    (['a', 'l', 'i', 't', 'i'], "al"),
    (['i', 'v', 'i', 't', 'i'], "ive"),
    (['b', 'i', 'l', 'i', 't', 'i'], "ble"),
    (['a', 't', 'o', 'r'], "ate"),
  ]
  for rule in step2_rules {
    let (suf, rep) = rule
    if has_suffix(chars, len, suf) {
      let stem_len = len - suf.length()
      if measure(chars, stem_len) > 0 {
        chars = replace_suffix(chars, len, suf.length(), rep)
        len = chars.length()
      }
      break
    }
  }

  // Step 3: Additional suffix cleanup
  let step3_rules : Array[(Array[Char], String)] = [
    (['i', 'c', 'a', 't', 'e'], "ic"),
    (['a', 't', 'i', 'v', 'e'], ""),
    (['a', 'l', 'i', 'z', 'e'], "al"),
    (['i', 'c', 'i', 't', 'i'], "ic"),
    (['i', 'c', 'a', 'l'], "ic"),
    (['n', 'e', 's', 's'], ""),
    (['f', 'u', 'l'], ""),
  ]
  for rule in step3_rules {
    let (suf, rep) = rule
    if has_suffix(chars, len, suf) {
      let stem_len = len - suf.length()
      if measure(chars, stem_len) > 0 {
        chars = replace_suffix(chars, len, suf.length(), rep)
        len = chars.length()
      }
      break
    }
  }

  // Step 4: Drop trailing silent 'e' when measure > 1
  if len > 2 && chars[len - 1] == 'e' {
    let m = measure(chars, len - 1)
    if m > 1 || (m == 1 && !ends_cvc(chars, len - 1)) {
      len -= 1
    }
  }

  chars_slice_to_string(chars, len)
}
