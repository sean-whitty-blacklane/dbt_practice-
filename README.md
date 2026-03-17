## Project Overview
I built this project to practice the industry-standard **Medallion Architecture** and dbt best practices. The goal was to transform raw, semi-structured JSON application data into high-performance, curated reporting tables.

### **1. Data Layering & Architecture**
I implemented a strict multi-stage pipeline to separate concerns and ensure data quality:
* **Staging Layer (`stg_`)**: Atomic cleanup. I used this layer to extract JSON fields, perform type casting, and enforce consistent naming conventions.
* **Intermediate Layer (`int_`)**: Logic and joins. I centralized heavy business logic and multi-table joins here to ensure DRY (Don't Repeat Yourself) code.
* **Mart/Curated Layer (`dim_`)**: Final presentation. This layer provides business-ready insights, such as user personas and ranked preferences.

### **2. Technical Features**
* **Jinja Macros**: I engineered a central macro to handle cross-border financial logic (VAT and FX rates) for Germany, Austria, and Switzerland.
* **Incremental Modeling**: I implemented incremental materialization using a `created_at` high-water mark to ensure the pipeline scales efficiently with data volume.
* **Data Integrity**: I used automated YAML tests (`unique`, `not_null`) to act as quality gates between layers.

### **3. Tool Stack**
* **dbt Core**: Transformation and modeling.
* **DuckDB**: Local analytical database engine.
* **Jinja/SQL**: Dynamic logic and data manipulation.