///|
fn main {
  let posts : Map[String, @radar.Post] = {
    "feed#3": { title: "$75", body: "", source: Some("board#2"), },
    "board#2": { title: "$75", body: "", source: Some("sdk#1"), },
    "sdk#1": {
      title: "Add a CLI example",
      body: "Please confirm the bounty before I start.",
      source: None,
    },
  }
  let result = @radar.trace(posts, "feed#3")
  println(result.path.join(" -> "))
  match result.status {
    Request => println("Request: verify the sponsor's approval.")
    NeedsReview => println("Check the original terms.")
    MissingSource => println("Fetch the missing post.")
    Cycle => println("Check the circular attribution.")
  }
}
