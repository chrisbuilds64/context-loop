# Handover of open sessions

What a session that is still open would hand over if it ended now. One section per open
session. The agent keeps it up to date while it works; `/session-end` turns it into the session
log and removes the section. If a session is never closed, the next `/session-start` on its
topic finds its section here and begins from it.

A section is rewritten in place, not added to: it holds the state now, in a few lines.

```
## <topic> — started <YYYY-MM-DD HH:MM>

**Updated:** <YYYY-MM-DD HH:MM>
**Done so far:** <what is finished, in a line or two each>
**Open:** <what is unresolved, as a problem>
**Next:** <the sentence the next session would begin with>
```

---

