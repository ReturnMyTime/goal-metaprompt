# Superpowers Bridge

Detection, install offer, and handoff phrases for the Superpowers integration. Both Build and Audit modes read this file.

**Authoritative Superpowers references** (verified 2026-05-14):
- Plugin marketplace: `claude-plugins-official`
- Plugin id: `superpowers`
- Skill ids used: `brainstorming`, `writing-plans`, `subagent-driven-development`
- Install command: `claude /plugin install superpowers@claude-plugins-official`
- Source: https://github.com/anthropics/superpowers

---

## Detection

Probe in this order. First match wins.

1. **State file.** Read `./.goal-metaprompt.state` in the current working directory. If it contains `superpowers=yes` → powered. If `superpowers=skip` → standalone. Done; do not probe further.
2. **Plugin cache.** Check `~/.claude/plugins/cache/claude-plugins-official/superpowers/` exists.
3. **Plugin direct.** Check `~/.claude/plugins/superpowers/` exists.
4. **Skill direct.** Check `~/.claude/skills/superpowers/` exists.
5. **Session skill listing.** If the host environment exposes the current session's skill list (e.g., a system-reminder block enumerating available skills), check whether `superpowers:brainstorming` appears there.

If any of 2–5 matched → write `superpowers=yes` to `./.goal-metaprompt.state` silently and proceed on the **powered path**.

If none matched → proceed to "Install offer" below.

## Install offer (only when detection returns no match)

Ask the user, once:

> I don't see Superpowers installed locally. With it, I can give you a research-design-implement pipeline that produces a much tighter `/goal`. Three options:
>
> 1. Install it for me (I'll run the install command)
> 2. I'll install it myself (here's the link)
> 3. Skip — just use the standalone path
>
> Pick 1, 2, or 3.

Use `AskUserQuestion` with three options if available; otherwise plain text.

### Handling answers

- **1 → install for me.** Run: `claude /plugin install superpowers@claude-plugins-official`. After the command completes, re-run detection step 2. If it now hits → write `superpowers=yes` to `./.goal-metaprompt.state`, proceed powered. If still missing → print the install command's output verbatim, set `superpowers=skip` for this session only (do NOT write the state file), and proceed standalone.
- **2 → I'll install myself.** Print:
  > Install instructions: https://github.com/anthropics/superpowers
  >
  > After installing, re-invoke this skill and I'll detect it automatically.
  Do NOT write the state file. Proceed standalone for this session only.
- **3 → skip.** Write `superpowers=skip` to `./.goal-metaprompt.state`. Proceed standalone.

## State file (`./.goal-metaprompt.state`)

Single-line key-value format:

```
# Created by goal-metaprompt v0.2.0 on YYYY-MM-DD
superpowers=yes
```

(or `superpowers=skip`)

After writing for the first time, print the one-line gitignore hint:

> Tip: `echo .goal-metaprompt.state >> .gitignore`

The user can delete the file or say "re-detect Superpowers" to override.

## Handoff phrases

When the Build mode invokes a Superpowers skill mid-flow, announce the handoff with these exact phrases:

- Research stage (Stage 1): announce `I'm using superpowers:brainstorming to explore intent.`, then invoke the skill.
- Design stage (Stage 2): announce `I'm using superpowers:writing-plans to produce the plan.`, then invoke the skill.
- Wrap stage (Stage 3): no Superpowers handoff. This skill produces the `/goal` block directly.

If any of those three skill ids is unavailable at runtime, fall back to standalone for the affected stage and tell the user explicitly:
> Superpowers `<skill_id>` is not available. Falling back to the standalone path for this stage.
