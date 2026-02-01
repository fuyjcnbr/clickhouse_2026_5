


--Создайте новую базу данных и перейдите в неё.
create database if not exists test_db;

use test_db;

--Разработайте таблицу для бизнес-кейса "Меню ресторана" с минимум пятью полями.
--Наполните таблицу данными, используя модификаторы (например, Nullable, LowCardinality), где это необходимо.
--Не забудьте добавить комментарии к полям.

create table if not exists test_db.table1 (
	dish_id Int16 not null
	,dish_name LowCardinality(String)
	,weight_gramms Int16
	,cooking_time_minutes Int16
	,price Decimal(10, 2)
)
engine=MergeTree
;

--Протестируйте выполнение операций CRUD на созданной таблице.


insert into test_db.table1 (dish_id, dish_name, weight_gramms, cooking_time_minutes, price)
with t_weight_gramms as (
	select generate_series
		,[100, 200, 300, 400, 500][randBinomial(5, 0.2) + 1] as weight_gramms
	from generate_series(1, 10)
)
,cooking_time_minutes as (
	select generate_series
		,[100, 200, 300, 400, 500][randBinomial(5, 0.2) + 1] as cooking_time_minutes
	from generate_series(1, 10)
)
,price as (
	select generate_series
		,[100, 200, 300, 400, 500][randBinomial(5, 0.2) + 1] as price
	from generate_series(1, 10)
)
select s.generate_series as dish_id
	,randomPrintableASCII(randUniform(5, 10)) AS dish_name
	,a.weight_gramms
	,b.cooking_time_minutes
	,c.price
from generate_series(1, 10) as s
inner join t_weight_gramms as a
on s.generate_series = a.generate_series
inner join cooking_time_minutes b
on s.generate_series = b.generate_series
inner join price c
on s.generate_series = c.generate_series
;

select *
from test_db.table1
limit 30;



alter table test_db.table1
update weight_gramms = weight_gramms + 10
where 1 = 1;

select *
from test_db.table1
limit 30;



delete from test_db.table1
where cooking_time_minutes < 300;

select *
from test_db.table1
limit 30;



--Добавьте несколько новых полей в таблицу и удалите два-три существующих.


alter table test_db.table1 drop column if exists weight_gramms;

alter table test_db.table1 drop column if exists cooking_time_minutes;

alter table test_db.table1 drop column if exists price;


alter table test_db.table1 add column if not exists col1 timestamp;

alter table test_db.table1 add column if not exists col2 Float64;



select *
from test_db.table1
limit 30;



--Выполните выборку данных (select) из любой таблицы из sample dataset

select date
	,location_key
	,new_recovered
from url(
    'https://storage.googleapis.com/covid19-open-data/v3/epidemiology.csv'
    ,'CSVWithNames'
)
where new_recovered is not null
limit 5;


--2020-03-23	AF_BAL	0
--2020-03-24	AF_BAL	0
--2020-03-25	AF_BAL	0
--2020-03-27	AF_BAL	0
--2020-03-31	AF_BAL	0


--Материализуйте выбранную таблицу, создав её копию в виде отдельной таблицы.


describe url(
    'https://storage.googleapis.com/covid19-open-data/v3/epidemiology.csv'
    ,'CSVWithNames'
);

--date	Nullable(Date)
--location_key	Nullable(String)
--new_confirmed	Nullable(Int64)
--new_deceased	Nullable(Int64)
--new_recovered	Nullable(Int64)
--new_tested	Nullable(Int64)
--cumulative_confirmed	Nullable(Int64)
--cumulative_deceased	Nullable(Int64)
--cumulative_recovered	Nullable(Int64)
--cumulative_tested	Nullable(Int64)


insert into test_db.table2
select *
from url(
    'https://storage.googleapis.com/covid19-open-data/v3/epidemiology.csv'
    ,'CSVWithNames'
)
where new_recovered is not null
limit 100
;



select *
from test_db.table2
limit 30;


--Попрактикуйтесь с партициями: выполните операции ATTACH, DETACH и DROP.
--После этого добавьте новые данные в первоначально созданную таблицу.


create table if not exists test_db.table12 (
	dish_id Int16 not null
	,dish_name LowCardinality(String)
	,col1 timestamp
	,col2 Float64
)
engine=MergeTree
;

insert into test_db.table12 (dish_id, dish_name, col1, col2) values
(1, 'lala1', '2000-01-01 12:12:12', 10.1)
,(2, 'lala2', '2000-01-02 12:12:12', 12.1)
;

select *
from test_db.table12
limit 30;


select database
	,table
	,active
	,path
	,*
from system.parts
where database = 'test_db'
and table in ('table1', 'table12')
limit 30;


--test_db	table1	1	/var/lib/clickhouse/store/2ca/2ca612f8-bc6e-4e6b-8b53-2db1b19a257c/all_1_1_0_6/	tuple()	all_1_1_0_6
--test_db	table12	1	/var/lib/clickhouse/store/0fb/0fb0fd20-ae93-46ed-b6dd-005d71ed61de/all_1_1_0/	tuple()	all_1_1_0


alter table test_db.table1 detach part 'all_1_1_0_6';


select *
from test_db.table1
limit 30;

--пусто

--# ls -la /var/lib/clickhouse/store/2ca/2ca612f8-bc6e-4e6b-8b53-2db1b19a257c/detached/
--total 12
--drwxr-x--- 3 clickhouse clickhouse 4096 Feb  1 12:19 .
--drwxr-x--- 4 clickhouse clickhouse 4096 Feb  1 12:19 ..
--drwxr-x--- 2 clickhouse clickhouse 4096 Feb  1 12:19 all_1_1_0_6



set allow_drop_detached = true;

--alter table test_db.table1 drop detached part ALL;

alter table test_db.table1 drop detached part 'all_1_1_0_6';


--# ls -la /var/lib/clickhouse/store/2ca/2ca612f8-bc6e-4e6b-8b53-2db1b19a257c/detached/
--total 8
--drwxr-x--- 2 clickhouse clickhouse 4096 Feb  1 12:26 .
--drwxr-x--- 4 clickhouse clickhouse 4096 Feb  1 12:19 ..


alter table test_db.table1 attach partition tuple() from test_db.table12;

select *
from test_db.table1
limit 30;

--1	lala1	2000-01-01 15:12:12	10.1
--2	lala2	2000-01-02 15:12:12	12.1









