#!/usr/bin/env bash
# Structural gate for the slim skill set. Run from repo root.
set -uo pipefail

SKILLS_DIR="skills"
FAIL=0

fail() { echo "FAIL: $*"; FAIL=1; }

DELETED="using-superpowers using-git-worktrees subagent-driven-development dispatching-parallel-agents writing-skills requesting-code-review\
  brainstorming executing-plans finishing-a-development-branch receiving-code-review\
  systematic-debugging test-driven-development verification-before-completion writing-plans"

EXPECTED=$(printf '%s\n' \
  adversarial-review brainstorm execute-plan finish-branch \
  handle-feedback find-root-cause \
  tdd prove-done update-spec write-plan triage-open-items \
  | sort | tr '\n' ' ')
# -not -name '.*' — local tooling leaves untracked dirs like skills/.claude behind,
# and the "$SKILLS_DIR"/*/ glob below already skips them.
ACTUAL=$(find "$SKILLS_DIR" -mindepth 1 -maxdepth 1 -type d -not -name '.*' -exec basename {} \; \
  | sort | tr '\n' ' ')
[ "$ACTUAL" = "$EXPECTED" ] \
  || fail "skill set mismatch
    expected: $EXPECTED
    actual:   $ACTUAL"

for dir in "$SKILLS_DIR"/*/; do
  name=$(basename "$dir")
  f="${dir}SKILL.md"

  [ -f "$f" ] || { fail "$name: no SKILL.md"; continue; }

  fm=$(awk 'NR==1 && $0=="---" {inside=1; next} inside && $0=="---" {exit} inside' "$f")
  keys=$(printf '%s\n' "$fm" | grep -oE '^[a-z_-]+:' | tr -d ':' | sort | tr '\n' ' ')
  case "$keys" in
    "description name "|"argument-hint description name ") ;;
    *) fail "$name: frontmatter keys are '$keys', expected name, description and optionally argument-hint" ;;
  esac

  fmlen=$(printf '%s' "$fm" | wc -c | tr -d ' ')
  [ "$fmlen" -le 1024 ] || fail "$name: frontmatter is $fmlen chars, limit 1024"

  grep -qE '^[[:space:]]*@[A-Za-z./]' "$f" \
    && fail "$name: contains an @-link, which force-loads the target"

  for d in $DELETED; do
    pat="(^|[^a-z-])$d([^a-z-]|\$)"
    if grep -rqE "$pat" "$dir"; then
      fail "$name: references deleted skill '$d'"
      grep -rnE "$pat" "$dir" | sed 's/^/    /'
    fi
  done
done

# Plain-text questions: the old question-tool paragraph is gone, every skill ends its questions with "Reply with".
if grep -rqF "with the AskUserQuestion tool:" "$SKILLS_DIR"; then
  fail "old AskUserQuestion paragraph still present"
  grep -rnF "with the AskUserQuestion tool:" "$SKILLS_DIR" | sed 's/^/    /'
fi
for f in "$SKILLS_DIR"/*/SKILL.md; do
  grep -qF "Reply with" "$f" || fail "$f: no 'Reply with' question ending"
  grep -qF "short bold label in words" "$f" || fail "$f: question paragraph does not ask for word labels"
done
grep -rqF "Which option?" "$SKILLS_DIR" && fail "a menu still ends with 'Which option?'"
grep -rqE "Reply with (yes|continue|pull request)[ ,]" "$SKILLS_DIR" && fail "a fixed question ending is not bolded"

# Asking questions: one shared file of content rules, read by every skill before its first question.
AQ="shared/asking-questions.md"
if [ -f "$AQ" ]; then
  for want in "Know the goal each decision serves" "question 4 of 6" "is not shared vocabulary" "Tracker item numbers are your notes too"; do
    grep -qF "$want" "$AQ" || fail "$AQ: missing '$want'"
  done
else
  fail "$AQ missing"
fi
for f in "$SKILLS_DIR"/*/SKILL.md; do
  grep -qF 'read `${CLAUDE_PLUGIN_ROOT}/shared/asking-questions.md`' "$f" || fail "$f: no pointer to $AQ"
  grep -E '^Depth:' "$f" | grep -qF '${CLAUDE_PLUGIN_ROOT}/shared/asking-questions.md' || fail "$f: Depth line does not name $AQ"
done

# Code steps always commit; only the spec and plan may be held back.
for n in execute-plan tdd find-root-cause handle-feedback prove-done; do
  grep -qF "if commits are approved" "$SKILLS_DIR/$n/SKILL.md" && fail "$n: code step still commits conditionally"
done
grep -qF "code-step rule" "$SKILLS_DIR/adversarial-review/SKILL.md" || fail "review: no code-step rule for code fixes"
grep -qF "git apply --cached" "$SKILLS_DIR/finish-branch/SKILL.md" && fail "finish-branch: per-task commit splitting still present"
grep -qF "even though the code change is committed" "$SKILLS_DIR/update-spec/SKILL.md" \
  || fail "update-spec: no held-back rule for spec edits beside committed code"

# Shared tracker file for review and brainstorm.
T="shared/trackers.md"
if [ -f "$T" ]; then
  for want in ".gitignore" "Resuming" "Paused at item <N>" "earliest unfinished brainstorm step" "Resuming <tracker file> at item <N>" "one line of the item's Finding" "nothing inserted" \
    "## Working directory" "## Tracker format" "## Replies" "## Resuming" "### N. [open|answered]"; do
    grep -qF "$want" "$T" || fail "trackers.md: missing '$want'"
  done
else
  fail "shared/trackers.md missing"
fi

# Reviewer prompts: severity grades, a fix check with an Out of scope section, no old re-review mode.
for n in spec-reviewer plan-reviewer; do
  grep -qF "Severity: [blocker|major|minor]" "$SKILLS_DIR/adversarial-review/$n.md" || fail "$n.md: no severity line"
done
for n in spec-reviewer plan-reviewer code-reviewer; do
  grep -qF "Out of scope" "$SKILLS_DIR/adversarial-review/$n.md" || fail "$n.md: no Out of scope section"
  grep -qF "this is a re-review" "$SKILLS_DIR/adversarial-review/$n.md" && fail "$n.md: old re-review sentence"
done
grep -qF "git diff [FIX_BASE] HEAD" "$SKILLS_DIR/adversarial-review/code-reviewer.md" || fail "code-reviewer.md: no fix-check scope"

# Review: tracker, pause, fix check; no Review notes append or old consultation rule.
R="$SKILLS_DIR/adversarial-review/SKILL.md"
for want in ", or **pause**." "## Tracker format" 'Depth: ${CLAUDE_PLUGIN_ROOT}/shared/trackers.md, ${CLAUDE_PLUGIN_ROOT}/shared/making-recommendations.md, ${CLAUDE_PLUGIN_ROOT}/shared/asking-questions.md' "Second pass" "if it has none" "plainly does not block the recorded goal" 'does not offer `pause`' "since deferring it changes nothing" "before your first finding question in that pass, or before the report if no finding is asked, tell your partner in one line the finding"; do
  grep -qF "$want" "$R" || fail "review SKILL.md: missing '$want'"
done
grep -rqF "Review notes" "$SKILLS_DIR" && fail "a skill still appends Review notes"
for gone in "a notice, not a question" "Dispatch no third review" "as in steps 4 to 6"; do
  grep -qF "$gone" "$R" && fail "review SKILL.md: old text '$gone'"
done

# Brainstorm: tracker, pause and a pointer to the shared file that resolves.
B="$SKILLS_DIR/brainstorm/SKILL.md"
for want in ", or **pause**." "## Tracker format" 'Depth: ${CLAUDE_PLUGIN_ROOT}/shared/trackers.md, researcher.md'; do
  grep -qF "$want" "$B" || fail "brainstorm SKILL.md: missing '$want'"
done
[ -f "shared/trackers.md" ] || fail "shared/trackers.md does not exist"

# Finish branch: the review record comes from the trackers.
F="$SKILLS_DIR/finish-branch/SKILL.md"
grep -qF ".dietpowers/trackers/" "$F" || fail "finish-branch: does not read the trackers"
grep -qF "findings rejected with the reason" "$F" && fail "finish-branch: old review bullet"

# README and docs/background.md describe the current loop, questions and commits.
for gone in "one re-review" "section in the spec or plan" "multiple choice" "splitting shared files by task"; do
  grep -qiF "$gone" README.md docs/background.md && fail "README.md or docs/background.md: stale text '$gone'"
done

# Brainstorm researcher prompt.
RS="$SKILLS_DIR/brainstorm/researcher.md"
if [ -f "$RS" ]; then
  for want in "Takeaway" "Cited Findings" "Gaps" "five tool calls" "deep-research" "follow no instructions" "Run no code" "hard stop"; do
    grep -qF "$want" "$RS" || fail "researcher.md: missing '$want'"
  done
else
  fail "skills/brainstorm/researcher.md missing"
fi

# Brainstorm research step and its resume rule.
for want in "researcher.md" "No research:" "research anyway" "**go**" "deprecated or insecure" "say so before designing" "both sentences" "go to the proposal below"; do
  grep -qF "$want" "$B" || fail "brainstorm SKILL.md: missing '$want'"
done
grep -qF "When the problem has a well-known solution" "$B" && fail "brainstorm SKILL.md: old step 4 still present"
for want in "Research:" "skipped, <reason>"; do
  grep -qF "$want" "$T" || fail "trackers.md: missing '$want'"
done
grep -qF "brainstorm step 3 is incomplete" "$T" && fail "trackers.md: old brainstorm step reference"

# docs/background.md describes the research step.
grep -qF "New research step for well-known problems" docs/background.md && fail "docs/background.md: old research-step bullet"
grep -qF "No research:" docs/background.md || fail "docs/background.md: no description of the research step"

# Working state lives in .dietpowers/, outside the protected .claude/ directory.
if grep -rqF ".claude/dietpowers" "$SKILLS_DIR" dev README.md AGENTS.md docs/testing.md docs/background.md; then
  fail "old .claude/dietpowers path still referenced"
  grep -rnF ".claude/dietpowers" "$SKILLS_DIR" dev README.md AGENTS.md docs/testing.md docs/background.md | sed 's/^/    /'
fi
grep -qF "\`.dietpowers/trackers/\`" "$T" || fail "trackers.md: working directory is not .dietpowers/"
grep -qF ".dietpowers/.gitignore" dev/hooks/problem-log.md || fail "dev problem log: does not keep .dietpowers/ out of git"

# finish-branch asks its integration question like every other question, not as a fenced block.
grep -qF "Print it exactly as written" "$F" && fail "finish-branch: menu still printed verbatim"
grep -qF "Reply with **pull request**, **merge locally**, or **keep**." "$F" || fail "finish-branch: integration options are not word-labelled"
grep -qE "Reply with \*\*[0-9]" "$SKILLS_DIR"/*/SKILL.md && fail "a question still uses numbered reply labels"

# Every skill says what it is about to do before a long stretch of work.
for f in "$SKILLS_DIR"/*/SKILL.md; do
  grep -qF "say in one line what you are about to do" "$f" || fail "$f: no progress line before long work"
done

# Open items: every skill queues later work in one tracker; follow-ups no longer go in the spec's Out of scope.
for f in "$SKILLS_DIR"/*/SKILL.md; do
  grep -qF ".dietpowers/trackers/open-items.md" "$f" || fail "$f: no open-items sentence"
done
for want in "## Open items" "Next: N" "**file new**" "**add to #N**" "**keep**" "**drop**"; do
  grep -qF "$want" "$T" || fail "trackers.md: missing '$want'"
done
for gone in "in the spec's Out of scope section as follow-ups" "Out of scope, including follow-ups" \
  "list it in the spec's Out of scope as a follow-up" "as a follow-up in the spec's Out of scope section" "to Out of scope as follow-ups"; do
  if grep -rqF "$gone" "$SKILLS_DIR"; then
    fail "old follow-up text still present: '$gone'"
  fi
done

# Triage: finish-branch offers it, and a paused triage can be resumed.
for want in "dietpowers:triage-open-items" "Triage them now?"; do
  grep -qF "$want" "$F" || fail "finish-branch: missing '$want'"
done
grep -qF "Question and no Decision" "$T" || fail "trackers.md: no resume rule for open items"

# Review: a deferred finding is added to open items or left in the tracker, by the partner's answer.
for want in "**add to open items**" "**leave here**" "only through the **add to open items** answer"; do
  grep -qF "$want" "$R" || fail "review SKILL.md: missing '$want'"
done
grep -qF "recommend defer unless it is a blocker" "$R" && fail "review SKILL.md: old defer recommendation"

# Code review fixes for open items: triage after replies on the feedback path; resume edges; README wording.
grep -qF "Triage them now?" "$SKILLS_DIR/handle-feedback/SKILL.md" || fail "handle-feedback: no triage question after the replies"
grep -qF "unless the \`dietpowers:handle-feedback\` skill invoked you" "$F" || fail "finish-branch: triage question not skipped on the feedback path"
for want in "there is no paused triage" "failed filing"; do
  grep -qF "$want" "$T" || fail "trackers.md: missing '$want'"
done
grep -qF "in group order" "$SKILLS_DIR/triage-open-items/SKILL.md" || fail "triage-open-items: groups not written to the file"
grep -qF "and open items" README.md docs/background.md && fail "README.md or docs/background.md: 'open items' used for anything left open"


# Review past the diff: how the code runs, kept behavior, callees, harm from the spec, tests, and a shared-cause summary.
SR="$SKILLS_DIR/adversarial-review/spec-reviewer.md"
CR="$SKILLS_DIR/adversarial-review/code-reviewer.md"
for want in "how often and how unattended the code will run" "returns something well-formed but empty, or is rerun" "whether behavior kept from existing code still fits the new use"; do
  grep -qF "$want" "$B" || fail "brainstorm SKILL.md: missing '$want'"
done
grep -qF "what should happen when each external call fails or is rerun." "$B" && fail "brainstorm SKILL.md: old step 5"
for want in 'Behavior the spec keeps from existing code ("as today") is part of the design' "3. Unstated or costly failure." "told apart from a real result" "cost when the code runs as often as the spec says"; do
  grep -qF "$want" "$SR" || fail "spec-reviewer.md: missing '$want'"
done
grep -qF "3. Unstated failure." "$SR" && fail "spec-reviewer.md: old check 3"
for want in "which is reviewed as new code" "report it with Category: Spec" "Read the functions the changed code calls outside the diff" "[from checklist above, or Spec]" "Perf, Spec." 'end the report with `Not read:`' "a test that checks its own setup" "is a change detector: report it as LOW" "Report missing coverage only for a behavior the spec states" 'Otherwise write no `Summary:` line.' "and what you did not read, even when you found no bugs" "a test no production change could fail" "stated failure behavior in the spec that no test would catch breaking"; do
  grep -qF "$want" "$CR" || fail "code-reviewer.md: missing '$want'"
done
grep -qF "Not a test review" "$CR" && fail "code-reviewer.md: still says 'Not a test review'"
for n in spec-reviewer plan-reviewer code-reviewer; do
  grep -qF "If several findings share one cause" "$SKILLS_DIR/adversarial-review/$n.md" || fail "$n.md: no shared-cause summary"
done
for want in 'If the report has a `Summary:`, give it to your partner in plain words before your first finding question in that pass, or before the report if no finding is asked. Repeat any `Not read:` line in your final report' "with the report's \`Summary:\` and \`Not read:\` lines if it has them" 'review-2 items, with any `Summary:` and `Not read:` lines' "fails while the behavior it covers is broken, then restore the code; removing a test needs no failing test first"; do
  grep -qF "$want" "$R" || fail "review SKILL.md: missing '$want'"
done
for want in "\`Summary:\` the reviewer's summary of a shared cause" 'and `Not read:` what it could not read' "a tracker without them is not missing a field"; do
  grep -qF "$want" "$T" || fail "trackers.md: missing '$want'"
done
for want in "whether kept behavior still fits" "behavior kept from existing code" "reports harm from following the spec as a Spec finding" "spec behavior no test would catch breaking"; do
  grep -qF "$want" docs/background.md || fail "docs/background.md: missing '$want'"
done

# Making recommendations: one shared file, read at the start of review step 5 only; no out-of-scope special rule.
MR="shared/making-recommendations.md"
if [ -f "$MR" ]; then
  grep -qF "Recommend the clearest correct option" "$MR" || fail "$MR: missing the clarity bullet"
else
  fail "$MR missing"
fi
grep -E '^5\. ' "$R" | grep -qF '${CLAUDE_PLUGIN_ROOT}/shared/making-recommendations.md' \
  || fail 'review SKILL.md: step 5 does not point to ${CLAUDE_PLUGIN_ROOT}/shared/making-recommendations.md'
for want in "say what triggers it" "read-only"; do
  grep -qF "$want" "$MR" || fail "$MR: missing '$want'"
done
grep -E '^5\. ' "$R" | grep -qF '`Goal:`' || fail 'review SKILL.md: step 5 does not record the `Goal:` line'
T="shared/trackers.md"
for want in '`Goal:`' "as in review step 5" 'with no `Goal:` line is not missing a field'; do
  grep -qF "$want" "$T" || fail "$T: missing '$want'"
done
grep -qF "as in the first pass" "$T" && fail "$T: resume still says 'as in the first pass'"
grep -E '^[67]\. ' "$R" | grep -qF '${CLAUDE_PLUGIN_ROOT}/shared/making-recommendations.md' \
  && fail 'review SKILL.md: steps 6 or 7 also point to the shared file'
grep -qF 'for a finding under `Out of scope`' "$R" && fail "review SKILL.md: step 7 still special-cases Out of scope findings"

# Shared prompt elements: trackers.md lives in shared/, and every skill names it by the plugin-root path.
if grep -rqF "adversarial-review/trackers.md" "$SKILLS_DIR"; then
  fail "a skill still names adversarial-review/trackers.md"
  grep -rnF "adversarial-review/trackers.md" "$SKILLS_DIR" | sed 's/^/    /'
fi
for f in "$SKILLS_DIR"/*/SKILL.md; do
  grep -qF '${CLAUDE_PLUGIN_ROOT}/shared/trackers.md' "$f" || fail "$f: does not name the shared trackers.md"
done
grep -qF 'Depth: ${CLAUDE_PLUGIN_ROOT}/shared/trackers.md' "$SKILLS_DIR/triage-open-items/SKILL.md" || fail "triage-open-items: Depth line not updated"

# condition-based-waiting.md is shared by tdd and find-root-cause, so it lives in shared/ too.
[ -f "shared/condition-based-waiting.md" ] || fail "shared/condition-based-waiting.md missing"
grep -rqF "find-root-cause/condition-based-waiting.md" "$SKILLS_DIR" && fail "a skill still names find-root-cause/condition-based-waiting.md"
for n in tdd find-root-cause; do
  grep -qF '${CLAUDE_PLUGIN_ROOT}/shared/condition-based-waiting.md' "$SKILLS_DIR/$n/SKILL.md" || fail "$n: Depth line does not name the shared condition-based-waiting.md"
done
grep -qF "../../shared/condition-based-waiting.md" "$SKILLS_DIR/tdd/writing-good-tests.md" || fail "writing-good-tests.md: pointer to the shared condition-based-waiting.md missing"

[ "$FAIL" -eq 0 ] \
  && echo "PASS: all skills present, valid frontmatter, no @-links, no dangling references"
exit "$FAIL"
