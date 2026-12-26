# tiny-cloud

A very small AWS setup in OpenTofu: a private network, a managed Postgres, an IAM role that can do exactly one thing, and a DNS name. The comments explain the choices.

```text
VPC (no way in or out of the internet)
├── app security group ──5432──▶ db security group
├── two private subnets ───────▶ RDS Postgres
└── private DNS zone ──────────▶ db.tiny-cloud.internal

IAM role "app" ── rds-db:connect ──▶ one database user
```

## Choices worth a look

- **No password in the state.** RDS generates the admin password and keeps it in Secrets Manager. The app uses short-lived IAM tokens.
- **No NAT gateway.** Nothing here needs the internet, and it would cost more than the rest combined.
- **Access by security group, not by address.** Only members of the app group reach Postgres.
- **Tests without an AWS account.** They use a mocked provider and check that the database stays private and the role stays narrow.

## Check it without AWS

Needs OpenTofu 1.8 or later (`mise install` gets the pinned version).

```sh
tofu init
tofu validate
tofu test
```

## Run it on AWS

With AWS credentials set up. Expect roughly $15 a month in `us-east-1` if you leave it running.

```sh
tofu apply
tofu destroy
```

`destroy` deletes the database **without a final snapshot**. That is a demo setting; see `database.tf`.

## What's missing on purpose

There is no app, so nothing connects to the database yet. An ECS task would need the app role and the app security group, plus network routes for pulling its image and writing logs. Before its first login, an admin has to create its database user from inside the VPC:

```sql
CREATE USER app;
GRANT rds_iam TO app;
```

A production version would also want remote state, Multi-AZ, longer backups and deletion protection.

## License

Apache-2.0
