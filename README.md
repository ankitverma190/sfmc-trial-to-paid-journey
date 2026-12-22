# Free trial to paid: an SFMC journey design

**A practice project by Ankit Verma.** It uses sample data. It has not been run in a live Salesforce Marketing Cloud (SFMC) account, so there are no campaign results here.

**Short version:** [9-slide summary (PDF)](SFMC-practice-project-Ankit-Verma.pdf)

## The problem

A software company offers a free trial. It wants to email only the trial users who really use the product, and only if they agreed to get email.

## The solution in short

1. **Data:** three data extensions, linked by `user_id`.
2. **Rule:** one SQL query picks active users who opted in.
3. **Journey:** one email per use case, then one follow-up if there is no click.

## Data model

```mermaid
erDiagram
    User_Register ||--o{ Usage_Register : "one user, many usage events"
    User_Register ||--o| Trial_Activation_Entry : "one user, at most one entry row"
    User_Register {
        text user_id PK
        text full_name
        text email
        text primary_use_case
        text email_consent
    }
    Usage_Register {
        text usage_id PK
        text user_id FK
        text feature_used
        date usage_date
    }
    Trial_Activation_Entry {
        text user_id PK
        text email
        text primary_use_case
        date log_date
        number feature_events_14d
    }
```

The diagram shows the main fields. The full list is in the [data files](data).

## Who gets picked

| Step | Users left |
|---|---|
| All sample users | 60 |
| Used the product in the last 14 days | 53 |
| 5 or more uses | 33 |
| Agreed to email | 30 |
| Not already in the list | **29** |

Counts are for 21 December 2026. The query uses today's date, so they change over time.

See the [SQL query](sql/Trial_Activation_Query_v1.0_2026-12-21.sql).

## The tricky part

A user can have many uses in total and still not be active now.

| User | All uses | Uses in the last 14 days | Result |
|---|---|---|---|
| U1004 | 6 | 3 | OUT |
| U1001 | 5 | 5 | IN |

If the query counted all uses, U1004 would get the email by mistake. So it filters to the last 14 days first, and then asks for 5 or more uses.

## The journey

```mermaid
flowchart TD
    A[Entry: Trial_Activation_Entry] --> B{Main use case?}
    B --> C[Reporting email]
    B --> D[Automation email]
    B --> E[Integrations email]
    C --> F[Wait 3 days]
    D --> F
    E --> F
    F --> G{Clicked the upgrade link?}
    G -->|Yes| H[Journey ends]
    G -->|No| I[Send follow-up email]
    I --> J[Wait 1 day]
    J --> H
```

## Four design choices

| Choice | Why |
|---|---|
| Store `user_id` as Text | It has to link to the Contact Key, which is text |
| Check consent inside the query | Users who did not opt in never reach the journey |
| Use Update, not Overwrite | Overwrite would erase users already in the list |
| No re-entry | Nobody gets the same email series twice |

## Testing

Five test users check the edges of the rule. See the [test cases](docs/test-cases.md).

The query logic was checked in SQLite, with the date functions adapted, using the sample files. The first run picked 29 users. A second run picked 0.

## What is in this project

| Folder | Contents |
|---|---|
| [data](data) | Sample users, usage events and one existing entry row |
| [sql](sql) | The query that picks the users |
| [docs](docs) | Test cases |

## Credit

I learned the project structure from a Black Friday SFMC training project by Paramita Bhattacharya ([video](https://www.youtube.com/watch?v=TDgPD9zDz8w)). I changed the business, the entry rule, the data and the journey split, and added a consent check.

All names, companies and email addresses in the data are made up.
