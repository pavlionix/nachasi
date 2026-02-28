APP   = Nachasi.app
PLIST = Sources/Nachasi/Info.plist

.PHONY: app debug run install test clean

# Release build → Nachasi.app in project root
app:
	swift build -c release
	rm -rf $(APP)
	mkdir -p $(APP)/Contents/MacOS
	cp .build/release/Nachasi $(APP)/Contents/MacOS/
	cp $(PLIST) $(APP)/Contents/
	codesign --sign - --force --deep $(APP)

# Debug build → .app without blocking terminal
debug:
	swift build
	rm -rf .build/Nachasi-Debug.app
	mkdir -p .build/Nachasi-Debug.app/Contents/MacOS
	cp .build/debug/Nachasi .build/Nachasi-Debug.app/Contents/MacOS/
	cp $(PLIST) .build/Nachasi-Debug.app/Contents/
	codesign --sign - --force --deep .build/Nachasi-Debug.app
	pkill -x Nachasi 2>/dev/null || true
	sleep 0.3
	open .build/Nachasi-Debug.app

# Build release and launch
run: app
	pkill -x Nachasi 2>/dev/null || true
	sleep 0.3
	open $(APP)

# Copy release build to /Applications
install: app
	cp -r $(APP) /Applications/

test:
	swift run NachasiTests

clean:
	rm -rf .build $(APP)
