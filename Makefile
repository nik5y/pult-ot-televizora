.PHONY: doctor project open test

doctor:
	./scripts/doctor.sh

project:
	xcodegen generate

open: project
	open Pult.xcodeproj

test: project
	xcodebuild test \
		-project Pult.xcodeproj \
		-scheme Pult \
		-destination 'platform=iOS Simulator,name=iPhone 16 Pro,OS=latest'
