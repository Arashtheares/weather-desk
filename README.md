# Weather Desk

A Rails app for saving locations and looking up weather through two versions of a JSON API. A member can manage their own locations. An administrator can inspect the audit trail. Both API versions share a server-side cache of public weather observations.

## Run locally

Requires Ruby 3.4 and Bundler.

```sh
bundle install
bin/rails db:prepare db:seed
bin/rails server -p 3000
```

Open http://localhost:3000. Local accounts are `member@example.test` with `Local-only-member-2026` and `admin@example.test` with `Local-only-admin-2026`. Demo observations are available for Brisbane, Canberra and Sydney. For live weather, set `WEATHER_MODE=live` and `WEATHER_API_KEY` before starting Rails. The upstream is [WeatherAPI](https://www.weatherapi.com/docs/).

```sh
RAILS_ENV=test bin/rails db:prepare test
```

- [API contracts](docs/api.md)
- [Design decisions](docs/design.md)
- [Deployment, backup and recovery](docs/operations.md)
