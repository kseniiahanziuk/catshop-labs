# Three queries and what they returned

Run in https://grizik.tech/obs/vmui/ after the deploy in
https://github.com/kseniiahanziuk/catshop-labs/actions/runs/50360722454 and about six minutes of
generated traffic (`/cats`, `/cats?page=2`, `/visits`, `/health`, `/whoami` in both environments,
plus five `/boom` and five `/nope` each). My series are `{student="kseniiahanziuk"}`: two
environments, two copies each, so every query sums over `copy`. The window is `[10m]`, so the
whole traffic run fits in it.

## 1. Error rate by environment

```promql
sum by (env) (rate(app_errors_total{student="kseniiahanziuk"}[10m]))
  /
sum by (env) (rate(app_requests_total{student="kseniiahanziuk"}[10m]))
```

```
{env="integration"}  last 0.004717  (0.47 %)   median 0.004757   max 0.05476
{env="prod"}         last 0.004721  (0.47 %)   median 0.004222   max 0.1667
```

Both are the /boom 500s and nothing else: five on purpose per environment during the traffic run. The pipeline's own trace /boom is older than the 10-minute window, so it is not in the last value; it is the early spike below. The `/nope` 404s are `route="unmatched"` and do not count as errors. The early maxima (prod 16.7 %) are the pipeline's single `/boom` divided by the handful of
requests before the traffic started: a ratio over almost no traffic.

![error rate](images/error-rate.png)

## 2. p95 latency from the histogram

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="kseniiahanziuk"}[10m])))
```

```
{env="integration"}  last 0.02246 s (22.5 ms)   median 0.02205
{env="prod"}         last 0.02246 s (22.5 ms)   median 0.02239
```

Both land in the `le="0.025"` bucket (10-25 ms), so 22.5 ms is a linear interpolation inside a
15 ms wide bucket, and the identical last value says the two environments put the same share of
requests in the same buckets, not that they are equally fast to the millisecond. The slow end is
`/visits`, which opens a new Postgres connection per request; everything else answers in well
under a millisecond (the traced `/boom` took 0.2 ms).

![p95](images/p95.png)

## 3. My own: how long has each copy been running?

```promql
time() - max by (env, copy) (process_start_time_seconds{student="kseniiahanziuk"})
```

Run in the terminal through `/obs/api/v1/query`:

```
{env="integration", copy="0"}  2625.99 s  (43.8 min)
{env="integration", copy="1"}  2626.00 s  (43.8 min)
{env="prod", copy="0"}         2475.20 s  (41.3 min)
{env="prod", copy="1"}         2475.19 s  (41.3 min)
```

The environments answer differently: prod's copies are about 151 s younger than integration's,
because a release replaces integration's copies first and prod's only after QA, the review approval
and the prod approval. The same gap is in the run's logs: integration's traced `/boom` at
1797618665.8, prod's at 1797618811.7, 146 s apart. Inside an environment the two copies started
within 10 ms of each other, and they are still two processes with two start times, which is why it
is one target per copy.
