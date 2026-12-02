
# Practice 11 — REST API Integration

## Level 1 — API Exploration

### API Information

- API: JSONPlaceholder
- Base URL: https://jsonplaceholder.typicode.com
- Tool: cURL
- Data format: JSON
- Testing date: November 30, 2026

### 1. HTTP Request Results

| Method | Endpoint | Status Code | Content-Type | Response |
|---|---|---|---|---|
| GET | /users | 200 OK | application/json; charset=utf-8 | Array of 10 users |
| GET | /users/1 | 200 OK | application/json; charset=utf-8 | Single user object |
| GET | /users/999 | 404 Not Found | application/json; charset=utf-8 | Empty object {} |
| GET | /users?id=3 | 200 OK | application/json; charset=utf-8 | Array with one user |
| POST | /users | 201 Created | application/json; charset=utf-8 | New user with ID 11 |

### 2. POST Request

Request body:

```json
{
  "name": "Alex Smith",
  "username": "alexsmith",
  "email": "alex@example.com"
}
```

Response body:

```json
{
  "name": "Alex Smith",
  "username": "alexsmith",
  "email": "alex@example.com",
  "id": 11
}
```

The server returned status 201 Created and assigned ID 11.
JSONPlaceholder simulates resource creation without permanently
saving the new user.

### 3. User Data Structure

| Field | JSON Type | Dart Type | Nullable |
|---|---|---|---|
| id | number | int | No |
| name | string | String | No |
| username | string | String | No |
| email | string | String | No |
| phone | string | String | No |
| website | string | String? | Yes |
| address | object | Address | No |
| company | object | Record | No |

### 4. Address Data Structure

| Field | JSON Type | Dart Type | Nullable |
|---|---|---|---|
| street | string | String | No |
| suite | string | String | No |
| city | string | String | No |
| zipcode | string | String | No |
| geo | object | Geo | No |

### 5. Geo Data Structure

| Field | JSON Type | Dart Type | Nullable |
|---|---|---|---|
| lat | string | double | No |
| lng | string | double | No |

Latitude and longitude are returned as strings.
They must be converted to double using double.parse().

### 6. Company Data Structure

| Field | JSON Type | Dart Type | Nullable |
|---|---|---|---|
| name | string | String | No |
| catchPhrase | string | String | No |
| bs | string | String | No |

The company name and catchPhrase will be represented
using a Dart named record.

### 7. Main Observations

- GET /users returns a JSON array containing 10 users.
- GET /users/1 returns a single JSON object.
- GET /users/999 returns status 404 and an empty object.
- Query parameters can be used to filter users.
- POST /users returns status 201 and a generated ID.
- Address, geo, and company are nested JSON objects.
- Geographic coordinates require type conversion.
- The website field will be nullable according to the model requirements.
- All five API requests were tested successfully.


## Level 2 — Dart Data Models

### Implemented Models

- User
- Address
- Geo
- Company represented as a Dart named record

All models use final fields, const constructors,
fromJson(), and toJson() methods.

### Model Testing Results

| Test | Result |
|---|---|
| JSON deserialization | Passed |
| JSON serialization | Passed |
| Nested object parsing | Passed |
| Coordinate conversion | Passed |
| Phone digits getter | Passed |
| Round-trip equality | true |
| JSON equality | true |
| Invalid latitude type | Expected TypeError |
| Invalid ID type | Expected TypeError |
| Flutter analyze | No issues found |

### Error Analysis

Latitude and longitude are returned as strings.
Direct casting from String to double causes a TypeError.
The correct solution is double.parse().

The user ID must be an integer.
Passing a String instead of an int causes a TypeError.

Both errors were successfully caught using try-catch.

All model tests completed successfully on Android Emulator.


## Level 3 — API Client and Repository

### Architecture

The networking layer consists of:

- ApiException
- ApiClient
- UserRepository

ApiClient uses dependency injection through http.Client.
All URLs are constructed using Uri.https().
The request timeout is set to 10 seconds.

### Runtime Test Results

| Request | Status | Duration | Result |
|---|---|---|---|
| GET /users | 200 | 859 ms | 10 users |
| GET /users/1 | 200 | 64 ms | Leanne Graham |
| GET /users/999 | 404 | 271 ms | NotFoundException |
| POST /users | 201 | 632 ms | Created user ID 11 |

### Exception Handling

- NoConnectionException
- ServerException
- NotFoundException
- UnauthorizedException
- BadResponseException

The repository converts JSON responses into typed User objects.
TypeError and FormatException are converted into
BadResponseException.

### HTTP Import Isolation

The http package is imported only in:

- lib/core/api/api_client.dart
- lib/features/users/user_repository.dart

The standard repository factory creates the HTTP client
without importing the http package into main.dart.

### Code Quality

- Dart formatting completed.
- Flutter analyze: No issues found.
- All four runtime API requests completed successfully.
- Android Internet permission configured.

### Release build evidence
Debug APK: 155.36 MiB; arm64 release APK: 17.13 MiB.
```
Not a signed jar file

```
