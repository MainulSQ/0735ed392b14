# Project Development Notes

## Architecture & Structure
- Separated validation, routing, and database access clearly
- Kept analytics logic in a pure service layer (no DB, no Express)

## Validation & Data Quality
- Used Zod for strict payload validation
- Rejected future timestamps (with small tolerance) to protect real-time integrity
- Did not auto-fix invalid data — invalid data is rejected, not guessed

## Database & Performance
- Used SQLite with automatic init on startup
- Used prepared statements for inserts and reads (safety + performance)
- Added indexes for `device_id` + `timestamp` for efficient queries

## API Design
- GET endpoints return 200 + empty array, not errors, when no data exists
- Query params (`limit`, `device_id`) are validated and limits are capped
- POST and GET are treated as independent HTTP methods

## Debugging & Problem Solving
- Used temporary debug routes to isolate Express routing issues
- Verified router mounting vs route registration (method + path)
- Removed all debug code after confirming the fix
- Isolated environment issues (PowerShell, npm) from backend logic

## Engineering Mindset
- Prioritized correctness and clarity over shortcuts
- Debugged by narrowing scope, not random changes
- Used AI as a reasoning partner, not a code generator

---

## Key Decisions

### Why SQLite?
- Simple, file-based
- No external dependencies
- Perfect for this scale
- Easy to backup and migrate

### Why Zod?
- Runtime validation
- Clear error messages
- TypeScript-friendly (even in JS projects)
- Composable schemas

### Why Prepared Statements?
- SQL injection protection
- Performance (query plan reuse)
- Cleaner code

---

## Lessons Learned

1. **Validation is not optional** - Better to reject bad data than store it
2. **Debug systematically** - Isolate variables, don't change multiple things
3. **Clean architecture pays off** - Easy to test, easy to modify
4. **Empty results ≠ errors** - HTTP 200 with `[]` is semantically correct
5. **AI collaboration** - Best when used for reasoning, not copy-paste

---

## Future Considerations

- [ ] Add request rate limiting
- [ ] Implement data retention policy
- [ ] Add metrics/monitoring endpoint
- [ ] Consider migration to PostgreSQL if scale requires
- [ ] Add authentication/authorization layer
- [ ] Implement backup strategy for SQLite file

---

## Tech Stack

**Backend:**
- Node.js + Express
- SQLite3 (better-sqlite3)
- Zod for validation

**Principles:**
- Clean separation of concerns
- Data integrity over convenience
- Explicit over implicit
- Testable, maintainable code

**Api Client:**
- “I centralized networking config in ApiClient so data sources can reuse one Dio instance and keep the rest of the app independent from HTTP setup.” @D:\Projects\New folder\flutter_app\lib\core\network\api_client.dart

**Vital Model** 
- “The model matches backend JSON and handles serialization; the domain entity stays clean and app-focused.” @data/models/vital_model.dart

**Vital DataSources**
- “RemoteDataSource isolates API calls so the repository can switch sources later without affecting business logic.” @data/datasources/vitals_remote_datasource.dart

**Vital Entity**
- “Entities represent business data in a framework-agnostic way; they don’t know about Dio, JSON, or SQLite.” @domain/entities/vital_entity.dart

**Vital Repositories**
- “The presentation layer depends on a repository contract so the data source can change without touching UI state management.” @domain/repositories/vitals_repository.dart


**✅ If interviewer asks “Explain Clean Architecture here”**
- “I separated the code into Presentation, Domain, and Data layers. Presentation contains Cubit and UI, Domain contains entities and repository contracts, and Data contains API models, remote data source, and repository implementation. This keeps UI independent from networking and makes the core logic testable.”

**✅ If interviewer asks “Explain how POST works”**
- “UI triggers submit(), Cubit emits loading, calls repository, repository converts entity to API model and sends it via remote data source using Dio. On success Cubit emits success; on failure it emits an error state.”
# Clean Architecture Key Concepts

## Entity vs Model

**Entity** is domain/business representation.  
**Model** is DTO (Data Transfer Object) for API JSON.

If the API changes, I update the model/datasource mapping so UI and business logic remain stable.

---

## Cubit depends on Repository

**Cubit** is presentation logic.  
It depends on a **repository interface** to stay independent of Dio/networking and to be easily testable with fakes.

---

## RepositoryImpl Role

**RepositoryImpl** bridges domain and data:
- It maps **Entity → Model**
- Delegates to the datasource for the actual API call

---

## Visual Flow
```
UI/Cubit → Repository (interface) → RepositoryImpl → DataSource → API
   ↓            ↓                        ↓              ↓
Entity       Entity                  Model          JSON
(domain)     (contract)              (DTO)       (API format)
```

---

## Why This Matters

- **Entity** = Clean business objects (DateTime, enums, no JSON knowledge)
- **Model** = Dirty JSON handling (fromJson, toJson, snake_case)
- **Repository Interface** = Contract (what, not how)
- **RepositoryImpl** = Implementation (how)
- **DataSource** = Actual HTTP calls

### Benefits:
1. ✅ API changes → only update Model + DataSource
2. ✅ Business logic stays clean and testable
3. ✅ Easy to swap implementations (API → Local DB)
4. ✅ UI doesn't know about HTTP, JSON, or Dio

### 1️⃣ Repository gives Cubit what…?

Repository gives Cubit only the data and operations the UI needs, without exposing where or how the data is fetched.

---

### 2️⃣ Entity is stable because…?

Entity is stable because it represents core business rules, which should not change when APIs, databases, or frameworks change.

---

### 3️⃣ Backend changes are isolated in…?

Backend changes are isolated in the data layer, specifically in the remote data source and model mapping.
