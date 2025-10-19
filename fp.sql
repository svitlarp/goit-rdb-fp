use pandemic;

-- Part2: Normalisation to 2NF 
-- 1). create a new entity_info table
create table if not exists entity_info(
	id int auto_increment primary key, 
    entity varchar(255), 
    code varchar(52)
);

-- 2) seed table 
insert into entity_info(entity, code) 
select distinct entity, code from infectious_cases;

-- 3) add a new column to infectious_cases
alter table infectious_cases 
add column entity_id int;

-- 4) seed with data
set sql_safe_updates = 0;

update infectious_cases ic
join pandemic.entity_info ei
on ic.entity = ei.entity and ic.code = ei.code
set ic.entity_id = ei.id;

set sql_safe_updates = 1;

-- 5) add FK consstraint
alter table infectious_cases
add constraint fk_entity
foreign key (entity_id) references entity_info(id);

-- 5) remove unnecessary columns;
alter table infectious_cases
drop column entity, drop column code;

alter table infectious_cases
modify column entity_id int first;

-- Part3:
-- 1) Для кожної унікальної комбінації Entity та Code або їх id порахуйте середнє, мінімальне, максимальне значення та суму для атрибута Number_rabies
select ic.entity_id, min(Number_rabies) min, max(Number_rabies) max, avg(Number_rabies) avg, sum(Number_rabies) sum
from infectious_cases ic
join entity_info ei
	on ei.id = ic.entity_id
where ic.Number_rabies != ''    
group by ic.entity_id
order by avg desc
limit 10;    


-- Part4:
-- Побудуйте колонку різниці в роках.
-- 1) create a column
alter table infectious_cases
add column year_diff int
after year;

-- 2) seed with data 
set sql_safe_updates = 0;

update infectious_cases 
set year_diff = timestampdiff(year, curdate(), makedate(year, 1));

set sql_safe_updates = 1;

-- Part5: 
-- Побудуйте власну функцію. Створіть і використайте функцію, що будує такий же атрибут, як і в попередньому завданні.
drop function if exists year_diff;
delimiter //

create function year_diff(given_year int)
returns int
deterministic
no sql
begin
	declare res int;
    set res = timestampdiff(year, curdate(), makedate(given_year, 1));
    return res;
end //

delimiter ;

-- Part5 / 2
-- функцію, що рахує кількість захворювань за певний період.
drop function if exists infections_in_period;
delimiter //
create function infections_in_period(year_cases int, period int)
returns int
deterministic
no sql
begin
	declare res int;
    set res = year_cases / period;
    return res;
end //
delimiter ;

select 
	ic.Year,
    sum(ic.polio_cases) as total_cases,
    pandemic.infections_in_period(sum(ic.polio_cases), 12) as polio_cases_per_month
from infectious_cases ic
group by year
order by year;


