with temp1 as (select c.Customer_id as customer_id, e.Lesson, dense_rank() over (partition by c.Customer_id order by e.Lesson) as number_of_day
from Customer c, Enrollment e 
where c.Customer_id = e.Student_id),

temp2 as (select customer_id, max(number_of_day) as study_day
from temp1
group by customer_id)

select cast(100.0* sum(case when study_day = 10 then 1 else 0 end)/count(*)as decimal(5,2)) as percentage_completed_course
from temp2
