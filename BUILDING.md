# Building FABLE from source

## Target
- iPhone 6s (arm64)
- iOS 15.8.8
- Rootless jailbreak package
- Dopamine / Sileo

## Build prerequisites
Install Theos and an iOS SDK on a Mac or Linux build host. Install the rootless toolchain and an appropriate package manager/dependency setup for the jailbreak environment.

## Build
From the repository root:

    make clean
    make package

Theos places the generated package under:

    packages/

The package target is configured for arm64 and rootless paths.

## Automated GitHub build

The repository includes `.github/workflows/build.yml`. A push to `main` starts a Theos build. If it succeeds, open the repository Actions tab, open the latest “Build FABLE rootless package” run, and download the `FABLE-rootless-deb` artifact. The artifact is temporary and is not a GitHub Release.

## Install
Transfer the generated .deb to the jailbroken iPhone and install it with Sileo. Keep a recovery method available before installing experimental SpringBoard tweaks.

## First test sequence
1. Install while prepared to disable the tweak from jailbreak safe mode.
2. Confirm SpringBoard starts and the software island appears.
3. Long-press the software island to open FABLE Customise.
4. Open each Studio preview and save settings.
5. Test selected native apps one at a time.
6. Check crash logs before enabling further hooks.

## Important
This repository has not yet been compiled in a Theos environment or tested on an iPhone 6s. The preview studios are implemented as separate FABLE interfaces; they do not yet replace the native Lock Screen, Home Screen or Control Centre. Do not interpret a successful package build as proof of runtime compatibility.
