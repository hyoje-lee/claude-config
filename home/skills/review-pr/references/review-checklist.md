# Review Checklist

Easily missed points to check on a large or risky diff:

- **Callers**: call sites, enum cases, schema paths, and feature-flag branches that still depend on the old behavior.
- **Data**: changes to serialization, schema shape, cache keys, or persistence format; whether rollback is safe if the deployment stops halfway.
- **Security**: weakened auth, permission checks, or tenant isolation; unvalidated external input in paths, queries, commands, or templates; sensitive data in logs, errors, or telemetry.
- **Failure**: swallowed errors, unsafe retries, and locks, transactions, or temporary resources left behind after a timeout, cancellation, or partial success.
- **Compatibility**: APIs, configs, data contracts, and CLI behavior; whether migrations and rollout order are documented well enough to deploy.
- **Performance**: new work on a hot path; more queries, memory, payload, lock contention, or remote calls; caching that is no longer correct.
- **Tests**: whether they cover the likeliest regression, or could pass while the bug remains.
