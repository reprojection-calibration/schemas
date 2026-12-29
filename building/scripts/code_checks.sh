#!/bin/bash

set -eou pipefail

cd /temporary

echo "Checking the shell scripts..."
find building -iname '*.sh' -print0 | xargs --null shellcheck

echo "Checking VERSION..."
[[ "$(cat VERSION)" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || {
    echo "VERSION must contain only a version like 1.2.3."
    exit 1
}

echo "Compiling the protobuf files..."
protoc --proto_path=proto --descriptor_set_out=/dev/null proto/*.proto

echo "Creating the SQL tables and triggers..."
database="$(mktemp)"
for file in sql/*_table.sql sql/*_trigger.sql; do
    echo "${file}"
    sqlite3 -bail "${database}" < "${file}"
done

# EXPLAIN compiles a query against the tables without running it, so the queries need no parameter values.
# Turning dqs_dml off makes a typo in a quoted column name an error instead of a string.
echo "Compiling the SQL queries..."
for file in sql/*.sql; do
    [[ "${file}" == *_table.sql || "${file}" == *_trigger.sql ]] && continue
    echo "${file}"
    { echo "EXPLAIN"; cat "${file}"; } |
        sqlite3 -bail -cmd ".dbconfig dqs_dml off" -cmd "PRAGMA foreign_keys = ON" "${database}" > /dev/null
done
