# Architecture and protocol notes

## Components

- **Naming server:** owns the global path index (Trie), tracks storage-server registrations, routes client operations, and maintains two designated backup-server views.
- **Storage server:** exports a local directory tree, handles filesystem operations, and communicates with the naming server over TCP.
- **Client:** sends commands to the naming server. Read, write, and metadata operations are routed to a selected storage server using a temporary/direct connection.
- **Shared utilities:** Trie path lookup, LRU cache, port helpers, terminal formatting, and event logging live in extra_functions.c/.h.

## Request flow

~~~mermaid
sequenceDiagram
    participant C as Client
    participant N as Naming Server
    participant S as Storage Server
    C->>N: Command + path
    N->>N: Resolve path in Trie / cache
    N-->>C: Status or storage-server port
    C->>S: Direct read/write/get request
    S-->>C: Data or metadata
    Note over N,S: CREATE / DELETE / COPY are coordinated by the naming server
~~~

## Current protocol characteristics

The implementation uses TCP sockets and a compact custom protocol built from fixed-size character buffers, native integers, and operation strings. The naming server listens on ports defined in src/naming_server.c; storage-server and client connection ports are compiled into their respective C sources.

This is a local-machine prototype: endpoints use loopback addresses and the protocol sends native integer representations. It is not a portable wire protocol for heterogeneous machines.

## Important engineering limitations

- TCP is a byte stream. Several code paths assume a single send/recv transfers an entire logical message; partial reads/writes and message framing need a protocol layer.
- Fixed-size buffers and string concatenation require stronger bounds validation before accepting untrusted paths or commands.
- The naming server has centralized in-memory metadata; a process restart loses its index and server registry.
- Backup copies are application-level snapshots, not consensus or quorum replication.
- Storage-server liveness and reconnection need systematic tests under abrupt process termination and network interruption.
- Authentication, authorization, TLS, path sandboxing, and multi-user isolation are not implemented.
- Thread lifecycle, ownership of connection arguments, and socket cleanup need a dedicated concurrency review.

These are explicit follow-up items. Build and documentation improvements do not imply that the protocol has been hardened.
