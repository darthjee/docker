# Arcanum Split Issue

A checklist of concerns to consider when splitting a broad issue into sub-issues via `/arcanum-split-issue`. Not exhaustive — adjust or extend the list for this project's needs.

- **Sub-issue granularity** — is each sub-issue independently workable, or does it still depend on another sub-issue landing first?
- **Standalone clarity** — does each sub-issue stand on its own, without requiring the reader to have the parent issue open to understand it?
- **Shared contracts** — interfaces, schemas, or config keys touched by more than one sub-issue, and who owns getting them right first.
- **Sequencing** — is there a natural order sub-issues should be implemented/merged in, or can they proceed in parallel?
- **Responsible agents** — which specialist agent(s) each sub-issue is likely to fall to.
- **Image hierarchy order** — parent images (and the `scripts` image) must be released before the children that build on them.
- **Counterpart grouping** — whether a dev image and its `circleci_`/`production_` counterparts belong in one sub-issue or separate ones.
- **Specs** — does any part of this work need a design agreed in `docs/agents/specs/` first (worth its own "write the spec" sub-issue), and do existing specs listed in `docs/agents/specs.md` constrain how the sub-issues are shaped?
