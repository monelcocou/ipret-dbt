 with cleaned_emprunteur as 
(
select nullif(trim(id_emprunteur),'') as id_emprunteur, 
       nullif(nullif(nullif(nullif(trim(lb_civilite_emprunteur), ''), 'N/A'), 'NULL'), '-') as lb_civilite_emprunteur,
       nullif(trim(regexp_replace(initcap(lb_nom_emprunteur), '\\s+', ' ')),'') as lb_nom_emprunteur,
       nullif(trim(regexp_replace(initcap(lb_prenom_emprunteur), '\\s+', ' ')),'') as lb_prenom_emprunteur,
       try_to_date(trim(dt_naissance_emprunteur), 'DD/MM/YYYY') as dt_naissance_emprunteur,
       lower(nullif(nullif(nullif(nullif(trim(lb_email_emprunteur), ''), 'N/A'), 'NULL'), '-')) as lb_email_emprunteur,
       lpad(nullif(nullif(nullif(nullif(trim(cd_postal_emprunteur), ''), 'N/A'), 'NULL'), '-'), 5, '0') as cd_postal_emprunteur,
       nullif(trim(regexp_replace(cd_type_emprunteur, '\\s+', ' ')),'') as cd_type_emprunteur,
       nullif(trim(regexp_replace(cd_statut_emprunteur, '\\s+', ' ')),'') as cd_statut_emprunteur
from {{source('bronze', 'tb_emprunteur')}}
)
select *, 
    row_number() over (
        partition by id_emprunteur 
        order by lb_nom_emprunteur, lb_prenom_emprunteur
    ) as rn
from cleaned_emprunteur


