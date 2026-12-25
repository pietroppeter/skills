---
name: read-nim-forum
description: Use when you need to read a Nim forum thread (forum.nim-lang.org), which blocks automated clients; fetch it as Markdown through tomd.pietroppeter.xyz.
metadata:
  status: personal
---

# Read the Nim forum through tomd

The Nim forum (forum.nim-lang.org) often refuses automated clients or times out (403, 522). Do not fetch it directly. Use tomd, Pietro's own app ([pietroppeter/tomd](https://github.com/pietroppeter/tomd)), which calls the forum's JSON API on its server and returns a whole thread as Markdown.

## How

Put tomd's address in front of the thread's URL (the scheme of the thread's URL is optional):

```text
https://tomd.pietroppeter.xyz/forum.nim-lang.org/t/12345
https://tomd.pietroppeter.xyz/md?url=https://forum.nim-lang.org/t/12345
```

Both give the same `text/markdown`. Fetch it with whatever the session has (`curl`, WebFetch). `GET https://tomd.pietroppeter.xyz/healthz` answers `ok` when tomd is up.

## What comes back

YAML front matter for the thread, then every post, first to last, as a YAML block opened by `---` and closed by `...`, followed by the body exactly as its author typed it:

```markdown
---
title: "Some thread"
source: https://forum.nim-lang.org/t/12345
category: "Default"
author: "alice"
created_at: 2026-09-23T17:18:00Z
updated_at: 2026-09-24T08:02:00Z
posts: 2
---

---
post: 1
id: 100
url: https://forum.nim-lang.org/t/12345#100
author: "alice"
created_at: 2026-09-23T17:18:00Z
...

First post.

---
post: 2
id: 101
url: https://forum.nim-lang.org/t/12345#101
author: "bob"
created_at: 2026-09-23T18:02:00Z
reply_to: 1
reply_to_id: 100
reply_to_author: "alice"
...

Reply.
```

- A post that was edited also has `updated_at` and `edits`; one that was liked has `likes`; a reply has `reply_to` (a post number), `reply_to_id` and `reply_to_author`.
- Bodies may hold RST, headings or `---` lines of their own. To split posts, match a `---` line followed by a `post:` line, never a bare `---`.
- When you quote or cite a post, give its `url` and `created_at`, and its `author`.
- Check that the number of posts you read is the front matter's `posts`: the whole thread is there, long ones too.

## When it does not answer

| What you get | What it means | What to do |
|---|---|---|
| 502, `could not fetch ... -> 522` (or 403) | tomd is up, the forum did not answer tomd | Wait a minute and try again, a few times, spaced further apart. If it stays down, say so and carry on with the rest. |
| 404 | The thread does not exist | Check the number. |
| 400 | Not a Nim forum thread: tomd serves an allowlist of sites, and only threads of this one | Give it a thread's URL (`/t/<number>`). |
| 429 or 503 | Too many requests: more than 20 in a minute, or too many threads being fetched at once | Wait a minute, and ask for one thread at a time. A thread is cached for 10 minutes, so asking again sooner gives the same text. |
| No answer at all, or the sandbox's proxy refuses | The host `tomd.pietroppeter.xyz` is not allowed in this environment | Ask Pietro to allow that host. Do not try the forum directly instead. |

## Limits

- It reads threads. It has no search and no list of threads: get a thread's number from Pietro, from a link in another thread, or from a web search.
- It only reads. Nothing is posted to the forum from an agent: a post there is Pietro's, written and sent by him.
