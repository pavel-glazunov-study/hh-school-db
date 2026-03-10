select
    v.id,
    v.title
from vacancies v
         join applications a
              on a.vacancy_id = v.id
where a.applied_at <= v.created_at + interval '7 days'
group by v.id, v.title
having count(a.id) > 5;