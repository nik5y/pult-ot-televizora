#!/bin/zsh

set -u

print_value() {
  printf "%-18s %s\n" "$1" "$2"
}

print_value "macOS" "$(sw_vers -productVersion)"
print_value "architecture" "$(uname -m)"
print_value "Xcode path" "$(xcode-select -p 2>/dev/null || printf "not selected")"
print_value "Swift" "$(swift --version 2>/dev/null | head -n 1)"
print_value "XcodeGen" "$(xcodegen --version 2>/dev/null || printf "not installed")"

if xcodebuild -version >/tmp/pult-xcode-version 2>/tmp/pult-xcode-error; then
  print_value "Xcode" "$(tr '\n' ' ' </tmp/pult-xcode-version)"
  printf "\nReady to generate and build Pult.\n"
  exit 0
fi

printf "\nFull Xcode is not active.\n"
cat /tmp/pult-xcode-error
printf "\nRead docs/PREREQUISITES.md, install a compatible Xcode, then run:\n"
printf "  sudo xcode-select -s /Applications/Xcode.app/Contents/Developer\n"
exit 1
