///|
let contract_path : String = "docs/API_CONTRACT.txt"

///|
let packages : Array[(String, String)] = [
  ("root", "pkg.generated.mbti"),
  ("tokenizer", "tokenizer/pkg.generated.mbti"),
  ("chunker", "chunker/pkg.generated.mbti"),
  ("inverted", "inverted/pkg.generated.mbti"),
  ("query", "query/pkg.generated.mbti"),
  ("vector", "vector/pkg.generated.mbti"),
  ("hybrid", "hybrid/pkg.generated.mbti"),
  ("codec", "codec/pkg.generated.mbti"),
  ("web", "web/pkg.generated.mbti"),
]

///|
async fn main {
  let raw_args = @env.args()
  let args : Array[String] = []
  for i = 1; i < raw_args.length(); i = i + 1 {
    args.push(raw_args[i])
  }
  let update = args.contains("--update")
  let current_sections : Array[(String, Array[String])] = []
  let mut total_lines = 0
  for entry in packages {
    let name = entry.0
    let path = entry.1
    let text = @fs.read_text(path) catch {
      err => {
        println("error: failed to read \{path}: \{err}")
        @env.exit(1)
      }
    }
    let lines = @lib.public_api_lines(text)
    total_lines += lines.length()
    current_sections.push((name, lines))
  }
  let formatted = @lib.format_manifest(current_sections)
  if update {
    @fs.write_text(contract_path, formatted) catch {
      err => {
        println("error: failed to write \{contract_path}: \{err}")
        @env.exit(1)
      }
    }
    println(
      "updated \{contract_path}: \{packages.length()} packages, \{total_lines} public API lines",
    )
    return
  }
  let contract_text = @fs.read_text(contract_path) catch {
    err => {
      println("error: failed to read \{contract_path}: \{err}")
      println("hint: run with --update to create the contract")
      @env.exit(1)
    }
  }
  let expected = match @lib.parse_manifest(contract_text) {
    Ok(m) => m
    Err(err) => {
      println("error: invalid API contract: \{err}")
      @env.exit(1)
    }
  }
  let mut has_breaking = false
  let mut removed_total = 0
  let mut added_total = 0
  for section in current_sections {
    let name = section.0
    let current = section.1
    let expected_lines = match expected.get(name) {
      Some(lines) => lines
      None => {
        println("error: missing API contract section [\{name}]")
        has_breaking = true
        []
      }
    }
    let (missing, added) = @lib.diff_api(current, expected_lines)
    removed_total += missing.length()
    added_total += added.length()
    if missing.is_empty() && added.is_empty() {
      println("ok  [\{name}] \{current.length()} public API lines")
    } else {
      println(
        "\{if missing.is_empty() { "ok" } else { "ERR" }} [\{name}] \{current.length()} lines | removed=\{missing.length()} added=\{added.length()}",
      )
      for line in missing {
        println("  - REMOVED: \{line}")
        has_breaking = true
      }
      for line in added {
        println("  + ADDED:   \{line}")
      }
    }
  }
  for name, _ in expected {
    let mut found = false
    for section in current_sections {
      if section.0 == name {
        found = true
      }
    }
    if !found {
      println("error: contract section [\{name}] has no corresponding package")
      has_breaking = true
    }
  }
  println(
    "API audit summary: \{packages.length()} packages, \{total_lines} lines, removed=\{removed_total}, added=\{added_total}",
  )
  if has_breaking {
    println(
      "API contract check failed; breaking removals must be accompanied by a deliberate contract update.",
    )
    @env.exit(1)
  }
}
