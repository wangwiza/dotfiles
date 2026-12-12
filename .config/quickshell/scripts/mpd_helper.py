#!/usr/bin/env python3
"""Talk to MPD over its Unix socket (no mpc / mpd-mpris dependency).

Usage:
  mpd_helper.py watch        Emit one JSON line per state change (long-lived).
  mpd_helper.py cmd <cmd>    Send a single command, e.g. play, pause 1, next.
"""
import json
import os
import socket
import sys
import time

SOCKET_PATH = os.path.join(
    os.environ.get("XDG_RUNTIME_DIR", "/run/user/%d" % os.getuid()),
    "mpd",
    "socket",
)


def connect():
    sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    sock.settimeout(30)
    sock.connect(SOCKET_PATH)
    stream = sock.makefile("r", encoding="utf-8", errors="replace")
    greeting = stream.readline()
    if not greeting.startswith("OK MPD"):
        raise RuntimeError("unexpected greeting: %r" % greeting)
    return sock, stream


def run_command(sock, stream, command):
    sock.sendall((command + "\n").encode("utf-8"))
    result = {}
    while True:
        line = stream.readline()
        if not line:
            raise ConnectionError("mpd closed connection")
        line = line.rstrip("\n")
        if line == "OK":
            return result
        if line.startswith("ACK"):
            raise RuntimeError(line)
        if ": " in line:
            key, value = line.split(": ", 1)
            result[key] = value


def snapshot(sock, stream):
    song = run_command(sock, stream, "currentsong")
    status = run_command(sock, stream, "status")
    return {
        "title": song.get("Title", ""),
        "artist": song.get("Artist", "") or song.get("AlbumArtist", ""),
        "album": song.get("Album", ""),
        "state": status.get("state", ""),
    }


def watch():
    last = None
    while True:
        sock = None
        try:
            sock, stream = connect()
            while True:
                snap = snapshot(sock, stream)
                encoded = json.dumps(snap, ensure_ascii=False)
                if encoded != last:
                    print(encoded, flush=True)
                    last = encoded
                # Block until playback/playlist changes, then re-snapshot.
                sock.sendall(b"idle player playlist\n")
                while True:
                    line = stream.readline()
                    if not line:
                        raise ConnectionError("mpd closed connection")
                    if line.strip() == "OK":
                        break
        except Exception:
            if sock is not None:
                try:
                    sock.close()
                except Exception:
                    pass
            time.sleep(2)


def one_shot(command):
    sock, stream = connect()
    try:
        run_command(sock, stream, command)
    finally:
        sock.close()


if __name__ == "__main__":
    args = sys.argv[1:]
    if args[:1] == ["watch"]:
        watch()
    elif args[:1] == ["cmd"] and len(args) == 2:
        one_shot(args[1])
    else:
        sys.exit(__doc__)
