#!/usr/bin/env python3
"""Replay local git commits (remote/main..HEAD) onto GitHub main through the REST git-data API.
Usage: python3 push_api.py <repo_dir>   (credentials are injected on api.github.com)"""
import base64, json, subprocess, sys, urllib.request

REPO = "Aboumansour111/naghi-platformer"
API = "https://api.github.com/repos/" + REPO
d = sys.argv[1]


def git(*a, binary=False):
    out = subprocess.run(["git", "-C", d] + list(a), check=True, capture_output=True).stdout
    return out if binary else out.decode()


def call(method, path, body=None):
    req = urllib.request.Request(API + path, method=method,
                                 data=None if body is None else json.dumps(body).encode(),
                                 headers={"Accept": "application/vnd.github+json", "User-Agent": "hark",
                                          "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            return json.loads(r.read() or b"{}")
    except urllib.error.HTTPError as e:
        sys.exit("HTTP %s %s %s: %s" % (e.code, method, path, e.read()[:400]))


remote = call("GET", "/git/ref/heads/main")["object"]["sha"]
base = git("rev-parse", "origin/main").strip()
if remote != base:
    sys.exit("remote main %s != local origin/main %s: fetch/rebase first" % (remote, base))
commits = git("rev-list", "--reverse", base + "..HEAD").split()
parent = remote
for c in commits:
    pc = c + "^"
    changes = git("diff", "--name-status", "--no-renames", pc, c).splitlines()
    tree = []
    for line in changes:
        st, path = line.split("\t", 1)
        if st == "D":
            tree.append({"path": path, "mode": "100644", "type": "blob", "sha": None})
            continue
        data = git("show", "%s:%s" % (c, path), binary=True)
        blob = call("POST", "/git/blobs", {"content": base64.b64encode(data).decode(), "encoding": "base64"})
        mode = git("ls-tree", c, "--", path).split()[0]
        tree.append({"path": path, "mode": mode, "type": "blob", "sha": blob["sha"]})
    ptree = call("GET", "/git/commits/" + parent)["tree"]["sha"]
    nt = call("POST", "/git/trees", {"base_tree": ptree, "tree": tree})
    want_tree = git("rev-parse", c + "^{tree}").strip()
    msg = git("log", "-1", "--format=%B", c)
    an, ae, ad = git("log", "-1", "--format=%an%x00%ae%x00%aI", c).strip().split("\x00")
    nc = call("POST", "/git/commits", {"message": msg, "tree": nt["sha"], "parents": [parent],
                                        "author": {"name": an, "email": ae, "date": ad}})
    if nt["sha"] != want_tree:
        sys.exit("tree mismatch for %s (%s vs %s)" % (c, nt["sha"], want_tree))
    parent = nc["sha"]
    print("pushed", c[:8], "->", parent[:8], msg.splitlines()[0][:70])
call("PATCH", "/git/refs/heads/main", {"sha": parent, "force": False})
print("main ->", parent)
