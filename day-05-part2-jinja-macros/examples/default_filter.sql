select
    {{ never_defined | default(30) }} as case_one_undefined,
    {{ var('lookback_days', none) | default(30) }} as case_two_none,
    {{ var('lookback_days', none) | default(30, true) }} as case_three_true
