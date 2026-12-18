FROM ruby:3.3

RUN apt-get update \
 && apt-get install -y --no-install-recommends libpq-dev curl \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile* ./
RUN bundle install

COPY . .

EXPOSE 8080