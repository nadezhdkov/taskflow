FROM ghcr.io/cirruslabs/flutter:3.44.0 AS build

# URL pública do backend — precisa ser definida em tempo de BUILD, já que o
# Flutter Web compila `String.fromEnvironment` de forma estática (não dá
# pra trocar depois, em runtime, como uma env var normal de servidor).
ARG API_BASE_URL=http://localhost:8000

# URL do container do Excalidraw self-hosted (seção "Desenhos") — mesmo motivo
# do API_BASE_URL acima: precisa ser definida em tempo de build.
ARG EXCALIDRAW_URL=http://localhost:5001

WORKDIR /app
COPY . .

RUN flutter pub get
RUN flutter build web --release --dart-define=API_BASE_URL=${API_BASE_URL} --dart-define=EXCALIDRAW_URL=${EXCALIDRAW_URL}

FROM nginx:alpine
COPY --from=build /app/build/web /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
