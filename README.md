# CyanogenMod 13.0 device tree for Nubia Z9 Max (NX513J)

Nubia Z9 Max(NX513J, msm8939)용 CM 13.0(Android 6.0.1) 디바이스 트리입니다.
Bauuuuu의 [android_device_zte_nx512j](https://github.com/Bauuuuu/android_device_zte_nx512j) (cm-13.0)를 바탕으로 NX513J에 맞게 수정했습니다.

| 항목 | 내용 |
|---:|:---|
| SoC | Qualcomm MSM8939 Snapdragon 615 (Cortex-A53 4+4) |
| GPU | Adreno 405 |
| 화면 | 1080x1920 |
| 후면 카메라 | 13MP (4160x3120) |
| 전면 카메라 | 8MP (IMX219) |
| 순정 펌웨어 | NX513J_7.12 (Android 5.1.1), 모뎀 `NX513J_Z0_CN` |

## 작동 현황

2026-12-06 기준, 실제 기기(NX513J, 중국판 모뎀)에서 확인한 결과입니다.

| 기능 | 상태 | 비고 |
|---|:---:|---|
| 부팅 | ✅ | 일반 부팅 약 50초 |
| 디스플레이 / GPU | ✅ | 순정 Adreno 블롭 |
| 터치 | ✅ | |
| WiFi | ✅ | 2.4/5GHz (pronto, prima 드라이버) |
| 블루투스 | ✅ | |
| 오디오 (스피커/이어폰) | ✅ | |
| 카메라 (전·후면) | ✅ | 미리보기, 사진 촬영 |
| 센서 | ✅ | 가속도, 자이로, 지자기(나침반), 조도, 근접, 홀 |
| GPS | ✅ | 순정 `gps.default.so` HAL |
| 셀룰러 (통화/데이터) | ❓ | 미검증. SIM 없이 시험함. 국내 KT는 VoLTE(TTA VoLTE 2.0)가 필요해 사실상 사용 불가 |
| 동영상 녹화, NFC, 지문 등 | ❓ | 미검증 |

알려진 사항:

- SELinux는 permissive입니다 (`androidboot.selinux=permissive`).
- Widevine L3 DRM 라이브러리는 drmserver를 죽이기 때문에 넣지 않았습니다 (DRM 콘텐츠 재생 불가).

## 빌드 방법

### 1. 소스 받기

CM 13.0 소스를 받은 뒤 `.repo/local_manifests/nx513j.xml`을 추가합니다.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
  <remote name="gh" fetch="https://github.com/" />

  <project path="device/nubia/nx513j" name="lq0920084/android_device_zte_nx512j" remote="gh" revision="cm13-nx513j" />
  <project path="kernel/nubia/msm8939" name="lq0920084/NX512J_kernel" remote="gh" revision="cm13-nx513j" />

  <project path="device/qcom/common" name="LineageOS/android_device_qcom_common" remote="gh" revision="cm-13.0" />
  <project path="external/stlport" name="LineageOS/android_external_stlport" remote="gh" revision="cm-13.0" />
  <project path="external/sony/boringssl-compat" name="LineageOS/android_external_sony_boringssl-compat" remote="gh" revision="cm-13.0" />
  <project path="vendor/qcom/opensource/cryptfs_hw" name="LineageOS/android_vendor_qcom_opensource_cryptfs_hw" remote="gh" revision="cm-13.0" />
</manifest>
```

```bash
repo sync -c -j8
```

### 2. 벤더 블롭 추출

독점 블롭은 저장소에 포함되어 있지 않습니다. 순정 NX513J_7.12 펌웨어에서 추출해야 합니다.

```bash
cd device/nubia/nx513j
./extract-files.sh                    # 순정 ROM이 설치된 기기에서 adb로 추출
./extract-files.sh /path/to/rom       # 또는 순정 ROM을 푼 디렉터리에서 추출 (system/ 이 들어 있는 상위 디렉터리)
```

`vendor/nubia/nx513j`가 생성됩니다. 블롭 목록은 `proprietary-files.txt`에 있습니다.

### 3. 빌드

CM 13.0은 Ubuntu 16.04 + OpenJDK 8 환경이 필요합니다. 최신 배포판에서는 Docker를 쓰는 것이 편합니다.

```dockerfile
FROM ubuntu:16.04
ENV DEBIAN_FRONTEND=noninteractive
RUN dpkg --add-architecture i386 && apt-get update && apt-get install -y --no-install-recommends \
    openjdk-8-jdk git ca-certificates curl wget bc bison flex build-essential ccache \
    g++-multilib gcc-multilib gnupg gperf imagemagick lib32ncurses5-dev lib32readline6-dev \
    lib32z1-dev libesd0-dev liblz4-tool libncurses5-dev libsdl1.2-dev libssl-dev libwxgtk3.0-dev \
    libxml2 libxml2-utils lzop pngcrush rsync schedtool squashfs-tools xsltproc zip unzip zlib1g-dev \
    python python3 cpio kmod file procps locales maven libc6-dev-i386 x11proto-core-dev libx11-dev \
    libgl1-mesa-dev && locale-gen en_US.UTF-8 && rm -rf /var/lib/apt/lists/*
ENV LANG=en_US.UTF-8 LC_ALL=C USE_CCACHE=1
```

```bash
docker build -t cm13-build .
docker run --rm -it -u $(id -u):$(id -g) -v "$PWD":"$PWD" -w "$PWD" cm13-build bash

# 컨테이너 안에서
export USER=$(whoami)        # jack-admin이 USER 변수를 요구함
export ANDROID_JACK_VM_ARGS="-Xmx8g -Dfile.encoding=UTF-8 -XX:+TieredCompilation"
source build/envsetup.sh
lunch cm_nx513j-userdebug
make -j$(nproc) bacon
```

결과물: `out/target/product/nx513j/cm-13.0-*-UNOFFICIAL-nx513j.zip`

### 4. 설치

TWRP에서 설치합니다. 처음 설치할 때는 data/cache/dalvik/system을 초기화하세요.

이 기기에 많이 쓰이는 TWRP 3.1.1은 자신을 `NX512J`로 인식해서 zip의 기기 확인(assert)에 걸립니다.
이 경우 zip 안의 `META-INF/com/google/android/updater-script` 첫 줄의 `assert(...)`를 지운 사본으로 설치하세요.

## 빌드 시 주의사항

- **SELinux 정책 버전**: CM 13.0의 sepolicy는 policydb 30(ioctl xperms)입니다. 커널 `cm13-nx513j` 브랜치에는 이를 위한 SELinux 백포트가 들어 있습니다. 순정 3.10 커널을 그대로 쓰면 정책을 읽지 못하고 recovery로 재부팅됩니다.
- **블롭 교체 시**: `out/`에 이미 같은 경로의 파일이 있고 새 블롭의 수정 시각이 더 오래되면, 빌드가 다시 복사하지 않습니다. 블롭을 바꿨다면 `out/target/product/nx513j/system/` 쪽 파일을 지운 뒤 빌드하세요. 목록에서 뺀 블롭도 `out/`에서 직접 지워야 합니다.
- **LD_SHIM_LIBS**: `libboringssl-compat` 심은 필요한 블롭(Adreno EGL/GLES/OpenCL, mmqjpeg, wvdrm, libams)에만 적용합니다. `libcrypto.so`에 전역으로 걸면 zygote에 로그 소켓이 남아 system_server를 fork하지 못합니다.
- **akmd**: `akmd09911`은 `init.qcom.rc`에서 한 번만 실행해야 합니다. 두 개가 동시에 돌면 카메라를 켤 때 기기가 리셋됩니다.
- **GPS**: 순정 `libloc_eng`와 맞는 순정 `gps.default.so`를 씁니다. 소스의 `gps.msm8916` HAL은 순정 위치 라이브러리와 맞지 않아 로드되지 않습니다.

## 크레딧

- [Bauuuuu](https://github.com/Bauuuuu): NX512J 디바이스 트리, msm8939 커널 (cm-13.0 / cm-14.1)
- The CyanogenMod / LineageOS Project
