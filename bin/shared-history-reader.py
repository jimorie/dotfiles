#!/usr/bin/env python3
"""Emit recent unique Bash history entries, newest first, separated by NUL."""

import sys


def reverse_lines(history):
    history.seek(0, 2)
    position = history.tell()
    pending = b""
    while position:
        size = min(position, 65536)
        position -= size
        history.seek(position)
        parts = (history.read(size) + pending).split(b"\n")
        pending = parts[0]
        yield from reversed(parts[1:])
    yield pending


def is_timestamp(line: bytes) -> bool:
    return len(line) >= 2 and line[0] == 35 and 48 <= line[1] <= 57


def entries(history):
    timestamped = is_timestamp(history.read(2))
    history.seek(0, 2)
    size = history.tell()
    if not size:
        return
    history.seek(-1, 2)
    complete = history.read(1) == b"\n"
    lines = reverse_lines(history)
    if not complete:
        next(lines, None)

    command: list[bytes] = []
    for line in lines:
        if is_timestamp(line):
            if timestamped and command:
                yield b"\n".join(reversed(command))
                command.clear()
        elif line:
            if timestamped:
                command.append(line)
            else:
                yield line


def main() -> int:
    if len(sys.argv) not in (2, 3):
        print(f"Usage: {sys.argv[0]} HISTORY_FILE [LIMIT]", file=sys.stderr)
        return 2
    try:
        limit = int(sys.argv[2]) if len(sys.argv) == 3 else 1000
        if limit < 0:
            raise ValueError
    except ValueError:
        print("LIMIT must be a non-negative integer (0 means all)", file=sys.stderr)
        return 2

    try:
        with open(sys.argv[1], "rb") as history:
            seen: set[bytes] = set()
            for count, command in enumerate(entries(history), 1):
                if command not in seen:
                    sys.stdout.buffer.write(command + b"\0")
                    seen.add(command)
                if limit and count >= limit:
                    break
    except OSError as error:
        print(f"history reader: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
