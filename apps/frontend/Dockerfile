FROM ghcr.io/cirruslabs/flutter:3.44.2 AS build

# URL pública do backend — precisa ser definida em tempo de BUILD, já que o
# Flutter Web compila `String.fromEnvironment` de forma estática (não dá
# pra trocar depois, em runtime, como uma env var normal de servidor).
ARG API_BASE_URL=http://localhost:8000

WORKDIR /app
COPY . .

RUN flutter pub get
RUN flutter build web --release --dart-define=API_BASE_URL=${API_BASE_URL}

FROM nginx:alpine
COPY --from=build /app/build/web /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
