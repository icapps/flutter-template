---
type: decision
title: Filter selected Sentry events on the client with a rule-based beforeSend
status: draft
summary: Noisy Sentry events are dropped in the app by a rule engine wired into beforeSend, with a minimum level per flavor.
tags: [sentry, observability, flutter]
created: 2026-10-30
updated: 2026-10-30
source: architecture-decision-records
ticket: OSS-381
---

# ADR-0001: Filter selected Sentry events on the client with a rule-based beforeSend

**Status:** proposed
**Date:** 2026-10-30
**Decision-makers:** Flutter team
**Related:** OSS-381

## Context and Problem Statement

The app reports noisy events to Sentry that nobody can act on. Together with spans, logs and other items this pushed us against our Sentry limits, which also made it more expensive. We cannot filter these events in Sentry or through the Sentry API, so the only place left is the app, before the event is sent. The template is the base for many projects, so the mechanism has to be reusable and testable, and each project must be able to add its own rules.

## Decision Drivers

* Cut noise and cost: events that are not actionable must not be sent.
* Behaviour differs per flavor: in `dev` we want to see everything.
* Some rules depend on app state, such as the app being in the background.
* The logic must be unit-testable without starting Sentry or the app.
* A derived project adds a rule in one place and does not touch the four flavor entrypoints.

## Considered Options

* B. Write a `beforeSend` closure inline in each `main_*.dart`
* C. A rule engine behind `SentryEventFilter`, wired into `beforeSend`

Filtering in the Sentry project or through its API was not considered: it is not possible for us.

## Decision Outcome

Chosen option: "C. Rule engine behind `SentryEventFilter`", because it is the only option that is testable, reusable per project, and able to use app lifecycle state.

How it works:

* A `SentryDropRule` has an `id` and a `matcher(event, hint)`. The first matching rule decides.
* A matched event is dropped, unless its level is at or above the flavor's `minimumLevelToKeep`. Without a minimum level, every matched event is dropped. A matched event without a level is also dropped.
* `BackgroundSentryEventFilter` applies its rules only while the app is paused or hidden. `GeneralSentryEventFilter` always applies. `CombinedSentryEventFilter` runs background first, then general, and is the injectable default.
* Each flavor entrypoint sets `options.beforeSend` and calls `init(...)`:

| Flavor | `minimumLevelToKeep` | Effect on a matched event |
|---|---|---|
| `dev` | debug | Always kept |
| `alpha`, `beta` | warning | Kept at warning and above |
| `prod` | none | Always dropped, including fatal |

* The template ships one example rule that never matches, so nothing is dropped until a project adds a rule.

Scope: this covers events (`beforeSend`) only. Spans and logs are not filtered by this decision; they need their own hooks and a follow-up decision.

### Consequences

* Good, because dropping is explicit, named (`id`) and covered by unit tests.
* Good, because a project adds a rule without changing the engine or the entrypoints.
* Good, because `dev` never drops anything, so a rule can be checked there first.
* Bad, because `prod` has no safety net: a rule that matches too much silently drops errors and even fatal crashes.
* Bad, because `alpha` and `beta` still keep matched events at warning and above, so testers see noise that `prod` drops.
* Bad, because `beforeSend` has a single slot; an existing `beforeSend` in a project is overwritten.
* Bad, because the wiring in `lib/main*.dart` has no test: a flavor can lose its `beforeSend` or get the wrong minimum level unnoticed.

### Confirmation

Unit tests in `test/util/sentry/` and `test/util/lifecycle/` cover rule matching, the minimum level (including a cleared level), the background condition and the combined order. The wiring in the four entrypoints is verified by review only, until a test covers it. Every new rule needs a test with an event it must drop and one it must keep.

## Pros and Cons of the Options

### B. Inline `beforeSend` in each `main_*.dart`

* Good, because it is the smallest change.
* Bad, because the logic is duplicated across four entrypoints and cannot be tested without bootstrapping the app.

### C. Rule engine behind `SentryEventFilter`

* Good, because of the points under Consequences.
* Bad, because it adds several small classes to a template that did not need them before.

## More Information

* Ticket and pull request: OSS-381.
* Code: `lib/util/sentry/`, `lib/util/lifecycle/lifecycle_util.dart`, `lib/main*.dart`.
* The Sentry SDK drops an event when `beforeSend` returns `null` (checked in the `sentry-dart` source).
