# Output formats for `summarise`

## Contents

- [commit](#commit)
- [pr](#pr)
- [jira](#jira)
- [management](#management)
- [Plain mode](#plain-mode)

## `commit`

Print each message in a fenced block, ready to paste:

```text
<type>: <subject in the imperative, 72 characters or fewer>

<Body: what changed and why, in short paragraphs or a few bullets.
Wrap at 72 characters. No SHA lists, logs, or file inventories.>

<Any trailer lines the repo or the session requires>
```

For a split, print each block under a line that names its files. Then give the `git add` and
`git commit` order as text for the user to run. Do not run them.

## `pr`

Print the body in a fenced block. A reviewer reads it in under a minute.

```markdown
<Title, 72 characters or fewer>

## Summary
Two to four sentences: the problem, then how this change solves it.

## Changes
- One bullet per change a reviewer must know about. Group by area.

## Testing
What was verified, and how. If nothing was tested, say "Not tested".

## Notes for review
Risks, follow-ups, and anything a reviewer must check by hand. Leave out when empty.

<Any closing lines the repo or the session requires>
```

Do not paste logs, SHA lists, or metric tables. Link to them.

## `jira`

Follow [`jira-markdown.md`](jira-markdown.md), so that the text pastes into Jira with no editing.
Print it in one fenced block, so that the raw Markdown copies:

````markdown
**<KEY-123>: <What was done, 80 characters or fewer>**

**Background**
One or two sentences: the problem or the request.

**What we did**
1. One step per line, in the order the work happened.
2. Each step says what changed, in words a colleague outside the work understands.

**Why**
- One bullet per key decision: the choice, the reason, and what was ruled out.

**Result**
Done, partly done, or blocked. What was checked, or "Not tested".

**Next steps**
- What remains, and who owns it if known. Leave out when empty.

**References**
- KEY-123, the branch name, the PR link, and doc paths.
````

- Leave out the key and its colon when there is none.
- Use names (files, skills, commands) only where a colleague needs them to find the work.
- Keep it to about 250 words.

## `management`

Follow [`jira-markdown.md`](jira-markdown.md) too, so that the update pastes into Jira, email, or
chat. Print it in one fenced block:

````markdown
**<KEY-123>: <The outcome, in one line>**

**What we did:** One to three sentences.

**Why it matters:** One or two sentences in business terms, such as time saved, a risk removed,
or what it unblocks.

**Status:** Done, in progress, or blocked, and what comes next.

**Needs from you:** A decision or an approval, or "Nothing".
````

- About 120 words at most.
- Use the plain-mode rules below: no jargon, no file names, hashes, commands, or counts, and names
  the reader knows.
- Leave out the key when there is none.

## Plain mode

With `plain`, drop §3 and the bullet shape. Retell the same input like one person talking to
another:

- Short paragraphs of prose. No headings, no bullets, no tables.
- Shorter than the source. About a third of its length is a good target.
- Plain words. No jargon. When a technical term is the point, say what it means in the same
  sentence.
- Say what changed for the user, not how it was done.
- Leave out hashes, paths, commands, and counts unless the user needs one to act.
- Call each thing by a name the user would know, not a label invented in the chat.
- For `session` and `work`, keep the bucket order (decided, built, parked, open, or achieved, fixed,
  implemented), but as sentences, not headings.
