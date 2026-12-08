# ERP Core

Backend API untuk sistem ERP. Saat ini berisi modul master data: kategori, satuan, dan produk.

## Teknologi

- Ruby 4.0.9
- Rails 8.1 (mode API)
- PostgreSQL
- Minitest untuk testing
- Swagger UI (OpenAPI 3) untuk dokumentasi API

## Persiapan

### 1. Install dependency

```bash
bundle install
```

### 2. Atur koneksi database

Salin file contoh konfigurasi:

```bash
cp .env.example .env
```

Lalu isi `.env` sesuai PostgreSQL lokal:

| Variabel | Keterangan | Default |
|---|---|---|
| `DB_HOST` | Alamat server PostgreSQL | `localhost` |
| `DB_PORT` | Port PostgreSQL | `5432` |
| `DB_NAME` | Nama database development | `erp_core_development` |
| `DB_TEST_NAME` | Nama database test (harus berbeda dari `DB_NAME`) | `erp_core_test` |
| `DB_USERNAME` | User PostgreSQL | `postgres` |
| `DB_PASSWORD` | Password user PostgreSQL | - |

File `.env` tidak ikut masuk git.

### 3. Buat database

```bash
bin/rails db:create db:migrate db:seed
```

`db:seed` mengisi data contoh (satuan, kategori, dan produk).

## Menjalankan aplikasi

```bash
bin/rails server
```

Aplikasi berjalan di http://localhost:3000. Untuk memakai port lain, jalankan `bin/rails server -p 4000`.

## Dokumentasi API

Buka **http://localhost:3000/api-docs** setelah server berjalan. Halaman Swagger ini bisa langsung dipakai untuk mencoba endpoint lewat tombol "Try it out".

Spesifikasi OpenAPI ada di `public/api-docs/openapi.yaml`. Setiap kali menambah atau mengubah endpoint, perbarui file tersebut. Test `test/integration/api_docs_test.rb` akan gagal jika ada route yang belum terdokumentasi.

## Endpoint

Semua endpoint diawali `/api/v1`.

| Method | Path | Keterangan |
|---|---|---|
| `GET` | `/categories` | Daftar kategori |
| `POST` | `/categories` | Tambah kategori |
| `GET` | `/categories/:id` | Detail kategori |
| `PATCH` / `PUT` | `/categories/:id` | Ubah kategori |
| `DELETE` | `/categories/:id` | Hapus kategori |
| `GET` | `/units` | Daftar satuan |
| `POST` | `/units` | Tambah satuan |
| `GET` | `/units/:id` | Detail satuan |
| `PATCH` / `PUT` | `/units/:id` | Ubah satuan |
| `DELETE` | `/units/:id` | Hapus satuan |
| `GET` | `/products` | Daftar produk |
| `POST` | `/products` | Tambah produk |
| `GET` | `/products/:id` | Detail produk |
| `PATCH` / `PUT` | `/products/:id` | Ubah produk |
| `DELETE` | `/products/:id` | Hapus produk |

Parameter query pada endpoint daftar:

- `page`, `per_page`: pagination (default 25, maksimal 100 per halaman)
- `q`: pencarian (produk: nama, SKU, atau barcode)
- `category_id`, `unit_id`, `active`: filter khusus produk

Contoh request:

```bash
curl -X POST http://localhost:3000/api/v1/products \
  -H "Content-Type: application/json" \
  -d '{"product":{"sku":"ATK-001","name":"Pulpen Hitam","category_id":1,"unit_id":1,"selling_price":2500,"tax_rate":11}}'
```

Format respons:

```json
{ "data": { ... } }
{ "data": [ ... ], "meta": { "page": 1, "per_page": 25, "total": 3 } }
{ "errors": { "sku": ["Sku can't be blank"] } }
{ "error": "Data tidak ditemukan", "detail": "..." }
```

| Status | Arti |
|---|---|
| `200` | Berhasil |
| `201` | Data berhasil dibuat |
| `204` | Data berhasil dihapus |
| `400` | Parameter tidak lengkap |
| `404` | Data tidak ditemukan |
| `422` | Validasi gagal, atau data masih dipakai sehingga tidak bisa dihapus |

## Aturan data

- SKU wajib, unik, dan otomatis disimpan dalam huruf besar.
- Barcode boleh kosong. Jika diisi, harus unik.
- Harga jual tidak boleh negatif. Pajak (`tax_rate`) bernilai 0-100.
- Kategori dan satuan tidak bisa dihapus selama masih dipakai produk.

## Testing

```bash
bin/rails test
```

Test memakai database `DB_TEST_NAME`, yang dikosongkan ulang setiap test dijalankan.

Pemeriksaan gaya kode dan keamanan:

```bash
bin/rubocop
bin/brakeman
```

## Struktur folder penting

```
app/
  controllers/api/v1/   Controller API
  models/               Model dan validasi
config/
  routes.rb             Daftar route
  database.yml          Koneksi database (membaca .env)
db/
  migrate/              Migration tabel
  seeds.rb              Data contoh
public/api-docs/        Swagger UI dan openapi.yaml
test/
  fixtures/             Data untuk test
  models/               Unit test model
  controllers/api/v1/   Test endpoint API
  integration/          Test dokumentasi API
```
