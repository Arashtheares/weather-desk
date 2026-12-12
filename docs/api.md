# Weather API

The same-origin routes share the signed Rails session used by the dashboard. Sign in before calling them. Responses use `Cache-Control: private, no-store`.

| Method and path | Example response |
| --- | --- |
| `GET /api/v1/locations/42/weather` | `{"temperature":27.5}` |
| `GET /api/v2/locations/42/weather` | `{"temperature":{"value":27.5,"unit":"C"},"observed_at":"2026-01-01T02:00:00Z","freshness":"fresh","source":"demo"}` |

Both provide `X-Weather-Source` (`demo` or `weatherapi`) and `X-Weather-Stale` (`true` or `false`). v1 always uses Celsius. In v2, freshness describes the cache, and source distinguishes sample observations from the provider.

| Status | Error value |
| --- | --- |
| 401 | `sign_in_required` |
| 404 | `location_not_found` |
| 429 | `rate_limited` |
| 503 | `weather_unavailable` |

Errors contain an `error` key. A foreign record is indistinguishable from an absent record. v1 has no scheduled retirement. Announce any eventual retirement in release notes and add deprecation and sunset response headers once dates are agreed.
