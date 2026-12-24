///|
test "api manifest extracts only public lines from mbti text" {
  let mbti =
    #|// Generated using `moon info`, DON'T EDIT IT
    #|package "demo"
    #|
    #|import {
    #|  "dep",
    #|}
    #|
    #|pub fn alpha(String) -> Int32
    #|  pub fn Beta::method(Self) -> Unit
    #|priv fn hidden() -> Unit
    #|fn private_too() -> Unit
    #|pub(all) struct Thing {
    #|  x : Int32
    #|}
    #|pub let version : Int32 = 1
  let lines = @lib.public_api_lines(mbti)
  assert_eq(lines, [
    "pub fn alpha(String) -> Int32", "pub fn Beta::method(Self) -> Unit", "pub(all) struct Thing {",
    "pub let version : Int32 = 1",
  ])
  assert_eq(@lib.public_api_lines(""), [])
}

///|
test "api manifest format/parse round-trips sections and rejects malformed input" {
  let sections : Array[(String, Array[String])] = [
    ("root", ["pub fn one() -> Unit", "pub struct S {"]),
    ("codec", ["pub let version : Int32", "pub fn two() -> Int32"]),
    ("empty", []),
  ]
  let text = @lib.format_manifest(sections)
  let parsed = @lib.parse_manifest(text).unwrap()
  assert_eq(parsed.length(), 3)
  assert_eq(parsed.get("root").unwrap().length(), 2)
  assert_eq(parsed.get("codec").unwrap()[1], "pub fn two() -> Int32")
  assert_eq(parsed.get("empty").unwrap(), [])
  assert_true(@lib.parse_manifest("pub fn orphan() -> Unit") is Err(_))
  assert_true(
    @lib.parse_manifest("[a]\npub fn x() -> Unit\n[a]\npub fn y() -> Unit")
    is Err(_),
  )
}

///|
test "api manifest diff reports removed and added public API items" {
  let current = [
    "pub fn keep() -> Unit", "pub fn changed() -> String", "pub fn new_feature() -> Bool",
  ]
  let expected = ["pub fn keep() -> Unit", "pub fn changed() -> Int32"]
  let (missing, added) = @lib.diff_api(current, expected)
  assert_eq(missing, ["pub fn changed() -> Int32"])
  assert_eq(added, [
    "pub fn changed() -> String", "pub fn new_feature() -> Bool",
  ])
  let (m2, a2) = @lib.diff_api(current, current)
  assert_eq(m2, [])
  assert_eq(a2, [])
}
