# Promotion

One image, built once, resolved to one digest, deployed to integration and then to prod.

Run: https://github.com/kseniiahanziuk/catshop-labs/actions/runs/50238179738

## The digest

```
ghcr.io/kseniiahanziuk/catshop-lab-05@sha256:b597c4647df2bfed601300c3c22c8ffe6c124c5e95bb15603f27490c9b1df302
```

Decided in `.github/workflows/lab-05.yml`, job `resolve`, step `pin`:

```
digest=$(docker buildx imagetools inspect "$REPO:${{ github.sha }}" --format '{{json .Manifest.Digest}}' | tr -d '"')
```

## Deployments (Environments page)

| environment | URL | digest it runs (/version) | config (/ready) |
|---|---|---|---|
| integration | https://grizik.tech/kseniiahanziuk/integration/ | `sha256:b597c4647df2bfed601300c3c22c8ffe6c124c5e95bb15603f27490c9b1df302` | `6cc5ce598b0bdbef` |
| prod | https://grizik.tech/kseniiahanziuk/prod/ | `sha256:b597c4647df2bfed601300c3c22c8ffe6c124c5e95bb15603f27490c9b1df302` | `306a336465887020` |

The first deploy (https://github.com/kseniiahanziuk/catshop-labs/actions/runs/50204639222) ran `sha256:c2892c906768be554639db597a694687f5c8a2929efc89edcbe16deca5e51640`; this table is the latest run, which is what is live.

History: https://github.com/kseniiahanziuk/catshop-labs/deployments/integration and
https://github.com/kseniiahanziuk/catshop-labs/deployments/prod
