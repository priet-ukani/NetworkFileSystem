# Network File System

A multithreaded, TCP-based distributed file-system prototype written in C. The project explores naming-server routing, storage-server registration, direct client-to-storage-server operations, path indexing with a Trie, an LRU lookup cache, and backup-server copies.

<p align="center">
  <img src="https://img.shields.io/badge/C-GNU11-00599C?logo=c&logoColor=white" alt="C GNU11"/>
  <img src="https://img.shields.io/badge/Networking-TCP-informational" alt="TCP"/>
  <img src="https://img.shields.io/badge/Build-Make-427819" alt="Make"/>
  <img src="https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?logo=githubactions&logoColor=white" alt="GitHub Actions"/>
</p>

## What it demonstrates

- **Naming server:** central path-to-storage-server lookup using a Trie.
- **LRU cache:** caches recent path lookups to reduce repeated Trie traversal.
- **Storage servers:** export local directories and execute file/directory operations.
- **Direct data path:** clients receive a storage-server endpoint from the naming server and communicate directly for READ, WRITE, and GET.
- **Namespace operations:** CREATE, DELETE, COPY, and path listing are coordinated by the naming server.
- **Concurrent connections:** pthread-based handlers support multiple client and storage-server connections.
- **Backup copies:** the naming server maintains designated backup-server copies and can search backup namespaces when an original server is unavailable.

## Architecture

~~~mermaid
flowchart LR
    C["Client"] -->|"commands / path lookup"| N["Naming Server"]
    N -->|"resolve path"| T[("Trie + LRU Cache")]
    N <-->|"registration / control / backup coordination"| S1["Storage Server"]
    N <-->|"backup copy"| S2["Backup Server 1"]
    N <-->|"backup copy"| S3["Backup Server 2"]
    C -->|"direct READ / WRITE / GET"| S1
    S1 --> D1[("Local filesystem")]
    S2 --> D2[("Backup data")]
    S3 --> D3[("Backup data")]
~~~

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for request flow and protocol limitations.

## Repository structure

~~~text
.
├── src/
│   ├── client.c
│   ├── naming_server.c
│   ├── storage_server.c
│   ├── extra_functions.c
│   ├── extra_functions.h
│   ├── A/                  # Historical storage-server source/data snapshot
│   ├── B1/                 # Historical backup-server source/data snapshot
│   ├── B2/                 # Historical backup-server source/data snapshot
│   └── S/                  # Sample storage data
├── docs/
│   └── ARCHITECTURE.md
├── .github/workflows/ci.yml
├── Makefile
└── README.md
~~~

Generated executables are not source files. Build output is written to build/ and ignored by Git.

## Build

Requirements: Linux or macOS, GCC or Clang with POSIX threads, and GNU Make.

~~~bash
git clone https://github.com/priet-ukani/NetworkFileSystem.git
cd NetworkFileSystem
make
~~~

The build creates build/naming_server, build/storage_server, and build/client.

~~~bash
make check
make clean
~~~

## Running the prototype

The current implementation uses hard-coded loopback addresses and port constants in the C sources. Start the naming server first, then start a storage-server process from the directory it should export, and finally start the client:

~~~bash
# Terminal 1
./build/naming_server

# Terminal 2 — run from a directory whose contents should be exported
/path/to/NetworkFileSystem/build/storage_server

# Terminal 3
./build/client
~~~

The storage-server source currently defines its naming-server and client ports at compile time. Review the constants in src/storage_server.c and src/naming_server.c before running multiple local instances. Do not assume multiple storage servers can share the same port on one host without changing the configuration and protocol.

## Command reference

| Command | Form | Purpose |
|---|---|---|
| CREATE | CREATE <parent-path> <name> -f | Create a file |
| CREATE | CREATE <parent-path> <name> -d | Create a directory |
| DELETE | DELETE <path> | Delete a file or directory |
| COPY | COPY <source> <destination> | Copy a file or directory |
| READ | READ <path> | Read a file |
| WRITE | WRITE <path> <text> | Write text to a file |
| GET | GET <path> | Display file size and permissions |

Example:

~~~text
CREATE /home sample.txt -f
CREATE /home reports -d
WRITE /home/sample.txt hello from the network
READ /home/sample.txt
GET /home/sample.txt
COPY /home/sample.txt /home/reports
DELETE /home/reports/sample.txt
~~~

## Build checks

GitHub Actions compiles the naming server, storage server, and client on every pull request and push to main or feature branches.

~~~bash
make clean
make check
~~~

## Known limitations and roadmap

This is a learning prototype, not a drop-in implementation of the NFS protocol. The custom TCP protocol currently uses fixed-size buffers and native integer values. The code needs protocol framing, robust partial-send/receive handling, stricter path validation, safer buffer management, persistent naming metadata, and integration tests for server failure and recovery.

- [ ] Add a versioned, length-prefixed message protocol.
- [ ] Replace unsafe string construction with bounded helpers.
- [ ] Handle partial TCP reads/writes and interrupted system calls.
- [ ] Move port/address configuration to command-line flags or config files.
- [ ] Persist naming-server metadata and server registrations.
- [ ] Add health checks, reconnection tests, and backup consistency verification.
- [ ] Add automated integration tests for concurrent clients and server failures.
- [ ] Add authentication, authorization, and path sandboxing.

## Contributors

- [Priet Ukani](https://github.com/priet-ukani)
- [Shivam Mittal](https://github.com/mittalshivam2709)
- [Garvit Gupta](https://github.com/GarvitGuptaIIITH)
