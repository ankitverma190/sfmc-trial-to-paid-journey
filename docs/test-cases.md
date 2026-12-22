# Test cases

These use the sample files, with 21 December 2026 as today's date.

## Entry rule

| User | What it tests | Uses in last 14 days | Email consent | Already in list | Expected | Result |
|---|---|---|---|---|---|---|
| U1001 | Exactly at the limit | 5 | Yes | No | IN | IN |
| U1002 | Just below the limit | 4 | Yes | No | OUT | OUT |
| U1003 | Active, but no consent | 9 | No | No | OUT | OUT |
| U1004 | 3 recent uses and 3 old uses | 3 | Yes | No | OUT | OUT |
| U1005 | Already in the list | 8 | Yes | Yes | OUT | OUT |

## Whole run

| Test | Expected | Result |
|---|---|---|
| First run | 29 users picked | 29 |
| Second run, after the 29 are saved | 0 users picked | 0 |

The 29 users split into 11 Automation, 9 Reporting and 9 Integrations.

## How this was tested

The query logic was run in SQLite, with the date functions adapted. It was not run in a live SFMC account.

## Still to test in a real account

- Each user gets the email for their use case.
- A user who clicks does not get the follow-up.
- A user who does not click gets the follow-up after 3 days.
- A user cannot enter the journey twice.
