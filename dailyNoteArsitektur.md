# Daily Note — Dokumen Arsitektur Aplikasi (Versi Minimalis)

> AI Personal Assistant berbasis Flutter yang memahami bahasa natural dan otomatis mengklasifikasikan input pengguna ke fitur yang tepat (Jadwal, To-do, Catatan, Pengeluaran, Reminder), termasuk input multi-intent dalam satu kalimat.

**Filosofi arsitektur di dokumen ini:** dibuat seolah dikerjakan 1 senior developer untuk 1 aplikasi skala menengah — bukan tim besar dengan banyak lapisan abstraksi. Prinsipnya: **buat file/layer baru hanya kalau ada alasan konkret** (dipakai ulang, butuh testing terisolasi, atau logic-nya benar-benar beda concern), bukan karena "pola bilang harus begitu". Boilerplate CRUD, validasi, dan pemanggilan LLM digeneralisasi lewat base class, bukan ditulis ulang di tiap fitur.

---

## 1. Ringkasan Konsep

Prinsip inti: **tidak ada menu pilihan di awal**. Pengguna cukup mengetik/bicara bebas. `OrchestratorRepository` memanggil LLM, LLM mengembalikan JSON berisi satu/lebih intent, lalu setiap intent didistribusikan ke repository fitur terkait — **setelah dikonfirmasi oleh user**.

Contoh:

```
Input: "Besok jam 9 meeting dengan dosen, habis itu beli bensin 100 ribu."

Output LLM (JSON):
{
  "intents": [
    { "type": "calendar", "title": "Meeting dengan dosen", "date": "2026-07-16", "time": "09:00" },
    { "type": "expense", "title": "Bensin", "amount": 100000, "category": "transport", "date": "2026-07-16" },
    { "type": "reminder", "linked_to": "calendar:0", "title": "Reminder meeting dengan dosen", "trigger_offset_minutes": 30 }
  ]
}
```

`linked_to: "calendar:0"` merujuk ke index intent calendar dalam batch yang sama (di-resolve saat dispatch, karena event belum punya id database).

---

## 2. Tech Stack

| Layer | Pilihan | Alasan |
|---|---|---|
| Framework | Flutter (Dart) | Sesuai permintaan |
| State Management | **Riverpod** | Ringan, testable, tanpa BuildContext |
| Local Database | **Isar** | Cepat, schema-as-Dart-class (cocok untuk model minimalis) |
| LLM | Anthropic Claude, via backend proxy tipis | API key tidak boleh ada di client |
| Voice Input | `speech_to_text` | Hasil teks masuk ke pipeline input yang sama dengan teks manual |
| Notifikasi | `flutter_local_notifications` + `timezone` | Reminder & jadwal |
| Networking | `dio` | 1 client dipakai bersama untuk LLM & (jika ada) API lain |
| Routing | `go_router` | Deep-link dari notifikasi ke detail item |

> Tidak memakai `freezed`/`usecase per action`/dependency injection framework terpisah — untuk skala aplikasi ini, class model biasa + constructor + `fromJson/toJson` manual sudah cukup dan lebih sedikit generated file yang perlu di-maintain.

---

## 3. Struktur Root Proyek (Minimalis, Flat per Concern)

```
daily_note/
├── lib/
│   ├── main.dart
│   ├── app.dart                        # MaterialApp.router, tema
│   │
│   ├── core/
│   │   ├── database/
│   │   │   └── isar_service.dart       # init Isar, expose instance ke semua repository
│   │   ├── llm/
│   │   │   ├── llm_client.dart         # 1 class: kirim prompt ke backend proxy, terima JSON
│   │   │   └── intent_types.dart       # enum IntentType {calendar, todo, note, expense, reminder}
│   │   ├── base/
│   │   │   └── base_repository.dart    # 🔑 generic CRUD (create/update/delete/getAll/watch) untuk semua Isar collection
│   │   ├── router/
│   │   │   └── app_router.dart
│   │   ├── theme/
│   │   │   └── app_theme.dart
│   │   └── utils/
│   │       ├── date_time_helper.dart
│   │       └── currency_formatter.dart
│   │
│   ├── models/                         # 1 file = 1 fitur. Isar schema + fromJson/toJson jadi satu, TIDAK dipisah entity vs model
│   │   ├── calendar_event.dart
│   │   ├── todo_item.dart
│   │   ├── note_item.dart
│   │   ├── expense_item.dart
│   │   ├── reminder_item.dart
│   │   └── intent_result.dart          # model hasil parsing JSON dari LLM (dipakai ai_orchestrator)
│   │
│   ├── repositories/                   # 1 file = 1 fitur. extends BaseRepository, tambahkan method spesifik saja
│   │   ├── calendar_repository.dart
│   │   ├── todo_repository.dart
│   │   ├── note_repository.dart
│   │   ├── expense_repository.dart     # + method getSummaryByCategory()
│   │   ├── reminder_repository.dart    # + method scheduleNotification()
│   │   └── orchestrator_repository.dart # panggil llm_client, lalu dispatch ke repo lain di atas
│   │
│   ├── providers/                      # Riverpod. 1 file = 1 fitur. Provider bicara langsung ke repository (tanpa usecase perantara)
│   │   ├── calendar_provider.dart
│   │   ├── todo_provider.dart
│   │   ├── note_provider.dart
│   │   ├── expense_provider.dart
│   │   ├── reminder_provider.dart
│   │   └── orchestrator_provider.dart
│   │
│   ├── features/                       # UI SAJA. Flat — pecah ke widgets/ hanya kalau screen-nya memang butuh >1 widget custom
│   │   ├── home/
│   │   │   └── home_screen.dart        # greeting + motivation + universal input + ringkasan singkat
│   │   ├── universal_input/
│   │   │   ├── universal_input_screen.dart
│   │   │   └── intent_confirmation_card.dart   # widget konfirmasi hasil AI, cukup 1 file
│   │   ├── calendar/
│   │   │   └── calendar_screen.dart
│   │   ├── todo/
│   │   │   └── todo_screen.dart
│   │   ├── notes/
│   │   │   └── notes_screen.dart
│   │   ├── expense/
│   │   │   ├── expense_screen.dart
│   │   │   └── expense_pie_chart.dart
│   │   ├── reminder/
│   │   │   └── reminder_screen.dart
│   │   ├── ai_chat/
│   │   │   └── ai_chat_screen.dart
│   │   ├── daily_summary/
│   │   │   └── daily_summary_screen.dart
│   │   └── weekly_summary/
│   │       └── weekly_summary_screen.dart
│   │
│   └── shared_widgets/                 # widget reusable lintas fitur (button, empty state, dsb) — dibuat HANYA setelah dipakai ≥2 tempat
│
├── test/
│   ├── repositories/                   # test paling penting: repository (logic murni, tanpa Flutter)
│   └── core/
├── pubspec.yaml
└── analysis_options.yaml
```

### Aturan menambah file baru
Tambahkan file/folder baru hanya jika salah satu dari ini benar:
1. Widget dipakai ulang di ≥2 tempat → pindah ke `shared_widgets/`.
2. Sebuah screen sudah >150 baris atau logic-nya beda concern → baru dipecah jadi widget terpisah dalam folder fitur yang sama.
3. Ada logic yang perlu di-test terisolasi tanpa Flutter → taruh di `repositories/` (bukan di widget).

Kalau tidak memenuhi salah satu di atas, **jangan buat file baru** — tulis dalam file yang sudah ada.

---

## 4. Contoh Konkret: Generic Base Repository

Ini kunci dari pendekatan minimalis — CRUD dasar ditulis **1 kali**, semua fitur tinggal `extends`:

```dart
// core/base/base_repository.dart
import 'package:isar/isar.dart';

abstract class BaseRepository<T> {
  final Isar isar;
  BaseRepository(this.isar);

  IsarCollection<T> get collection;

  Future<int> create(T item) => isar.writeTxn(() => collection.put(item));
  Future<int> update(T item) => isar.writeTxn(() => collection.put(item));
  Future<bool> delete(int id) => isar.writeTxn(() => collection.delete(id));
  Future<List<T>> getAll() => collection.where().findAll();
  Stream<List<T>> watchAll() => collection.where().watch(fireImmediately: true);
}
```

```dart
// repositories/todo_repository.dart
import 'package:isar/isar.dart';
import '../core/base/base_repository.dart';
import '../models/todo_item.dart';

class TodoRepository extends BaseRepository<TodoItem> {
  TodoRepository(super.isar);

  @override
  IsarCollection<TodoItem> get collection => isar.todoItems;

  // Hanya method yang benar-benar spesifik untuk Todo yang ditambahkan di sini
  Future<void> toggleDone(TodoItem item) {
    item.isDone = !item.isDone;
    return isar.writeTxn(() => collection.put(item));
  }
}
```

Semua repository lain (`CalendarRepository`, `NoteRepository`, `ExpenseRepository`, `ReminderRepository`) mengikuti pola yang sama persis: `extends BaseRepository<T>`, override `collection`, tambah method spesifik seperlunya saja.

---

## 5. Alur Data Intent Classification (End-to-End)

```
[User ketik/bicara]
      │
      ▼
UniversalInputScreen ── teks mentah + timestamp lokal + timezone
      │
      ▼
OrchestratorProvider.classify(text)
      │
      ▼
OrchestratorRepository ──► LlmClient ──► Backend Proxy ──► Claude API
      │  (JSON terparsir → List<IntentResult>)
      ▼
IntentConfirmationCard  ← user bisa edit/hapus sebelum konfirmasi
      │  (setelah user tekan "Simpan")
      ▼
OrchestratorRepository.dispatch(intents)
      ├──► CalendarRepository.create()
      ├──► ExpenseRepository.create()
      ├──► ReminderRepository.create(linkedTo: eventId)
      ├──► TodoRepository.create()
      └──► NoteRepository.create()
```

Tidak ada lapisan "usecase" terpisah di tengah — `OrchestratorRepository` sendiri yang berperan sebagai orchestrator karena memang itu satu-satunya tanggung jawabnya. Menambah lapisan usecase di sini hanya menambah indirection tanpa manfaat nyata untuk skala aplikasi ini.

---

## 6. Skema Data per Fitur (ringkas)

| Fitur | Model | Field kunci |
|---|---|---|
| Calendar | `CalendarEvent` | id, title, date, startTime, endTime?, location? |
| Todo | `TodoItem` | id, title, dueDate?, isDone, priority |
| Notes | `NoteItem` | id, title, content, tags[] |
| Expense | `ExpenseItem` | id, title, amount, category, date |
| Reminder | `ReminderItem` | id, title, triggerAt, linkedType?, linkedId? |

Semua model punya `id`, `createdAt`, `updatedAt`, `origin` (`manual` | `ai_generated`).

---

## 7. Kontrak JSON LLM

```json
{
  "intents": [
    {
      "type": "calendar | todo | note | expense | reminder",
      "title": "string",
      "date": "YYYY-MM-DD atau null",
      "time": "HH:mm atau null",
      "amount": "number atau null (khusus expense)",
      "category": "string atau null (khusus expense)",
      "due_date": "YYYY-MM-DD atau null (khusus todo)",
      "trigger_offset_minutes": "number atau null (khusus reminder)",
      "linked_to": "string atau null, format 'type:index' merujuk intent lain di batch yang sama",
      "confidence": "number 0-1"
    }
  ],
  "clarification_needed": "string atau null — kalau LLM ragu, minta klarifikasi, JANGAN menebak"
}
```

---

## 8. Ringkasan Harian & Mingguan

Tidak butuh intent classification — ini generation biasa: query lokal (Isar) untuk rentang tanggal terkait → kirim data terstruktur ke LLM dengan prompt ringkas → cache hasilnya secara lokal.

---

## 9. Kebutuhan Non-Fungsional

- **Offline-first**: Calendar/Todo/Notes/Expense harus tetap jalan tanpa internet. Hanya AI orchestrator & summary generation yang butuh koneksi.
- **Privacy**: teks mentah dikirim ke LLM — perlu disclosure di onboarding.
- **Editable AI output**: user selalu bisa koreksi sebelum tersimpan permanen.
- **Timezone-aware**: pakai package `timezone` untuk semua reminder/notifikasi.