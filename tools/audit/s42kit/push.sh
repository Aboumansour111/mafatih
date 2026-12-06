set -e
cd /workspace/work/mafatih-audit
git config core.quotePath false
python3 tools/audit/api_push.py . Aboumansour111/mafatih content-audit
git fetch -q --depth 5 origin content-audit
git reset -q --soft FETCH_HEAD
git ls-remote origin content-audit
curl -s https://api.github.com/repos/Aboumansour111/mafatih/commits/content-audit | python3 -c "import sys,json;d=json.load(sys.stdin);print(d['sha'][:7],'parent',[p['sha'][:7] for p in d['parents']],d['commit']['message'].splitlines()[0])"
