## Devlog: why the read-nim-forum skill exists, and what was checked on the day it was added.
## Build from the repo root:  sh docs/deps.sh && nim r docs/devlog/read_nim_forum.nim
import std/os
import nimib
import ../site

let here = currentSourcePath().parentDir

nbInit
nb.doc.filename = here / "2026-12-25-read-nim-forum.html"
nb.title = "read-nim-forum: the forum, through tomd"
nb.useSiteTheme(home = "../index.html", tab = "devlog")

nbText: """
# read-nim-forum: the forum, through tomd

*2026-12-25 · personal skill*

The [Nim forum](https://forum.nim-lang.org) is where Nim's people talk, so a project about Nim
keeps needing to read a thread there: what was said about a library, how an announcement was
received, what somebody asked. An agent that fetches a thread directly gets nothing: the
page is empty until JavaScript fills it in, and at times the forum refuses automated clients or times out. The
[read-nim-forum skill](../index.html#read-nim-forum) says what to do instead: ask
[tomd](https://github.com/pietroppeter/tomd), a small app of mine that runs at
`tomd.pietroppeter.xyz`, calls the forum's own JSON API from its server and gives back a whole
thread as Markdown.

## Why a skill

The way in is one line: put tomd's address in front of the thread's URL. But an agent that has
not been told does not know that tomd exists, and every project found out again: it tried the
forum, failed, reported the forum as unreadable, and waited to be told. On 25 December 2026 I
wrote in a project's chat "Use tomd.pietroppeter.xyz to reach the forum! This should be something
every project should know", and that is what an account skill is for. It is the first skill of a
new plugin, `nim`, for what is about the Nim ecosystem and not about nimib.

## What each rule is for

- **Do not fetch the forum directly.** It gives an empty page or an error. Going through tomd is also kinder to the
  forum: tomd caches a thread for ten minutes and asks for it once.
- **Both spellings of the address** (`/<url>` and `/md?url=<url>`): some fetch tools mangle a URL
  inside a path, and the query form survives them.
- **Split posts on a `---` line followed by `post:`.** Bodies are left as their authors typed
  them, so they hold `---` lines, headings and RST of their own. An agent that splits on a bare
  `---` cuts posts in two and gives words to the wrong person.
- **Quote with the post's `url` and `created_at`.** A claim about what somebody said links to
  where they said it.
- **Compare the posts read with `posts` in the front matter.** The forum's API gives only the
  first and last ten posts of a long thread in full; tomd fills the gap, and the count is how a
  reader checks that it did.
- **Fetch with `curl` and read the file.** A fetch tool that summarises a page can drop posts or
  blend two people's words.
- **A table of failures, each with what to do.** An agent follows a skill to the letter, so
  "it may fail" is not enough: a 502 means wait and try again, a blocked host means ask me to
  allow it, and neither means go to the forum directly.
- **It only reads.** Nothing is posted to the forum by an agent: a post there is mine.

## What was checked

Two days, one with the forum down and one with it up.

| Request | 25 December 2026, forum down | 26 December 2026, forum up |
|---|---|---|
| `forum.nim-lang.org/t/14345`, directly | 522 | 200, 1,256 bytes of HTML, none of the thread's text |
| the same through tomd | 502, `could not fetch ... -> 522` | 200, the 3 posts |
| the same as `/md?url=...` | 502 | the same bytes |
| thread 14201, a long one | not tried | 200 in 14 seconds, 81 posts of 81, numbered 1 to 81 |
| thread 12345 | 502 | 200, `posts: 0` |
| thread 99999999 | not tried | 404 |
| `tomd.pietroppeter.xyz/example.com/`, `/forum.nim-lang.org/search` | 400 | not tried |

The day it was down gave the skill its row for the 502. The day it was up corrected three things:

- **Why not directly.** The page answers, but it is an empty shell that JavaScript fills in. An
  agent that sees a 200 and no posts may report an empty thread, which is worse than an error.
- **`posts: 0`** is a real answer: thread 12345, an easy number to type as an example, has none
  left, and the forum marks its author as a spammer. The skill's example is now a thread that has some.
- **Most posts do not say what they reply to**: 21 of the 81 do, so a missing `reply_to` means
  nothing.

The 429 and 503 are read from tomd's source and were not provoked.

## How it will be tested

It has no eval yet. A fair one: an agent with only the skill is asked what the third post of a
given thread says and who wrote it, on a thread whose first post contains a `---` line.
"""
nbSave
