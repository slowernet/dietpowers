# Review past the diff: spec

Issue: [#31](https://github.com/slowernet/dietpowers/issues/31). Branch: `31-review-past-the-diff`, on `main` after #30 merged and 0.2.0 was released.

## Goal

On rep PR #366 the full dietpowers flow passed four problems that a later `code-review-agent` review found: failed batches re-sent one article at a time, multiplying account errors about 26-fold; a blank reply repaired into an empty result and recorded as success; one Redis call per actor name in code moved with `git mv`; and a `gsub` backslash bug. Two of them were behavior the spec itself specified.

The partner's goal, in their words: "take the best of that approach and the current, and enhance each review stage while keeping them as minimal as possible." The change adds a few general rules, not rules fitted to #366: ask and check how the code runs and what an empty reply means; review kept and moved code as design and as new code; let the code reviewer report harm that following the spec causes; read what the changed code calls; and summarise findings that share a cause.

The partner added a check on tests (2026-12-08): the code reviewer reports tests that cannot fail or only check their own setup, spec behavior that no test would catch breaking, and tests that only restate a declared value.

The spec stays settled after spec review: the partner said "once it is buttoned up i don't want to open up the design up too far (just the fix-related updates)." Spec review is the last stage that questions the design broadly; after it, the code reviewer challenges the spec only where following it causes harm, and the fix goes through `dietpowers:update-spec`.

## Constraints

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

> **Changed 2026-12-23:** Constraints 5 and 6: step 5 reads the summary from the tracker, so a resumed review still gives it; the summary and `Not read:` lines are saved with the findings in steps 4 and 7 (from step 5), and step 6 gains a rule for findings about tests. Why: the code review found that a session ending after step 4 lost both lines, and that a missing test for working code cannot fail first. Made under the partner's instructions of 2026-12-23 to take the recommended solutions and finish #31; the pull request lists it for their review.

> **Changed 2026-12-23 (test checks):** Constraint 8, new Constraint 9 and the matching text in Constraint 7: the code and plan reviewers treat a test that only restates a static file or a declared value as a finding, and never ask for one (from: only values the spec does not state). The success criteria no longer test prompt wording; the checks fall from 37 to the 8 that keep two labels in step across files. Why: the code reviewer had asked for tests of this change's own wording. Requested by the partner: "we never want to test things that are essentially static files or other truisms".

> **Changed 2026-12-23 (calibration):** new Constraint 10, and Constraint 8 grades test findings by harm (from at least MEDIUM). Reviewers start neutral and must show proof (from assuming the work is broken); the review records how each finding was settled and can reject one or say it could not confirm it; minor findings are fixed only when the partner picks them (from fixed by default). Why: the partner asked what makes reviews converge and who checks the reviewer; 92% of about 575 past findings were fixed and one was rejected. Evidence: `docs/dietpowers/2026-12-23-ai-review-calibration-research.md`. Approved by the partner on 2026-12-23, with a replay on rep PR #366 before shipping. After the replay missed the retry bug, the reviewer was also told to count external calls per loop, and three more runs found it each time.

## Design

Text edits and their checks; no new files, inputs or skills.

| Unit | Responsibility | Interface |
|---|---|---|
| Brainstorm step 5 | Ask how the code runs, what an empty reply means, and whether kept behavior still fits | The partner's answers land in the spec's Constraints and Inputs and failure behavior, as today |
| Spec reviewer | Review kept behavior as design; check empty results and the cost of stated failure behavior | Same placeholders and finding format; check 3's wording changes |
| Code reviewer | Review moved code as new; read callees and name what it could not read; report harm from following the spec as `Category: Spec`; check that tests can catch a break | Same placeholders and finding format; one new category value |
| Reviewer summary | Name a shared cause when findings have one | An optional `Summary:` line opening the report |
| Review skill steps 4 to 7 | Save the summary and `Not read:` lines with the findings; show the summary before the first finding question of the pass; prove a test fix by breaking the behavior | The new tracker `Summary:` and `Not read:` lines |
| Plan reviewer | Flag planned tests that cannot fail or only restate a static file | Same placeholders and finding format |
| `check-skills.sh` | Keep the `Summary:` and `Not read:` labels the same in the files that share them | Exits 0, or prints one `FAIL:` line per violation |

Data flow: the review skill dispatches the reviewer as today. A report that opens with `Summary:` has it copied into the tracker header and told to the partner before the first finding question of that pass, in the same slot #30 uses for notices. A `Category: Spec` finding follows step 5 like any other: the partner is asked, unless it is a major that plainly does not block the recorded goal, which is deferred with a notice. Step 6 already routes a fix that changes the spec through `dietpowers:update-spec`; no new handling is added.

Error handling: a report with no `Summary:` changes nothing; a resumed tracker without the line is complete (Constraint 6).

> **Changed 2026-12-23:** follows the changes to Constraints 5, 6, 8, 9 and 10; see the notes there.

## Inputs and failure behavior

No new placeholder inputs and no new external calls.

| Case | Behavior |
|---|---|
| A reviewer report opens with `Summary:` | Saved in the tracker with the findings and told to the partner before the first finding question of the pass, or before the report if none is asked |
| No `Summary:` | No line written, nothing told |
| A summary in the second pass (fix check) | Same rule, for that pass; the first pass's line stays |
| A code finding with `Category: Spec` | Follows step 5: asked, unless it is a major that plainly does not block the recorded goal, which is deferred with a notice; a fix goes through `dietpowers:update-spec` |
| A code review given `REQUIREMENTS` and no spec | Harm from following them is also `Category: Spec`; with no approved spec to update, it is fixed as an ordinary finding |
| The code reviewer cannot read all the moved code or callees | It ends its report with `Not read:`; the review saves the line in the tracker with the findings and repeats it in the final report |
| Resume with a tracker that has no `Summary:` line | Not a missing field; resume proceeds |

> **Changed 2026-12-23:** follows the changes to Constraints 5, 6, 8, 9 and 10; see the notes there.

## Success criteria

1. The wording in Constraints 1 to 10 is in the files it names. Checked by reading the pull request's diff, with no standing test, because a test that a file contains its own text proves nothing.
2. `bash tests/skills/check-skills.sh` exits 0, and fails if `` `Summary:` `` is missing from any of the three reviewer prompts, `adversarial-review/SKILL.md` or `shared/trackers.md`, or `` `Not read:` `` from `code-reviewer.md`, `adversarial-review/SKILL.md` or `shared/trackers.md`.
3. Every check `check-skills.sh` ran before this change still passes.

> **Changed 2026-12-23:** follows the changes to Constraints 5, 6, 8, 9 and 10; see the notes there.

## Assumptions

1. Behavior is judged by reading and by the next real project run with the dev plugin, which records skill problems in `.dietpowers/problems.md`; the partner chose no scored reruns ("i don't want to make this quantitative"). That waives the question probe (`tests/question-probe/`) for this change too, although Constraint 5 edits the review steps it tests. On 2026-12-23 the partner approved one comparison of the old and new code reviewer on rep PR #366.
2. The xdg `code-review-agent` prompt itself has no instruction to price failures, read callees or check moved code; on #366 those came from the dispatching session's added focus. Its likely contributions, used here: correctness judged without treating the spec as settled, attention to surrounding context, and findings framed together. Unverified beyond one steered run (#366) and one unsteered run (#373).
3. Spec check 3's cost question needs the spec to say how often the code runs. Brainstorm step 5 now asks it. A spec written without brainstorm may not say, and the reviewer then reports nothing about cost; the partner accepted that gap.
4. #30 merged as #32 and shipped in 0.2.0; this branch is rebased onto it.

> **Changed 2026-12-23:** follows the changes to Constraints 5, 6, 8, 9 and 10; see the notes there.

## References

- Issue #31, [slowernet/dietpowers#31](https://github.com/slowernet/dietpowers/issues/31): the four missed findings, the proposals by stage, and the confound caveat.
- rep session `~/.claude/projects/-Users-eliot-code-rep/c5fa7605-79ac-43b6-9f6c-e2d3c1d40a77.jsonl`: the PR #366 dispatch to `code-review-agent:code-review-agent` named the extractor's batching and retries, Firestore reads, scaling with article count, production safety, duplication and conventions; the PR #373 dispatch asked only for "code quality, security, performance and maintainability".
- xdg `code-review-agent` 0.1.2, commit `ea1d781796e2b7ab2d47ec6318dbadeea4eb65ec`, [source](https://github.com/xdg/xdg-claude/tree/ea1d781796e2b7ab2d47ec6318dbadeea4eb65ec/code-review-agent): Analysis Framework item 0, "Evaluate code behavior for inconsistencies with requirements/specifications"; "Consider the broader system context and architectural implications"; an Executive Summary section.
- `skills/adversarial-review/code-reviewer.md:25`: the current scope rule, "Behavior the spec or plan requires that is missing or wrong is a bug."; `:27`: "Read the full file for every changed or new file ... Bugs hide in how new code interacts with the code around it."; `:131` and `:150`: the category field and short names.
- `skills/adversarial-review/spec-reviewer.md:9` and `:17`: the read instruction and check 3.
- `skills/adversarial-review/SKILL.md:24-26`: step 5, the `Goal:` sentence, and the "before your first finding question in that pass, or before the report if no finding is asked" slot for notices; `:27`: findings whose fix changes the approved spec are asked; step 6 routes spec-altering fixes through `dietpowers:update-spec`.
- `shared/trackers.md:20-28`: the review tracker header; `:104`: resume treats a missing field as a problem, with an exception for `Goal:`.
- `skills/update-spec/SKILL.md`: applies once the partner has chosen to continue to planning; a new goal or feature goes back to brainstorm.
- `tests/skills/check-skills.sh:8`: `fail()`; `:103-110`: existing reviewer assertions using `grep -qF`.

## Out of scope

- Plan reviewer checks and a write-plan kept-behavior list (#31, "Plan review").
- A `Matters when:` field (#31, "Code review"); #30's `Goal:` line and non-blocking-major deferral cover part of it.
- A `REVIEW_FOCUS` input.
- A separate quality pass (open item 6).
- Lens reviewers in parallel and evidence of absence (open item 7; relates to #15).
- The version bump for the release that carries #31.
