///|
/// Extract normalized public API lines (`pub ...`) from a generated
/// `pkg.generated.mbti` file, trimming leading/trailing whitespace and
/// ignoring private declarations and comments.
pub fn public_api_lines(mbti : String) -> Array[String] {
  let out : Array[String] = []
  for raw in mbti.split("\n") {
    let line = raw.trim().to_owned()
    if line.has_prefix("pub ") || line.has_prefix("pub(all) ") {
      out.push(line)
    }
  }
  out
}

///|
/// Serialize package API sections into the deterministic contract text format:
/// `[section]\n<public line>\n...`.
pub fn format_manifest(sections : Array[(String, Array[String])]) -> String {
  let sb = StringBuilder()
  for i = 0; i < sections.length(); i = i + 1 {
    if i > 0 {
      sb.write_char('\n')
    }
    sb.write_string("[\{sections[i].0}]\n")
    for line in sections[i].1 {
      sb.write_string(line)
      sb.write_char('\n')
    }
  }
  sb.to_string()
}

///|
/// Parse contract text produced by `format_manifest` into section -> lines.
/// Lines outside any section or malformed section headers yield an error.
pub fn parse_manifest(
  text : String,
) -> Result[Map[String, Array[String]], String] {
  let out : Map[String, Array[String]] = Map([])
  let mut current : String? = None
  let mut line_no = 0
  for raw in text.split("\n") {
    line_no += 1
    let line = raw.trim().to_owned()
    if line.length() == 0 {
      continue
    }
    if line.has_prefix("[") && line.has_suffix("]") && line.length() > 2 {
      let name = line[1:line.length() - 1].to_owned()
      if out.get(name) is Some(_) {
        return Err("duplicate section [\{name}] at line \{line_no}")
      }
      out.set(name, [])
      current = Some(name)
    } else {
      match current {
        Some(name) =>
          match out.get(name) {
            Some(arr) => arr.push(line)
            None => return Err("internal missing section [\{name}]")
          }
        None =>
          return Err("API line outside section at line \{line_no}: \{line}")
      }
    }
  }
  Ok(out)
}

///|
/// Compare current public lines against expected contract lines. Returns
/// `(missing, added)` where `missing` lists expected API items no longer
/// present (breaking change) and `added` lists new public API items.
pub fn diff_api(
  current : Array[String],
  expected : Array[String],
) -> (Array[String], Array[String]) {
  let missing : Array[String] = []
  for line in expected {
    if !current.contains(line) {
      missing.push(line)
    }
  }
  let added : Array[String] = []
  for line in current {
    if !expected.contains(line) {
      added.push(line)
    }
  }
  (missing, added)
}
