"""Push local commits (on top of the remote branch head) via the GitHub git-data API.
Usage: python3 api_push.py <repo_dir> <owner/repo> <branch>
Replays each local commit not on the remote: blobs for changed files, tree on base, commit, then moves the ref."""
import sys, subprocess, json, base64, urllib.request, urllib.error

repo_dir, slug, branch = sys.argv[1:4]
API = "https://api.github.com/repos/" + slug
H = {"Accept": "application/vnd.github+json", "User-Agent": "hark"}

def call(method, path, body=None):
    req = urllib.request.Request(API + path, method=method, headers=H,
                                 data=json.dumps(body).encode() if body is not None else None)
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            return json.loads(r.read())
    except urllib.error.HTTPError as e:
        sys.exit("%s %s -> %s %s" % (method, path, e.code, e.read()[:300]))

def git(*a):
    return subprocess.run(["git", "-C", repo_dir] + list(a), capture_output=True, check=True).stdout

remote = call("GET", "/git/ref/heads/" + branch)["object"]["sha"]
commits = git("rev-list", "--reverse", "%s..HEAD" % remote).decode().split()
parent = remote
for c in commits:
    base_tree = call("GET", "/git/commits/" + parent)["tree"]["sha"]
    import concurrent.futures as cf
    def one(line):
        st, path = line.split("\t", 1)
        if st == "D":
            return {"path": path, "mode": "100644", "type": "blob", "sha": None}
        data = git("show", "%s:%s" % (c, path))
        b = call("POST", "/git/blobs", {"content": base64.b64encode(data).decode(), "encoding": "base64"})
        mode = git("ls-tree", c, "--", path).decode().split()[0]
        return {"path": path, "mode": mode, "type": "blob", "sha": b["sha"]}
    with cf.ThreadPoolExecutor(8) as ex:
        tree = list(ex.map(one, git("diff-tree", "--no-commit-id", "-r", "--name-status", c).decode().splitlines()))
    t = call("POST", "/git/trees", {"base_tree": base_tree, "tree": tree})
    msg = git("log", "-1", "--format=%B", c).decode()
    nc = call("POST", "/git/commits", {"message": msg, "tree": t["sha"], "parents": [parent]})
    parent = nc["sha"]
    print("pushed", c[:7], "->", parent[:7], msg.splitlines()[0])
call("PATCH", "/git/refs/heads/" + branch, {"sha": parent})
print("ref", branch, "=", parent)
