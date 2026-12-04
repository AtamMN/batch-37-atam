# Weekly Test

Batch    : 37
Talent   : Muhammad Khatam Ramadhan
Materi   : Test Database - SQL 
Waktu    : 50 Menit

> Isi jawaban sesuai nomor soal yang diberikan


### Soal 1 Refactor

```md
pada tabel customers, empolyees, dan suplier bisa dapat ditambahkan tabel addresses untuk menyimpan city, region, country postal code karena memiliki baris duplikasi dan agar penulisan juga konsisten untuk tiap alamatnya

```

### Soal 2 Many-to-Many

```md
warehouse - product information many to many di pisah dengan tabel inventory, orders - product_information dipisah dengan tabel order_items
```

### Soal 3 

```sql
SELECT 
    pi.product_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS subtotal
FROM oe.order_items oi
JOIN oe.product_information pi 
    ON oi.product_id = pi.product_id
WHERE oi.order_id = 5
ORDER BY oi.line_item_id;
```

### Soal 4

```sql
SELECT c.country_id, count(c.customer_id)
FROM oe.customers c
GROUP BY country_id
ORDER BY count(c.customer_id) DESC, country_id
```

### Soal 5

```sql
SELECT 
    c.customer_id,  
    c.cust_first_name || ' ' || c.cust_last_name customer_name, 
    c.country_id, 
    COUNT(o.order_id) jumlah_order, 
    SUM(o.order_total) total_belanja
FROM oe.customers c
JOIN oe.orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id
ORDER BY total_belanja DESC, customer_name
```

### Soal 6

```sql
<isi jawaban disini>
```

### Soal 7

```sql
<isi jawaban disini>
```

### Soal 8

```sql
<isi jawaban disini>
```

### Soal 9

```sql
<isi jawaban disini>
```

### Soal 10

```sql
<isi jawaban disini>
```
