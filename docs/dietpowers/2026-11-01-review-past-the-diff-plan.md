# Review past the diff: plan

Spec: docs/dietpowers/2026-11-01-review-past-the-diff-spec.md @ 460e2b9
Base: main
Commits: approved

Goal: each review stage catches the kinds of problem the flow missed on rep PR #366, with a few short, general rules.

Architecture: text edits to brainstorm, the three reviewer prompts, review step 5, `shared/trackers.md` and `docs/background.md`, with a check in `tests/skills/check-skills.sh` that the labels the files share stay the same. No new files, inputs or skills. One task, because the assertions and the text they check are one test cycle.

## Global Constraints

Exact text, in fenced blocks. Line wrapping may follow each file's existing style.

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
     If the tracker has a `Summary:` for this pass, give it to your partner in plain words before your first finding question in that pass, or before the report if no finding is asked. Repeat any `Not read:` line in your final report.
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
   - `Summary:` the reviewer's summary of a shared cause, and `Not read:` what it could not read, one of each per pass, naming the pass, written only when its report has them; a tracker without them is not missing a field.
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
      It reviews moved code as new, reads the functions the changed code calls, and reports harm from following the spec as a Spec finding. It also checks the tests: tests that check their own setup, spec behavior no test would catch breaking, and tests that only restate a static file or a declared value. All three reviewers open with a short summary when several findings share a cause.
     ```
   The two reviewer insertions start with one space; the brainstorm insertion starts with its comma.
8. `skills/adversarial-review/code-reviewer.md`, tests:
   - In How to Read, the bullet beginning `- For each new or changed test` is replaced in full by:
     ```
     - For each new or changed test, name the production change that would make it fail. Report as a bug, graded by the harm of the break it would let through: a test no production change could fail; a test that checks its own setup, such as an assertion on a mock or an expected value computed by the code under test; and a success criterion or stated failure behavior in the spec that no test would catch breaking. A test that only restates a static file or a declared value, such as prompt wording, a document, a stylesheet value or a config default, is a change detector: report it as LOW. Never ask for one, even when the spec states the text; ask for a test of the behavior that depends on it.
     ```
   - In What This Review Is NOT, the bullet beginning `- Not a test review.` is replaced in full by:
     ```
     - Not a request for more tests. Report missing coverage only for a behavior the spec states, naming the behavior and the break no test would catch.
     ```
9. `skills/adversarial-review/plan-reviewer.md`, check 5: `A test with no such change is a finding.` becomes:
   ```
   A test with no such change is a finding, and so is one that only restates a static file or a declared value.
   ```
   In `docs/background.md`, the `plan-reviewer.md` bullet's `tests that cannot fail` becomes `tests that cannot fail or only restate a static file`.
10. Calibration, exact replacements (old text, then new):
    - `skills/adversarial-review/code-reviewer.md`: the bullet `- Assume every external call fails.` becomes:
      ```
      - Assume every external call fails. For each loop, count the external calls one run makes, and how many more it makes when all of them fail.
      ```
    - `skills/adversarial-review/code-reviewer.md`: the text beginning ``You are a hostile reviewer. Your job is to find bugs, not to`` becomes:
      ```
      You are reviewing code you did not write. It may be correct. Your job is to find the bugs that are really there and prove each one.
      ```
    - `skills/adversarial-review/code-reviewer.md`: the text beginning ``- **Guilty until proven innocent.** Every line of code is a`` becomes:
      ```
      - **Look before you claim.** Before you report something missing, look for where it is already handled.
      ```
    - `skills/adversarial-review/code-reviewer.md`: the text beginning ``- **No "potential issue" hedging.** If something looks wrong`` becomes:
      ```
      - **Say what you could not confirm.** State a proven bug plainly. If part of it is unconfirmed, say which part.
      ```
    - `skills/adversarial-review/code-reviewer.md`: the text beginning ``that trigger the bug. Don't hand-wave.`` becomes:
      ```
      that trigger the bug, with the expected and the actual result. If a finding rests on the spec, quote the line. Don't hand-wave.
      ```
    - `skills/adversarial-review/code-reviewer.md`: the text beginning ``Report as a bug, at least MEDIUM: a test no production chang`` becomes:
      ```
      Report as a bug, graded by the harm of the break it would let through: a test no production change could fail;
      ```
    - `skills/adversarial-review/spec-reviewer.md`: the text beginning ``You are a hostile reviewer of a design spec. Your job is to`` becomes:
      ```
      You are reviewing a design spec you did not write. It may be sound. Your job is to find where
      it really lets an engineer build the wrong thing, or build something that fails, and to prove
      each finding. Before you report something missing, look for where the spec or the existing code
      already settles it, and quote the line a finding rests on. Say what you could not confirm.
      ```
    - `skills/adversarial-review/plan-reviewer.md`: the text beginning ``You are a hostile reviewer of an implementation plan. Your j`` becomes:
      ```
      You are reviewing an implementation plan you did not write. It may be sound. Your job is to
      find where following it exactly would really produce broken software, or software that does not
      meet the spec, and to prove each finding. Before you report something missing, look for where the
      plan, the spec or the existing code already settles it, and quote the line a finding rests on.
      Say what you could not confirm.
      ```
    - `skills/adversarial-review/SKILL.md`: the text beginning ``Then check each finding against the files and record the evi`` becomes:
      ```
      Then check each finding yourself and record under Verified how it was settled: a failing test, a run that reproduced it, or reading only, with the evidence. The answer can be that it holds, that it is wrong, or that you could not confirm it.
      ```
    - `skills/adversarial-review/SKILL.md`: the text beginning ``- A minor finding that holds and has one reasonable fix: mar`` becomes:
      ```
         - A finding your check showed to be wrong: mark it `rejected`, set its Question to `notice only`, and tell your partner in one line what shows it is wrong. Do not wait for a reply.
         - Minor findings that hold: do not fix them by default. After the last question about a larger finding, list them in one message, one line each, say which you would fix and why, and end with `Reply with **the ones you suggest**, **all**, **none**, or **pause**.`; your partner may also name some. Mark the chosen ones `fix` and the rest `won't fix`. In the second pass, name them in the report without asking, and mark them `won't fix`.
      ```
    - `skills/adversarial-review/SKILL.md`: the text beginning ``and any finding you want to reject, downgrade, or fix in mor`` becomes:
      ```
      and any other major finding you could not confirm, want to downgrade, or could fix in more than one reasonable way: ask
      ```
    - `skills/adversarial-review/SKILL.md`: the text beginning ``then make it pass, and commit it. When the finding`` becomes:
      ```
      then make it pass, and commit it. If the test will not fail, the finding is not confirmed: set it back to `open` and decide it again as in step 5. When the finding
      ```
    - `shared/trackers.md`: the text beginning ``the file and line, or the calculation, that shows whether it`` becomes:
      ```
      whether it holds, is wrong or could not be confirmed, how that was settled (a failing test, a run that reproduced it, or reading only), and the file and line, output or calculation that shows it.
      ```
    - `shared/trackers.md`: the text beginning ```notice only` for a minor finding fixed without asking, or a`` becomes:
      ```
      `notice only` for a finding shown to be wrong, or a major
      ```
    - `docs/background.md`: the text beginning ``Minor findings with one obvious fix are fixed with a one-lin`` becomes:
      ```
      Each finding is checked first, and one shown to be wrong is rejected with a one-line notice. Every blocker, every major that blocks the goal or whose bearing on it is unclear, and any other major it could not confirm or could fix more than one way, comes to you one at a time with a recommendation. Minor findings come in one list, and only the ones you pick are fixed.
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

Interfaces: none change except the reviewer reports, which may open with `Summary:` and end with `Not read:`, and may use `Category: Spec`; and the review tracker header, which may hold `Summary:` and `Not read:` lines.

Context: Global Constraints 1 to 10 hold the text to use; References above.

Behavior:
1. Add the checks in success criterion 2 to `check-skills.sh`, run it, and confirm it prints a `FAIL:` line for each before changing any other file.
2. Make the edits in Global Constraints 1 to 10, word for word. Text not named there is unchanged.
3. In `code-reviewer.md` the first occurrence of `Category: [from checklist above]` is the only one; the summary table and its example rows are unchanged.

Tests: the spec's success criteria.

1. The wording in Constraints 1 to 10 is in the files it names. Checked by reading the pull request's diff, with no standing test, because a test that a file contains its own text proves nothing.
2. `bash tests/skills/check-skills.sh` exits 0, and fails if `` `Summary:` `` is missing from any of the three reviewer prompts, `adversarial-review/SKILL.md` or `shared/trackers.md`, or `` `Not read:` `` from `code-reviewer.md`, `adversarial-review/SKILL.md` or `shared/trackers.md`.
3. Every check `check-skills.sh` ran before this change still passes.

> **Changed 2026-12-23:** tests replaced with the spec's revised success criteria.

Run: `bash tests/skills/check-skills.sh`, expected to print `PASS:` and exit 0.
