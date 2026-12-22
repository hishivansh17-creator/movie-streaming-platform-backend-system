# Movie Streaming Platform Backend System

A complete MySQL relational database project modeling the backend architecture of a **Movie Streaming Platform**. Developed as a Project-Based Learning (PBL) assignment, this repository covers core database engineering concepts—from relational schema design and analytical querying to procedural SQL automation, step-by-step normalization (UNF to 3NF), and ACID transaction control.

---

## Table of Contents
- [Database Schema Overview](#database-schema-overview)
- [Project Modules & Features](#project-modules--features)
- [Tech Stack](#tech-stack)
- [Setup & Execution](#setup--execution)
- [Team Members](#team-members)

---

## Database Schema Overview

The core database (`ott_project`) manages users, movie catalogs, subscription tiers, watch progress, and user ratings across six relational tables:

| Table | Primary Key | Description |
| :--- | :--- | :--- |
| **`users`** | `user_id` | Stores user profile details, unique emails, credentials, and account creation dates. |
| **`genre`** | `genre_id` | Lookup table for unique movie categories (e.g., Action, Comedy, Drama, Thriller). |
| **`movie`** | `movie_id` | Stores movie metadata including title, release year, duration, language, and `genre_id`. |
| **`subscription`** | `subscription_id` | Tracks user subscription plans (`Basic`, `Standard`, `Premium`) and active date ranges. |
| **`watch_history`** | `history_id` | Logs user viewing activity, watch timestamps, and playback progress (`0-100%`). |
| **`rating`** | `rating_id` | Stores movie ratings (`1.0-5.0`) with composite uniqueness on `(user_id, movie_id)`. |

---

## Project Modules & Features

The SQL implementation is structured into four modular parts:

### 1. DDL, DML & DQL Operations
* **Schema & Integrity Constraints:** Defines core tables with `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `DEFAULT`, and `CHECK` constraints to enforce valid release years, rating ranges, and subscription tiers.
* **Schema Evolution:** Demonstrates `ALTER TABLE` (`ADD`, `MODIFY`) and `DROP TABLE` operations.
* **Data Manipulation & Basic Queries:** Inserts sample records and executes `UPDATE`, `DELETE`, pattern matching (`LIKE`), aggregate functions (`COUNT`, `AVG`), and table joins.

### 2. Joins, Nested Queries & Set Operations
* **Multi-Table Joins:** Uses `INNER JOIN` and `LEFT JOIN` to combine watch histories with user ratings, detect unsubscribed users, and identify genres with no movies.
* **Nested & Correlated Subqueries:** Computes genre-level total views and average ratings, filters unwatched movies (`NOT IN`), finds movies exceeding average duration, and retrieves top-rated titles using `HAVING`.
* **Set Operations:** Applies `UNION`, `INTERSECT`, and `EXCEPT` to compare watched content against rated content.

### 3. Procedural SQL (Procedures, Functions, Cursors & Triggers)
* **Stored Procedures:** `add_history` and `add_rating` featuring `SQLEXCEPTION` error handling, duplicate-key upsert logic (`1062`), and `SIGNAL SQLSTATE` validation.
* **User-Defined Functions:** `avg_rating()`, `total_views()`, and `sub_status()` to dynamically calculate movie statistics and evaluate `ACTIVE`, `EXPIRED`, or `NO PLAN` subscription states.
* **Cursors:** `fill_completed()` and `fill_expired()` iterate through result sets to populate summary tables (`completed` and `expired`).
* **Triggers:**
  * `new_user_sub` (`AFTER INSERT` on `users`): Automatically provisions a 30-day `Basic` trial subscription for new sign-ups.
  * `check_sub` (`BEFORE INSERT` on `watch_history`): Prevents playback logging if a user lacks an active subscription.
  * `movie_del` (`AFTER DELETE` on `movie`): Logs deleted movie records into an audit table (`movie_log`).

### 4. Normalization (UNF to 3NF) & Transactions
* **Step-by-Step Normalization:** Decomposes a denormalized `STREAMING_PLATFORM_UNF` table into **1NF** (composite primary key), **2NF** (eliminating partial dependencies), and **3NF** (eliminating transitive dependencies such as `genre_id -> genre_name` into `_3NF` tables).
* **ACID & Transaction Control:** Demonstrates `START TRANSACTION`, `SAVEPOINT`, partial `ROLLBACK TO SAVEPOINT` upon a `CHECK` constraint violation, and `COMMIT`.

---

## Tech Stack
* **Database Engine:** MySQL 8.0+ (required for `INTERSECT` and `EXCEPT` set operators)
* **SQL Components:** DDL, DML, DQL, Stored Procedures, Functions, Cursors, Triggers, Normalization, TCL

---

## Setup & Execution

1. **Clone the repository:**
   ```bash
   git clone <your-repository-url>
   cd <your-repository-folder>
   ```

2. **Execute the SQL script:**
   * **Using MySQL CLI:**
     ```bash
     mysql -u root -p < ott_project.sql
     ```
   * **Using MySQL Workbench:**
     1. Open the `.sql` file in MySQL Workbench.
     2. Run the script sequentially.
     3. *Note on Part 4 (Transactions):* The transaction section intentionally executes an invalid `INSERT` to showcase `ROLLBACK TO SAVEPOINT`. If your SQL client stops execution on errors, run the statements following `SAVEPOINT SP_UserAdded;` one by one.

---

## Team Members

| Name | Module Contribution |
| :--- | :--- |
| **Shivansh Agrawal** | Part 4: Normalization (UNF–3NF) & Transactions |
| **Nidhish Gupta** | Part 3: Procedures, Functions, Cursors & Triggers |
| **Divyansh Mishra** | Part 1: DDL, DML & DQL |
| **Atharv Sah** | Part 2: Joins, Nested Queries & Set Operations |
