# Design decisions

| Decision | Reason and verification |
| --- | --- |
| Rails session and bcrypt password hashing | Rails supplies the cookie, CSRF protection and password authentication primitives. A managed identity provider would make more sense for SSO, account recovery or MFA. This app provisions accounts through seeds. |
| Role and ownership checks | Admin authorization lives in the controller. Location queries are scoped to the signed-in user's association even for admins. Integration tests exercise both rules. |
| Proxy scope and secrets | WeatherAPI's hostname and path are fixed. Location input is validated and passed as an encoded query argument. Provider credentials exist only in the server environment. Each request path has a per-user limit. |
| Cache boundary | Cache stores public observations keyed by provider mode and normalized query. Authorization runs before cache access. Results are fresh for five minutes from fetch. The last observation is available for up to 30 minutes during an upstream failure. |
| Availability | Cache reads and writes can fail separately from the provider, with a recorded cache error. An upstream outage without usable cached data returns 503. Caches share a database with app data, so a full PostgreSQL outage also affects login. Concurrent cache misses can each trigger an upstream call. |
| API evolution | Changing temperature from a number to an object would break v1 clients. Keep both representations over one service and assert each shape in CI. |
| Operational evidence | Log cache hits, misses and stale responses plus provider timings and request IDs. Record location creation and deletion with actor, resource ID and timestamp in the same transaction. See the operations notes for compatible migrations, backup and restore. |
