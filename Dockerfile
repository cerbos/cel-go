FROM debian:stable AS binaryen
RUN apt-get update
RUN apt-get install --yes --no-install-recommends ca-certificates clang cmake git lld make
ARG BINARYEN_VERSION=version_126
RUN git clone --depth 1 --branch "${BINARYEN_VERSION}" https://github.com/WebAssembly/binaryen.git
WORKDIR /binaryen
RUN git submodule init
RUN git submodule update
RUN cmake .
RUN make

FROM tinygo/tinygo:0.40.1 AS build
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY ./ ./
COPY --from=binaryen /binaryen/bin/ /binaryen/bin/
COPY --from=binaryen /binaryen/lib/ /binaryen/lib/
RUN /binaryen/bin/wasm-opt --version
ENV GOOS=js
ENV GOARCH=wasm
ENV WASMOPT=/binaryen/bin/wasm-opt
RUN tinygo build -o server.wasm ./wasm

FROM scratch
COPY --from=build /app/server.wasm /out/
COPY --from=build /usr/local/tinygo/targets/wasm_exec.js /out/tinygo.js
CMD ["noop"]
