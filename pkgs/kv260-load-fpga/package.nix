{
  coreutils,
  writeShellApplication, 
}:
writeShellApplication {
  name = "kv260-load-fpga";
  runtimeInputs = [ coreutils ];
  # This script (due to a kernel bug) leaks roughly 172 bytes per reload (measured by LLM
  # ). This leak is different from the one that is fixed by the `release-failed-overlay.patch` in `dtbocfg`, in that, this is leaked by a kernel's device-tree subsystem bug. Well, I don't totally understand the bug yet, but it is something about kernel's inability to know whether a driver referencing a pointer to `firmware-name` (given to it by the kernel) is still in use.
  # so the kernel doesn't free the memory.
  # Maybe related (i havent read yet): https://lists.openwall.net/linux-kernel/2024/06/24/1458
  text = ''
    die() {
      echo "$1" >&2
      exit 1
    }

    [[ $# == 1 && "$1" == *.dtbo ]] ||
      die "Pass one compiled device tree overlay (.dtbo) to kv260-load-fpga."
    dtbo="$1"
    [[ -f "$dtbo" ]] || die "Check the path '$dtbo'. It must point to a file."
    [[ -s "$dtbo" ]] || die "'$dtbo' is empty. Rebuild the device tree overlay."

    overlay=/sys/kernel/config/device-tree/overlays/kv260-bitstream
    mkdir "$overlay"
    trap 'rmdir "$overlay"' EXIT

    cat -- "$dtbo" > "$overlay/dtbo"
    echo 1 > "$overlay/status"

    [[ $(cat "$overlay/status") == 1 ]] ||
      die "Could not apply '$dtbo'. Run 'dmesg | tail' to see why."
    [[ -s /proc/device-tree/fpga-region/firmware-name ]] ||
      die "'$dtbo' did not set 'firmware-name'. Set it to the .bit.bin filename under &fpga_full in the device tree source."

    state=$(cat /sys/class/fpga_manager/fpga0/state)
    [[ "$state" == operating ]] ||
      die "FPGA state is '$state', expected 'operating'. Run 'dmesg | tail' for details."
  '';


}
