create schema core;
create schema analytics;

create type core.event_status as enum
	('scheduled',
	 'cancelled',
	 'completed',
	 'postponed'
);

create type core.ticket_status as enum 
	('available',
	 'reserved',
	 'sold',
	 'refunded'
);

create type core.payment_status as enum 
	('pending',
	 'completed',
	 'failed',
	 'refunded'
);

create table core.venues
	(id serial primary key,
	 name text not null,
	 city text not null,
	 capacity int not null check (capacity > 0)
);

create table core.events
 	(id serial primary key,
	 title text not null,
 	 category text not null,
	 event_date timestamp not null,
	 venue_id int, 
	 constraint fk_event_venue
		foreign key (venue_id) 
		references core.venues(id)
		on delete set null,
	 base_price numeric(10,2) not null 
		check (base_price >= 0),
	 status core.event_status not null
		default 'scheduled'
);

create table core.seats
	(id serial primary key,
	 venue_id int not null,
	 constraint fk_seat_venue
                foreign key (venue_id)
                references core.venues(id)
                on delete cascade,
	 seat_number text not null,
	 zone text,
	 unique (venue_id, seat_number)
);

create table core.customers
	(id serial primary key,
	 full_name text not null,
	 email text not null unique,
	 created_at timestamp not null
		default current_timestamp
);

create table core.tickets
	(id serial primary key,
	 event_id int not null,
	 constraint fk_ticket_event
                foreign key (event_id)
                references core.events(id)
                on delete cascade,
	 seat_id int not null,
	 constraint fk_ticket_seat
		foreign key (seat_id)
		references core.seats(id)
		on delete cascade,
	 price numeric (10, 2) not null
		check (price >= 0),
	 status core.ticket_status not null
		default 'available',
	 unique (event_id, seat_id)
);

create table core.ticket_sales
	(id serial primary key,
	 ticket_id int not null,
	 constraint fk_sale_ticket
		foreign key (ticket_id)
		references core.tickets(id)
		on delete cascade,
	 customer_id int not null,
	 constraint fk_sale_customer
		foreign key (customer_id)
		references core.customers(id)
		on delete cascade,
	 sold_at timestamp not null
                default current_timestamp,
	 payment_status core.payment_status not null
		default 'pending'
);
