# Tekton CI Pipeline

A Tekton pipeline that clones a Python application, lints it, runs its unit
tests, and builds a container image. It was built while following the IBM
Skills Network Tekton labs on an OpenShift cluster.

## What the pipeline does

| Stage | Task | What it does |
|---|---|---|
| `init` | `cleanup` | Empties the shared workspace so old files cannot block the next run |
| `clone` | `git-clone` | Clones the repository (Tekton Catalog task) |
| `lint` | `flake8` | Checks the Python code style (Tekton Catalog task) |
| `tests` | `nose` | Installs the requirements and runs the unit tests with nosetests |
| `build` | `buildah` | Builds the image from the repo's Dockerfile and pushes it (ClusterTask) |
| `deploy` | `echo` | Placeholder that prints a message; a real deploy comes later |

The stages run in that order, each one after the one before it.

## Files

| File | Contents |
|---|---|
| `tasks.yaml` | The `echo`, `cleanup` and `nose` tasks |
| `pvc.yaml` | A 1Gi volume claim, `pipelinerun-pvc`, used as the shared workspace |
| `pipeline.yaml` | The `cd-pipeline` pipeline |
| `setup.sh` | Installs the catalog tasks and applies everything above |

## Parameters

| Parameter | Default | Meaning |
|---|---|---|
| `repo-url` | none (required) | Git repository to clone |
| `branch` | `main` | Branch to clone |
| `build-image` | none (required) | Full name and tag of the image to build and push |

## Set up

Run these from a terminal that is logged in to the cluster (`oc project`
should show your project):

    git clone https://github.com/sthembisonxumalo1998-arch/tekton-ci-pipeline-.git
    cd tekton-ci-pipeline-
    bash setup.sh

Then check that everything is there:

    tkn task list
    tkn pipeline list
    oc get pvc

You should see the tasks `cleanup`, `echo`, `flake8`, `git-clone` and `nose`,
the pipeline `cd-pipeline`, and the volume claim `pipelinerun-pvc`. The claim
shows `Pending` until the first run uses it, which is normal.

## Run the pipeline

Replace `YOUR-PROJECT` with your OpenShift project name:

    tkn pipeline start cd-pipeline \
      -p repo-url="https://github.com/ibm-developer-skills-network/wtecc-CICD_PracticeCode.git" \
      -p branch="main" \
      -p build-image="image-registry.openshift-image-registry.svc:5000/YOUR-PROJECT/cd-image:latest" \
      -w name=pipeline-workspace,claimName=pipelinerun-pvc \
      --showlog

A full run takes about 3 to 5 minutes. The `build` stage is the slowest.

## Check the result

    tkn pipelinerun ls
    oc get imagestream

The newest run should show `Succeeded`, and `cd-image` should show a recent
update time.

## Notes

- `buildah` is a ClusterTask, so the pipeline refers to it with
  `kind: ClusterTask`. Without that line Tekton looks for a normal task and
  fails.
- `TLSVERIFY` is set to `false` for the build because the cluster's built-in
  registry uses an internal certificate.
- The tasks `git-clone` and `flake8` come from the Tekton Catalog.
- The `nose` task runs on Python 3.9, because nose does not work on newer
  Python versions.
- The repo name ends with a hyphen. If you rename it on GitHub, change the
  clone address above to match.

## Troubleshooting

| Symptom | Likely cause |
|---|---|
| `Pipeline name cd-pipeline does not exist` | The environment was reset, so run `bash setup.sh` again |
| The run asks for a value for `build-image` | The `-p build-image=...` flag was left out |
| `task not found` for `buildah` | `kind: ClusterTask` is missing from the `build` stage |
| The `clone` stage fails with a permission error | The `init` stage did not clear the old workspace files |

## Next steps

- Replace the `deploy` placeholder with a real deployment of the built image.
- Trigger the pipeline from GitHub with a Tekton EventListener.
