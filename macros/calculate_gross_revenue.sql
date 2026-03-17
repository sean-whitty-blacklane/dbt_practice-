{% macro calculate_gross_revenue(net_amount, country_code) %}
    
    {# 1. Pull the entire dictionary from dbt_project.yml #}
    {% set rates = var('dach_rates') %}
    --lets look at our overall rate structure and select our dach_rates variable
    --dach_rates is a dictionary which contains 3 sub dictionaries, each dictionary represents a country with vlaues for exhcange and vat 
    
    {# 2. Get the specific rates for the country passed in (defaults to DE if not found) #}
    {% set country_info = rates.get(country_code, rates['DE']) %}
--country_code acts a placeholder, while rates['DE'] is the default if no variable is passed
    {# 3. Extract the specific tax and FX values #}
    --as you can see we have set county_info in the last line of code with a getter which reaches into rates
    {% set tax = country_info['tax'] %}
    {% set fx = country_info['fx'] %}
    --we can set our tax rate and exchange rate from exctracting our assigned country_info 
    --this means when we run our macro function, we pass the net amount, add the country specific vat
    -- and the exchange rate if necessary 

    {# 4. The Final SQL output #}
    ROUND(
        ({{ net_amount }} * {{ fx }}) * (1 + {{ tax }}), 
        2
        --we calculate using the extracted values and round to 2 decimal places (this is also why we multiply by net amount + VAT)
    )

{% endmacro %}