-- avegra score per each day of lesson
select Lesson, avg(Score)
from Enrollment
group by Lesson
order by Lesson

-- average score per each topic 
select q.Name_lesson, avg(e.Score) as avg_score
from Quiz q, Enrollment e 
where e.Lesson = q.Lesson
group by q.Name_lesson

-- percentage of regularity of student through each day of lesson
with temp1 as (select c.Customer_id as customer_id, e.Lesson, dense_rank() over (partition by c.Customer_id order by e.Lesson) as number_of_day
from Customer c, Enrollment e 
where c.Customer_id = e.Student_id),
temp2 as (select customer_id, max(number_of_day) as study_day
from temp1
group by customer_id),
temp3 as (select customer_id, case when study_day <=2 then 'new' when study_day >=7 then 'regular' else 'normal' end as level 
from temp2),
temp4 as (select level, count(*) as number_of_each_level, sum(count(*)) over() as total
from temp3
group by level)
select level, number_of_each_level, cast(number_of_each_level*1.0/total*100 as decimal(5,2)) as percent_of_level
from temp4

-- average, max, min score through each level
with temp1 as (select c.Customer_id as customer_id, e.Lesson, dense_rank() over (partition by c.Customer_id order by e.Lesson) as number_of_day
from Customer c, Enrollment e 
where c.Customer_id = e.Student_id),
temp2 as (select customer_id, max(number_of_day) as study_day
from temp1
group by customer_id),
temp3 as (select customer_id, case when study_day <=2 then 'new' when study_day >=7 then 'regular' else 'normal' end as level 
from temp2)
select t.level, avg(e.Score) as average_score, max(e.Score) as max_score, min(e.Score) as min_score
from temp3 t, Enrollment e 
where t.customer_id = e.Student_id
group by t.level

-- topic which has the lowest average score
select top 1 q.Name_lesson, avg(e.Score) as average_score 
from Quiz q, Enrollment e 
where q.Lesson = e.Lesson
group by q.Name_lesson
order by average_score asc

-- topic which has the highest number of submiting
select top 1 q.Name_lesson, count(*) as number_of_submit
from Quiz q, Enrollment e 
where q.Lesson = e.Lesson
group by q.Name_lesson
order by number_of_submit desc

-- high performers
with temp1 as (select c.Customer_id as customer_id, avg(e.Score) as average_score, count(distinct e.Lesson) as study_day
from Customer c, Enrollment e 
where c.Customer_id = e.Student_id
group by c.Customer_id),
temp2 as (select customer_id, average_score, study_day, case when average_score >8.0 and study_day>=7 then 1 else 0 end as high_performer
from temp1)
select top 10 customer_id, average_score, study_day
from temp2
where high_performer = 1
order by average_score, study_day desc

