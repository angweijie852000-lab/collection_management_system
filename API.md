# API Documentation
//this is for documentation, to be done later...

## 1. Overview

**Project:** Universal Collection Management System

**Backend:** Node.js + Express

**Database:** Supabase PostgreSQL

**Purpose:** This document describes the API endpoints used by the frontend to communicate with the backend.

### Base URL

Development:
`http://localhost:5000`

Production:
`[Production backend URL]`

### Request Format

- Request body: JSON
- Response format: JSON
- Authentication: Supabase Authentication

---

## 2. Authentication

Endpoints related to user registration, login and account management.

### POST /api/auth/register

**Purpose:** Register a new user account.

Request body:

```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

Success response:

```json
{
  "message": "Account created successfully"
}
```

Possible errors:
- 400: Invalid input
- 409: Email already registered
- 500: Server error

### POST /api/auth/login

**Purpose:** Authenticate a user.

Request body:

```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

Success response:

```json
{
  "message": "Login successful",
  "user": {
    "id": "user-uuid",
    "email": "user@example.com"
  }
}
```

### POST /api/auth/logout

**Purpose:** Sign out the authenticated user.

---

## 3. Collections

Endpoints for creating and managing collections.

### GET /api/collections

**Purpose:** Retrieve all collections belonging to the authenticated user.

### POST /api/collections

**Purpose:** Create a new collection.

### GET /api/collections/:collectionId

**Purpose:** Retrieve a specific collection.

### PUT /api/collections/:collectionId

**Purpose:** Update collection information.

### DELETE /api/collections/:collectionId

**Purpose:** Delete a collection and its associated data.

---

## 4. Collection Attributes

Endpoints for managing