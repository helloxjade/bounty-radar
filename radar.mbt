///| A source is an explicit repost attribution, never an arbitrary related link.
pub(all) struct Post {
  title : String
  body : String
  source : String?
}

///| A price in a title alone cannot establish funding.
#derive(Eq)
pub(all) enum Status {
  Request
  NeedsReview
  MissingSource
  Cycle
}

///| The last element is the original post, missing reference or repeated key.
pub(all) struct Finding {
  path : Array[String]
  status : Status
}

///|
fn classify(post : Post) -> Status {
  let title = post.title.to_lower()
  let body = post.body.to_lower()
  if title.contains("proposal") ||
    title.contains("bounty request") ||
    title.contains("悬赏申请") ||
    body.contains("please confirm the bounty") ||
    body.contains("confirm $") ||
    body.contains("请确认赏金") {
    Request
  } else {
    NeedsReview
  }
}

///| Follow source keys in an offline snapshot. The keys are case sensitive.
pub fn trace(posts : Map[String, Post], start : String) -> Finding {
  let path = []
  let seen : Map[String, Bool] = Map([])
  for key = start {
    path.push(key)
    if seen.contains(key) {
      return { path, status: Cycle }
    }
    seen[key] = true
    guard posts.get(key) is Some(post) else {
      return { path, status: MissingSource }
    }
    match post.source {
      Some(next) => continue next
      None => return { path, status: classify(post) }
    }
  }
}
