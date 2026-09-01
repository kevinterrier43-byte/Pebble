# Pebble Notifications

## V1 Behavior

Pebble supports optional daily time-based local reminders.

Notification permission is requested only after a user explicitly chooses a reminder while creating a Pebble.

## Storage

A Pebble stores:

- reminderEnabled
- reminderHour
- reminderMinute

## Scheduling

Each Pebble receives a stable local notification identifier based on its UUID.

The notification body contains the user's Pebble text.

## Foundation Behavior

When a Pebble graduates to I Believe:

- Pending reminders are canceled.
- Delivered reminders for that Pebble are removed.
- The user's configured reminder time is preserved.

When a Pebble is reactivated:

- Its previous reminder is scheduled again if notifications remain authorized.

## V1 Scope

V1 does not include:

- Location reminders
- Calendar-based reminders
- Focus Mode integration
- Predictive reminders
- Multiple reminders per Pebble

## Editing Reminders

Active Pebbles allow users to:

- Add a reminder
- Change the reminder time
- Disable the reminder

When a reminder changes, Pebble cancels the existing notification request before scheduling the replacement.

This prevents duplicate reminder schedules for the same Pebble.
