--1. Create table oe.customer_location_mapping
CREATE TABLE oe.customer_location_mapping (
    customer_id INTEGER NOT NULL REFERENCES oe.customers(customer_id),
    location_id SERIAL NOT NULL,
    street_address VARCHAR(40),
    postal_code VARCHAR(12),
    city VARCHAR(30),
    state_province VARCHAR(25),
    country_id CHAR(2),
    PRIMARY KEY (customer_id, location_id)
);

	--2. Mengatur location_id pada tabel mapping agar melanjutkan id pada tabel hr.locations
	SELECT setval(
	    pg_get_serial_sequence('oe.customer_location_mapping', 'location_id'),
	    COALESCE((SELECT MAX(location_id) FROM hr.locations), 0) + 1,
	    false
	);

--3. Populate tabel customer_location_mapping dari tabel oe.customers
INSERT INTO oe.customer_location_mapping (
    customer_id,
    street_address,
    postal_code,
    city,
    state_province,
    country_id
)
SELECT
    oc.customer_id,
    oc.cust_street_address,
    oc.cust_postal_code,
    oc.cust_city,
    oc.cust_state_province,
    oc.country_id
FROM oe.customers oc;

--5. Cek country_id yang belum ter daftar pada hr.countries
SELECT DISTINCT m.country_id
FROM oe.customer_location_mapping m
LEFT JOIN hr.countries c ON m.country_id = c.country_id
WHERE m.country_id IS NOT NULL
  AND c.country_id IS NULL;

--6. Masukkan Data country_id ke hr.countries (masih dengan country_name placeholder)
INSERT INTO hr.countries (country_id, country_name, region_id)
SELECT DISTINCT
    m.country_id,
    m.country_id AS country_name, -- placeholder country_name bisa di update
    1 AS region_id                -- placeholder menggunakan 1 bisa di update menyesuaikan hr.regions
FROM oe.customer_location_mapping m
WHERE m.country_id IS NOT NULL
ON CONFLICT (country_id) DO NOTHING;

--7. Pindahkan data dari tabel mapping ke hr.locations
INSERT INTO hr.locations (
    location_id,
    street_address,
    postal_code,
    city,
    state_province,
    country_id
)
SELECT
    location_id,
    street_address,
    postal_code,
    city,
    state_province,
    country_id
FROM oe.customer_location_mapping;

--8. Masukan kolom location_id yang akan digunakan sebagai FK pada tabel oe.customer untuk relasi tabel hr.locations dan tabel oe.customer
ALTER TABLE oe.customers
ADD COLUMN location_id INTEGER;

--9. update location_id pada tabel oe.customers menyesuaikan dengan tabel mapping
UPDATE oe.customers oc
SET location_id = m.location_id
FROM oe.customer_location_mapping m
WHERE oc.customer_id = m.customer_id;

--10. Alter kolom location_id pada oe.customers sebagai FK ke hr.locations(location_id)
ALTER TABLE oe.customers
ADD CONSTRAINT fk_customers_location
    FOREIGN KEY (location_id) REFERENCES hr.locations(location_id);

--11. Hapus kolom tentang location pada tabel oe.customers
ALTER TABLE oe.customers
    DROP COLUMN cust_street_address,
    DROP COLUMN cust_postal_code,
    DROP COLUMN cust_city,
    DROP COLUMN cust_state_province,
    DROP COLUMN country_id;


SELECT * FROM oe.customers
SELECT * FROM oe.customer_location_mapping
SELECT * FROM hr.locations
SELECT * FROM hr.countries
SELECT * FROM hr.regions