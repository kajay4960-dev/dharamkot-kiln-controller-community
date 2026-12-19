# Security policy

## Reporting a vulnerability

Please do **not** open a public issue for security problems.

Use GitHub's private vulnerability reporting on this repository
(Security tab -> "Report a vulnerability"). Include:

- what is affected (file, example, version or commit),
- how to reproduce it,
- what an attacker could do with it.

This is a one-maintainer project with no paid support. The aim is a first
reply within 14 days, but this is not guaranteed. Reports about something
that could make a real kiln unsafe are handled first.

## Scope

In scope: code in this repository, including the ESP32 examples and the
Flutter packages.

Out of scope: the private production system this edition came from, and
third-party libraries (report those upstream).

## Safety issues

A bug that could make someone's real kiln unsafe if they copied an example is
treated as a security issue. Report it the same way. See also `SAFETY.md`.

## Secrets

This repository must never contain credentials, IP addresses of real
installations, or device secrets. None of the examples need a network or a
password: they print to the USB serial port. `.gitignore` also blocks
common secret files (`.env`, `secrets.h`, `*.pem`) as a second guard.
