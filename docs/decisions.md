# VinylStack — Technical Decisions

**Project:** Lab 2 & Final Project  
**Decision Owner:** Zhandarbek Mereke  
**Student ID:** 23B030354

| ID | Selected Decision | Rejected Alternative | Reason | Owner |
|---|---|---|---|---|
| D01 | Feature-based architecture | Single folder architecture | Better separation of responsibilities | Mereke |
| D02 | MusicBrainz API | Hardcoded music catalogue | Access to real music metadata | Mereke |
| D03 | MockAPI | Firebase | Simple REST-based CRUD operations | Mereke |
| D04 | Provider and ChangeNotifier | Global mutable state | Predictable state management | Mereke |
| D05 | Centralized ApiClient | HTTP requests inside widgets | Consistent network handling | Mereke |
| D06 | Sealed API exceptions | Generic exceptions | Type-safe error handling | Mereke |
| D07 | Secure Storage | SharedPreferences for tokens | More secure session storage | Mereke |
| D08 | SharedPreferences | Database for simple settings | Lightweight local persistence | Mereke |
| D09 | JSON file cache on Android | Network-only catalogue | Offline catalogue availability | Mereke |
| D10 | Fake repositories | Live API in automated tests | Deterministic offline testing | Mereke |
| D11 | Debounced server search | Request on every keystroke | Reduced API requests | Mereke |
| D12 | Join by release ID | Join by album title | Accurate matching of releases | Mereke |
| D13 | Server-confirmed CRUD | Optimistic offline updates | Avoid misleading collection changes | Mereke |
| D14 | Adaptive grid and list layouts | Fixed screen layout | Better accessibility and responsiveness | Mereke |
| D15 | Cover Art Archive with placeholders | Mandatory remote artwork | Graceful handling of unavailable covers | Mereke |

## Summary

These decisions support maintainability, reliability, testability, accessibility and a consistent user experience in VinylStack.