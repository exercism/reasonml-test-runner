FROM node:26.13.1-alpine3.24@sha256:6bd9ab43c0ec0190ca7b2d193906cb8b7edf6e7f4afa43ddeccd6452710bffb5 AS base

FROM base AS builder

RUN apk add --no-cache build-base curl git opam

ENV OPAMROOT=/opt/opam
ENV OPAMYES=1
WORKDIR /app

RUN opam init --bare --disable-sandboxing && \
    opam switch create runner ocaml-base-compiler.4.14.2
RUN apk add --no-cache bash && \
    opam install dune melange.7.0.1-414 reason.3.17.2 melange-jest.0.2.0 && \
    opam clean --all-switches --download-cache --logs

COPY docker/stage-toolchain.sh /tmp/
RUN sh /tmp/stage-toolchain.sh

FROM base AS jest
WORKDIR /app
COPY package.json package-lock.json ./
RUN apk add --no-cache binutils gcompat && \
    npm ci --omit=optional && \
    rm -rf node_modules/bs-platform/darwin node_modules/bs-platform/win32 \
        node_modules/bs-platform/freebsd node_modules/bs-platform/vendor \
        node_modules/bs-platform/lib/4.06.1 node_modules/bs-platform/lib/es6 && \
    strip --strip-debug node_modules/bs-platform/linux/bsb.exe \
        node_modules/bs-platform/linux/bsc.exe node_modules/bs-platform/linux/ninja.exe

FROM base AS runner

RUN apk add --no-cache bash gcompat jq

ENV OPAM_SWITCH_PREFIX=/opt/opam/runner
ENV PATH=/opt/opam/runner/bin:${PATH}
WORKDIR /opt/test-runner

COPY --from=builder /runtime/ /opt/opam/runner/
COPY --from=jest /app/node_modules ./node_modules
COPY dune dune-project ./
COPY bin ./bin

ENTRYPOINT ["/opt/test-runner/bin/run.sh"]
