select  
        row_number() over (order by sc.dbt_scd_id) as id_dim_emprunteur,
        sc.dbt_valid_from as valid_from,
        sc.dbt_valid_to as valid_to,
        case when sc.dbt_valid_to is null then 1 else 0 end as is_current_version,
        sc.id_emprunteur,
        sc.lb_civilite_emprunteur,
        sc.lb_nom_emprunteur,
        sc.lb_prenom_emprunteur,
        sc.dt_naissance_emprunteur,
        sc.lb_email_emprunteur,
        pc.id_dim_postal_code,                              
        tc.id_dim_type_emprunteur,                          
        ts.id_dim_statut_emprunteur   
from {{ref('snap_emprunteur')}} sc
        left outer join {{ref('dim_postal_code')}} pc 
            on sc.cd_postal_emprunteur = pc.code_postal
        left outer join {{ref('dim_type_emprunteur')}} tc 
            on sc.cd_type_emprunteur = tc.cd_type_emprunteur
        left outer join {{ref('dim_statut_emprunteur')}} ts 
            on sc.cd_statut_emprunteur = ts.cd_statut_emprunteur
where tc.id_dim_type_emprunteur is not null                 
  and ts.id_dim_statut_emprunteur is not null              
  and (sc.cd_postal_emprunteur is null or pc.id_dim_postal_code is not null)
     