with join_pret as
(
    select  p.id_pret,
            p.dt_pret,
            p.id_emprunteur,
            p.cd_type_pret,
            p.cd_statut_pret,
            p.cd_periodicite_remboursement,
            ca.id_dim_calendar,
            e.id_dim_emprunteur,
            tp.id_dim_type_pret,
            sp.id_dim_statut_pret,
            pr.id_dim_periodicite_remboursement
    from {{ ref('stg_pret') }} p
        left outer join {{ ref('dim_emprunteur') }} e
            on p.id_emprunteur = e.id_emprunteur
            and (p.dt_pret < e.valid_to or e.valid_to is null)
        left outer join {{ ref('dim_type_pret') }} tp
            on p.cd_type_pret = tp.cd_type_pret
        left outer join {{ ref('dim_statut_pret') }} sp
            on p.cd_statut_pret = sp.cd_statut_pret
        left outer join {{ ref('dim_periodicite_remboursement') }} pr
            on p.cd_periodicite_remboursement = pr.cd_periodicite_remboursement
        left outer join {{ ref('dim_calendar') }} ca
            on p.dt_pret = ca.dt_calendar
    qualify row_number() over (partition by p.id_pret order by e.valid_from asc) = 1
)
select  id_pret,
        dt_pret,
        id_emprunteur,
        cd_type_pret,
        cd_statut_pret,
        cd_periodicite_remboursement,
        convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
        case when id_dim_emprunteur is null                then 'emprunteur not found'
             when id_dim_type_pret is null                 then 'type pret not found'
             when id_dim_statut_pret is null               then 'statut pret not found'
             when id_dim_periodicite_remboursement is null then 'periodicite not found'
             when id_dim_calendar is null                  then 'date not in calendar'
        end as rejected_reason
from join_pret
where id_dim_calendar is null
   or id_dim_emprunteur is null
   or id_dim_type_pret is null
   or id_dim_statut_pret is null
   or id_dim_periodicite_remboursement is null