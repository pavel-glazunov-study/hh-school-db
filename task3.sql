select
    c.id as city_id,
    c.name as city_name,

    avg(v.min_salary) as avg_compensation_from,
    avg(v.max_salary) as avg_compensation_to,
    avg((v.min_salary + v.max_salary) / 2.0) as avg_compensation_middle

from vacancies v
         join organizations o
              on v.organization_id = o.id
         join organization_addresses oa
              on oa.organization_id = o.id
         join organization_address_subways oas
              on oas.organization_addresses_id = oa.id
         join cities c
              on c.id = oas.city_id

group by c.id, c.name;