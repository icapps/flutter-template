<!--
Compact PR template (icapps SDLC)
1. Pick your risk size first (section 1). It decides how much evidence you provide.
2. Replace every TODO. Not applicable? Write "n/a — <short reason>".
3. Do not remove these comment blocks; they are invisible in the rendered PR.
-->

## 1. Risk: TODO (S / M / L)

<!--
L: at least one of
   - universal risk list: auth/authorisation, sessions/tokens, payments, personal data,
     API/event contract, database schema/migration, shared infra/CI, new/upgraded dependency
   - repo-specific L paths configured in .ai/config/pr-description.json
M: new behaviour or a new flow inside one feature, or platform-specific behaviour
S: copy, styling, internal refactor with existing tests, small bugfix with a regression test
The reviewer may raise the size, never lower it.
-->

**Why this size?** TODO (1 sentence, name the deciding criterion)

**Where should the reviewer look, and what am I unsure about?** TODO

## 2. What changed and why

**Ticket:** TODO (link)

**ADR (L, or new dependency / architecture choice):** TODO ("None" or link to `.ai/artifacts/decisions/NNNN-<slug>.md`)

TODO (2 to 4 sentences, in your own words. What changes for the user, what changes in the code, and why this way?)

## 3. Evidence: Flow / Proof of Delivery

<!--
One row per acceptance criterion from the ticket. "Evidence" is a link, test name, or artifact path — not a claim.
Minimum evidence per size (see .ai/config/pr-description.json for stack specifics):
  S: a test or screenshot per criterion
  M: S + a screen recording or E2E flow (Maestro / Playwright / XCUITest / Compose UI) + key edge cases
  L: M + target platforms/viewports verified + ADR when an architectural choice was made
-->

| Acceptance criterion | Evidence (test / screenshot / recording / E2E) | Covered? |
|---|---|---|
| TODO | TODO | Yes / No / Partial |

**Edge cases tested (M and L):** TODO (e.g. no network, empty state, error message, long text, rotation)

**Tested on (M and L):** TODO (device/emulator + OS version, or viewport + browser)

**Does anything deviate from the ticket?** TODO (if not: "No")

<!-- Ready for review when every field is filled in. Validated by local hook and CI. -->
