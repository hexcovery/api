# Hexcovery API

The gRPC contract between the [Hexcovery](https://hexcovery.com) agent and the Hexcovery ingest
endpoint: the protocol-buffer definition, and the Go code generated from it.

It is published so that you can see exactly what the agent can send. What it collects by default,
and how to turn each source off, is in
[What the agent collects](https://docs.hexcovery.com/data-collection/what-the-agent-collects/).

**To send your own data, use OpenTelemetry**, not this API: Hexcovery accepts traces, logs and
metrics over standard OTLP. See
[Sending data with OpenTelemetry](https://docs.hexcovery.com/data-collection/opentelemetry/).

## Contents

| Path | What it is |
|---|---|
| [`proto/hexcovery/ingest/v1/ingest.proto`](proto/hexcovery/ingest/v1/ingest.proto) | The definition: `hexcovery.ingest.v1.IngestService`, one RPC per kind of object |
| [`ingest/v1`](ingest/v1) | The Go code generated from it, package `ingestv1` |

Every call carries the organization's ingest key as `x-api-key` gRPC metadata.

## Versions

RPCs and fields are only added, never removed, renamed or renumbered, so that an agent already
installed keeps working: CI compares every change with the last released version. What changed in
each version is on the [releases page](https://github.com/hexcovery/api/releases).

## Checking it yourself

You need git, make and Go at the version in `go.mod` or later. The other tools are fetched at
their pinned versions.

```bash
make generate   # regenerate the Go code from the .proto
make check      # everything CI runs
```

## Issues and security

Questions and mistakes: open an issue. We do not accept external contributions, see
[CONTRIBUTING.md](CONTRIBUTING.md). Report a vulnerability as described in
[SECURITY.md](SECURITY.md), never in a public issue.

## License

[Apache License 2.0](LICENSE). Copyright 2026 Hexcovery S.r.l.
