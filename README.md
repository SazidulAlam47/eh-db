# EventHive Database

## Project Overview
EventHive Database is a PostgreSQL project for an event booking platform.  
It stores users, events, and bookings, and reports booking history, events that have never been booked, available upcoming tech events, and ticket sales and revenue.

The project shows relational design (primary keys, foreign keys, constraints) together with the four core SQL query types: joins, existence checks, filtering, and grouping.

---

## Design Considerations
- The database has three tables: `users`, `events`, and `bookings`.
- One user can book the same event more than once, and one event can be booked by many users.
- A booking stores `total_price` as a snapshot of what was paid at booking time. A later change to an event's ticket `price` does not change old bookings.
- An event's `available_seats` always stays between `0` and `total_seats`.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that fill in automatically.

---

## Database Tables

### Users Table
Stores the people who use EventHive (attendees and organizers).

Attributes:
- `id` (Primary Key, auto-generated)
- `name` (required)
- `email` (Unique, required)
- `password` (required, hashed)
- `role` (`attendee` or `organizer`, default `attendee`)
- `created_at`, `updated_at`

---

### Events Table
Stores the events created by organizers.

Attributes:
- `id` (Primary Key, auto-generated)
- `title` (required, not unique because two events can share a title)
- `description` (required)
- `category` (required)
- `date` (required)
- `location` (required)
- `total_seats` (greater than `0`)
- `available_seats` (between `0` and `total_seats`)
- `price` (`0` or more, two decimal places)
- `organizer_id` (Foreign Key referencing `users.id`)
- `created_at`, `updated_at`

---

### Bookings Table
Stores every ticket booking made by a user for an event. It links `users` and `events`.

Attributes:
- `id` (Primary Key, auto-generated)
- `event_id` (Foreign Key referencing `events.id`, `ON DELETE CASCADE`)
- `attendee_id` (Foreign Key referencing `users.id`)
- `tickets_booked` (greater than `0`)
- `total_price` (two decimal places, fixed at booking time)
- `status` (`confirmed` or `cancelled`, default `confirmed`)
- `created_at`, `updated_at`

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User (Organizer) → Events | 1:N | N:1 | A user can organize zero or more events. Each event has one organizer. |
| User (Attendee) → Bookings | 1:N | N:1 | A user can have zero or more bookings. Each booking belongs to one attendee. |
| Event → Bookings | 1:N | N:1 | An event can appear in zero or more bookings. Each booking is for one event. |
| Users ↔ Events | M:N | M:N | A user can book many events and an event can be booked by many users. The `bookings` table sits in the middle and holds the extra data such as `tickets_booked`, `total_price`, and `status`. |

---

## ERD
[EventHive ERD](https://drawsql.app/teams/sazidul-alam/diagrams/event-hive)

---

## queries.sql Explanation

All four queries are written in the `queries.sql` file, in order, and each one is labelled with a comment.

---

### Query 1: INNER JOIN
Requirement:  
Show every booking (including cancelled ones) with the attendee's name and the event's title, sorted by booking ID.

Explanation:  
The `bookings` table is joined to `users` through `attendee_id` and to `events` through `event_id`, both with `INNER JOIN`.  
Every booking has a valid attendee and a valid event because of the foreign keys, so no booking is lost.  
Both confirmed and cancelled bookings appear, and `ORDER BY booking_id ASC` gives the required order.

---

### Query 2: NOT EXISTS
Requirement:  
Find events that have never been booked.

Explanation:  
For each event, the inner `SELECT` looks for any row in `bookings` that points to it.  
`NOT EXISTS` keeps the event only when that search finds nothing.  
An event whose bookings were all cancelled still has booking history, so it is not listed.

---

### Query 3: WHERE
Requirement:  
List `tech` events that still have available seats and start on or after `2027-02-01 09:00:00+06`.

Explanation:  
Three conditions are combined with `AND`: `category = 'tech'`, `available_seats > 0`, and `date >= '2027-02-01 09:00:00+06'` (the exact cutoff time is included).  
Events with no seats left are filtered out.  
The result is sorted by `date ASC`, then by `event_id ASC`.

---

### Query 4: GROUP BY and HAVING
Requirement:  
For events with more than two confirmed bookings, show the event ID, title, number of confirmed bookings, tickets sold, and revenue (confirmed bookings only).

Explanation:  
`WHERE status = 'confirmed'` removes cancelled bookings before grouping happens, because `WHERE` filters individual rows.  
`GROUP BY event_id, title` creates one group per event, keeping two events with the same title separate.  
`HAVING count(*) > 2` removes groups with two or fewer confirmed bookings, because `HAVING` filters groups after `COUNT` and `SUM` are calculated.  
The result is sorted by `revenue DESC`, then by `event_id ASC`.

---

## Key Features
- Clean three-table design with proper keys and constraints
- Price snapshot stored in `bookings.total_price` at booking time
- Use of `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, `HAVING`, `COUNT`, and `SUM`
- Queries verified in PostgreSQL against the sample dataset (5 users, 7 events, 15 bookings)

---

## Viva Video
[Youtube Playlist](https://www.youtube.com/playlist?list=PLS0cJ3MfiDAI)

---

## Conclusion
EventHive Database shows how an event booking system can be modelled with three related tables and queried with joins, existence checks, filters, and grouped reports.