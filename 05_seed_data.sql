set search_path to core;


insert into venues (name, city, capacity)
values
	('Olympic Stadium', 'Berlin', 70000),
	('City Concert Hall', 'Prague', 1200),
	('Open Air Arena', 'Vienna', 15000);


insert into events (title, category, event_date, venue_id, base_price, status)
values
	('Rock Festival', 'music', '2026-07-10 19:00', 1, 120.00, 'scheduled'),
	('Classical Night', 'music', '2026-05-15 18:30', 2, 80.00, 'scheduled'),
	('Tech Conference', 'conference', '2026-09-01 10:00', 3, 250.00, 'scheduled');


insert into seats (venue_id, seat_number, zone)
	select 1, 'A' || gs::text, 'VIP'
	from generate_series(1, 5) as gs;
insert into seats (venue_id, seat_number, zone)
        select 1, 'B' || gs::text, 'Regular'
        from generate_series(1, 5) as gs;
insert into seats (venue_id, seat_number, zone)
        select 2, 'A' || gs::text, 'VIP'
        from generate_series(1, 3) as gs;
insert into seats (venue_id, seat_number, zone)
        select 2, 'B' || gs::text, 'Regular'
        from generate_series(1, 3) as gs;
insert into seats (venue_id, seat_number, zone)
        select 3, 'A' || gs::text, 'Premium'
        from generate_series(1, 4) as gs;
insert into seats (venue_id, seat_number, zone)
        select 3, 'B' || gs::text, 'Standard'
        from generate_series(1, 4) as gs;


insert into customers (full_name, email)
values
	('Anna Petrova', 'anna.petrova@example.com'),
	('Ivan Sidorov', 'ivan.sidorov@example.com'),
	('Maria Volkova', 'maria.volkova@example.com'),
	('Oleg Smirnov', 'oleg.smirnov@example.com'),
	('Elena Kozlova', 'elena.kozlova@example.com');


insert into tickets (event_id, seat_id, price, status)
	select e.id, s.id, 150.00, 'available'
	from events e
	join seats s on s.venue_id = e.venue_id
	where e.title = 'Rock Festival'
	  and s.seat_number = 'A1';
insert into tickets (event_id, seat_id, price, status)
	select e.id, s.id, 150.00, 'available'
	from events e
	join seats s on s.venue_id = e.venue_id
	where e.title = 'Rock Festival'
	  and s.seat_number = 'A2';
insert into tickets (event_id, seat_id, price, status)
	select e.id, s.id, 150.00, 'reserved'
	from events e
	join seats s on s.venue_id = e.venue_id
	where e.title = 'Rock Festival'
	  and s.seat_number = 'A3';
insert into tickets (event_id, seat_id, price, status)
	select e.id, s.id, 150.00, 'sold'
	from events e
	join seats s on s.venue_id = e.venue_id
	where e.title = 'Rock Festival'
	  and s.seat_number = 'A4';
insert into tickets (event_id, seat_id, price, status)
	select e.id, s.id, 90.00, 'available'
	from events e
	join seats s on s.venue_id = e.venue_id
	where e.title = 'Classical Night'
	  and s.seat_number = 'A1';
insert into tickets (event_id, seat_id, price, status)
	select e.id, s.id, 90.00, 'reserved'
	from events e
	join seats s on s.venue_id = e.venue_id
	where e.title = 'Classical Night'
	  and s.seat_number = 'A2';
insert into tickets (event_id, seat_id, price, status)
	select e.id, s.id, 90.00, 'sold'
	from events e
	join seats s on s.venue_id = e.venue_id
	where e.title = 'Classical Night'
	  and s.seat_number = 'A3';
insert into tickets (event_id, seat_id, price, status)
	select e.id, s.id, 300.00, 'available'
	from events e
	join seats s on s.venue_id = e.venue_id
	where e.title = 'Tech Conference'
	  and s.seat_number = 'A1';
insert into tickets (event_id, seat_id, price, status)
	select e.id, s.id, 300.00, 'reserved'
	from events e
	join seats s on s.venue_id = e.venue_id
	where e.title = 'Tech Conference'
	  and s.seat_number = 'A2';
insert into tickets (event_id, seat_id, price, status)
	select e.id, s.id, 300.00, 'available'
	from events e
	join seats s on s.venue_id = e.venue_id
	where e.title = 'Tech Conference'
	  and s.seat_number = 'A3';


insert into ticket_sales (ticket_id, customer_id, payment_status)
	select t.id, c.id, 'completed'
	from tickets t
	join events e on e.id = t.event_id
	join seats s on s.id = t.seat_id
	join customers c on c.email = 'anna.petrova@example.com'
	where e.title = 'Rock Festival'
	  and s.seat_number = 'A4';
insert into ticket_sales (ticket_id, customer_id, payment_status)
	select t.id, c.id, 'completed'
	from tickets t
	join events e on e.id = t.event_id
	join seats s on s.id = t.seat_id
	join customers c on c.email = 'ivan.sidorov@example.com'
	where e.title = 'Classical Night'
	  and s.seat_number = 'A3';
insert into ticket_sales (ticket_id, customer_id, payment_status)
	select t.id, c.id, 'pending'
	from tickets t
	join events e on e.id = t.event_id
	join seats s on s.id = t.seat_id
	join customers c on c.email = 'maria.volkova@example.com'
	where e.title = 'Tech Conference'
	  and s.seat_number = 'A2';
