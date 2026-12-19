#

build_dir=$(pwd)

OSX_SDK_VERSION=26.1
OSX_VERSION_MIN=13.3

sudo apt-get update
sudo apt-get install -y libarchive-tools scons

git clone --depth 1 https://github.com/tpoechtrager/osxcross

cd osxcross
sudo tools/get_dependencies.sh

curl -fsSL -o "./tarballs/MacOSX${OSX_SDK_VERSION}.sdk.tar.xz" \
    "https://github.com/joseluisq/macosx-sdks/releases/download/${OSX_SDK_VERSION}/MacOSX${OSX_SDK_VERSION}.sdk.tar.xz"
echo 'BUILD step 0'
UNATTENDED="1" OSX_VERSION_MIN=${OSX_VERSION_MIN} ./build.sh

echo 'BUILD step 1'
DISABLE_PARALLEL_ARCH_BUILD=1 ./build_compiler_rt.sh

export OSXCROSS_ROOT=$build_dir/osxcross
export PATH=$PATH:$OSXCROSS_ROOT/target/bin

# start

# echo 'BUILD Darwin compiler-rt os_version_check'

# CC=x86_64-apple-darwin25.1-clang
# AR=x86_64-apple-darwin25.1-ar

# # 获取当前交叉编译器使用的 runtime 目录
# RTDIR=$($CC -print-runtime-dir)

# echo "CC=$CC"
# echo "Runtime dir=$RTDIR"

# mkdir -p "$RTDIR"

# # 获取当前 Clang 版本，保证源码版本匹配
# CLANG_VERSION=$($CC --version |
#     sed -n '1s/.*version \([0-9][0-9.]*\).*/\1/p')

# echo "Clang version=$CLANG_VERSION"

# LLVM_TAG="llvmorg-${CLANG_VERSION}"

# curl -fsSL \
#     "https://raw.githubusercontent.com/llvm/llvm-project/${LLVM_TAG}/compiler-rt/lib/builtins/os_version_check.c" \
#     -o /tmp/os_version_check.c

# # 编译 x86_64 版本
# $CC \
#     -O2 \
#     -mmacosx-version-min=${OSX_VERSION_MIN} \
#     -c /tmp/os_version_check.c \
#     -o /tmp/os_version_check.o

# # 加入 compiler-rt 静态库
# # 注意：如果原库已经存在，这里是追加成员，不是覆盖整个库
# $AR rcs "$RTDIR/libclang_rt.osx.a" /tmp/os_version_check.o

# echo 'CHECK compiler-rt symbol'

# nm -g "$RTDIR/libclang_rt.osx.a" |
#     grep '__isPlatformVersionAtLeast'

# rm -f /tmp/os_version_check.c /tmp/os_version_check.o

# end

cd $build_dir

gd_ver='4.8'

git clone --depth 1 -b $gd_ver --recursive https://github.com/godotengine/godot
cd godot
gd_dir=$(pwd)

openssl rand -hex 32 >godot.gdkey
export SCRIPT_AES256_ENCRYPTION_KEY=$(cat godot.gdkey)

echo "version=$(git rev-parse --short HEAD)" >>$GITHUB_ENV

curl -fSL -JO https://github.com/KhronosGroup/MoltenVK/releases/download/v1.4.2/MoltenVK-all.tar
bsdtar -xf MoltenVK-all.tar

build_args="$qjs"

echo 'BUILD MACOS'
scons platform=macos arch=x86_64 target=editor vulkan_sdk_path=$gd_dir/MoltenVK/MoltenVK/static/MoltenVK.xcframework osxcross_sdk=darwin25.1 $build_args

cp -r misc/dist/macos_tools.app ./Godot.app
mkdir -p Godot.app/Contents/MacOS
cp bin/godot.macos.editor.x86_64 Godot.app/Contents/MacOS/Godot
chmod +x Godot.app/Contents/MacOS/Godot

# mkdir -p $build_dir/osxcross
# cd $build_dir/osxcross
# if [[ -d "target" ]]; then
#     echo 'target directory existed'
# else
#     ln -sf $build_dir/osxcross target
# fi
# export OSXCROSS_ROOT=$build_dir/osxcross
# export PATH="$build_dir/osxcross/bin:$build_dir/osxcross/target/bin:$PATH"
# export LD_LIBRARY_PATH="$build_dir/osxcross/lib:$build_dir/osxcross/target/lib:$LD_LIBRARY_PATH"
# echo '-----------------------'
# ls $build_dir/osxcross/target/bin

# # macOS needs MoltenVK
# mkdir -p $build_dir/moltenvk
# cd $build_dir/moltenvk
# curl -fSL -JO https://github.com/godotengine/moltenvk-osxcross/releases/download/vulkan-sdk-1.3.283.0-2/MoltenVK-all.tar
# bsdtar -xf MoltenVK*.tar
# rm -rf MoltenVK*.tar
# mv MoltenVK/MoltenVK/include/ MoltenVK/
# mv MoltenVK/MoltenVK/static/MoltenVK.xcframework/ MoltenVK/

# # accesskit-c for Windows, macOS and Linux
# mkdir -p $build_dir/accesskit
# cd $build_dir/accesskit
# curl -fSL -JO https://github.com/godotengine/godot-accesskit-c-static/releases/download/0.18.0/accesskit-c-0.18.0.zip
# bsdtar -xf accesskit*.zip
# rm -rf accesskit*.zip
# mv accesskit-c-* accesskit-c

# # Windows and macOS need ANGLE
# mkdir -p $build_dir/angle
# cd $build_dir/angle
# base_url=https://github.com/godotengine/godot-angle-static/releases/download/chromium%2F7578/godot-angle-static
# curl -fSL -JO $base_url-arm64-llvm-release.zip
# curl -fSL -JO $base_url-x86_64-gcc-13-release.zip
# curl -fSL -JO $base_url-x86_32-gcc-13-release.zip
# curl -fSL -JO $base_url-arm64-macos-release.zip
# curl -fSL -JO $base_url-x86_64-macos-release.zip
# for f in $(ls *.zip); do
#     bsdtar -xf "$f"
#     rm -rf $f
# done

# cd $build_dir
# git clone -b 4.5.1-stable --depth 1 --recursive https://github.com/godotengine/godot
# cd godot
# openssl rand -hex 32 >godot.gdkey
# export SCRIPT_AES256_ENCRYPTION_KEY=$(cat godot.gdkey)
# echo "version=$(git rev-parse --short HEAD)" >>$GITHUB_ENV

# # git clone --depth 1 --recursive https://github.com/mauville-technologies/godot_dragonbones modules/godot_dragonbones && git apply --directory modules/godot_dragonbones $build_dir/4.x_1.patch
# # git clone --depth 1 --recursive https://github.com/quinnvoker/qurobullet modules/qurobullet && git apply --directory modules/qurobullet $build_dir/4.x_2.patch
# # git clone --depth 1 --recursive https://github.com/Zylann/godot_voxel modules/voxel
# # git clone --depth 1 --recursive https://github.com/limbonaut/limboai modules/limboai

# echo 'BUILD MACOS'
# args="osxcross_sdk=darwin22.4 production=yes use_volk=no vulkan_sdk_path=$build_dir/moltenvk angle_libs=$build_dir/angle accesskit_sdk_path=$build_dir/accesskit/accesskit-c"
# scons -Q platform=macos arch=x86_64 target=editor $args
# # scons -Q platform=macos arch=arm64 target=editor $args
# # lipo -create bin/godot.macos.editor.x86_64 bin/godot.macos.editor.arm64 -output bin/godot.macos.editor.universal
# cp -r misc/dist/macos_tools.app ./Godot.app
# mkdir -p Godot.app/Contents/MacOS
# # cp bin/godot.macos.editor.universal Godot.app/Contents/MacOS/Godot
# cp bin/godot.macos.editor.x86_64 Godot.app/Contents/MacOS/Godot
# chmod +x Godot.app/Contents/MacOS/Godot
# # codesign --force --timestamp --options=runtime --entitlements misc/dist/macos/editor.entitlements -s - Godot.app

# echo 'PACKAGE ALL'
# cd $build_dir/godot
# cp godot.gdkey bin/
# ls -la bin/
# rm -rf bin/godot.macos* bin/obj
# bsdtar -czf Godot.tgz Godot.app bin/*
