CREATE OR REPLACE TEMP VIEW main AS
SELECT * FROM read_csv('datos/crudos/*/main.csv',
                       all_varchar = true, union_by_name = true, filename = true);
