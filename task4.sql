select
    date_trunc('month', created_at) as month,
    count(*) as vacancies_count
from vacancies
group by month
order by vacancies_count desc
limit 1;