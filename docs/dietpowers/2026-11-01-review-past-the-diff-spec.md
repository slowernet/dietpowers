# Review past the diff: spec

Issue: [#31](https://github.com/slowernet/dietpowers/issues/31). Branch: `31-review-past-the-diff`, cut from `30-question-content` (#30); its pull request is stacked on #30's.

## Goal

On rep PR #366 the full dietpowers flow passed four problems that a later `code-review-agent` review found: failed batches re-sent one article at a time, multiplying account errors about 26-fold; a blank reply repaired into an empty result and recorded as success; one Redis call per actor name in code moved with `git mv`; and a `gsub` backslash bug. Two of them were behavior the spec itself specified.

The partner's goal, in their words: "take the best of that approach and the current, and enhance each review stage while keeping them as minimal as possible." The change adds a few general rules, not rules fitted to #366: ask and check how the code runs and what an empty reply means; review kept and moved code as design and as new code; let the code reviewer report harm that following the spec causes; read what the changed code calls; and summarise findings that share a cause.

The spec stays settled after spec review: the partner said "once it is buttoned up i don't want to open up the design up too far (just the fix-related updates)." Spec review is the last stage that questions the design broadly; after it, the code reviewer challenges the spec only where following it causes harm, and the fix goes through `dietpowers:update-spec`.

## Constraints

Exact text, in fenced blocks. Line wrapping may follow each file's existing style, but each fragment that `check-skills.sh` asserts (Success criteria) must stay on one line.

1. `skills/brainstorm/SKILL.md`: step 5 is replaced in full by:
   ```
   5. Ask the remaining design questions: constraints, success criteria, the allowed values of each new input, how often and how unattended the code will run, what should happen when each external call fails, returns something well-formed but empty, or is rerun, and whether behavior kept from existing code still fits the new use.
   ```
2. `skills/adversarial-review/spec-reviewer.md`:
   - After the sentence beginning `Read the spec in full. Then read the existing code it touches`, add:
     ```
     Behavior the spec keeps from existing code ("as today") is part of the design; review it like the rest.
     ```
   - Check 3 is replaced in full by:
     ```
     3. Unstated or costly failure. For every external call, file, network or third-party service: what happens when it fails, times out, partly succeeds, or returns something well-formed but empty, and is that told apart from a real result? What happens on a rerun? What does the stated behavior cost when the code runs as often as the spec says?
     ```
   - The check count stays nine; `Check: [1-9 from the list above]` is unchanged.
3. `skills/adversarial-review/code-reviewer.md`:
   - The Scope paragraph is replaced in full by:
     ```
     Scope: every change since the base, committed or not, including code the change moves or rewrites (`git mv` too), which is reviewed as new code. Behavior the spec or plan requires that is missing or wrong is a bug. Where following the spec causes harm, such as lost or silently wrong data, multiplied cost, or a state that cannot be recovered, report it with Category: Spec, naming the spec line, the harm and the trigger.
     ```
   - After `Bugs hide in how new code interacts with the code around it.`, add:
     ```
     Read the functions the changed code calls outside the diff too, and judge how they combine with it.
     ```
   - In the output format, `Category: [from checklist above]` becomes `Category: [from checklist above, or Spec]`.
   - In the short category names line, `Perf.` becomes `Perf, Spec.`; the rest of the line is unchanged.
4. Summary sentence, identical in all three reviewer prompts:
   ```
   If several findings share one cause, or together show the approach itself is wrong, open the report with `Summary:` in one or two sentences naming the cause and the findings. Otherwise write no summary.
   ```
   In `spec-reviewer.md` and `plan-reviewer.md` it goes on its own line, after a blank line, directly before `For each finding:`. In `code-reviewer.md` it goes directly under `## Output Format`, before `For each bug found:`.
5. `skills/adversarial-review/SKILL.md`, step 5: after the sentence beginning `This question is not a tracker item`, add:
   ```
   If the report opens with a Summary, record it in the tracker's `Summary:` line and give it to your partner in plain words before your first finding question in that pass, or before the report if no finding is asked.
   ```
6. `shared/trackers.md`, review tracker header: a new bullet directly after the `Goal:` bullet:
   ```
   - `Summary:` the reviewer's summary of a shared cause, one per pass, written only when its report gave one; a tracker without it is not missing a field.
   ```
7. `README.md`:
   - The `spec-reviewer.md` bullet under the per-skill changes: after `over-complex designs,` insert:
     ```
      empty results and the cost of stated failure behavior, behavior kept from existing code,
     ```
   - The `code-reviewer.md` bullet under the per-skill changes: append to its end:
     ```
      It reviews moved code as new, reads the functions the changed code calls, and reports harm from following the spec as a Spec finding. All three reviewers open with a short summary when several findings share a cause.
     ```
   Each inserted text starts with one space.

## Design

Six text edits and their checks; no new files, inputs or skills.

| Unit | Responsibility | Interface |
|---|---|---|
| Brainstorm step 5 | Ask how the code runs, what an empty reply means, and whether kept behavior still fits | The partner's answers land in the spec's Constraints and Inputs and failure behavior, as today |
| Spec reviewer | Review kept behavior as design; check empty results and the cost of stated failure behavior | Same placeholders and finding format; check 3's wording changes |
| Code reviewer | Review moved code as new; read callees; report harm from following the spec as `Category: Spec` | Same placeholders and finding format; one new category value |
| Reviewer summary | Name a shared cause when findings have one | An optional `Summary:` line opening the report |
| Review skill step 5 | Record the summary and show it before the first finding question of the pass | The new tracker `Summary:` line |
| `check-skills.sh` | Assert the new text and the absence of the replaced text | Exits 0, or prints one `FAIL:` line per violation |

Data flow: the review skill dispatches the reviewer as today. A report that opens with `Summary:` has it copied into the tracker header and told to the partner before the first finding question of that pass, in the same slot #30 uses for notices. A `Category: Spec` finding's fix changes the approved spec, so the existing step 5 rule already asks the partner, and step 6 already routes the fix through `dietpowers:update-spec`; no new handling is added.

Error handling: a report with no `Summary:` changes nothing; a resumed tracker without the line is complete (Constraint 6).

## Inputs and failure behavior

No new placeholder inputs and no new external calls.

| Case | Behavior |
|---|---|
| A reviewer report opens with `Summary:` | Recorded in the tracker's `Summary:` line for that pass and told to the partner before the first finding question of the pass, or before the report if none is asked |
| No `Summary:` | No line written, nothing told |
| A summary in the second pass (fix check) | Same rule, for that pass; the first pass's line stays |
| A code finding with `Category: Spec` | Handled as any finding whose fix changes the approved spec: asked, then fixed through `dietpowers:update-spec` |
| Resume with a tracker that has no `Summary:` line | Not a missing field; resume proceeds |

## Success criteria

Each is checked by `bash tests/skills/check-skills.sh`, which exits 0 after the change.

1. `skills/brainstorm/SKILL.md` contains `how often and how unattended the code will run` and `returns something well-formed but empty, or is rerun`, and no longer contains `what should happen when each external call fails or is rerun.`
2. `spec-reviewer.md` contains `Behavior the spec keeps from existing code ("as today") is part of the design` and `3. Unstated or costly failure.`, and no longer contains `3. Unstated failure.`
3. `spec-reviewer.md` contains `told apart from a real result` and `cost when the code runs as often as the spec says`.
4. `code-reviewer.md` contains `which is reviewed as new code`, `report it with Category: Spec`, `Read the functions the changed code calls outside the diff`, `[from checklist above, or Spec]` and `Perf, Spec.`
5. `spec-reviewer.md`, `plan-reviewer.md` and `code-reviewer.md` each contain `If several findings share one cause`.
6. `adversarial-review/SKILL.md` contains `If the report opens with a Summary, record it in the tracker's`.
7. `shared/trackers.md` contains `` `Summary:` the reviewer's summary of a shared cause `` and `a tracker without it is not missing a field`.
8. `README.md` contains `behavior kept from existing code` and `reports harm from following the spec as a Spec finding`.
9. Every check `check-skills.sh` ran before this change still passes.

## Assumptions

1. Behavior is judged by reading and by the next real project run with the dev plugin, which records skill problems in `.dietpowers/problems.md`; the partner chose no scored reruns ("i don't want to make this quantitative").
2. The xdg `code-review-agent` prompt itself has no instruction to price failures, read callees or check moved code; on #366 those came from the dispatching session's added focus. Its likely contributions, used here: correctness judged without treating the spec as settled, attention to surrounding context, and findings framed together. Unverified beyond one steered run (#366) and one unsteered run (#373).
3. Spec check 3's cost question needs the spec to say how often the code runs; brainstorm step 5 now asks it, and a reviewer may raise its absence under check 3 when cost depends on it.
4. #30 merges before #31; this branch contains #30's commits until then.

## References

- Issue #31, [slowernet/dietpowers#31](https://github.com/slowernet/dietpowers/issues/31): the four missed findings, the proposals by stage, and the confound caveat.
- rep session `~/.claude/projects/-Users-eliot-code-rep/c5fa7605-79ac-43b6-9f6c-e2d3c1d40a77.jsonl`: the PR #366 dispatch to `code-review-agent:code-review-agent` named the extractor's batching and retries, Firestore reads, scaling with article count, production safety, duplication and conventions; the PR #373 dispatch asked only for "code quality, security, performance and maintainability".
- xdg `code-review-agent` 0.1.2, commit `ea1d781796e2b7ab2d47ec6318dbadeea4eb65ec`, [source](https://github.com/xdg/xdg-claude/tree/ea1d781796e2b7ab2d47ec6318dbadeea4eb65ec/code-review-agent): Analysis Framework item 0, "Evaluate code behavior for inconsistencies with requirements/specifications"; "Consider the broader system context and architectural implications"; an Executive Summary section.
- `skills/adversarial-review/code-reviewer.md:25`: the current scope rule, "Behavior the spec or plan requires that is missing or wrong is a bug."; `:27`: "Read the full file for every changed or new file ... Bugs hide in how new code interacts with the code around it."; `:131` and `:150`: the category field and short names.
- `skills/adversarial-review/spec-reviewer.md:9` and `:17`: the read instruction and check 3.
- `skills/adversarial-review/SKILL.md:24-26` (on #30's branch): step 5, the `Goal:` sentence, and the "before your first finding question in that pass, or before the report if no finding is asked" slot for notices; `:27`: findings whose fix changes the approved spec are asked; step 6 routes spec-altering fixes through `dietpowers:update-spec`.
- `shared/trackers.md:20-28` (on #30's branch): the review tracker header; `:104`: resume treats a missing field as a problem, with an exception for `Goal:`.
- `skills/update-spec/SKILL.md`: applies once the partner has chosen to continue to planning; a new goal or feature goes back to brainstorm.
- `tests/skills/check-skills.sh:8`: `fail()`; `:103-110`: existing reviewer assertions using `grep -qF`.

## Out of scope

- Plan reviewer checks and a write-plan kept-behavior list (#31, "Plan review").
- A `Matters when:` field (#31, "Code review"); #30's `Goal:` line and non-blocking-major deferral cover part of it.
- A `REVIEW_FOCUS` input.
- A separate quality pass (open item 6).
- Lens reviewers in parallel and evidence of absence (open item 7; relates to #15).
- Scored reruns on rep commit `00603758`.
- The `0.2.0-alpha` version bump, a release step after #30 and #31 merge.
