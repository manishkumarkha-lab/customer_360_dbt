{% test is_greater_than_or_equal_to(model, column_name, min_value=0) %}

    with validation as (
        select
            {{ column_name }} as test_column
        from {{ model }}
        -- Ignore nulls so this test strictly checks the value range
        -- (Use the standard `not_null` test if you also need to catch nulls)
        where {{ column_name }} is not null
    ),

    validation_errors as (
        select
            test_column
        from validation
        -- The test fails if this condition evaluates to true
        where test_column < {{ min_value }}
    )

    select *
    from validation_errors

{% endtest %}