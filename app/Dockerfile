FROM ruby:3.4.1-slim AS builder
RUN apt-get update -qq && apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    default-libmysqlclient-dev \
    libyaml-dev \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /myapp
COPY Gemfile Gemfile.lock ./
RUN gem install bundler && bundle install
FROM ruby:3.4.1-slim
RUN apt-get update -qq \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends \
      libyaml-0-2 \
      libpq5 \
      libmariadb3 \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /myapp
COPY --from=builder /usr/local/bundle /usr/local/bundle
COPY . /myapp