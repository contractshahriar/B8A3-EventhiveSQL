-- EventHive: Event management and reservation system
-- Database: eventhive
-- Tables used: users, events, bookings


-- Query 1
-- Show all bookings with the attendee's name and event title.
-- Use INNER JOIN to get related information from all three tables.
-- Sort the results by booking ID in ascending order.
SELECT
   b.id AS booking_id,
   u.name AS attendee_name,
   b.event_id,
   e.title AS event_title,
   b.tickets_booked,
   b.total_price,
   b.status
FROM
   bookings b
   INNER JOIN events e ON b.event_id = e.id
   INNER JOIN users u ON b.attendee_id = u.id
ORDER BY
   b.id;



-- Query 2
-- Show events that have no bookings.
-- Use NOT EXISTS to check if an event has any booking.
-- Both confirmed and cancelled bookings are considered.
-- Sort the results by event ID in ascending order.
SELECT
   e.id AS event_id,
   e.title,
   e.category
FROM
   events e
WHERE
   NOT EXISTS (
      SELECT 1
      FROM bookings b
      WHERE e.id = b.event_id
   )
ORDER BY
   e.id;



-- Query 3
-- Show tech events that have available seats.
-- Only include events that start on or after 1 February 2027 at 09:00 BST.
-- Sort by event date, then by event ID.
SELECT
   e.id as event_id,
   e.title,
   e.available_seats,
   e.price
FROM
   events e
WHERE
   e.category = 'tech'
   AND e.available_seats > 0
   AND e.date >= TIMESTAMPTZ '2027-02-01 09:00:00+06'
ORDER BY
   e.date,
   e.id;



-- Query 4
-- Show events that have more than two confirmed bookings.
-- Count the confirmed bookings and calculate total tickets sold and revenue.
-- Use WHERE to exclude cancelled bookings before grouping the results.
-- Use GROUP BY to calculate the totals for each event.
-- Use HAVING to show only events with more than two confirmed bookings.
-- Sort by revenue from highest to lowest.
-- Use event ID to sort events with the same revenue.
SELECT
   e.id AS event_id,
   e.title,
   COUNT(b.id) AS confirmed_bookings,
   SUM(b.tickets_booked) as tickets_sold,
   SUM(b.total_price) AS revenue
FROM
   bookings b
   INNER JOIN events e ON e.id = b.event_id
WHERE
   b.status = 'confirmed'
GROUP BY
   e.id, e.title
HAVING
   COUNT(b.id) > 2
ORDER BY
   revenue DESC,
   e.id ASC;
