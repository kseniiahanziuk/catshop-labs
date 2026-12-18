# Drift

Run: https://github.com/kseniiahanziuk/catshop-labs/actions/runs/50184647039

## What I did

The job `bonus · drift: stop web-1` ran `docker stop web-1` through the Docker API of my space,
not through Terraform, so the state still said web-1 was running.

```
NAMES     STATUS
proxy     Up About a minute
web-1     Exited (0) 4 seconds ago
web-0     Up 11 minutes
db        Up 34 minutes
```

## What users saw while web-1 was down

20 requests to `/health`, all 200:

```
200 200 200 200 200 200 200 200 200 200 200 200 200 200 200 200 200 200 200 200
```

`/whoami` 10 times: `web-0` every time (before the stop it was `4 web-0`, `6 web-1`).

`proxy_next_upstream error timeout http_502 http_503;` with `proxy_connect_timeout 1s;` retries the
request on the other copy when one refuses the connection, and `resolve` in the upstream drops
web-1 from the list once its name stops resolving.

## What plan said

```
docker_container.web[1]: Refreshing state... [id=9c8d8899953b...]
  # docker_container.web[1] will be created
Plan: 1 to add, 0 to change, 0 to destroy.
##[notice]changes pending
```

`changes pending` is the grader's message for `terraform plan -detailed-exitcode` exit code 2.

## What apply did

```
docker_container.web[1]: Creating...
docker_container.web[1]: Creation complete after 5s [id=4ba5bc782718...]
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
health: ok
distinct copies answering: 2 (need 2)
No changes. Your infrastructure matches the configuration.
```

## First attempt

The [first drift run](https://github.com/kseniiahanziuk/catshop-labs/actions/runs/50183509586) did the same and repaired web-1, but the grader's check right after apply
printed `distinct copies answering: 1 (need 2)`. The proxy looked names up again only every 5 s
(`resolver 127.0.0.11 valid=5s`), the new web-1 had a new address, and the check came about 6 s
after `Creation complete`. With `valid=2s` the repaired copy is back before the check.

## Why Terraform knew

On every plan Terraform refreshes each resource in the state by its id through the Docker API, and
the docker provider treats a container that is not running (`must_run = true` by default) as gone,
so web-1 dropped out of the state and plan wanted to create it again, while the network, the volume,
the database and the other copy were read back unchanged.
