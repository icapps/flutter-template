#!/bin/bash
set -e
cd "$(dirname "$0")/../.."

echo "Setup 1/5: Rename the project"
tool/setup/rename_project.sh

echo "Setup 2/5: Remove the example code"
tool/setup/strip_boilerplate_project.sh

echo "Setup 3/5: Create the Android keystores"
tool/setup/android_keystore_generator.sh

echo "Setup 4/5: Format the code"
tool/format.sh

echo "Setup 5/5: Remove the setup scripts"
tool/setup/remove_setup_scripts.sh
