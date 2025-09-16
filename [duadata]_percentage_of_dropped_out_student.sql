with temp1 as (select c.Customer_id as customer_id, e.Lesson, dense_rank() over (partition by c.Customer_id order by e.Lesson) as number_of_day
from Customer c, Enrollment e 
where c.Customer_id = e.Student_id),

temp2 as (select customer_id, max(number_of_day) as study_day
from temp1
group by customer_id),
temp3 as (select study_day, count(*) as number_of_student_dropped, sum(count(*)) over () as total_student
from temp2
group by study_day)
select study_day, cast(100*number_of_student_dropped/total_student as DECIMAL(5,2)) as percentage_drop
from temp3