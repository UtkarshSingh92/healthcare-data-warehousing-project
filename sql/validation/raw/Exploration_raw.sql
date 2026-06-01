select p."FIRST", 
p."LAST",
p."MARITAL",
p."GENDER",
e."START",
e."ENCOUNTERCLASS",
e."CODE",
e."TOTAL_CLAIM_COST"
       from raw_data.patient p 
       join raw_data.encounters e 
       on p."id" = e."PATIENT"
limit 20;

select count(*) from raw_data.encounters ;
select distinct "ENCOUNTERCLASS" from raw_data.encounters;

select "DESCRIPTION",
"TOTAL_CLAIM_COST" from raw_data.encounters 
order by "TOTAL_CLAIM_COST" desc limit 50;

select p."GENDER",
count(*) as encounter_count
from raw_data.patient p  
join raw_data.encounters e 
on p."id"= e."PATIENT" 
group by p."GENDER" ;

