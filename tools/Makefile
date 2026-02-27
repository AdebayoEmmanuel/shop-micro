# Makefile for the tools directory

# This Makefile provides commands to build and run the health check tool.

.PHONY: build run clean

build:
	go build -o healthcheck ./healthcheck/main.go

run: build
	./healthcheck

clean:
	rm -f healthcheck