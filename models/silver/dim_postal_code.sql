with deduplicated_postal_code as
(
select code_postal, postal_commune_name, code_department,
       row_number() over (partition by code_postal order by code_department, postal_commune_name) as rn
from {{ ref('stg_file_zone_geographique') }}
)
select row_number() over (order by code_postal) as id_dim_postal_code,
       code_postal,
       postal_commune_name,
       d.id_dim_department
from deduplicated_postal_code cp
    inner join {{ ref('dim_department') }} d on cp.code_department = d.cd_department
where rn = 1