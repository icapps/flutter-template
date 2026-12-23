#!/bin/bash
# iOS offers to save the password after a login, in a dialog that Maestro can't see. This turns that off for one simulator.
# The simulator restarts. Erasing the simulator turns it on again.
#
# Usage: disable_password_saving.sh <simulator udid>
set -euo pipefail

udid="$1"
data="$HOME/Library/Developer/CoreSimulator/Devices/$udid/data"
key="restrictedBool.allowPasswordAutoFill.value"
files=(
  "$data/Containers/Shared/SystemGroup/systemgroup.com.apple.configurationprofiles/Library/ConfigurationProfiles/UserSettings.plist"
  "$data/Library/UserConfigurationProfiles/EffectiveUserSettings.plist"
  "$data/Library/UserConfigurationProfiles/PublicInfo/PublicEffectiveUserSettings.plist"
)

# The files exist after the first start of the simulator
xcrun simctl bootstatus "$udid" -b > /dev/null
xcrun simctl shutdown "$udid"
for file in "${files[@]}"; do
  plutil -replace "$key" -bool NO "$file"
done
xcrun simctl bootstatus "$udid" -b > /dev/null
echo "Password saving is off on $udid"
