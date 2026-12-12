FROM ruby:3.4-slim
RUN apt-get update && apt-get install -y --no-install-recommends build-essential libpq-dev pkg-config curl && rm -rf /var/lib/apt/lists/*
WORKDIR /app
ENV RAILS_ENV=production BUNDLE_WITHOUT=development:test
COPY Gemfile* ./
RUN bundle install
RUN useradd --create-home --uid 10001 app
COPY --chown=app:app . .
RUN mkdir -p storage && chown app:app storage
USER app
EXPOSE 3000
CMD ["bundle", "exec", "puma", "-b", "tcp://0.0.0.0:3000", "config.ru"]
