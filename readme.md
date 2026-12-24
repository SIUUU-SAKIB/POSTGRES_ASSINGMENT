# EventHive: PostgreSQL Database Assignment (B8A3)

A small event booking database. Organizers create events, users book tickets, and SQL queries report on bookings and sales.

## Tables

| Table | Main columns |
| --- | --- |
| `users` | `id`, `name`, `email`, `password`, `role` |
| `events` | `id`, `title`, `description`, `category`, `date`, `location`, `total_seats`, `available_seats`, `price`, `organizer_id` |
| `bookings` | `id`, `event_id`, `attendee_id`, `tickets_booked`, `total_price`, `status` |

All three tables also have `created_at` and `updated_at`.

## Relationships

- One organizer (user) can create many events.
- One user can make many bookings, including several for the same event.
- One event can have many bookings.

## Business rules

- Only users with the `organizer` role can create events.
- A booking reserves at least one ticket.
- A booking starts as `confirmed` and can change to `cancelled`.
- A booking is rejected if there are not enough seats.
- Cancelling restores the seats and keeps the booking record.
- `total_price` keeps the ticket price from the time of booking.
- Cancelled bookings are excluded from ticket sales and revenue.

## Queries (`queries.sql`)

| # | Report | Concepts used |
| --- | --- | --- |
| 1 | Booking history | `INNER JOIN` |
| 2 | Events with no booking history | `NOT EXISTS` |
| 3 | Available tech events | `WHERE`, `AND`, `ORDER BY` |
| 4 | Ticket sales and revenue | `WHERE`, `GROUP BY`, `HAVING`, `COUNT`, `SUM` |

## How to run

1. Create a database:

   ```bash
   createdb eventhive
   ```

2. Create the three tables.
3. Load the sample data from the assignment's [QUERY.md](https://github.com/Apollo-Level2-Web-Dev/B8A3/blob/main/QUERY.md). If booking triggers are already set up, disable them while loading.
4. Run the queries:

   ```bash
   psql -d eventhive -f queries.sql
   ```