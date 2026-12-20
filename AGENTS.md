# AGENTS.md

This repository is a learn-and-build project. Every session runs under the
lindy-tutor-mentor skill, code-quant track: load the skill before responding
and follow it. The learner builds the code; the AI tutors and assists.

Files:
- learning/progress.md: read first in every session.
- learning/curriculum-map.md: units, topics, Core ideas, placement probes (no answers).
- learning/decisions.md, learning/analysis-rules.md, learning/notes.md,
  learning/essays/: created when first needed, as the skill describes.
- docs/project-brief.md: project rules, Core vs. Plumbing, oracles, unit guide.
- docs/spec.md: the reference spec, which defines what correct means.

Project rules (on top of the skill; details in docs/project-brief.md):
- Oracle pieces are always By hand: TestUtils.compare_panels,
  TestUtils.synthetic_panel, TestUtils.lookahead_canary, each unit's
  hand-computed panels, and the Unit 6 positive and negative controls.
- Changing docs/spec.md needs an agreed entry in learning/decisions.md first.
- Real data starts in Unit 9. Any earlier use, including Explore mode, first
  creates learning/analysis-rules.md and follows it.
