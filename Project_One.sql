-- Data cleaning

select*
from layoffs
;

alter table layoffs
rename to layoffs_raw_data
;

select*
from layoffs_raw_data
;

create table layoffs
like layoffs_raw_data
;

select *
from layoffs
;

insert into layoffs
select * 
from layoffs_raw_data
;

select *
from layoffs
;

-- Finding duplicates
select *,
row_number() over(partition by company, location, industry, total_laid_off, percentage_laid_off, 'date', stage, country, funds_raised_millions) as row_num
from layoffs
;

with duplicates as (
	select *,
	row_number() over(
    partition by company, location, industry, total_laid_off, percentage_laid_off, 'date', stage, country, funds_raised_millions) as row_num
	from layoffs
) 
select *
from duplicates
where row_num > 1
;

select *
from layoffs
where company = 'olist'
;

 CREATE TABLE `layoffs_stage_2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


select *
from layoffs_stage_2
;


insert into layoffs_stage_2
select *,
row_number() over(
    partition by company, location, industry, total_laid_off, percentage_laid_off, 'date', stage, country, funds_raised_millions
) as row_num
from layoffs
;


delete 
from layoffs_stage_2
where row_num >= 2
;

select *
from layoffs_stage_2
;

-- Standardizing the data
select *
from layoffs_stage_2
;

update layoffs_stage_2
set company = trim(company)
;

select distinct industry
from layoffs_stage_2
order by 1
;

update layoffs_stage_2
set industry = 'Crypto'
where industry like '%crypto%'
;

select distinct location
from layoffs_stage_2
order by 1
;

update layoffs_stage_2
set location = 'Dusseldorf'
where location like '%d%orf'
;

update layoffs_stage_2
set location = 'Malmo'
where location like 'malm%'
;

update layoffs_stage_2
set location = 'Florianopolis'
where location like 'floria%'
;

select *
from layoffs_stage_2
;

select distinct country
from layoffs_stage_2
order by 1
;

update layoffs_stage_2
set country = trim(trailing '.' from country)
where country like 'united states%'
;

select `date`,
str_to_date (`date`,' %m/%d/%Y')
from layoffs_stage_2
;

update layoffs_stage_2
set `date` = str_to_date (`date`,' %m/%d/%Y')
;

select `date`
from layoffs_stage_2
;

alter table layoffs_stage_2
modify column `date` date 
;

select *
from layoffs_stage_2
;

-- Working with null and blank values

select *
from layoffs_stage_2
where total_laid_off is null
;

select *
from layoffs_stage_2
where industry is null or industry = ''
;

select *
from layoffs_stage_2
where company = 'Airbnb'
;

 update layoffs_stage_2
set industry = null
where industry = ''
;

select t1.industry, t2.industry
from layoffs_stage_2 t1
join layoffs_stage_2 t2
	on	t1.company = t2.company
where t1.industry is null and t2.industry is not null
;
    
update layoffs_stage_2 as t1
join layoffs_stage_2 as t2 
	on t1.company = t2.company
set t1.industry  = t2.industry
where t1.industry is null and t2.industry is not null
;

select *
from layoffs_stage_2
;

create table layoffs_stage_3
like layoffs_stage_2
;

insert into layoffs_stage_3
select *
from layoffs_stage_2
;

select *
from layoffs_stage_3
;

delete from layoffs_stage_3
where total_laid_off is null and percentage_laid_off is null
;

alter table layoffs_stage_2
drop column row_num
;

alter table layoffs_stage_3
drop column row_num
;

select *
from layoffs_stage_2
;

select *
from layoffs_stage_3
;