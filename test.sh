#!/bin/bash
# OnePlus 6T (fajita) EDL Flash Script using edl-ng
# Run from the directory containing your firmware files.
# Device must be in EDL mode (9008) before running.
# Enter EDL: power off, hold Vol Up + Vol Down, plug USB

set -e

LOADER="prog_firehose_ddr.elf"
BASE="edl-ng --loader $LOADER --memory UFS"

echo "=== OnePlus 6T EDL Flash Script (edl-ng) ==="
echo ""

# ── Verify device is present ────────────────────────────────────────
echo "Checking for EDL device..."
lsusb | grep 9008 || { echo "ERROR: Device not in EDL mode. Aborting."; exit 1; }
echo ""

# ── Bootloader chain (LUN 1 / critical partitions) ──────────────────
echo "[1/9] Flashing XBL..."
$BASE write-part xbl_a xbl.elf
$BASE write-part xbl_b xbl.elf
$BASE write-part xbl_config_a xbl_config.elf
$BASE write-part xbl_config_b xbl_config.elf

echo "[2/9] Flashing ABL..."
$BASE write-part abl_a abl.elf
$BASE write-part abl_b abl.elf

echo "[3/9] Flashing TZ / HYP / secure firmware..."
$BASE write-part tz_a tz.mbn
$BASE write-part tz_b tz.mbn
$BASE write-part hyp_a hyp.mbn
$BASE write-part hyp_b hyp.mbn
$BASE write-part devcfg_a devcfg.mbn
$BASE write-part devcfg_b devcfg.mbn
$BASE write-part storsec_a storsec.mbn
$BASE write-part storsec_b storsec.mbn
$BASE write-part apdp_a apdp.mbn
$BASE write-part apdp_b apdp.mbn
$BASE write-part msadp_a msadp.mbn
$BASE write-part msadp_b msadp.mbn
$BASE write-part cmnlib_a cmnlib.mbn
$BASE write-part cmnlib_b cmnlib.mbn
$BASE write-part cmnlib64_a cmnlib64.mbn
$BASE write-part cmnlib64_b cmnlib64.mbn
$BASE write-part keymaster_a km4.mbn
$BASE write-part keymaster_b km4.mbn
$BASE write-part aop_a aop.mbn
$BASE write-part aop_b aop.mbn

echo "[4/9] Flashing DSP / modem / bluetooth..."
$BASE write-part dsp_a dspso.bin
$BASE write-part dsp_b dspso.bin
$BASE write-part modem_a NON-HLOS.bin
$BASE write-part modem_b NON-HLOS.bin
$BASE write-part bluetooth_a BTFM.bin
$BASE write-part bluetooth_b BTFM.bin

echo "[5/9] Flashing QUP firmware..."
$BASE write-part qupfw_a qupv3fw.elf
$BASE write-part qupfw_b qupv3fw.elf

echo "[6/9] Flashing boot / dtbo / vbmeta..."
$BASE write-part boot_a boot.img
$BASE write-part boot_b boot.img
$BASE write-part dtbo_a dtbo.img
$BASE write-part dtbo_b dtbo.img
$BASE write-part vbmeta_a vbmeta.img
$BASE write-part vbmeta_b vbmeta.img

echo "[7/9] Flashing logo / config / sec / param..."
$BASE write-part LOGO_a logo.bin
$BASE write-part LOGO_b logo.bin
$BASE write-part config config.bin
$BASE write-part sec sec.dat
$BASE write-part param param.bin
$BASE write-part logfs logfs_ufs_8mb.bin

# UFS fw partitions (matched to your chip vendor)
# These map to the fw_4j1ed and fw_4u1ea partitions seen in getvar
$BASE write-part fw_4j1ed_a 4j1ed.bin
$BASE write-part fw_4j1ed_b 4j1ed.bin
$BASE write-part fw_4u1ea_a 4u1ea.bin
$BASE write-part fw_4u1ea_b 4u1ea.bin

echo "[8/9] Flashing system / vendor / odm / op partitions..."
$BASE write-part system_a system.img
$BASE write-part system_b system.img
$BASE write-part vendor_a vendor.img
$BASE write-part vendor_b vendor.img
$BASE write-part odm_a odm.img
$BASE write-part odm_b odm.img
$BASE write-part op1 op1.img
$BASE write-part op2 op2.img

echo "[9/9] Flashing persist and userdata..."
$BASE write-part persist persist.img
# WARNING: this wipes all user data
$BASE write-part userdata userdata.img

# ── OEM NVRAM backups ───────────────────────────────────────────────
# These restore NV calibration data. Only flash if these came from
# THIS specific device — flashing another device's nvbk will corrupt
# IMEI and radio calibration.
# $BASE write-part oem_dycnvbk dynamic_nvbk.bin
# $BASE write-part oem_stanvbk static_nvbk.bin

echo ""
echo "Rebooting device..."
$BASE reset

echo "=== Flash complete ==="
