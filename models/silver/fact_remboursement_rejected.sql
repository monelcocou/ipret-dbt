with join_remboursement as
(
    select  r.id_remboursement,
            r.id_pret,
            r.dt_remboursement,
            r.cd_mode_remboursement,
            fp.id_pret as id_pret_found,
            ca.id_dim_calendar,
            mr.id_dim_mode_remboursement,
            fp.id_dim_emprunteur,
            fp.id_dim_type_pret,
            fp.id_dim_statut_pret,
            fp.id_dim_periodicite_remboursement
    from {{ ref('stg_remboursement') }} r
        left outer join {{ ref('fact_pret') }} fp
            on r.id_pret = fp.id_pret
        left outer join {{ ref('dim_mode_remboursement') }} mr
            on r.cd_mode_remboursement = mr.cd_mode_remboursement
        left outer join {{ ref('dim_calendar') }} ca
            on r.dt_remboursement = ca.dt_calendar
)
select  id_remboursement,
        id_pret,
        dt_remboursement,
        cd_mode_remboursement,
        convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
        case when id_pret_found is null             then 'pret not found'
             when id_dim_mode_remboursement is null then 'mode remboursement not found'
             when id_dim_calendar is null           then 'date not in calendar'
        end as rejected_reason
from join_remboursement
where id_pret_found is null
   or id_dim_mode_remboursement is null
   or id_dim_calendar is null