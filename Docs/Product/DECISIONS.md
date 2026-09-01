# Pebble Product Decision Log

This document records meaningful product decisions and why they were made.

---

## Decision 001 — Native iPhone App

Date: August 31, 2026

Decision:
Build Pebble as a native iPhone application using Swift and SwiftUI.

Reason:
Pebble is an iPhone-first experience involving native notifications, widgets, haptics, animations, and an intimate mobile interaction model.

Status:
Accepted

---

## Decision 002 — Local-First V1

Date: August 31, 2026

Decision:
Store Pebbles on-device initially. V1 will not require user accounts.

Reason:
This keeps the first version simpler, private, faster to build, and focused on validating the core product loop.

Status:
Accepted

---

## Decision 003 — "I Believe" Is a Graduation Action

Date: August 31, 2026

Decision:
"I Believe" will not be the highest point on the normal belief rating scale.

Reason:
Graduating a Pebble should be a deliberate emotional moment rather than simply selecting rating number five.

The human decides when a belief has been internalized.

Status:
Accepted

---

## Decision 004 — No Required Reinforcement Count

Date: August 31, 2026

Decision:
Pebble will not require a fixed number of repetitions during reinforcement.

Reason:
The experience should support deliberate practice rather than feel like completing affirmation reps or satisfying an arbitrary counter.

Status:
Accepted

---

## Decision 005 — No Streaks in V1

Date: August 31, 2026

Decision:
Pebble will not use daily streak mechanics in V1.

Reason:
The product is about internalizing beliefs, not maximizing daily app engagement.

Status:
Accepted

---

## Decision 006 — Context and Time Remain Separate

Date: August 31, 2026

Decision:
Contexts describe why or where a belief matters. Morning, afternoon, and evening are not contexts.

Reason:
"Social" describes why the Pebble matters. "6:00 PM" describes when it should appear. Mixing these concepts would make the product model less clear.

Status:
Accepted

---

## Decision 007 — Time-Based Reminders Only in V1

Date: August 31, 2026

Decision:
V1 reminders will be based on time only.

Reason:
Location awareness, calendar integrations, Focus Modes, and predictive reminders would substantially expand technical scope before the core experience has been validated.

Status:
Accepted

---

## Decision 008 — Widget Included in V1

Date: August 31, 2026

Decision:
Pebble V1 will include one simple Home Screen widget.

Reason:
Encountering a thought at the moment it matters is central to Pebble's product promise. The widget is therefore part of the core experience rather than merely decorative functionality.

Status:
Accepted

---

## Decision 009 — Quiet, Non-Gamified Product Tone

Date: August 31, 2026

Decision:
Pebble should favor calm, tactile, quietly satisfying interactions over aggressive gamification.

Reason:
The emotional goal is internalization and self-reflection rather than maximizing dopamine-driven engagement.

Status:
Accepted

---

## Decision 010 — Believed Pebbles Are Not Permanently Locked

Date: August 31, 2026

Decision:
A Pebble reaching the Foundation means the belief is currently internalized. It does not mean the belief can never weaken or need reinforcement again.

Reason:
Beliefs can change as circumstances, relationships, confidence, and life experiences change. Pebble should allow a previously internalized belief to become active again without treating that as failure.

Implication:
The app should preserve a Pebble's history rather than treating graduation as a permanent endpoint.

Future:
Foundation Check-ins can periodically invite users to review previously internalized Pebbles and decide whether they still believe them or want to reinforce them again.

Status:
Accepted

---

## Decision 011 — Active Pebble Reminders Are Editable

Date: August 31, 2026

Decision:
Users can add, edit, or disable a daily reminder from an active Pebble's detail screen.

Reason:
A reminder time that was useful when a Pebble was created may no longer fit the user's routine. Reminder configuration should remain under the user's control.

Behavior:
Changing a reminder cancels the previous scheduled notification before creating the replacement.

Turning reminders off cancels the scheduled notification.

Foundation Pebbles do not actively send reminders.

Status:
Accepted
