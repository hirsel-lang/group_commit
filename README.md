# `hirsel.ai/group_commit`

Reusable Hirsel library for coordinated owner-local replacement across a fixed group of owners in one process, built strictly over existing Hirsel primitives (`posted`, `shared`, `conn`, `task`, `code`, `unique`, `isolate`, `bound bytes`, `bound steps`, `Deque`, `List`, `sha3`) with zero new runtime or compiler primitives.

## Modules

- `types`: Cross-unit `shareable + cross` epoch metadata (`EpochSnapshot` — never contains `Code` or `CodeSlot` handles), opaque per-instance `GroupId` (`Unique` + label digest), `ResourceBounds`, `PrepareOrder`, opaque `ControlMessage` tokens minted exclusively by `owner` lifecycle transitions, SHA3-256 target/decision digests, and typed error surfaces.
- `writer`: `FinalWriter[O]` owned directly inside each `Owner`. Tracks every staged effect through `Queued -> Dequeued -> PartiallyTransmitted -> CommittedLocal | EnteredRecovery | AbortedBeforeCommit`, maintains strictly bounded consumable output rings (`take_committed` / `take_recovery`) with pre-mutation backpressure, forbids settling on dequeue or partial transmission, forbids silently aborting partially transmitted writes, and records the observed `posted` epoch on every local commit.
- `coordinator`: Single-coordinator state machine over `posted.Publisher[EpochSnapshot]` / `Reader[EpochSnapshot]` and bounded `conn`. Freezes fixed membership with a process-unique `GroupId`, issues at most one non-copyable opaque cross-unit `MemberSlot` per `owner_id` (`take_member_slot`), assigns strictly monotonic non-reusable attempt IDs, rejects wrong-group/unknown/stale/duplicate/digest-mismatched votes, publishes `Committed` or `Aborted` once, and mints an opaque `ReleaseCertificate` bound to `(group_id, attempt, generation, decision_digest)` only after all required `ReleaseAck`s arrive.
- `owner`: Unit-local `Owner[H, S, O]` state machine constructed exclusively by consuming a one-time `coordinator.MemberSlot`, owning its bound `FinalWriter[O]` and an explicit live one-use ticket table (`AdmittedWork`). Implements Prepare (bounded isolated handle validation and pre-decision `code.ActivateError` mapping), Intake Closure (retryable refusal or separately bounded wait queue), Final-Writer Settlement + Checked Migration, Ambiguity Closure, zero-fallible-activation commit selection, single-owner Lost-Owner Recovery (the committed generation with its committed code, or stay stopped), and certificate-gated retirement reclamation.
- `code_handle`: Concrete `LocalCode[F]` (`Code[F]` + digest over `code.identity`/`code.revision`), isolated `run_local_step`, and `IndependentOwner` for ungrouped rolling replacement where mixed generations are safe.

## Releasing an attempt

The coordinator starts no new attempt until every member has acknowledged the last decision. Each
member gets that acknowledgement from `observe_decision`, including one that refused before it
staged a candidate and one that was lost and recovered before it acknowledged. A member that stays
stopped gets it from `mark_lost`.

## Cost

A grouped replacement takes about twice the instructions per owner of replacing the same owner
independently, and 3.7 times in a group of one. See [`bench`](bench/README.md).
