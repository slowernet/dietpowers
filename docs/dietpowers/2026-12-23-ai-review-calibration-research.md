# Calibrating an AI code reviewer so its reviews finish

Tell the reviewer exactly what proof a finding needs, let the checking step throw findings out, run one full review, and limit the next look to the fixes. Dietpowers already does the last two. Research supports stopping there: in one test, a second full review found about half a real bug more and four and a half more false ones ([2026 preprint](https://arxiv.org/html/2603.16244)).

The weak spot is who checks the reviewer. A 92% fix rate cannot show that the findings were good, because the same agent session checked them and fixed them. Facts from outside the model can: a test that fails before the fix, and past bugs the reviewer should find again. Google's work teaches the same lesson. It measures its reviewers against known bugs and against what people chose to act on, and it switches off checks that do badly.

For issue #31, build a small replay test first, then make four edits to the review instructions. Add no more reviewers or rounds.

## Contents

- [Words used in this report](#words-used-in-this-report)
- [What makes findings worth acting on](#what-makes-findings-worth-acting-on)
- [What makes the loop finish](#what-makes-the-loop-finish)
- [Who checks the reviewer](#who-checks-the-reviewer)
- [What Google's curation teaches](#what-googles-curation-teaches)
- [What this means for dietpowers](#what-this-means-for-dietpowers)
- [What the replay found](#what-the-replay-found)
- [How much to trust this report](#how-much-to-trust-this-report)

## Words used in this report

- Finding: one problem the reviewer reports, such as "a blank reply is saved as an empty result".
- False positive: a finding about a problem that does not exist, such as "no null check" when the check is three lines above.
- Precision: the share of reported findings that are real. Six real findings out of ten is 60%.
- Recall: the share of real bugs that get reported. Finding three of four known bugs is 75%.
- Nit: a true finding that is not worth acting on, such as a slightly unclear variable name.
- Persona: a role or attitude set by the prompt, such as "you are a hostile reviewer".
- Fix check: dietpowers' second pass, which looks only at the fixes and what they touch.
- Clean change: a code change believed to have no serious bug, used to count false alarms.
- LLM judge: a second AI call that grades the first one's output, such as "did this review find the known bug?"
- Preprint: a paper posted before peer review.

## What makes findings worth acting on

### Independent evidence

A hostile persona adds false alarms. In a preprint using 540 C and C++ functions, "assume the code is hostile" raised the odds of a false positive by 29% in three small models. The increases were 18% for Claude Sonnet 5 and 27% for GPT-5 mini ([preprint](https://arxiv.org/html/2612.31867)). For scale, 29% higher odds turns a 30% false positive rate into about 36%.

Reassurance does more harm. Told that code was secure, GPT-4o mini's detection rate fell from 97.2% to 3.6%, and Claude Opus 4.5's fell by 6.9 points ([ICSE 2027 paper](https://arxiv.org/html/2603.18740)). So the replacement for a hostile stance should be neutral.

False findings follow patterns that a prompt can target. In the same paper, 40% of false alarms missed a check already in the code, and 39% misdescribed what the code does. In another study, 48.2% of wrongful rejections were vague claims, and 14.1% relied on requirements the spec never stated ([preprint](https://arxiv.org/html/2603.00539)).

Running the code settles many false findings. That study also tested the reviewer's proposed fix against the original code. Averaged over five models, wrongful rejection of correct code fell from 54.8% to 16.3% on one set of small problems with ready-made tests.

### What companies report

Anthropic warns that vague limits such as "be conservative" can make the model find a bug and then leave it out. It advises naming a concrete threshold, or reporting broadly and filtering in a separate step ([Opus 4.8 guide](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-4-8)).

Accurate findings can still be noise. Greptile, which sells a reviewer, audited its own comments in 2024: about 19% were good, 2% were wrong and 79% were nits ([Greptile](https://www.greptile.com/blog/make-llms-shut-up)).

## What makes the loop finish

### Independent evidence

| Study | What happened when rounds were added |
|---|---|
| [Second full review of planted errors](https://arxiv.org/html/2603.16244) (preprint, one author, Claude Opus 4.6) | Average findings rose from 9.3 to 18.4. Real ones rose from 2.64 to 3.10, false ones from 5.23 to 9.70. |
| [MCR-Bench](https://arxiv.org/pdf/2608.27442) (ISSTA 2026, 2,269 real multi-round reviews) | Most models got worse. The largest cause of false positives, 32.5%, was reporting an already fixed defect as new. |

One study points the other way: merging ten parallel reviews raised a combined precision and recall score by 43.67% for Gemini 2.5 Flash ([preprint](https://arxiv.org/html/2509.01494)). It tested a better first pass, and did not test review after each fix.

### What companies report

Anthropic describes one pull request that went through more than fifty rounds. About 59% of the code flagged had been there since the first pass, so the reviewer was mostly "finding a few more old ones each round". Anthropic then limited later rounds to the changes, stopped repeat findings, asked for whole classes of bug to be named at once, and prompted a rethink after three rounds. Average reviews to pass fell from 2.08 to 1.32 ([Anthropic](https://claude.dev/blog/solving-code-review-at-anthropic/)). There was no control group, and the four changes were not measured separately.

Its documentation also warns that a reviewer asked to find problems "will always find *something*", and that fixing all of it leads to "extra abstraction layers and tests for cases that can't happen" ([Claude Code best practices](https://code.claude.com/docs/en/best-practices)).

## Who checks the reviewer

Known bugs should check it, together with clean changes. Either alone is easy to pass: a reviewer that reports everything finds the known bugs, and one that reports nothing passes the clean changes.

Approval rates mislead. In an independent preprint, Gemini Code Assist's comments were judged useful 78.0% of the time, yet it found 8.1% of known defects ([CR-Bench-v2](https://arxiv.org/pdf/2611.02566)). LLM judges need checking too: the best one there matched the human majority on 71.7% of 60 reviews.

More agents do not remove the problem. In one field study, more than 80 agents endorsed a security flaw that did not exist, and a single test disproved it. Agents also unanimously dismissed a real bug as having no plausible trigger ([preprint](https://arxiv.org/html/2604.19049v1)). A checker therefore needs three answers: holds, disproved, and could not confirm.

Anthropic says it adds past incidents to a test set, confirms each bug by hand, and keeps a prompt change only if the score rises ([Anthropic](https://claude.dev/blog/solving-code-review-at-anthropic/)). Its documentation suggests at least 20 changes that introduced bugs and as many healthy ones ([eval-builder](https://code.claude.com/docs/en/eval-builder)). Smaller sets show only large differences. By this report's own calculation, finding 6 of 10 bugs is consistent with a true recall anywhere from 31% to 83%.

## What Google's curation teaches

The "machine-graded review problems" you remember are probably the benchmark for Sashiko, Google's AI reviewer for Linux kernel patches. This is a best guess at roughly even odds. Google built it from nearly 1,000 real kernel bugs that human review had missed ([Google Cloud](https://cloud.google.com/blog/products/application-development/lessons-from-building-sashiko-an-agentic-code-review-system)). An LLM scores whether each bug was found ([LWN](https://lwn.net/Articles/1096963/)). Some suites also contain clean changes and disproved claims that must not be reported ([Sashiko docs](https://github.com/sashiko-dev/sashiko/blob/main/docs/benchmarking.md)).

The other candidate is Tricorder, Google's older system for automated checks, where people did the grading. Three practices are useful here. The results are Google's own claims.

1. Judge a finding by what the reader does. Tricorder counts a finding as a false positive if the developer chooses not to act on it. A check rated "not useful" 10% of the time goes on probation ([Tricorder paper](https://research.google.com/pubs/archive/43322.pdf)). The 10% figure was chosen "somewhat arbitrarily" ([Google, 2018](https://6826.csail.mit.edu/2020/papers/google-analysis-cacm.pdf)).
2. Remove bad categories. AutoCommenter, an AI reviewer for coding rules, was stuck at 54% useful. It reached its 80% target after Google turned off 22 rules and rewrote summaries ([AutoCommenter paper](https://arxiv.org/html/2405.13565v1)).
3. Require proof both ways. Sashiko accepts neither a bug claim nor a dismissal "without concrete code proof" ([Google Cloud](https://cloud.google.com/blog/products/application-development/lessons-from-building-sashiko-an-agentic-code-review-system)).

A good benchmark did not make the loop finish. One kernel developer sent an 18-patch series seven or eight times "because Sashiko keeps finding different problems each time" ([LWN](https://lwn.net/Articles/1073583/)).

## What this means for dietpowers

The design of one full review plus one fix check fits the evidence, so keep it. The fix check is needed: in this repository's trackers, 21 of the 23 second passes with a recorded count found something.

The acceptance record needs a closer look. You report that about 92% of roughly 575 findings were fixed and one was rejected. I did not recount that total. This repository's own trackers show the same pattern: of 219 graded findings, 196 were fixed and none rejected. For comparison, developers accepted 36.4% of CodeRabbit comments that got a reply ([preprint](https://arxiv.org/pdf/2607.03316)). The dietpowers findings may simply be better, but the record does not say how each was proved.

### Five changes, in order of value

1. Replay known bugs before changing more wording. [Issue #31](https://github.com/slowernet/dietpowers/issues/31) already proposes rerunning the reviewer on the `rep` project's PR #366 before its fixes. Do that with the prompts from `main` and from this branch, three times each, and add at least one clean change. Count the four substantive bugs found and the serious false alarms. Supported by Google's and Anthropic's practice; the size is my inference, and one pull request will show only large effects. Add any bug that later escapes review.

2. Let the checking step reject a finding. In [step 4](../../skills/adversarial-review/SKILL.md), have the tracker's Verified line say how the finding was proved: failing test, reproduced, or reading only. In step 6, if the test cannot be made to fail, recommend rejecting it. If neither side can be proved, tell your partner "could not confirm". Supported by the studies on running tests; the exact wording is inference.

3. Replace the presumption of guilt with a proof requirement. All three reviewer prompts now say to assume the work is broken, incomplete or wrong "and prove yourself right". Say instead: "You are reviewing work you did not write. It may be correct." Ask for the trigger, the expected and actual result, a search for an existing guard, and the quoted spec line if the finding rests on one. Replace the ban on hedging with "say what you could not confirm". Supported for code on other models; applying it to specs and plans is inference.

4. Stop fixing minor findings by default. Step 5 now fixes any minor finding that holds and has one reasonable fix. In this repository, 96 of the 196 fixed findings were minor, a grade that means the work would not go wrong without the fix. List them once and fix only those your partner picks. Supported by Anthropic's advice and by Greptile's audit; no controlled test was found.

5. Carry decisions into a repeat review. Choosing "revise" starts a new review with a new tracker, so earlier rejections are lost and the one-review limit starts again. Have the main session compare new findings with the earlier tracker and mark repeats, which keeps the reviewer's view fresh. Before a third full review of the same work, ask whether the approach is wrong. The repeat problem is supported by MCR-Bench; the limit of three comes from [Anthropic's practice](https://claude.dev/blog/solving-code-review-at-anthropic/).

Keep this branch's instruction to read functions outside the diff. Sashiko also reads widely, but keeps most old bugs out of its reports ([LWN](https://lwn.net/Articles/1099594/)).

### What not to add

- Another full review after the fixes, or a loop that runs until the reviewer finds nothing.
- A panel of specialist reviewers. Four role-based judges did not measurably beat one in a [workshop paper](https://arxiv.org/abs/2511.16708). Leave out the parallel reviewers and separate quality pass proposed in issue #31.
- A 1 to 10 severity or confidence score with a cutoff. Greptile found its model's scores "nearly random" in 2024 ([Greptile](https://www.greptile.com/blog/make-llms-shut-up)).
- A target for the fix or rejection rate. The agent could meet it by changing its answers.
- Two proposals in issue #31: the `Matters when:` field, since step 5 already asks whether a trigger exists now, and `REVIEW_FOCUS` (a list of risk areas sent to the reviewer), until a replay shows it helps.

## What the replay found

On 2026-12-23 three versions of the code reviewer each reviewed rep PR #366 three times, from a copy of the code before its later fixes (`rep` commit `00603758`) with no access to later history. "Old" is version 0.2.0. "New" is issue #31 with the neutral wording. "Final" adds one sentence telling the reviewer to count the external calls each loop makes, and how many more when all of them fail.

| Known bug | Old | New | Final |
|---|---|---|---|
| Blank reply saved as an empty result | 2 of 3 | 3 of 3 | 3 of 3 |
| Backslash in article text corrupts the prompt | 3 of 3 | 3 of 3 | 3 of 3 |
| Failed batches re-sent one article at a time, whatever the cause | 0 of 3 | 0 of 3 | 3 of 3 |
| One Redis call per actor name | 0 of 3 | 0 of 3 | 0 of 3 |

The new and final reviewers also found, in all six runs, that an article the model leaves out of its reply is saved as finished. The spec asked for that. The old reviewer never reported it.

| Average per run | Old | New | Final |
|---|---|---|---|
| Findings graded serious (blocker or major) | 1.7 | 4.3 | 4.0 |
| All findings | 4.7 | 8.0 | 7.0 |

On rep PR #353, a small change with no known bugs, the old reviewer reported nothing and the new one reported two minor findings. The final version was not run on it.

These are few runs on one change, so they show only large differences. The final sentence was added after seeing which bugs were missed, so its result on this change is not independent evidence that it works elsewhere. The agent that wrote the prompts also scored the runs, and it checked only a sample of the extra findings.

## How much to trust this report

I am most confident about limiting repeat reviews and requiring outside proof, because several kinds of evidence agree. I am moderately confident about the persona change: the effect is modest and comes from small C and C++ functions. The advice on minor findings rests on company experience.

No study found tests this exact setup: a current Opus model reviewing specs, plans and code, with the authoring session checking the findings. No independent study measured AI review plus AI fixes round by round against true bug counts. Much of the evidence is from preprints, and the companies describe their own products.

This report draws on three sets of research notes. I rechecked the main figures from four sources against their pages: the persona study, the second-review study, and Anthropic's post and best-practices page. The other figures come from the notes. The repository counts come from tracker headings, so findings recorded in another format are missing. If the replay shows that neutral wording misses bugs the hostile wording finds, keep the hostile wording.
