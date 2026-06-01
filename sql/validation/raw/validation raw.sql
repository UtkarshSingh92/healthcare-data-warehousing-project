select count(*) from raw_data.encounters;
select * from raw_data.encounters limit 10;

select count(*) from raw_data.organization;
select * from raw_data.organization limit 10;

select count(*) from raw_data.payer;
select * from raw_data.payer;

select count(*) from raw_data.provider;
select * from raw_data.provider limit 20;

select id, count(*) from raw_data.claims_transaction 
group by id
having count(*) > 1;

select id, count(*) from raw_data.claims 
group by id
having count(*) > 1;
