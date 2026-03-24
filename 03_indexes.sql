set search_path to core;

create index if not exists idx_events_event_date
        on events(event_date);

create index if not exists idx_events_category
        on events(category);

create index if not exists idx_events_venue_id
        on events(venue_id);

create index if not exists idx_events_category_event_date
        on events(category, event_date);


create index if not exists idx_seats_venue_id
        on seats(venue_id);

create index if not exists idx_seats_zone
        on seats(zone);


create index if not exists idx_tickets_event_id
        on tickets(event_id);

create index if not exists idx_tickets_seat_id
        on tickets(seat_id);

create index if not exists idx_tickets_status
        on tickets(status);

create index if not exists idx_tickets_event_id_status
        on tickets(event_id, status);

create index if not exists idx_tickets_event_id_sold
        on tickets(event_id)
        where status = 'sold';


create index if not exists idx_ticket_sales_ticket_id
        on ticket_sales(ticket_id);

create index if not exists idx_ticket_sales_customer_id
        on ticket_sales(customer_id);

create index if not exists idx_ticket_sales_payment_status
        on ticket_sales(payment_status);

create index if not exists idx_ticket_sales_sold_at
        on ticket_sales(sold_at);

create index if not exists idx_ticket_sales_customer_id_payment_status
        on ticket_sales(customer_id, payment_status);

create index if not exists idx_ticket_sales_customer_id_completed
        on ticket_sales(customer_id)
        where payment_status = 'completed';
