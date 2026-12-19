# EventhiveSQL

## Project Overview
EventHive is a PostgreSQL database project for an event management and ticket reservation system.

It stores users, events and bookings, and answers practical questions such as which events have never received a booking, which events still have available seats, and how much revenue each popular event has earned.

The project shows relational design (primary keys, foreign keys, constraints, indexes and triggers) together with the four core SQL query types: joins, existence checks, filtering and grouping.

---

## Design Considerations
- Three tables: users, events and bookings.
- One organizer runs many events; users can book the same event more than once.
- Roles and booking statuses use ENUM types to limit allowed values.
- A booking keeps the price from the day it was made.
- Available seats stay between zero and total seats.
- Passwords are stored as hashes, never plain text.
- Timestamps fill in automatically and update on changes.
- Queries use UPPERCASE keywords and short table aliases.

---

## Database Tables

### Users Table
Stores the people who use EventHive, including attendees and organizers.

Attributes:
- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (`attendee` or `organizer`, default `attendee`)
- created_at, updated_at

---

### Events Table
Stores the events that organizers create and users can book.

Attributes:
- id (Primary Key, auto-generated)
- organizer_id (Foreign Key referencing Users, required)
- title (required, not unique because different events can share a title)
- description (text)
- category (required)
- date (required, date and time with time zone)
- location (required)
- price (required, 0 or more, two decimal places)
- total_seats (required, greater than 0)
- available_seats (required, between 0 and total_seats)
- created_at, updated_at

---

### Bookings Table
Stores every time a user books tickets for an event. It links users and events.

Attributes:
- id (Primary Key, auto-generated)
- event_id (Foreign Key referencing Events, required)
- attendee_id (Foreign Key referencing Users, required)
- tickets_booked (required, greater than 0)
- total_price (required, 0 or more, two decimal places, fixed at booking time)
- status (`confirmed` or `cancelled`, default `confirmed`)
- created_at, updated_at

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User → Events (organizer) | 1:N | N:1 | • An organizer can run zero or more events.<br>• Each event has one organizer. |
| User → Bookings | 1:N | N:1 | • A user can make zero or more bookings.<br>• Each booking belongs to one user. |
| Event → Bookings | 1:N | N:1 | • An event can receive zero or more bookings.<br>• Each booking is for one event. |
| Users ↔ Events (attendance) | M:N | M:N | • A user can attend many events.<br>• An event can have many attendees. |

The M:N attendance relationship is resolved through the `bookings` table, which also stores ticket quantity, total price and status. The organizer relationship is separate.

---

## ERD
[EventHive ERD on drawSQL](https://drawsql.app/teams/shahriar-arefin/diagrams/eventhive)

---

## Queries Explanation

All four queries are written in the `queries.sql` file, in order, and each one is labelled with a comment.

---

### Query 1: INNER JOIN

Requirement: \
Show every booking with the attendee's name and event title, including cancelled bookings, ordered by booking ID.

Explanation:
- Join `bookings` to `events` and `users` with `INNER JOIN` using `event_id` and `attendee_id`.
- Both confirmed and cancelled bookings remain, since every booking has a valid event and attendee.
- `ORDER BY b.id` sorts the result by booking ID in ascending order.

---

### Query 2: NOT EXISTS

Requirement: \
Find events that have never received a booking.

Explanation:
- The inner `SELECT` checks `bookings` for any row matching the event's ID.
- `NOT EXISTS` keeps only events with no matching booking row.
- Events whose bookings were all cancelled still have booking history, so they are excluded.

---

### Query 3: WHERE

Requirement: \
List `tech` events that still have at least one available seat and start on or after 1 February 2027 at 09:00 in Dhaka (`2027-02-01 09:00:00+06`).

Explanation:
- `WHERE` filters by category `tech`, `available_seats > 0`, and the fixed cutoff date.
- `AND` combines all three conditions, so an event must satisfy each one.
- `ORDER BY e.date, e.id` sorts by start time and then event ID.

---

### Query 4: GROUP BY and HAVING

Requirement: \
Find events with more than two confirmed bookings and show the number of confirmed bookings, tickets sold, and revenue from confirmed bookings.

Explanation:
- `WHERE b.status = 'confirmed'` removes cancelled bookings before grouping.
- `GROUP BY e.id, e.title` makes one group per event, keeping events with the same title separate.
- `COUNT(b.id)` counts confirmed bookings, while `SUM` totals tickets sold and revenue.
- `HAVING COUNT(b.id) > 2` keeps only groups with more than two confirmed bookings.
- `ORDER BY revenue DESC, e.id ASC` shows highest revenue first, then smaller event ID first.

---

## Key Features
- Clean three-table design with proper keys and constraints
- Booking price snapshot stored at booking time
- Use of `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, `HAVING`, `COUNT`, and `SUM`
- Case-insensitive unique email index, helpful foreign-key indexes, and automatic `updated_at` triggers
- Queries tested in PostgreSQL against a small sample dataset (5 users, 7 events, 15 bookings)

---

## Viva Video
[Viva Videos on Google Drive](https://drive.google.com/drive/folders/1FZMkdgQJtOBgjdXR6zVnem6wQ6EajrIA?usp=sharing)

---

## Conclusion
EventHive shows how a simple event and ticketing system can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.
