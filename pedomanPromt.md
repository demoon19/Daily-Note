# Pedoman Pengembangan "Daily Note" (Baku — Jangan Diubah Tanpa Diskusi Eksplisit)

Sumber kebenaran tunggal untuk semua sesi pengembangan Daily Note berikutnya. Lampirkan/rujuk file ini di awal prompt setiap kali melanjutkan pengembangan, contoh:
> "Lanjutkan pengembangan Daily Note sesuai DAILY_NOTE_ARSITEKTUR.md dan DAILY_NOTE_PEDOMAN_PROMPT.md. Buatkan repository untuk reminder."

---

## 1. Keputusan yang Sudah Final

| Keputusan | Nilai Final |
|---|---|
| Nama aplikasi / package | Daily Note / `daily_note` |
| State management | Riverpod |
| Local database | Isar |
| Routing | go_router |
| **Filosofi arsitektur** | **Minimalis — bukan Clean Architecture berlapis.** Struktur per fitur: `models/xxx.dart`, `repositories/xxx_repository.dart`, `providers/xxx_provider.dart`, `features/xxx/xxx_screen.dart`. **Tidak ada** pemisahan entity vs model, **tidak ada** usecase-per-action file. |
| CRUD dasar | Digeneralisasi lewat `core/base/base_repository.dart` (generic `create/update/delete/getAll/watchAll`). Repository fitur `extends BaseRepository<T>` dan **hanya** menambahkan method yang benar-benar spesifik. |
| LLM provider | Anthropic Claude, via backend proxy tipis (bukan langsung dari client) |
| Bahasa UI | Bahasa Indonesia |
| Mata uang default | IDR (Rupiah) |

**Prinsip kerja default: minimalis & efisien.** Setiap kali membuat fitur baru, jangan membuat file/folder tambahan kecuali memenuhi salah satu dari 3 syarat di bagian "Aturan menambah file baru" pada `DAILY_NOTE_ARSITEKTUR.md` bagian 3. Kalau ragu antara "buat file baru" vs "tambahkan ke file yang ada" — **defaultnya tambahkan ke file yang ada**, kecuali user secara eksplisit minta dipecah.

---

## 2. Glosarium Istilah (Indonesia ↔ Nama Teknis)

| Istilah Indonesia | Nama di kode |
|---|---|
| Jadwal | `calendar` (`CalendarEvent`, `CalendarRepository`) |
| To-do / Tugas | `todo` (`TodoItem`, `TodoRepository`) |
| Catatan | `notes` (`NoteItem`, `NoteRepository`) |
| Pengeluaran | `expense` (`ExpenseItem`, `ExpenseRepository`) |
| Pengingat | `reminder` (`ReminderItem`, `ReminderRepository`) |
| Ringkasan Harian | `daily_summary` |
| Ringkasan Mingguan | `weekly_summary` |
| Ucapan otomatis | `greeting` |
| Motivasi harian | `motivation` |
| Input suara | `voice_input` |
| Asisten chat AI | `ai_chat` |
| Otak pengklasifikasi input bebas | `orchestrator` (`OrchestratorRepository`, `OrchestratorProvider`) |

**Aturan:** saat user menyebut fitur dengan istilah Indonesia, petakan ke nama di atas. Jangan membuat nama modul baru yang mirip (mis. `catatan/` vs `notes/`).

---

## 3. Aturan Penamaan

- Folder & file: `snake_case.dart`
- Class: `PascalCase`
- Model: nama polos tanpa akhiran (`TodoItem`, bukan `TodoItemModel`/`TodoEntity`)
- Repository: akhiran `Repository` (`TodoRepository`)
- Provider: akhiran `Provider` (`todoProvider`)
- Setiap model wajib punya field: `id`, `createdAt`, `updatedAt`, `origin` (`manual` | `ai_generated`)

---

## 4. Kontrak yang Tidak Boleh Berubah Sepihak

### 4.1 Skema JSON output LLM
Skema di `DAILY_NOTE_ARSITEKTUR.md` bagian 7 adalah kontrak baku antara backend proxy dan app. Field lama tidak boleh dihapus/diganti nama tanpa migration plan.

### 4.2 Enum `IntentType`
```dart
enum IntentType { calendar, todo, note, expense, reminder }
```
Multi-intent selalu berupa **list of IntentType**, bukan enum gabungan baru.

### 4.3 Alur konfirmasi
Setiap hasil ekstraksi AI **wajib** melalui konfirmasi/edit user sebelum tersimpan. Ini keputusan produk, bukan sekadar teknis — jangan dihilangkan demi "menyederhanakan" tanpa persetujuan eksplisit.

### 4.4 Base repository
`BaseRepository<T>` di `core/base/` adalah satu-satunya tempat logic CRUD generik. Repository fitur **dilarang** menulis ulang method `create/update/delete/getAll` versi sendiri — override hanya kalau ada kebutuhan sangat spesifik (dan itu harus disebutkan alasannya di komentar kode).

---

## 5. Template Prompt untuk Sesi Lanjutan

```
Konteks: Proyek Daily Note (Flutter), rujuk DAILY_NOTE_ARSITEKTUR.md + DAILY_NOTE_PEDOMAN_PROMPT.md.
Pendekatan: minimalis — jangan tambah file/layer baru kecuali memang perlu (lihat "Aturan menambah file baru").
Yang ingin dikerjakan sekarang: [nama fitur/file spesifik]
Yang TIDAK boleh diubah: struktur folder, Riverpod, Isar, base repository generik.
Output yang diharapkan: [kode lengkap / hanya 1 file / hanya rencana — sebutkan eksplisit]
```

---

## 6. Checklist Sebelum Menganggap Satu Fitur "Selesai"

- [ ] Model di `models/` sudah punya Isar annotation + `fromJson`/`toJson`
- [ ] Repository `extends BaseRepository<T>`, hanya menambahkan method spesifik (bukan menulis ulang CRUD dasar)
- [ ] Provider Riverpod expose state via `AsyncValue`, memanggil repository langsung (tanpa usecase perantara)
- [ ] Screen di `features/xxx/` — belum dipecah ke widget terpisah kecuali >150 baris atau dipakai ulang
- [ ] Field `origin` (`manual`/`ai_generated`) terisi benar saat data dibuat dari intent AI
- [ ] Ada test untuk repository (logic murni), bukan untuk widget kecuali ada interaksi kompleks

---

## 7. Hal yang Sering Jadi Sumber Kesalahpahaman

1. **Reminder bisa berdiri sendiri ATAU menempel ke Calendar/Todo** — jangan asumsikan selalu ada `linkedTo`.
2. **Voice Input bukan jalur klasifikasi terpisah** — hasil STT masuk ke `OrchestratorProvider` yang sama dengan input teks manual.
3. **AI Chat ≠ Universal Input.** `ai_chat` = percakapan bebas; `orchestrator` = ekstraksi intent terstruktur dari kalimat aktivitas. System prompt beda, jangan digabung.
4. **Ringkasan Harian/Mingguan tidak melakukan intent classification** — murni generation dari data yang sudah ada di Isar.
5. Tanggal/waktu relatif ("besok", "habis itu") diresolusi ke tanggal absolut **oleh backend/LLM** menggunakan timestamp+timezone user sebagai konteks — bukan diresolusi di client dengan regex.
6. **Jangan buat layer/usecase/abstraksi baru "untuk jaga-jaga"** — kalau butuh sesuatu yang belum ada di dokumen ini, tanyakan dulu ke user sebelum menambah kompleksitas, karena prinsip proyek ini adalah minimalis.