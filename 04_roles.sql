drop role if exists admin_user;
drop role if exists analyst_user;
drop role if exists sales_user;

drop role if exists event_admin;
drop role if exists event_analyst;
drop role if exists event_sales;

create role event_admin;
create role event_analyst;
create role event_sales;

grant usage on schema core to event_admin;
grant usage on schema analytics to event_admin;

grant usage on schema core to event_analyst;
grant usage on schema analytics to event_analyst;

grant usage on schema core to event_sales;

grant select, insert, update, delete on all tables in schema core to event_admin;
grant select, insert, update, delete on all tables in schema analytics to event_admin;

grant select on all tables in schema core to event_analyst;
grant select on all tables in schema analytics to event_analyst;

grant select, insert, update on all tables in schema core to event_sales;

alter default privileges in schema core
grant select, insert, update, delete on tables to event_admin;
alter default privileges in schema analytics
grant select, insert, update, delete on tables to event_admin;

alter default privileges in schema core
grant select on tables to event_analyst;
alter default privileges in schema analytics
grant select on tables to event_analyst;

alter default privileges in schema core
grant select, insert, update on tables to event_sales;

grant usage, select on all sequences in schema core to event_sales;

grant usage, select, update on all sequences in schema core to event_admin;

alter default privileges in schema core
grant usage, select on sequences to event_sales;

alter default privileges in schema core
grant usage, select, update on sequences to event_admin;

create role admin_user login password 'Admin_12345';
create role analyst_user login password 'Analyst_12345';
create role sales_user login password 'Sales_12345';

grant event_admin to admin_user;
grant event_analyst to analyst_user;
grant event_sales to sales_user;
