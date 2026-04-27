# Offline Functionality & Security (Q&A)


**1. How would you queue document uploads when offline?**
Uploads are saved in a local queue (using Hive, our local database). Each upload is stored with its file path, type, and status. When the app detects internet again, it uploads the oldest file first. If an upload fails, it retries a few times, then lets the user tap to retry. If the upload was interrupted, we’d try to resume from where it left off (using file chunks if supported). In plain terms: files wait in line until you’re back online, and the app tries to finish them for you.


**2. How would you handle task sync conflicts?**
If two people change the same task (one offline, one online), the app checks for differences when syncing. If there’s a conflict, it shows both versions and asks the user which to keep, or tries to merge simple changes (like comments). Technically, this is called “conflict resolution.” In plain terms: if two people change the same thing, the app helps you pick the right version.


**3. What works offline, and what needs a connection?**
You can always view and edit tasks and documents offline—everything is saved locally. Uploading documents and getting live status updates need internet. If you’re offline, uploads just wait and status updates pause, but you can keep working. In plain terms: the app works fine without internet, but some things (like sending files or getting updates) need a connection.

**Security**

**1. How would you encrypt documents?**
We’d use strong encryption (like AES) for files on the device, and HTTPS for sending files over the internet. Flutter has packages like `encrypt` and built-in HTTPS support.

**2. How would you manage keys?**
We’d store keys in the phone’s secure storage (Keychain for iOS, Keystore for Android) so only the app can use them.

**3. How would you do an audit trail?**
We’d log every important action (like upload, verify, delete) with who did it and when. Locally, this would be a list in Hive; with a server, we’d send logs to the backend for safe keeping.


# ARCHITECTURE SUMMARY

**State Management:**
We used Riverpod because it’s simple, testable, and works well for async state. Each feature (tasks, documents) has its own controller and state — they don’t share state except for app-wide things like theme.

**Dependency Injection:**
All services (like storage, reminders) are registered in `core/constant/providers.dart` and provided app-wide. Features use these via Riverpod, so there’s no tight coupling.

**Data Layer:**
We used Hive for local storage because it’s fast and easy to set up. Each feature has its own repository. Data flows: UI → controller → repository → storage → UI.

**Project Structure:**
Folders are by feature: `features/tasks/`, `features/documents/`, plus `core/` for shared stuff and `shared/` for widgets. This makes it easy for a team to work in parallel.

**Seams/Boundaries:**
Repositories separate persistence from logic. Controllers separate logic from UI. Each feature is self-contained.

**Offline & Sync:**


Everything is local only—there’s no server or real sync yet. You can view and edit tasks/documents offline. Uploads and status are just mocked for demo.

**Security (Production):**
Right now, security is just what Hive provides for local data. If we add a server, we’d encrypt files, use secure key storage, and keep an audit trail.
