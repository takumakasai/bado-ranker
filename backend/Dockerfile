# syntax=docker/dockerfile:1
FROM ruby:3.3-slim

ENV LANG=C.UTF-8 \
    BUNDLE_PATH=/usr/local/bundle \
    RAILS_LOG_TO_STDOUT=true

WORKDIR /app

# ビルド・実行に必要なパッケージ (開発/本番共通)
RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
      build-essential \
      libpq-dev \
      libyaml-dev \
      git \
      curl \
    && rm -rf /var/lib/apt/lists/*

# Gemfile.lock は生成しない前提。lockなしでbundle installが走るようにする。
COPY Gemfile ./
RUN bundle install

COPY . .

RUN chmod +x /app/bin/rails /app/bin/rake /app/bin/setup /app/docker-entrypoint.sh

EXPOSE 3000

ENTRYPOINT ["/app/docker-entrypoint.sh"]
CMD ["bin/rails", "server", "-b", "0.0.0.0"]
