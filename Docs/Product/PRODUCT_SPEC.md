# Pebble V1 Product Spec

Last updated: August 31, 2026

## Product Promise

Pebble helps you remember the thoughts you want to carry with you, reinforce them when you need them, and recognize when they have become beliefs.

## Core Loop

Create → Context → Reinforce → Reflect → Believe

## North-Star Outcome

Beliefs internalized.

## Core Question

What do you need right now?

## Brand Promise

Small thoughts. Stronger you.

## Product Philosophy

Pebble does not optimize for keeping someone dependent on every belief forever.

A successful Pebble is one that eventually becomes unnecessary because the user genuinely believes it.

The user — not the app — decides when that has happened.

---

## V1 Essential Screens

### 1. Create Pebble

Primary question:

"What do you want to believe?"

The user creates a personal thought or belief in their own words.

### 2. Pebble Setup

The user chooses:

- Context
- Starting belief level
- Optional time-based reminder

Initial contexts:

- Social
- Work
- Study
- Workout
- Dating
- Anytime

Time of day is not a context.

### 3. Today

Shows:

- A relevant Pebble
- Active Pebbles
- Foundation count
- Reinforce action
- Create Pebble action

Primary question:

"What do you need right now?"

### 4. My Pebbles

Shows all active Pebbles.

Users can select a Pebble to view its details or reinforce it.

### 5. Pebble Detail / Reinforcement

The user can deliberately repeat a belief.

Reinforcement should feel calm and tactile rather than gamified.

Possible interaction:

- Tap after repeating the thought
- Subtle Pebble squish/bounce
- Light haptic feedback
- No required repetition target

At the end of reinforcement, the user can update how true the belief feels.

### 6. I Believe / Foundation

Contains Pebbles the user has intentionally graduated.

The user can view the history of an internalized belief and may bring it back if they need it again.

---

## Belief Scale

V1 uses four active belief levels:

1. Not yet
2. A little
3. Getting there
4. Mostly true

"I Believe" is NOT a fifth rating.

It is a deliberate graduation action.

---

## Graduation

The Pebble detail screen includes:

"I believe this now"

Pebble never automatically graduates a belief based on repetition count, elapsed time, or an algorithm.

The user decides when the belief feels genuinely internalized.

When graduated:

- Status becomes Believed
- Believed date is stored
- The Pebble moves to the Foundation
- The moment should feel quietly satisfying, not excessively gamified

A graduated Pebble can later be restored to active status.

---

## Reminders

V1 supports time-based reminders only.

Examples:

- Morning
- Afternoon
- Evening
- Custom time

V1 does not use:

- Location
- Calendar events
- Focus Modes
- AI prediction
- Automatic context detection

---

## Widget

One simple Home Screen widget is included in V1.

It should display either:

1. A Pebble relevant to the current reminder period, or
2. A rotating active Pebble when nothing is scheduled.

The widget should be glanceable, calm, and visually aligned with Pebble.

---

## Initial Data Model

A Pebble needs approximately:

- Text
- Context
- Created date
- Starting belief
- Current belief
- Optional reminder
- Reinforcement count
- Status
- Optional believed date

Possible status values:

- Active
- Believed

---

## V1 Success Test

A person who has never heard of Pebble should be able to:

1. Open the app
2. Create "I am confident"
3. Understand what a Pebble represents
4. Encounter it again later
5. Reinforce it
6. Reflect on how true it feels
7. Understand why they would eventually move it to "I Believe"

They should be able to do this without someone explaining the product to them.
