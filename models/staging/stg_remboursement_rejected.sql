{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
select
       {{ dbt_utils.generate_surrogate_key(['id_remboursement', 'rn']) }} as rejection_id,
       id_remboursement,
         dt_remboursement,
         mt_rembourse,
            mt_capital_paye,
            mt_interet_paye,
            cd_mode_remboursement,
            id_pret,
       convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
       case 
            when id_remboursement is null  then 'missing remboursement id' 
            when dt_remboursement is null then 'missing date de remboursement'
            when mt_rembourse is null then 'missing montant de remboursement'
            when mt_capital_paye is null then 'missing capital paye'
            when mt_interet_paye is null then 'missing interet paye'
            when cd_mode_remboursement is null then 'missing mode de remboursement'
        end as rejected_reason
from {{ref('stg_remboursement_deduplicated')}} 
where rn > 1
    or id_pret is null
    or dt_remboursement is null
    or mt_rembourse is null
    or mt_capital_paye is null
    or mt_interet_paye is null
    or cd_mode_remboursement is null
    or id_pret is null
