 with cleaned_pret as 
(
select nullif(trim(id_pret),'') as id_pret, 
       coalesce(
    case when length(trim(dt_pret)) = 8 then try_to_date(trim(dt_pret), 'DD/MM/YY') end,
            try_to_date(trim(dt_pret), 'DD/MM/YYYY'),
            try_to_date(trim(dt_pret), 'YYYY-MM-DD'),
            try_to_date(trim(dt_pret), 'DD-MM-YYYY'),
            try_to_date(trim(dt_pret), 'DD.MM.YYYY')
        ) as dt_pret,
       try_to_decimal(replace(regexp_replace(mt_pret, '[^0-9,.-]', ''), ',', '.'), 18, 2) as mt_pret,
       try_to_number(trim(nb_duree_remboursement)) as nb_duree_remboursement,
       try_to_decimal(replace(regexp_replace(tx_interet_pret, '[^0-9,.-]', ''), ',', '.'), 10, 4) as tx_interet_pret,
       nullif(trim(regexp_replace(cd_type_pret, '\\s+', ' ')),'') as cd_type_pret,
       nullif(trim(regexp_replace(id_emprunteur, '\\s+', ' ')),'') as id_emprunteur,
       nullif(trim(regexp_replace(cd_statut_pret, '\\s+', ' ')),'') as cd_statut_pret,
       nullif(trim(regexp_replace(cd_periodicite_remboursement, '\\s+', ' ')),'') as cd_periodicite_remboursement
from {{source('bronze', 'tb_pret')}}
)
select *, 
    row_number() over (
        partition by id_pret 
        order by dt_pret
    ) as rn
from cleaned_pret 


