///|
test "follow both mirrors and classify only the original" {
  let posts : Map[String, @bounty_radar.Post] = {
    "a": { title: "$75", body: "", source: Some("b") },
    "b": { title: "$75", body: "", source: Some("c") },
    "c": { title: "Docs", body: "Confirm $75 before work.", source: None },
  }
  let result = @bounty_radar.trace(posts, "a")
  assert_true(result.path == ["a", "b", "c"])
  assert_true(result.status == Request)
}

///|
test "a price alone still needs review" {
  let posts : Map[String, @bounty_radar.Post] = {
    "a": { title: "[$250] Fix selection", body: "", source: None },
  }
  assert_true(@bounty_radar.trace(posts, "a").status == NeedsReview)
}

///|
test "request markers in English and Chinese" {
  for title in ["BOUNTY PROPOSAL", "Docs bounty request", "悬赏申请"] {
    let posts : Map[String, @bounty_radar.Post] = {
      "a": { title, body: "", source: None },
    }
    assert_true(@bounty_radar.trace(posts, "a").status == Request)
  }
}

///|
test "missing original preserves the unresolved key" {
  let posts : Map[String, @bounty_radar.Post] = {
    "a": { title: "$75", body: "", source: Some("b") },
  }
  let result = @bounty_radar.trace(posts, "a")
  assert_true(result.path == ["a", "b"])
  assert_true(result.status == MissingSource)
}

///|
test "stop at the first repeated key" {
  let posts : Map[String, @bounty_radar.Post] = {
    "a": { title: "", body: "", source: Some("b") },
    "b": { title: "", body: "", source: Some("a") },
  }
  let result = @bounty_radar.trace(posts, "a")
  assert_true(result.path == ["a", "b", "a"])
  assert_true(result.status == Cycle)
}
