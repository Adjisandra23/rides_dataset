# 🚴‍♂️ Rides Activities Analysis (SQL-Based)

## 📌 Project Overview
Analisis ini bertujuan untuk mengevaluasi **habit/kebiasaan aktivitas pengguna** berdasarkan dataset rides.  
Pendekatan yang digunakan adalah eksplorasi data menggunakan **SQL** untuk menghasilkan insight terkait perilaku pengguna, performa station, serta pola penggunaan waktu.

---

## 📂 Dataset
Dataset terdiri dari 3 tabel utama:

- **rides.csv** → Data aktivitas perjalanan user  
- **stations.csv** → Informasi station  
- **users.csv** → Data user & membership  

---

# 🚴‍♂️ Rides Activities Analysis (SQL-Based)

## 📌 Project Overview

Analisis ini bertujuan untuk mengevaluasi **habit/kebiasaan aktivitas pengguna** berdasarkan dataset rides.
Pendekatan yang digunakan adalah eksplorasi data menggunakan **SQL** untuk menghasilkan insight terkait perilaku pengguna, performa station, serta pola penggunaan waktu.

---

## 🔍 Data Exploration & SQL Query

### 1. Total Data

```sql
SELECT
    (SELECT COUNT(*) FROM rides) AS total_riders,
    (SELECT COUNT(*) FROM stations) AS total_stations,
    (SELECT COUNT(*) FROM users) AS total_users;
```

---

### 2. Data Quality Check (NULL Value)

```sql
SELECT
    SUM(CASE WHEN ride_id IS NULL THEN 1 ELSE 0 END) AS ride_id,
    SUM(CASE WHEN user_id IS NULL THEN 1 ELSE 0 END) AS user_id,
    SUM(CASE WHEN start_station_id IS NULL THEN 1 ELSE 0 END) AS start_station_id,
    SUM(CASE WHEN end_station_id IS NULL THEN 1 ELSE 0 END) AS end_station_id,
    SUM(CASE WHEN start_time IS NULL THEN 1 ELSE 0 END) AS start_time,
    SUM(CASE WHEN end_time IS NULL THEN 1 ELSE 0 END) AS end_time,
    SUM(CASE WHEN distance_km IS NULL THEN 1 ELSE 0 END) AS distance_km
FROM rides;
```

---

### 3. Analisa Jarak & Durasi

```sql
SELECT
    MIN(distance_km) AS min_distance,
    ROUND(MAX(distance_km),2) AS max_distance,
    ROUND(AVG(distance_km),2) AS avg_distance,
    MIN(DATEDIFF(MINUTE, start_time, end_time)) AS min_duration,
    MAX(DATEDIFF(MINUTE, start_time, end_time)) AS max_duration,
    AVG(DATEDIFF(MINUTE, start_time, end_time)) AS avg_duration
FROM rides;
```

---

### 4. Cek Data Anomaly (0 Value)

```sql
SELECT
    SUM(CASE WHEN distance_km = 0 THEN 1 ELSE 0 END) AS distance_zero,
    SUM(CASE WHEN DATEDIFF(MINUTE, start_time, end_time) = 0 THEN 1 ELSE 0 END) AS zero_minute
FROM rides;
```

---

### 5. Analisa Membership Behavior

```sql
SELECT
    u.membership_level,
    COUNT(r.user_id) AS total_user,
    ROUND(AVG(distance_km),1) AS avg_distance_km,
    AVG(DATEDIFF(MINUTE, start_time, end_time)) AS avg_using_duration_minute
FROM rides r
JOIN users u
    ON r.user_id = u.user_id
GROUP BY u.membership_level;
```

---

### 6. Peak Hour Analysis

```sql
SELECT
    DATEPART(HOUR, start_time) AS hour,
    COUNT(*) AS total_activities
FROM rides
GROUP BY DATEPART(HOUR, start_time)
ORDER BY hour;
```

---

### 7. Top 10 Most Popular Stations

```sql
SELECT TOP 10
    s.station_name,
    COUNT(r.start_station_id) AS total_activities
FROM rides r
JOIN stations s
    ON r.start_station_id = s.station_id
GROUP BY s.station_name
ORDER BY COUNT(r.start_station_id) DESC;
```

---

### 8. Kategori Durasi Perjalanan

```sql
WITH time_durations AS (
    SELECT
        CASE
            WHEN DATEDIFF(MINUTE, start_time, end_time) <= 30 THEN 'short_duration'
            WHEN DATEDIFF(MINUTE, start_time, end_time) <= 60 THEN 'middle_duration'
            ELSE 'long_duration'
        END AS duration_category
    FROM rides
)
SELECT
    duration_category,
    COUNT(*) AS total_activities
FROM time_durations
GROUP BY duration_category;
```

---

### 9. Analisa Keseimbangan Station

```sql
WITH keberangkatan AS (
    SELECT
        start_station_id,
        COUNT(*) AS total_keberangkatan
    FROM rides
    GROUP BY start_station_id
),
kepulangan AS (
    SELECT
        end_station_id,
        COUNT(*) AS total_kepulangan
    FROM rides
    GROUP BY end_station_id
)
SELECT
    kb.start_station_id,
    kb.total_keberangkatan,
    kp.total_kepulangan,
    kb.total_keberangkatan - kp.total_kepulangan AS selisih
FROM keberangkatan kb
JOIN kepulangan kp
    ON kb.start_station_id = kp.end_station_id
ORDER BY kb.start_station_id;
```


## 🔍 Data Quality Check

### Total Data
| Tabel     | Total Data |
|----------|-----------|
| rides    | 15.000    |
| stations | 25        |
| users    | 1.000     |

### Null Value Check
Tidak ditemukan nilai NULL pada seluruh kolom di tabel `rides`.

✅ **Kesimpulan:**  
Data bersih dan siap digunakan untuk analisis lebih lanjut.

---

## 📏 Analisa Jarak & Durasi

| Metric        | Nilai |
|--------------|------|
| Min Distance | 0 km |
| Max Distance | 19.37 km |
| Avg Distance | 5.85 km |
| Min Duration | 0 menit |
| Max Duration | 96 menit |
| Avg Duration | 28 menit |

### Insight
- Mayoritas perjalanan tergolong **jarak pendek–menengah**
- Sistem digunakan sebagai **transportasi urban / jarak dekat**

### Data Anomaly
- Distance = 0 → 1 data  
- Duration = 0 → 47 data  

⚠️ Kemungkinan:
- Error tracking  
- Ride dibatalkan / tidak selesai  

---

## 👥 Analisa Berdasarkan Membership

| Membership | Total Aktivitas | Avg Distance | Avg Duration |
|------------|---------------|--------------|--------------|
| Casual     | 10.676        | 7 km         | 34 menit     |
| Subscriber | 4.324         | 3 km         | 14 menit     |

### Insight
- **Casual User**
  - Jarak lebih jauh
  - Durasi lebih lama
  - Cenderung untuk rekreasi

- **Subscriber User**
  - Jarak pendek
  - Durasi singkat
  - Digunakan untuk aktivitas harian (commuter)

### Kesimpulan
- Subscriber = **core user**
- Casual = **high-value per trip**

---

## ⏰ Peak Hour Analysis

### Jam Terpadat
| Jam | Total Aktivitas |
|-----|----------------|
| 15  | 1617 |
| 16  | 1500 |
| 07  | 1213 |
| 14  | 1204 |

### Insight
- Terdapat 2 peak utama:
  - **Pagi (07:00–08:00)** → jam berangkat kerja
  - **Sore (14:00–16:00)** → jam pulang / aktivitas siang

⚠️ Anomali:
- Jam 19:00 sangat rendah (5 aktivitas)

---

## 📍 Top 10 Station Paling Ramai

Contoh station teratas:
- Jennifer Land St  
- King Harbors St  
- Megan Manors St  
- Harper Well St  

### Insight
- Aktivitas cukup merata antar station
- Tidak ada dominasi ekstrem

---

## ⏱️ Kategori Durasi Perjalanan

| Kategori | Total Aktivitas |
|----------|----------------|
| Short (≤30 menit) | 8.520 |
| Medium (30-60 menit) | 6.040 |
| Long (>60 menit) | 440 |

### Insight
- Mayoritas perjalanan adalah **short trip (~57%)**
- Long trip sangat sedikit (~3%)

### Kesimpulan
Sistem digunakan sebagai:
**Last-mile transportation**

---

## 🔄 Analisa Keseimbangan Station

Contoh:
- Station 8 → +66 (lebih banyak keberangkatan)  
- Station 25 → -66 (lebih banyak kedatangan)  

### Insight
- Terdapat ketidakseimbangan distribusi kendaraan
- Beberapa station:
  - Kekurangan unit
  - Kelebihan unit

### Dampak
- Sulit menemukan kendaraan di station tertentu
- Station penuh saat pengembalian

---

## 🚀 Key Insights

1. Mayoritas penggunaan untuk **perjalanan jarak pendek**  
2. Subscriber adalah **pengguna utama (daily usage)**  
3. Peak hour terjadi pada **jam kerja (pagi & sore)**  
4. Terdapat masalah operasional:
   - **Ketidakseimbangan station**  
5. Ditemukan data anomaly yang perlu validasi  

---

## 💡 Business Recommendations

### 1. Rebalancing Kendaraan
- Redistribusi kendaraan antar station  
- Gunakan prediksi demand  

### 2. Strategi Marketing
- Casual → promo leisure / weekend  
- Subscriber → paket langganan  

### 3. Optimasi Peak Hour
- Tambah unit di jam sibuk  
- Pertimbangkan dynamic pricing  

### 4. Data Quality Improvement
- Investigasi:
  - Duration = 0  
  - Distance = 0  

---

## 🛠️ Tools Used
- SQL (Data Exploration & Analysis)

---