{{ dynamic_pivot(
    relation=ref('stg_payments'),
    pivot_column='payment_method',
    value_column='payment_amount',
    agg_function='sum',
    group_by_columns=[]
) }}
