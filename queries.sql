-- Query 1
select bookings.id as booking_id, name as attendee_name, event_id, title as event_title, tickets_booked, total_price, status from bookings
inner join users on bookings.attendee_id = users.id
inner join events on bookings.event_id = events.id
order by booking_id asc;

-- Query 2
select id as event_id, title, category from events
where not exists(
  select event_id from bookings
  where bookings.event_id = events.id
)
order by id asc;

-- Query 3
select id as event_id, title, available_seats, price from events
where category = 'tech' and available_seats > 0 and date >= '2027-02-01 09:00:00+06'
order by date asc, event_id asc;

-- Query 4
select event_id, title, count(*) as confirmed_bookings, sum(tickets_booked) as tickets_sold, sum(total_price) as revenue from bookings
inner join events on bookings.event_id = events.id
where status = 'confirmed'
group by event_id, title
having count(*) > 2
order by revenue desc, event_id asc;
