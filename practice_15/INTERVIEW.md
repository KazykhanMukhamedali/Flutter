# Practice 15 — Interview Day

This is a reconstructed junior interview question bank because the lecture slides were not provided. Questions 10 and 14 follow the topics explicitly identified in the assignment. Code references refer to the Users application from Practices 11–14.

## 20 questions

### 1. What is Flutter?
Flutter is a framework for building cross-platform applications. In `lib/main.dart`, I use Flutter to create the Users application. Flutter builds interfaces from widgets and renders them using its own rendering engine.

### 2. StatelessWidget vs StatefulWidget?
A StatelessWidget has no mutable State object, while a StatefulWidget has one. In `profile_screen.dart`, state is needed to manage the selected avatar. A StatefulWidget itself is immutable, but its State can change and request a rebuild.

### 3. What is BuildContext?
BuildContext identifies a widget's location in the widget tree. In `settings_screen.dart`, it provides access to models and navigation. The available providers depend on the ancestors of that context.

### 4. What is setState?
setState tells Flutter that local widget state has changed. In `profile_screen.dart`, it can update the displayed avatar. After an asynchronous operation, mounted must be checked before updating State.

### 5. What are Future and async/await?
A Future represents a result that may become available later. In `api_client.dart`, asynchronous methods wait for HTTP responses. Await suspends the asynchronous function without blocking the UI isolate.

### 6. What is REST?
REST is an architectural style for communicating with resources through a uniform interface. In `user_repository.dart`, I access users through HTTP requests. GET retrieves resources, while POST can submit a new resource.

### 7. How do you handle API errors?
API error handling converts network and response failures into meaningful application errors. In `api_client.dart` and `api_exception.dart`, failures are represented by typed exceptions. A sealed exception hierarchy helps distinguish error cases consistently.

### 8. What is a repository?
A repository provides an abstraction for accessing application data. In `user_repository.dart`, the Users model depends on a repository interface. This allows a fake implementation to replace the real HTTP implementation during testing.

### 9. What is ChangeNotifier?
ChangeNotifier is a class that notifies registered listeners when state changes. In `users_model.dart`, it supports updates to the user list and loading state. Calling notifyListeners lets listening widgets rebuild without manually passing callbacks through every screen.

### 10. What is the difference between watch, read and select?
Watch subscribes to changes, read retrieves a value without subscribing, and select subscribes to a selected part of a value. In `warmups/counter_app/lib/main.dart`, watch displays the count and read handles button actions. Select can reduce unnecessary rebuilds when unrelated model properties change.

### 11. What is dependency injection?
Dependency injection means supplying dependencies from outside a class. In `users_model.dart`, the repository is provided through the constructor. This makes the model easier to test without real network requests.

### 12. What is offline caching?
Offline caching stores data locally so it can be used when the network is unavailable. In `users_cache.dart`, user data is saved to a local file. Cached data may be stale, so the UI should distinguish it from fresh server data.

### 13. SharedPreferences vs secure storage?
SharedPreferences stores ordinary settings, while secure storage is intended for sensitive values. In `settings_model.dart` I store preferences, and in `secure_store.dart` I store the token. Secure storage uses platform-specific protection rather than treating a token as an ordinary preference.

### 14. Why can JSON int vs double cause errors?
JSON numbers decoded by Dart can have an int or double runtime type. In `user.dart`, geographic coordinates need conversion to the model's numeric type, and the API also supplies coordinates as strings. For numeric JSON values, casting to num and calling toDouble handles both int and double, while strings require parsing.

### 15. How do Flutter forms work?
A Form groups fields and validates their input. In `warmups/form_validation_app/lib/main.dart`, the form uses validators and a form key. Controllers should be created once and disposed when the owning State is removed.

### 16. What are unit and widget tests?
Unit tests check isolated logic, while widget tests check widget behavior in a test environment. In `test/features/users/`, the Users application has tests for models, repositories and UI behavior. Fake dependencies make tests deterministic and avoid relying on a live API.

### 17. What is a fake repository?
A fake repository is a working substitute for a real data source. In `warmups/fake_repository_app/lib/main.dart`, it supports testing data, empty and failure states. Constructor injection allows the same model to use different repository implementations.

### 18. What is dart-define?
Dart defines supply compile-time configuration values. In `lib/core/env.dart`, they configure the API host, environment and fake mode. Changing a compile-time value requires a new build or run with the corresponding configuration.

### 19. What is the difference between debug and release?
Debug mode supports development tools, while release mode is optimized for distribution. In `settings_screen.dart`, the About feature exposes application build information. Android release signing also establishes the signing identity required for compatible updates.

### 20. What are APK, AAB and obfuscation?
An APK is an installable Android package, an AAB is a publishing bundle, and obfuscation makes compiled Dart identifiers harder to interpret. In `android/app/build.gradle.kts` and `pubspec.yaml`, the Users project configures its Android identity and version. Split debug symbols must be retained to interpret obfuscated stack traces.

## Three stories — rehearsal drafts

### Bug story
During Practice 12, the Android build failed because a permission dependency required a newer SDK. My first step was to inspect the build configuration rather than assume the Dart UI was broken. The Gradle output identified the incompatible dependency requirement. I used a compatible permission_handler version and rebuilt successfully. My habit now is to read the first actionable build error and check dependency compatibility before changing unrelated code.

### Design decision
I used a repository interface and Provider with ChangeNotifier to separate data access, state and UI. An alternative was to make HTTP requests directly inside widgets and manage everything with setState. That would have made isolated testing and fake data harder, especially across multiple screens. The repository approach adds some files but makes the dependencies explicit and the state reusable.

### What I would change
I would introduce the fake repository and automated tests earlier. This would let me build and verify loading, error and empty states before connecting the real API. I would also check Android dependency compatibility before adding packages.

## Rehearsal record

- Questions exceeding 40 seconds: pending actual rehearsal.
- Lecture comparison: unavailable until slides are provided.
- Five recorded answers and two improvements: pending.
- Verify file references and personalize the stories before submission.
