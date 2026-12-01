 with cleaned_remboursement as 
(
select nullif(trim(id_remboursement),'') as id_remboursement, 
       coalesce(
    case when length(trim(dt_remboursement)) = 8 then try_to_date(trim(dt_remboursement), 'DD/MM/YY') end,
            try_to_date(trim(dt_remboursement), 'DD/MM/YYYY'),
            try_to_date(trim(dt_remboursement), 'YYYY-MM-DD'),
            try_to_date(trim(dt_remboursement), 'DD-MM-YYYY'),
            try_to_date(trim(dt_remboursement), 'DD.MM.YYYY')
        ) as dt_remboursement, 
       try_to_decimal(replace(regexp_replace(mt_rembourse, '[^0-9,.-]', ''), ',', '.'), 18, 2) as mt_rembourse,
       try_to_decimal(replace(regexp_replace(mt_capital_paye, '[^0-9,.-]', ''), ',', '.'), 18, 2) as mt_capital_paye,
       try_to_decimal(replace(regexp_replace(mt_interet_paye, '[^0-9,.-]', ''), ',', '.'), 18, 2) as mt_interet_paye,
       nullif(trim(regexp_replace(cd_mode_remboursement, '\\s+', ' ')),'') as cd_mode_remboursement,
       nullif(trim(regexp_replace(id_pret, '\\s+', ' ')),'') as id_pret
from {{source('bronze', 'tb_remboursement')}}
)
select *, 
    row_number() over (
        partition by id_remboursement 
        order by dt_remboursement
    ) as rn
from cleaned_remboursement 


