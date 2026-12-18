# Promotion

One image, built once, resolved to one digest, deployed to integration and then to prod.

Run: https://github.com/kseniiahanziuk/catshop-labs/actions/runs/50204639222

## The digest

```
ghcr.io/kseniiahanziuk/catshop-lab-05@sha256:c2892c906768be554639db597a694687f5c8a2929efc89edcbe16deca5e51640
```

Decided in `.github/workflows/lab-05.yml`, job `resolve`, step `pin`:

```
digest=$(docker buildx imagetools inspect "$REPO:${{ github.sha }}" --format '{{json .Manifest.Digest}}' | tr -d '"')
```

## Deployments (Environments page)

| environment | URL | digest it runs (/version) | config (/ready) |
|---|---|---|---|
| integration | https://grizik.tech/kseniiahanziuk/integration/ | `sha256:c2892c906768be554639db597a694687f5c8a2929efc89edcbe16deca5e51640` | `6cc5ce598b0bdbef` |
| prod | https://grizik.tech/kseniiahanziuk/prod/ | `sha256:c2892c906768be554639db597a694687f5c8a2929efc89edcbe16deca5e51640` | `306a336465887020` |

History: https://github.com/kseniiahanziuk/catshop-labs/deployments/integration and
https://github.com/kseniiahanziuk/catshop-labs/deployments/prod
