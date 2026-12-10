CC ?= gcc
BUILD_DIR ?= build
CPPFLAGS ?= -Isrc
CFLAGS ?= -std=gnu11 -O2 -g -Wall -Wextra -Wno-unused-parameter
LDLIBS ?= -pthread

.PHONY: all clean check help

all: $(BUILD_DIR)/naming_server $(BUILD_DIR)/storage_server $(BUILD_DIR)/client

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/naming_server: src/naming_server.c src/extra_functions.c src/extra_functions.h | $(BUILD_DIR)
	$(CC) $(CPPFLAGS) $(CFLAGS) src/naming_server.c src/extra_functions.c -o $@ $(LDLIBS)

$(BUILD_DIR)/storage_server: src/storage_server.c | $(BUILD_DIR)
	$(CC) $(CPPFLAGS) $(CFLAGS) src/storage_server.c -o $@ $(LDLIBS)

$(BUILD_DIR)/client: src/client.c | $(BUILD_DIR)
	$(CC) $(CPPFLAGS) $(CFLAGS) src/client.c -o $@ $(LDLIBS)

check: all
	@echo "All NetworkFileSystem binaries compiled successfully."

clean:
	rm -rf $(BUILD_DIR) src/a.out src/A/a.out src/S/a.out src/storage_server

help:
	@echo "make        Build naming server, storage server, and client"
	@echo "make check  Build all targets (CI smoke check)"
	@echo "make clean  Remove generated binaries"
