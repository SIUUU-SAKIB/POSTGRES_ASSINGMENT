CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name varchar(100) NOT NULL,
  email varchar(100) UNIQUE NOT NULL,
  password varchar(50) NOT NULL,
  role varchar(50) DEFAULT 'attendee' CHECK (role IN ('organizer', 'attendee'))
);


CREATE TABLE events (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    category VARCHAR(50) NOT NULL,
    event_date TIMESTAMP NOT NULL,
    location VARCHAR(100) NOT NULL,
    total_seats INT NOT NULL CHECK (total_seats > 0),
    available_seats INT NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    organizer_id INT NOT NULL REFERENCES users(id),

    CHECK (
        available_seats >= 0
        AND available_seats <= total_seats
    )
);
CREATE OR REPLACE FUNCTION check_organizer_role()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM users
        WHERE id = NEW.organizer_id
        AND role = 'organizer'
    ) THEN
        RAISE EXCEPTION 'Only organizers can organize events';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TABLE BOOKINGS (
  ID SERIAL PRIMARY KEY,
   EVENT_ID INT NOT NULL REFERENCES EVENTS(ID),
  ATTENDEE_ID INT NOT NULL REFERENCES USERS(ID),
  TICKETS_BOOKED INT NOT NULL CHECK(TICKETS_BOOKED >= 0),
  TOTAL_PRICE NUMERIC(10, 2) NOT NULL CHECK(TOTAL_PRICE >= 0),
  STATUS VARCHAR(20) DEFAULT 'confirmed'
  check (STATUS IN ('confirmed', 'cancelled')),
  crated_at timestamptz 
)



SELECT
    b.id   AS booking_id,
    u.name AS attendee_name,
    e.id   AS event_id,
    e.title AS event_title,
    b.tickets_booked,
    b.total_price,
    b.status
FROM bookings AS b
INNER JOIN users AS u ON u.id = b.attendee_id
INNER JOIN events AS e ON e.id = b.event_id
ORDER BY b.id ASC;


SELECT
    e.id AS event_id,
    e.title,
    e.category
FROM events AS e
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings AS b
    WHERE b.event_id = e.id
)
ORDER BY e.id ASC;


SELECT
    e.id AS event_id,
    e.title,
    e.available_seats,
    e.price
FROM events AS e
WHERE e.category = 'Technology'
  AND e.available_seats > 0
  AND e.date >= TIMESTAMPTZ '2027-02-01 09:00:00+06'
ORDER BY e.date ASC, e.id ASC;


SELECT
    e.id AS event_id,
    e.title,
    COUNT(b.id)           AS confirmed_bookings,
    SUM(b.tickets_booked) AS tickets_sold,
    SUM(b.total_price)    AS revenue
FROM events AS e
INNER JOIN bookings AS b ON b.event_id = e.id
WHERE b.status = 'confirmed'
GROUP BY e.id, e.title
HAVING COUNT(b.id) > 2
ORDER BY revenue DESC, e.id ASC;