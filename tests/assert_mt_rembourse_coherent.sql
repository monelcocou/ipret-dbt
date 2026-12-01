select *
from {{ ref('gold_fact_remboursement') }}
where mt_rembourse <> mt_capital_paye + mt_interet_paye