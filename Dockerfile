FROM ubuntu:16.04

RUN /usr/sbin/useradd --no-create-home -u 1337 user

ENV DEBIAN_FRONTEND=noninteractive
RUN dpkg --add-architecture i386
RUN apt update && apt install -y \
    build-essential git cmake wget curl m4 \
    libglib2.0-dev libboost-all-dev clang-6.0 llvm-6.0-dev opam autoconf automake \
    libc6-dbg:i386 libc6:i386 ocaml ocaml-native-compilers camlp4-extra \
    emacs pkg-config protobuf-compiler libgmp-dev libzmq3-dev cmake valgrind libssl-dev \
    zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev libffi-dev libncurses5-dev libncursesw5-dev \
    gcc-multilib g++-multilib libc6-dev-i386 libc6-i386 linux-libc-dev tk-dev xz-utils graphviz \
    perl socat libtool libtool-bin libpixman-1-dev bison flex ca-certificates

WORKDIR /home/user

COPY ./Python-2.7.18.tgz .
RUN tar xzf Python-2.7.18.tgz \
 && cd Python-2.7.18 \
 && ./configure \
      --prefix=/opt/python2.7 \
      --enable-shared \
      --with-system-ffi \
 && make -j$(nproc) \
 && make install

# Make Python 2.7 visible
ENV PATH="/opt/python2.7/bin:${PATH}"
ENV LD_LIBRARY_PATH="/opt/python2.7/lib:${LD_LIBRARY_PATH}"

# Symlink for legacy scripts
RUN ln -sf /opt/python2.7/bin/python2.7 /usr/bin/python

RUN wget -q https://bootstrap.pypa.io/pip/2.7/get-pip.py \
 && python get-pip.py \
 && rm get-pip.py

RUN opam init
RUN opam switch 4.05.0
RUN opam depext conf-m4.1
RUN opam install merlin ocp-indent caml-mode tuareg menhir ocamlgraph ocamlfind piqi zmq.5.0.0 zarith llvm.6.0.0
RUN eval `opam config env`

RUN python -m pip install networkx pydot

COPY Graph-Easy-0.76.tar.gz .
RUN tar xzf Graph-Easy-0.76.tar.gz && \
    cd Graph-Easy-0.76 && \
    perl Makefile.PL; make test; make install && \
    export GRAPH_EASY_PATH=/usr/local/bin/graph-easy

COPY uafuzz ./uafuzz
WORKDIR /home/user/uafuzz

RUN export IDA_PATH=/ida/idat && \
    export GRAPH_EASY_PATH=/usr/local/bin/graph-easy && \
    export UAFUZZ_PATH=$(pwd) && \
    ./scripts/build.sh uafuzz

ENV IDA_PATH=/ida/idat
ENV GRAPH_EASY_PATH=/usr/local/bin/graph-easy
ENV UAFUZZ_PATH=/home/user/uafuzz
ENV AFL=/uafbench/afl-2.52b
ENV SCRIPTS=/home/user/uafuzz/scripts
ENV UAFBENCH_PATH=/uafbench
ENV AFL_I_DONT_CARE_ABOUT_MISSING_CRASHES=1

RUN apt install -y \
    zlib1g-dev libbz2-dev liblzo2-dev liblzma-dev libjpeg-dev \
    zlib1g-dev:i386 libbz2-dev:i386 liblzo2-dev:i386 liblzma-dev:i386 \
    texinfo

RUN apt install -y help2man

RUN chown -R user:user /home/user

COPY start.sh /start.sh
RUN chmod +x /start.sh

USER user

CMD ["/start.sh"]
