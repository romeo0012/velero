: <<'COMMENT'
git init
git add .
git commit -m "Initial VELERO commit"
git branch -M main
git remote add origin https://github.com/romeo0012/velero.git
git branch -M main
git push -u origin main
COMMENT
git add -A
git commit --amend --no-edit
git push --force-with-lease origin main