# Review past the diff: plan

Spec: docs/dietpowers/2026-11-01-review-past-the-diff-spec.md @ 460e2b9
Base: main
Commits: approved

Goal: each review stage catches the kinds of problem the flow missed on rep PR #366, with a few short, general rules.

Architecture: text edits to brainstorm, the three reviewer prompts, review step 5, `shared/trackers.md` and `docs/background.md`, each with assertions in `tests/skills/check-skills.sh`. No new files, inputs or skills. One task, because the assertions and the text they check are one test cycle.

## Global Constraints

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
     Scope: every change since the base, committed or not, including code the change moves or rewrites (`git mv` too), which is reviewed as new code. Behavior the spec or plan requires that is missing or wrong is a bug. Where following the spec or `REQUIREMENTS` causes harm, such as lost or silently wrong data, multiplied cost, or a state that cannot be recovered, report it with Category: Spec, naming the line, the harm and the trigger.
     ```
   - After `Bugs hide in how new code interacts with the code around it.`, add:
     ```
     Read the functions the changed code calls outside the diff too, and judge how they combine with it. If you cannot read all of the moved code or those functions, end the report with `Not read:` and what you did not read, even when you found no bugs.
     ```
   - In the output format, `Category: [from checklist above]` becomes `Category: [from checklist above, or Spec]`.
   - In the short category names line, `Perf.` becomes `Perf, Spec.`; the rest of the line is unchanged.
4. Summary sentence, identical in all three reviewer prompts:
   ```
   If several findings share one cause, or together show the approach itself is wrong, open the report with `Summary:` in one or two sentences naming the cause and the findings. Otherwise write no `Summary:` line.
   ```
   In `spec-reviewer.md` and `plan-reviewer.md` it goes on its own line, after a blank line, directly before `For each finding:`. In `code-reviewer.md` it goes directly under `## Output Format`, before `For each bug found:`.
5. `skills/adversarial-review/SKILL.md`:
   - Step 4: ``and write every finding into it at once as an unchecked `open` item, so none is lost`` becomes:
     ```
     and write every finding into it at once as an unchecked `open` item, with the report's `Summary:` and `Not read:` lines if it has them, so none is lost
     ```
   - Step 5: after the sentence beginning `This question is not a tracker item`, add:
     ```
     If the report has a `Summary:`, give it to your partner in plain words before your first finding question in that pass, or before the report if no finding is asked. Repeat any `Not read:` line in your final report.
     ```
   - Step 6: after the sentence beginning `For code, start each fix with a test`, add:
     ```
     When the finding is about a test, show instead that the new or corrected test fails while the behavior it covers is broken, then restore the code; removing a test needs no failing test first.
     ```
   - Step 7: ``write all its findings as `open` review-2 items and set`` becomes:
     ```
     write all its findings as `open` review-2 items, with any `Summary:` and `Not read:` lines, and set
     ```
6. `shared/trackers.md`, review tracker header: a new bullet directly after the `Goal:` bullet:
   ```
   - `Summary:` the reviewer's summary of a shared cause, and `Not read:` what it could not read, one of each per pass, written only when its report has them; a tracker without them is not missing a field.
   ```
7. `docs/background.md` (the per-skill changes, moved there from `README.md`):
   - The brainstorm bullet `Asks only questions that change the design`: after `failure and rerun behavior`, insert:
     ```
     , empty replies, how the code runs, and whether kept behavior still fits
     ```
   - The `spec-reviewer.md` bullet under the per-skill changes: after `over-complex designs,` insert:
     ```
      empty results and the cost of stated failure behavior, behavior kept from existing code,
     ```
   - The `code-reviewer.md` bullet under the per-skill changes: append to its end:
     ```
      It reviews moved code as new, reads the functions the changed code calls, and reports harm from following the spec as a Spec finding. It also checks the tests: tests that check their own setup, spec behavior no test would catch breaking, and change detectors. All three reviewers open with a short summary when several findings share a cause.
     ```
   The two reviewer insertions start with one space; the brainstorm insertion starts with its comma.
8. `skills/adversarial-review/code-reviewer.md`, tests:
   - In How to Read, the bullet beginning `- For each new or changed test` is replaced in full by:
     ```
     - For each new or changed test, name the production change that would make it fail. Report as a bug, at least MEDIUM: a test no production change could fail; a test that checks its own setup, such as an assertion on a mock or an expected value computed by the code under test; and a success criterion or stated failure behavior in the spec that no test would catch breaking. A test that fails only when a deliberate value the spec does not state changes, such as a stylesheet value, copy text or a config default, is a change detector: report it as LOW.
     ```
   - In What This Review Is NOT, the bullet beginning `- Not a test review.` is replaced in full by:
     ```
     - Not a request for more tests. Report missing coverage only for a behavior the spec states, naming the behavior and the break no test would catch.
     ```

> **Changed 2026-12-23:** see the spec's note under Constraints.

## References

- `tests/skills/check-skills.sh`: `fail()` at line 8; reviewer prompt assertions under the comment `# Reviewer prompts:`; `R` is the review `SKILL.md`, `B` the brainstorm `SKILL.md`, `T` is `shared/trackers.md`; `docs/background.md` assertions under `# docs/background.md describes the research step.` Presence is `grep -qF "..." file || fail "..."`; absence is `grep -qF "..." file && fail "..."`. Fragments containing backticks need single quotes, or double quotes with escaped backticks when they also hold an apostrophe; in plain double quotes bash runs the backticked text.
- `skills/adversarial-review/spec-reviewer.md` and `plan-reviewer.md` wrap lines near 95 characters; `grep -qF` matches within one line, so each fragment asserted below stays on one line. `code-reviewer.md`, both `SKILL.md` files, `shared/trackers.md` and `docs/background.md` keep one paragraph or bullet per line.
- `skills/adversarial-review/code-reviewer.md` line 18 tells the reviewer to write "No bugs found" and stop; Constraint 3's `Not read:` sentence says "even when you found no bugs", so line 18 stays as it is.

## Tasks

### - [x] Task 1: Add the review rules and their checks

Files:
- Modify: `tests/skills/check-skills.sh`, `skills/brainstorm/SKILL.md`, `skills/adversarial-review/spec-reviewer.md`, `skills/adversarial-review/plan-reviewer.md`, `skills/adversarial-review/code-reviewer.md`, `skills/adversarial-review/SKILL.md`, `shared/trackers.md`, `docs/background.md`

Interfaces: none change except the reviewer reports, which may open with `Summary:` and end with `Not read:`, and may use `Category: Spec`; and the review tracker header, which may hold a `Summary:` line.

Context: Global Constraints 1 to 8 hold the text to use; References above.

Behavior:
1. Add the assertions listed under Tests to `check-skills.sh`, run it, and confirm it prints a `FAIL:` line for each before changing any other file.
2. Make the edits in Global Constraints 1 to 8, word for word. Text not named there is unchanged.
3. In `code-reviewer.md` the first occurrence of `Category: [from checklist above]` is the only one; the summary table and its example rows are unchanged.

Tests: these assertions, copied from the spec's success criteria. Removing or rewording the text each one names makes it fail.

Each is checked by `bash tests/skills/check-skills.sh`, which exits 0 after the change.

1. `skills/brainstorm/SKILL.md` contains `how often and how unattended the code will run` and `returns something well-formed but empty, or is rerun`, `whether behavior kept from existing code still fits the new use`, and no longer contains `what should happen when each external call fails or is rerun.`
2. `spec-reviewer.md` contains `Behavior the spec keeps from existing code ("as today") is part of the design` and `3. Unstated or costly failure.`, and no longer contains `3. Unstated failure.`
3. `spec-reviewer.md` contains `told apart from a real result` and `cost when the code runs as often as the spec says`.
4. `code-reviewer.md` contains `which is reviewed as new code`, `report it with Category: Spec`, `Read the functions the changed code calls outside the diff`, `[from checklist above, or Spec]`, `Perf, Spec.` and ``end the report with `Not read:` ``
5. `spec-reviewer.md`, `plan-reviewer.md` and `code-reviewer.md` each contain `If several findings share one cause`.
6. `adversarial-review/SKILL.md` contains ``If the report has a `Summary:`, give it to your partner in plain words before your first finding question in that pass, or before the report if no finding is asked. Repeat any `Not read:` line in your final report``, ``with the report's `Summary:` and `Not read:` lines if it has them``, ``review-2 items, with any `Summary:` and `Not read:` lines`` and `fails while the behavior it covers is broken, then restore the code; removing a test needs no failing test first`.
7. `shared/trackers.md` contains `` `Summary:` the reviewer's summary of a shared cause ``, ``and `Not read:` what it could not read`` and `a tracker without them is not missing a field`.
8. `docs/background.md` contains `whether kept behavior still fits`, `behavior kept from existing code` and `reports harm from following the spec as a Spec finding`.
9. Every check `check-skills.sh` ran before this change still passes.
10. `code-reviewer.md` contains ``Otherwise write no `Summary:` line.``, `and what you did not read, even when you found no bugs`, `a test no production change could fail`, `stated failure behavior in the spec that no test would catch breaking`, `a test that checks its own setup`, `is a change detector: report it as LOW` and `Report missing coverage only for a behavior the spec states`, and no longer contains `Not a test review`; `docs/background.md` contains `spec behavior no test would catch breaking`.

> **Changed 2026-12-23:** assertions 1, 6, 7 and 10 updated with the spec's success criteria.

Run: `bash tests/skills/check-skills.sh`, expected to print `PASS:` and exit 0.
