# List available recipes
default:
    @just --list

# Configure and build all Linux binaries
build:
    @rm -rf build
    @cmake -B build -DCMAKE_POLICY_VERSION_MINIMUM=3.5 .
    @cmake --build build -j$(nproc)

# Build with debug information
debug:
    @rm -rf build
    @cmake -B build -DDEBUG=ON -DCMAKE_POLICY_VERSION_MINIMUM=3.5 .
    @cmake --build build -j$(nproc)

# Configure, build and run the unit tests
test:
    @cmake -B build-unittests -DCMAKE_BUILD_TYPE=Unittests -DCMAKE_POLICY_VERSION_MINIMUM=3.5 .
    @cmake --build build-unittests -j$(nproc)
    @./build-unittests/rehlds/engine_i486 -all

# Build and stage Linux release artifacts under publish/
release: build
    @rm -rf publish/bin/linux32 publish/hlsdk
    @mkdir -p publish/bin/linux32/valve/dlls
    @cp rehlds/lib/linux32/libsteam_api.so publish/bin/linux32/
    @cp build/rehlds/engine_i486.so publish/bin/linux32/
    @cp build/rehlds/dedicated/hlds_linux publish/bin/linux32/
    @cp build/rehlds/HLTV/Console/hltv publish/bin/linux32/
    @cp build/rehlds/HLTV/Core/core.so publish/bin/linux32/
    @cp build/rehlds/HLTV/Proxy/proxy.so publish/bin/linux32/
    @cp build/rehlds/HLTV/DemoPlayer/demoplayer.so publish/bin/linux32/
    @cp build/rehlds/HLTV/Director/director.so publish/bin/linux32/valve/dlls/
    @cp build/rehlds/filesystem/FileSystem_Stdio/filesystem_stdio.so publish/bin/linux32/
    @for f in publish/bin/linux32/*.so publish/bin/linux32/valve/dlls/*.so; do patchelf --set-rpath '$ORIGIN/.' "$f"; done
    @patchelf --set-interpreter /lib/ld-linux.so.2 --set-rpath '$ORIGIN/.' publish/bin/linux32/hlds_linux
    @patchelf --set-interpreter /lib/ld-linux.so.2 --set-rpath '$ORIGIN/.' publish/bin/linux32/hltv
    @cp rehlds/version/appversion.h publish/appversion.h
    @mkdir -p publish/hlsdk
    @rsync -a rehlds/common/ publish/hlsdk/common/
    @rsync -a rehlds/dlls/ publish/hlsdk/dlls/
    @rsync -a rehlds/pm_shared/ publish/hlsdk/pm_shared/
    @rsync -a rehlds/public/ publish/hlsdk/public/ --exclude rehlds/
    @rsync -a rehlds/public/rehlds/ publish/hlsdk/engine

# Build release artifacts and check glibc/ABI compatibility
check-release: release
    @rehlds/version/glibc_test.sh \
        publish/bin/linux32/engine_i486.so \
        publish/bin/linux32/hlds_linux \
        publish/bin/linux32/hltv \
        publish/bin/linux32/core.so \
        publish/bin/linux32/proxy.so \
        publish/bin/linux32/demoplayer.so \
        publish/bin/linux32/valve/dlls/director.so \
        publish/bin/linux32/filesystem_stdio.so

# Remove build outputs
clean:
    @rm -rf build build-unittests publish
