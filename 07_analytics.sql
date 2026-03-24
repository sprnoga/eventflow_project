set search_path to core;

select
	e.title,
	count(t.id) as total_tickets,
	count(*) filter (where t.status = 'sold') as sold_tickets,
	count(*) filter (where t.status = 'available') as available_tickets,
	count(*) filter (where t.status = 'reserved') as reserved_tickets
from  events e
left join tickets t on t.event_id=e.id
group by e.title
order by sold_tickets desc, e.title;

select
	e.title,
	count(*) filter (where t.status = 'sold') as sold_tickets,
	coalesce (
		sum(t.price) filter (where t.status = 'sold'),
		0
	) as total_revenue
from events e
left join tickets t on t.event_id = e.id
group by e.title
order by total_revenue desc, e.title;

select
	e.title,
	v.capacity,
	count(t.id) as total_tickets,
	round(
		count(*) filter (where t.status = 'sold') * 100.0 / v.capacity,
		2
	) as fill_rate
from events e
left join tickets t on t.event_id = e.id
join venues v on v.id = e.venue_id
group by e.title, v.capacity
order by fill_rate, e.title;

select
	title,
	total_revenue,
	rank() over (order by total_revenue desc) as revenue_rank
from (
	select
		e.title as title,
		coalesce (
			sum(t.price) filter (where t.status = 'sold'),
			0
		) as total_revenue
	from events e
	left join tickets t on t.event_id = e.id
	group by e.title
) sub;

select
	title,
	category,
	total_revenue,
	rank() over (
		partition by category
		order by total_revenue desc
	) as revenue_rank_in_category
from (
	select
		e.title as title,
		e.category as category,
		coalesce (
                        sum(t.price) filter (where t.status = 'sold'),
                        0
                ) as total_revenue
	from events e
	left join tickets t on t.event_id = e.id
        group by e.title, e.category
) t;

select
	name,
	tickets_count,
	total_spent,
	rank() over (order by total_spent desc, name) as customer_rank
from (
	select
		c.full_name as name,
		count(*) filter (where ts.payment_status = 'completed') as tickets_count,
		coalesce (
			sum(t.price) filter (where ts.payment_status = 'completed'),
			0
		) as total_spent
	from customers c
	join ticket_sales ts on ts.customer_id = c.id
	join tickets t on t.id = ts.ticket_id
	group by c.full_name
) t;
