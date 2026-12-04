BEGIN;

INSERT INTO oe.customers
(customer_id, cust_first_name, cust_last_name, cust_street_address, cust_postal_code, cust_city,
 cust_state_province, country_id, phone_number, cust_email, account_mgr_id, credit_limit,
 date_of_birth, marital_status, gender, income_level) VALUES
(1,  'Constantin', 'Welles',   '1 Market St',            '94105',   'San Francisco', 'California', 'US', '+1 415 555 0101', 'constantin.welles@code.id', 145, 5000.00, DATE '1985-03-14', 'married',  'M', 'E: 90,000 - 109,999'),
(2,  'Harrison',   'Pacino',   '22 King St W',           'M5H 1A1', 'Toronto',       'Ontario',    'CA', '+1 416 555 0102', 'harrison.pacino@code.id',   146, 3500.00, DATE '1990-07-02', 'single',   'M', 'D: 70,000 - 89,999'),
(3,  'Dolores',    'Bates',    '15 Baker St',            'W1U 3BW', 'London',         NULL,        'UK', '+44 20 5550 0103', 'dolores.bates@code.id',    176, 4000.00, DATE '1988-11-23', 'married',  'F', 'F: 110,000 - 129,999'),
(4,  'Matthias',   'Keller',   'Leopoldstr. 120',        '80802',   'Munich',         'Bavaria',   'DE', '+49 89 5550 0104', 'matthias.keller@code.id',  177, 2500.00, DATE '1979-01-30', 'divorced', 'M', 'C: 50,000 - 69,999'),
(5,  'Sari',       'Wulandari','Jl. Asia Afrika 8',      '40111',   'Bandung',        'Jawa Barat','ID', '+62 22 5550 0105', 'sari.wulandari@code.id',   178, 3000.00, DATE '1993-05-09', 'single',   'F', 'C: 50,000 - 69,999'),
(6,  'Budi',       'Santoso',  'Jl. Sudirman 45',        '10220',   'Jakarta',        'DKI Jakarta','ID','+62 21 5550 0106', 'budi.santoso@code.id',     179, 6000.00, DATE '1982-09-17', 'married',  'M', 'G: 130,000 - 149,999'),
(7,  'Emily',      'Nguyen',   '400 Pine St',            '98101',   'Seattle',        'Washington','US', '+1 206 555 0107', 'emily.nguyen@code.id',    145, 2000.00, DATE '1996-12-04', 'single',   'F', 'B: 30,000 - 49,999'),
(8,  'Oliver',     'Brandt',   '9 Queen Victoria St',    'EC4N 4TQ','London',         NULL,        'UK', '+44 20 5550 0108', 'oliver.brandt@code.id',    176, 7500.00, DATE '1975-06-21', 'married',  'M', 'H: 150,000 - 169,999'),
(9,  'Lena',       'Fischer',  'Marienplatz 3',          '80331',   'Munich',         'Bavaria',   'DE', '+49 89 5550 0109', 'lena.fischer@code.id',     177, 1500.00, DATE '1999-02-11', 'single',   'F', 'A: Below 30,000'),
(10, 'Akira',      'Tanaka',   '2-1 Marunouchi',         '100-0005','Tokyo',          'Tokyo',     'JP', '+81 3 5550 0110',  'akira.tanaka@code.id',     146, 4500.00, DATE '1987-08-19', 'married',  'M', 'E: 90,000 - 109,999'),
(11, 'Mei',        'Lim',      '1 Raffles Place',        '048616',  'Singapore',      NULL,        'SG', '+65 5550 0111',    'mei.lim@code.id',          178, 5500.00, DATE '1991-04-27', 'single',   'F', 'F: 110,000 - 129,999'),
(12, 'Jack',       'Morrison', '88 George St',           '2000',    'Sydney',         'NSW',       'AU', '+61 2 5550 0112',  'jack.morrison@code.id',    179, 3000.00, DATE '1984-10-05', 'divorced', 'M', 'D: 70,000 - 89,999'),
(13, 'Sophie',     'Martin',   '12 Rue de Rivoli',       '75004',   'Paris',          NULL,        'FR', '+33 1 5550 0113',  'sophie.martin@code.id',    145, 2500.00, DATE '1992-03-08', 'married',  'F', 'C: 50,000 - 69,999'),
(14, 'Daan',       'de Vries', 'Damrak 70',              '1012 LM', 'Amsterdam',      NULL,        'NL', '+31 20 555 0114',  'daan.devries@code.id',     177, 2000.00, DATE '1995-07-15', 'single',   'M', 'B: 30,000 - 49,999'),
(15, 'Putri',      'Ayu',      'Jl. Braga 21',           '40111',   'Bandung',        'Jawa Barat','ID', '+62 22 5550 0115', 'putri.ayu@code.id',        178, 1800.00, DATE '1998-01-25', 'single',   'F', 'A: Below 30,000');

INSERT INTO oe.warehouses (warehouse_id, warehouse_name, location_id, warehouse_spec) VALUES
(1, 'Southlake, Texas',       1400, '<Warehouse whNo="1"><Building>Owned</Building><Area>25000</Area><Docks>2</Docks><DockType>Rear load</DockType><WaterAccess>false</WaterAccess><RailAccess>N</RailAccess><Parking>Street</Parking></Warehouse>'::xml),
(2, 'San Francisco',          1500, '<Warehouse whNo="2"><Building>Rented</Building><Area>50000</Area><Docks>1</Docks><DockType>Side load</DockType><WaterAccess>true</WaterAccess><RailAccess>N</RailAccess><Parking>Lot</Parking></Warehouse>'::xml),
(3, 'Seattle, Washington',    1700, '<Warehouse whNo="3"><Building>Rented</Building><Area>35700</Area><Docks>1</Docks><DockType>Rear load</DockType><WaterAccess>false</WaterAccess><RailAccess>N</RailAccess><Parking>Lot</Parking></Warehouse>'::xml),
(4, 'Toronto',                1800, '<Warehouse whNo="4"><Building>Owned</Building><Area>40000</Area><Docks>3</Docks><DockType>Side load</DockType><WaterAccess>false</WaterAccess><RailAccess>Y</RailAccess><Parking>Lot</Parking></Warehouse>'::xml),
(5, 'London',                 2400, '<Warehouse whNo="5"><Building>Owned</Building><Area>30000</Area><Docks>2</Docks><DockType>Rear load</DockType><WaterAccess>false</WaterAccess><RailAccess>Y</RailAccess><Parking>Street</Parking></Warehouse>'::xml),
(6, 'Munich, Germany',        2700, '<Warehouse whNo="6"><Building>Rented</Building><Area>45000</Area><Docks>2</Docks><DockType>Side load</DockType><WaterAccess>false</WaterAccess><RailAccess>Y</RailAccess><Parking>Lot</Parking></Warehouse>'::xml);


INSERT INTO oe.product_information
(product_id, product_name, product_description, category_id, weight_class, warranty_period,
 supplier_id, product_status, list_price, min_price, catalog_url) VALUES
(1,  'Laptop Pro 14',        'Laptop 14 inci, 16 GB RAM, SSD 512 GB, layar IPS.',                 11, 2, INTERVAL '2 years',  101, 'orderable',  1299.00, 1050.00, 'www.code.id/p/laptop-pro-14'),
(2,  'Laptop Basic 15',      'Laptop 15 inci untuk kebutuhan kantor dan sekolah.',                11, 3, INTERVAL '1 year',   101, 'orderable',   699.00,  560.00, 'www.code.id/p/laptop-basic-15'),
(3,  'Monitor 27 4K',        'Monitor 27 inci resolusi 4K dengan port USB-C.',                    12, 3, INTERVAL '3 years',  102, 'orderable',   449.00,  360.00, 'www.code.id/p/monitor-27-4k'),
(4,  'Monitor 24 FHD',       'Monitor 24 inci Full HD, panel IPS.',                               12, 2, INTERVAL '3 years',  102, 'orderable',   179.00,  140.00, 'www.code.id/p/monitor-24-fhd'),
(5,  'Mechanical Keyboard',  'Keyboard mekanik dengan switch tactile dan backlight.',             12, 1, INTERVAL '1 year',   103, 'orderable',    89.00,   65.00, 'www.code.id/p/mech-keyboard'),
(6,  'Wireless Mouse',       'Mouse nirkabel ergonomis, baterai hingga 12 bulan.',                12, 1, INTERVAL '1 year',   103, 'orderable',    39.00,   28.00, 'www.code.id/p/wireless-mouse'),
(7,  'USB-C Dock',           'Docking station USB-C dengan HDMI, Ethernet, dan card reader.',     12, 1, INTERVAL '2 years',  103, 'orderable',   129.00,   95.00, 'www.code.id/p/usbc-dock'),
(8,  'External SSD 1TB',     'SSD eksternal 1 TB, kecepatan baca hingga 1000 MB/s.',              13, 1, INTERVAL '3 years',  104, 'orderable',   119.00,   90.00, 'www.code.id/p/ssd-1tb'),
(9,  'External HDD 4TB',     'Hard disk eksternal 4 TB, USB 3.0.',                                13, 2, INTERVAL '2 years',  104, 'orderable',   109.00,   85.00, 'www.code.id/p/hdd-4tb'),
(10, 'Smartphone X',         'Smartphone layar OLED 6,5 inci, kamera 50 MP.',                     14, 1, INTERVAL '1 year',   105, 'orderable',   899.00,  750.00, 'www.code.id/p/smartphone-x'),
(11, 'Tablet 10',            'Tablet 10 inci dengan stylus, penyimpanan 128 GB.',                 14, 2, INTERVAL '1 year',   105, 'orderable',   329.00,  260.00, 'www.code.id/p/tablet-10'),
(12, 'Wireless Headphones',  'Headphone nirkabel dengan noise cancelling aktif.',                 15, 1, INTERVAL '1 year',   106, 'orderable',   199.00,  150.00, 'www.code.id/p/headphones'),
(13, 'Bluetooth Speaker',    'Speaker Bluetooth portabel tahan air, baterai 12 jam.',             15, 1, INTERVAL '1 year',   106, 'orderable',    79.00,   55.00, 'www.code.id/p/bt-speaker'),
(14, 'Laser Printer',        'Printer laser monokrom dengan Wi-Fi dan duplex otomatis.',          16, 4, INTERVAL '2 years',  107, 'orderable',   249.00,  195.00, 'www.code.id/p/laser-printer'),
(15, 'Webcam HD',            'Webcam 1080p dengan mikrofon ganda.',                               12, 1, INTERVAL '1 year',   103, 'orderable',    59.00,   42.00, 'www.code.id/p/webcam-hd'),
(16, 'Wi-Fi 5 Router',       'Router dual-band Wi-Fi 5 (model lama).',                            17, 2, INTERVAL '1 year',   108, 'obsolete',     69.00,   45.00, 'www.code.id/p/router-wifi5'),
(17, 'Wi-Fi 6 Router',       'Router dual-band Wi-Fi 6 dengan 4 port Gigabit.',                   17, 2, INTERVAL '2 years',  108, 'orderable',   149.00,  110.00, 'www.code.id/p/router-wifi6'),
(18, 'Smartwatch Z',         'Smartwatch dengan sensor kesehatan (belum dirilis).',               14, 1, INTERVAL '1 year',   105, 'planned',     249.00,  200.00, 'www.code.id/p/smartwatch-z');


INSERT INTO oe.product_descriptions (product_id, language_id, translated_name, translated_description) VALUES
(1,  'en', 'Laptop Pro 14',       '14-inch laptop, 16 GB RAM, 512 GB SSD, IPS display.'),
(1,  'id', 'Laptop Pro 14',       'Laptop 14 inci, RAM 16 GB, SSD 512 GB, layar IPS.'),
(1,  'de', 'Laptop Pro 14',       '14-Zoll-Laptop, 16 GB RAM, 512 GB SSD, IPS-Display.'),
(2,  'en', 'Laptop Basic 15',     '15-inch laptop for office and school use.'),
(2,  'id', 'Laptop Basic 15',     'Laptop 15 inci untuk kebutuhan kantor dan sekolah.'),
(2,  'de', 'Laptop Basic 15',     '15-Zoll-Laptop fuer Buero und Schule.'),
(3,  'en', 'Monitor 27 4K',       '27-inch 4K monitor with USB-C port.'),
(3,  'id', 'Monitor 27 4K',       'Monitor 27 inci resolusi 4K dengan port USB-C.'),
(3,  'de', 'Monitor 27 4K',       '27-Zoll-4K-Monitor mit USB-C-Anschluss.'),
(4,  'en', 'Monitor 24 FHD',      '24-inch Full HD monitor, IPS panel.'),
(4,  'id', 'Monitor 24 FHD',      'Monitor 24 inci Full HD, panel IPS.'),
(5,  'en', 'Mechanical Keyboard', 'Mechanical keyboard with tactile switches and backlight.'),
(5,  'id', 'Keyboard Mekanik',    'Keyboard mekanik dengan switch tactile dan backlight.'),
(6,  'en', 'Wireless Mouse',      'Ergonomic wireless mouse, up to 12 months battery life.'),
(6,  'id', 'Mouse Nirkabel',      'Mouse nirkabel ergonomis, baterai hingga 12 bulan.'),
(7,  'en', 'USB-C Dock',          'USB-C docking station with HDMI, Ethernet and card reader.'),
(7,  'id', 'Dok USB-C',           'Docking station USB-C dengan HDMI, Ethernet, dan card reader.'),
(8,  'en', 'External SSD 1TB',    '1 TB external SSD, read speed up to 1000 MB/s.'),
(8,  'id', 'SSD Eksternal 1TB',   'SSD eksternal 1 TB, kecepatan baca hingga 1000 MB/s.'),
(9,  'en', 'External HDD 4TB',    '4 TB external hard drive, USB 3.0.'),
(9,  'id', 'HDD Eksternal 4TB',   'Hard disk eksternal 4 TB, USB 3.0.'),
(10, 'en', 'Smartphone X',        '6.5-inch OLED smartphone with 50 MP camera.'),
(10, 'id', 'Smartphone X',        'Smartphone layar OLED 6,5 inci, kamera 50 MP.'),
(11, 'en', 'Tablet 10',           '10-inch tablet with stylus, 128 GB storage.'),
(11, 'id', 'Tablet 10',           'Tablet 10 inci dengan stylus, penyimpanan 128 GB.'),
(12, 'en', 'Wireless Headphones', 'Wireless headphones with active noise cancelling.'),
(12, 'id', 'Headphone Nirkabel',  'Headphone nirkabel dengan noise cancelling aktif.');


INSERT INTO oe.inventories (product_id, warehouse_id, quantity_on_hand)
SELECT p.product_id,
       w.warehouse_id,
       CASE WHEN p.product_status = 'obsolete'
            THEN (p.product_id * 7 + w.warehouse_id * 3) % 15 + 1
            ELSE (p.product_id * 37 + w.warehouse_id * 53) % 180 + 10
       END
FROM oe.product_information p
CROSS JOIN oe.warehouses w
WHERE p.product_status <> 'planned'
  AND (p.product_id + w.warehouse_id) % 3 <> 0;


INSERT INTO oe.orders (order_id, order_date, order_mode, customer_id, order_status, order_total, sales_rep_id, promotion_id) VALUES
(1,  TIMESTAMPTZ '2026-01-05 09:15:00+07', 'direct', 1,  10, 0, 145, NULL),
(2,  TIMESTAMPTZ '2026-01-12 14:30:00+07', 'online', 2,  10, 0, NULL, NULL),
(3,  TIMESTAMPTZ '2026-01-20 11:05:00+07', 'direct', 3,  10, 0, 146, 1),
(4,  TIMESTAMPTZ '2026-02-02 16:45:00+07', 'online', 4,  10, 0, NULL, 2),
(5,  TIMESTAMPTZ '2026-02-14 10:20:00+07', 'direct', 5,  10, 0, 176, NULL),
(6,  TIMESTAMPTZ '2026-02-28 13:00:00+07', 'online', 6,  9,  0, NULL, NULL),
(7,  TIMESTAMPTZ '2026-03-09 08:55:00+07', 'direct', 7,  10, 0, 177, NULL),
(8,  TIMESTAMPTZ '2026-03-18 19:40:00+07', 'online', 8,  10, 0, NULL, 1),
(9,  TIMESTAMPTZ '2026-04-03 10:10:00+07', 'direct', 9,  8,  0, 178, NULL),
(10, TIMESTAMPTZ '2026-04-22 12:25:00+07', 'online', 10, 10, 0, NULL, NULL),
(11, TIMESTAMPTZ '2026-05-06 15:35:00+07', 'direct', 1,  10, 0, 145, 2),
(12, TIMESTAMPTZ '2026-05-19 09:50:00+07', 'online', 11, 9,  0, NULL, NULL),
(13, TIMESTAMPTZ '2026-06-02 17:15:00+07', 'direct', 12, 7,  0, 179, NULL),
(14, TIMESTAMPTZ '2026-06-25 11:45:00+07', 'online', 13, 6,  0, NULL, 1),
(15, TIMESTAMPTZ '2026-07-14 14:05:00+07', 'direct', 14, 5,  0, 146, NULL),
(16, TIMESTAMPTZ '2026-08-08 10:30:00+07', 'online', 15, 4,  0, NULL, NULL),
(17, TIMESTAMPTZ '2026-09-01 13:20:00+07', 'direct', 3,  3,  0, 176, 2),
(18, TIMESTAMPTZ '2026-10-10 09:00:00+07', 'online', 2,  2,  0, NULL, NULL),
(19, TIMESTAMPTZ '2026-11-05 16:10:00+07', 'direct', 5,  1,  0, 177, NULL),
(20, TIMESTAMPTZ '2026-11-28 20:30:00+07', 'online', 8,  0,  0, NULL, 1);


INSERT INTO oe.order_items (order_id, line_item_id, product_id, unit_price, quantity) VALUES
(1,  1, 1,  1249.00, 1),
(1,  2, 5,    85.00, 1),
(1,  3, 6,    37.00, 2),
(2,  1, 10,  879.00, 1),
(2,  2, 12,  189.00, 1),
(3,  1, 3,   429.00, 2),
(3,  2, 7,   119.00, 2),
(4,  1, 8,   109.00, 3),
(5,  1, 2,   679.00, 5),
(5,  2, 6,    35.00, 5),
(5,  3, 4,   169.00, 5),
(6,  1, 11,  319.00, 1),
(7,  1, 14,  239.00, 2),
(7,  2, 9,    99.00, 2),
(8,  1, 13,   75.00, 2),
(8,  2, 12,  199.00, 1),
(9,  1, 1,  1299.00, 2),
(10, 1, 17,  139.00, 1),
(10, 2, 15,   55.00, 1),
(11, 1, 3,   449.00, 1),
(11, 2, 5,    89.00, 1),
(11, 3, 7,   125.00, 1),
(12, 1, 10,  899.00, 1),
(13, 1, 2,   699.00, 1),
(13, 2, 8,   115.00, 1),
(14, 1, 4,   175.00, 2),
(15, 1, 11,  329.00, 3),
(15, 2, 12,  195.00, 3),
(16, 1, 6,    39.00, 1),
(16, 2, 15,   59.00, 1),
(17, 1, 14,  249.00, 1),
(17, 2, 13,   79.00, 2),
(18, 1, 9,   105.00, 2),
(19, 1, 1,  1299.00, 1),
(19, 2, 3,   445.00, 1),
(19, 3, 7,   129.00, 1),
(20, 1, 12,  199.00, 2),
(20, 2, 8,   119.00, 1);


UPDATE oe.orders o
   SET order_total = t.total
  FROM (SELECT order_id, SUM(unit_price * quantity) AS total
          FROM oe.order_items
         GROUP BY order_id) t
 WHERE o.order_id = t.order_id;


SELECT setval(pg_get_serial_sequence('oe.customers',           'customer_id'), (SELECT MAX(customer_id) FROM oe.customers));
SELECT setval(pg_get_serial_sequence('oe.warehouses',          'warehouse_id'), (SELECT MAX(warehouse_id) FROM oe.warehouses));
SELECT setval(pg_get_serial_sequence('oe.product_information', 'product_id'),  (SELECT MAX(product_id) FROM oe.product_information));
SELECT setval(pg_get_serial_sequence('oe.orders',              'order_id'),    (SELECT MAX(order_id) FROM oe.orders));

COMMIT;

