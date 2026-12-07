# Rollback / Recovery Plan

Status: UNVERIFIED TEMPLATE

## Preconditions
<Version / release, backup status, RPO/RTO, incident contact, who may approve rollback.>

## Application rollback
<Exact *reviewed* steps to revert app release; account for rolling deploy and feature flags.>

## Database recovery
<Restoration strategy; irreversible migrations; schema expand/contract compatibility. Do not assume down migrations are safe.>

## Verification
<Health, smoke, integration and data integrity checks.>

Never perform rollback automatically without authorized approval.
