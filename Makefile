SCHEME      ?= Lume
PROJECT     ?= Lume.xcodeproj
DESTINATION ?= platform=iOS Simulator,name=iPhone 17

.PHONY: bootstrap lint lint-fix format build test clean

bootstrap: ## Install tooling (Homebrew)
	brew bundle --file=Brewfile

lint: ## SwiftLint (strict)
	swiftlint lint --strict

lint-fix: ## SwiftLint autocorrect
	swiftlint --fix

format: ## SwiftFormat
	swiftformat .

build: ## Build for simulator
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -destination '$(DESTINATION)' -quiet build

test: ## Run unit + UI tests
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -destination '$(DESTINATION)' -quiet test

clean:
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) clean
	rm -rf DerivedData
