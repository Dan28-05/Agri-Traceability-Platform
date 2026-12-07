# Database Design

Status: UNVERIFIED TEMPLATE

## Source of truth
<Actual migrations, schema snapshot or DDL paths; DB engine/version.>

## Entities and relations
| Entity | PK | Relationships | Sensitive fields | Source |
|---|---|---|---|---|
| TBD | TBD | TBD | TBD | TBD |

## Migration discipline
- Never rewrite applied migrations.
- Stage additive schema changes before removing old fields.
- Backups and migration runbooks must be reviewed before production execution.
- Record test migration results and rollback constraints.

## Diagram
<Add ER diagram after confirming the schema; don't invent tables.>
