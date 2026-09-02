   FROM instrumentisto/flutter:3.41.6 AS builder
   WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .

RUN flutter build apk --release