#

build_dir=$(pwd)

OSX_SDK_VERSION=26.1
OSX_VERSION_MIN=11.0

dpkg --add-architecture arm64
apt-get update
apt-get install -y libarchive-tools scons

git clone --depth 1 https://github.com/tpoechtrager/osxcross

cd osxcross
tools/get_dependencies.sh

curl -fsSL -o "./tarballs/MacOSX${OSX_SDK_VERSION}.sdk.tar.xz" \
    "https://github.com/joseluisq/macosx-sdks/releases/download/${OSX_SDK_VERSION}/MacOSX${OSX_SDK_VERSION}.sdk.tar.xz"
echo 'BUILD step 0'
UNATTENDED=1 OSX_VERSION_MIN=${OSX_VERSION_MIN} ./build.sh

export OSXCROSS_ROOT=$build_dir/osxcross
export PATH=$PATH:$OSXCROSS_ROOT/target/bin

echo 'BUILD step 1'
DISABLE_PARALLEL_ARCH_BUILD=1 JOBS=1 ENABLE_COMPILER_RT_INSTALL=1 ./build_compiler_rt.sh

darwin_ver=darwin25.1

echo 'BUILD step 2'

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
scons platform=macos arch=x86_64 target=editor vulkan_sdk_path=$gd_dir/MoltenVK/MoltenVK/static/MoltenVK.xcframework osxcross_sdk=${darwin_ver} $build_args

cp -r misc/dist/macos_tools.app ./Godot.app
mkdir -p Godot.app/Contents/MacOS
cp bin/godot.macos.editor.x86_64 Godot.app/Contents/MacOS/Godot
chmod +x Godot.app/Contents/MacOS/Godot

echo 'PACKAGE ALL'
cd $gd_dir
cp godot.gdkey bin/
ls -la bin/
rm -rf bin/godot.macos* bin/obj
bsdtar -czf Godot.tgz Godot.app bin/*
