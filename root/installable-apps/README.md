# Installable apps

This folder contains app-installation scripts used by `installapps.sh`. The installer runs the script for each app selected in TrevVM’s `options.json`.

## Adding an app

1. Add an installation script to this folder, such as `example-app.sh`.
2. Connect the app’s selection value in `installer.py` to the matching check in `installapps.sh`.
3. Make sure the script can run unattended during the Docker image build.
4. Test a Docker build with the app selected and unselected.

Scripts are copied into `/installable-apps` during the build. `installapps.sh` removes that directory after installation, so these files are source/build-time scripts—not files users should expect to find in the running image.
