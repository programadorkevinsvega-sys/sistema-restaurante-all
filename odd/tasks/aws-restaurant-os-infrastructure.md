# AWS Restaurant OS Infrastructure

Objective: create and verify the shared AWS staging infrastructure for Restaurant OS while preserving ENSAMBRIA isolation.

Branch: feat/aws-restaurant-os-infra

Delivery: feature branch, work-unit commits, pull request; merge not authorized

Test runner: repository scripts plus shell and SQL readback checks

## Specs

S1: ENSAMBRIA and Restaurant OS keep separate PostgreSQL databases.

S2: Restaurant OS uses only its own modules, roles, tables and variables.

S3: ENSAMBRIA credentials and runtime secrets are not reused by Restaurant OS.

S4: Redis isolation uses the `restaurant-os:*` prefix and a dedicated ACL identity.

S5: NATS isolation uses `restaurant.os.>` subjects and a dedicated account/user identity.

S6: AWS configuration uses SSM Parameter Store and Secrets Manager, with least-privilege IAM.

S7: Do not claim application deployment until Dockerfiles, runtime binaries and health checks exist.

S8: Preserve existing ENSAMBRIA configuration and data.

## Tasks

T1 — S1,S2,S3,S8: define and verify PostgreSQL database, schemas, migration identity and runtime roles; route inline; status: complete; commit: b8d07eb.

T2 — S3,S4,S8: define and verify Restaurant OS Redis ACL and AWS secret reference; route inline; status: complete; commit: 139ed2d.

T3 — S3,S5,S8: define and verify Restaurant OS NATS account/user and AWS secret reference; route inline; status: complete; commit: 139ed2d.

T4 — S6,S8: create staging Parameter Store and Secrets Manager resources with least-privilege IAM; route inline; status: complete; commit: 139ed2d.

T5 — S7: add focused validation scripts and verify no secret material enters the repository; route inline; status: complete; commit: 139ed2d.

## Log

L1: The owner requested verbatim: "vamos a reutilizar lo de ensambria en aws" and "si vamos con eso crera todo lo de este sistema en aws".
L2: Shared infrastructure is authorized on existing EC2 VMs: `ssh ubuntu@redis` for Redis/NATS and `ssh ubuntu@postgres` for PostgreSQL.
L3: A `restaurant_os` PostgreSQL database and `restaurant_*` role names already exist, but the database currently has only the public schema and no application tables.
L4: AWS account `939529920494` is active in `us-east-1`; existing KMS aliases and ENSAMBRIA secrets/parameters are present and must not be reused.
L5: The Redis VM is Ubuntu 24.04 and has Redis listening on loopback and NATS listening on TCP 4222. The PostgreSQL VM is Ubuntu 24.04 with PostgreSQL 18 and PgBouncer.
L6: Existing ENSAMBRIA NATS authorization allows only an mTLS identity for `CN=ensambria-core` and subjects under `ensambria.>`.
L7: Provisioned `restaurant_os` database ownership and least-privilege role foundation for migration and the four application processes. RED: `verify-restaurant-os-postgres.sh` failed before provisioning. GREEN: the same script passed after applying `provision-restaurant-os-postgres.sql`.
L8: Independent verification passed the role/database SQL and `verify-restaurant-os-postgres.sh`; it identified the remaining need to verify module ownership, credentials and persisted-state baselines separately.
L9: Provisions separate PostgreSQL login passwords, Redis ACL identity and NATS mTLS identity. Redis authentication was observed with `AUTH restaurant-os-cache` over TLS and returned `PONG`.
L10: PostgreSQL `restaurant_public_backend` login was observed in `restaurant_os` using SCRAM plus a separate mTLS certificate and CA verification.
L11: NATS authorization contains separate `CN=restaurant-os-nats` permissions for `restaurant.os.>` and `_INBOX.>`; the NATS configuration validates and `nats-native` is active.
L12: AWS Secrets Manager, SSM Parameter Store and the `instanceRole` inline policy `RestaurantOSRuntimeReadOnly` are scoped to `restaurant-os/staging/*` resources for the runtime integration.
L13: Independent recheck resolved the three blockers: staging-only IAM scope, NATS subscription to `restaurant.os.>` and safe PostgreSQL password literal escaping.
