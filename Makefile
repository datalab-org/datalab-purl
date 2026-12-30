.ONESHELL:
SHELL := /bin/sh

build-nginx-config:
	uv run src/build-nginx-configs.py
