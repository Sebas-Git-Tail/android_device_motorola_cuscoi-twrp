# TWRP 3.7.1_14 for the Motorola Edge 50 Fusion (cuscoi)

Unofficial TWRP for the Snapdragon 7s Gen 2 **Motorola Edge 50 Fusion (`cuscoi`)**, running Android 16 firmware with kernel 6.6.
It decrypts `/data` with your PIN. **This is a beta**: it was tested on a single phone, an XT2429-2 (RETEU) on `W1UUIS36H.110-51-1-4`.

Do not flash it on `cusco` (Snapdragon 6 Gen 1) or on any other model. You do this at your own risk.

## Status

Tested on the phone:

- Boots; screen, touch and ADB work
- FBE + metadata decryption of the main user with a PIN, including wrapped keys and Gatekeeper/KeyMint over AIDL
- Reading internal storage and copying files with `adb pull`
- Reading every partition over ADB (used for a full, hash-checked firmware backup)

**`/data` is read-only on purpose.** TWRP cannot write to internal storage, so you cannot save backups there or delete files.
`Wipe` and `Format Data` are **not** blocked and really erase your data.

Not tested: installing ZIPs, backup/restore from the TWRP menu, MTP, USB OTG, fastbootd, vibration, pattern/password locks,
Android 15 firmware, other variants of the phone.

Not decrypted: other profiles, such as Motorola's Secure Folder. TWRP does not try your PIN on them.

## Install

You need an unlocked bootloader. **Unlocking it wipes the phone.** Keep a copy of your stock `recovery.img` first.

```
fastboot getvar current-slot
fastboot flash recovery_a twrp-3.7.1_14-cuscoi-20261217-beta1.img    # recovery_b if your current slot is b
fastboot reboot recovery
```

Enter your PIN on the phone. To go back, flash the stock `recovery.img` to the same slot.

The published image is the one that was tested, except for the build user and host names in `prop.default` (34 bytes), which
were replaced to remove personal data. After that change it was booted in QEMU, not on the phone.

## Protections

The decryption code of TWRP was changed so that it does not touch the phone's keys. Every blocked action logs `SEGURO:`.

- keystore2 never calls `deleteKey`, `deleteAllKeys` or `upgradeKey` on the secure hardware. Its garbage collector tried to
  delete more than 1700 keys on the test phone, so do not remove this.
- vold does not create, replace, rename or destroy keys, or prepare directories in `/data`
- `/data` is mounted read-only and its block device is locked
- KeyMint gets the Android version and patch level of the installed system. If they cannot be read, decryption does not start.

## Build

```
repo init -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-14.1
repo sync
git clone https://github.com/Sebas-Git-Tail/android_device_motorola_cuscoi-twrp -b twrp-14.1 device/motorola/cuscoi
device/motorola/cuscoi/tools/apply-patches.sh
repo sync external/guava
export ALLOW_MISSING_DEPENDENCIES=true
source build/envsetup.sh && lunch twrp_cuscoi-ap2a-eng && mka recoveryimage
device/motorola/cuscoi/tools/pack.sh twrp-cuscoi.img
```

Set `CUSCOI_NOCRYPTO=true` to build without decryption. `patches/` has every change made outside this tree, with the exact base
commit of each repository in `patches/BASES`. If the image comes out without a theme, delete `out/soong/build*.ninja` and rebuild.

## Credits

- [TeamWin](https://github.com/TeamWin) for TWRP
- [Motorola-Parrot](https://github.com/Motorola-Parrot/android_device_motorola_cuscoi-twrp), Rakhshan Ali and the earlier authors of the device tree this is based on
- Jamie Leigh Falconer for the pending TWRP patches in `patches/bootable_recovery/0001` to `0004`
- The changes in this repository were written with Claude Code (Anthropic)

The kernel, DTB and vendor binaries come from Motorola's stock firmware and belong to their owners. The patches keep the license of
the project they apply to (`bootable/recovery` is GPL-3.0).
