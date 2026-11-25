oc apply -f https://github.com/tektoncd/catalog/raw/main/task/git-clone/0.10/git-clone.yaml
oc apply -f https://github.com/tektoncd/catalog/raw/main/task/flake8/0.1/flake8.yaml
oc apply -f tasks.yaml
oc apply -f pvc.yaml
oc apply -f pipeline.yaml
