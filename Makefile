FLUTTER  := flutter
ADB      ?= $(shell command -v adb || echo $(HOME)/Library/Android/sdk/platform-tools/adb)
DEVICE   ?= emulator-5554
PHONE    ?= $(shell $(ADB) devices | awk 'NR>1 && $$2=="device" && $$1!~/emulator/ {print $$1; exit}')
PERF_TEST := integration_test/perf/card_swipe_perf_test.dart

.PHONY: format lint metrics build build-android-release test-unit test-integration check check-android-release perf run deploy

format:
	dart format lib test integration_test test_driver tool

lint:
	dart analyze --fatal-infos
	# Analyzer plugins (recporec_lints in analysis_options.yaml) only report when
	# files are named one by one: flutter analyze ignores them and a directory
	# run drops their results (Dart 3.13).
	dart analyze --fatal-infos $$(find lib -name '*.dart')

# DCM rules and metric thresholds from the `dcm` section of
# analysis_options.yaml. Kept out of `check`: DCM is installed separately.
metrics:
	dcm analyze lib
	dcm calculate-metrics lib

build:
	$(FLUTTER) build apk --debug

build-android-release:
	$(FLUTTER) build appbundle --release

test-unit:
	$(FLUTTER) test test

test-integration:
	@if [ -z "$(DEVICE)" ] || ! echo "$(DEVICE)" | grep -q '^emulator-'; then \
		echo "test-integration must run on an Android emulator (for example DEVICE=emulator-5554)"; \
		exit 1; \
	fi
	$(FLUTTER) test -d $(DEVICE) $(wildcard integration_test/*_test.dart)

run:
	$(FLUTTER) run -d $(DEVICE)

deploy:
	$(FLUTTER) build apk --release
	$(ADB) -s $(PHONE) install -r build/app/outputs/flutter-apk/app-release.apk

check: format lint test-unit test-integration build

check-android-release: format lint test-unit build-android-release

# Frame-timing check on a real 90/120 Hz phone (profile mode). Emulators can't
# run it: they neither use high refresh rates nor reflect real GPU timing.
# Results: build/integration_response_data.json
perf:
	@if [ -z "$(PHONE)" ]; then \
		echo "perf needs a connected physical phone (PHONE=<device id>)"; \
		exit 1; \
	fi
	@if [ ! -f "$(PERF_TEST)" ]; then \
		echo "perf test $(PERF_TEST) does not exist yet: it arrives with the card screen"; \
		exit 1; \
	fi
	$(FLUTTER) drive --profile -d $(PHONE) \
		--driver=test_driver/integration_test.dart \
		--target=$(PERF_TEST)
