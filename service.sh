#!/system/bin/sh
# Disable USB autosuspend for the G20S 2.4G dongle (VID 1915 / PID 1025).
# Symptom fixed: after ~3s idle the first remote key press only wakes the
# dongle and is dropped; the second press works.
# Re-applied in a light loop because the sysfs path changes on
# re-enumeration / reconnect.

VID="1915"
PID="1025"
USB_ROOT="/sys/bus/usb/devices"

write_if_diff() {
    # $1 = file, $2 = desired value
    [ -w "$1" ] || return 0
    cur="$(cat "$1" 2>/dev/null)"
    [ "$cur" = "$2" ] || echo "$2" > "$1" 2>/dev/null
}

apply_to() {
    dev="$1"
    write_if_diff "$dev/power/control" "on"
    write_if_diff "$dev/power/autosuspend_delay_ms" "-1"
    write_if_diff "$dev/power/wakeup" "enabled"
}

parent_of() {
    # e.g. 1-1.2 -> 1-1 ; 1-1 -> usb1 ; usb1 -> (none)
    name="$(basename "$1")"
    case "$name" in
        *.*) echo "$USB_ROOT/${name%.*}" ;;
        *-* ) echo "$USB_ROOT/usb${name%%-*}" ;;
        *) echo "" ;;
    esac
}

# Wait for boot to finish before starting the loop.
while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 2
done

while true; do
    for dev in "$USB_ROOT"/*; do
        [ -f "$dev/idVendor" ] || continue
        [ "$(cat "$dev/idVendor" 2>/dev/null)" = "$VID" ] || continue
        [ "$(cat "$dev/idProduct" 2>/dev/null)" = "$PID" ] || continue

        apply_to "$dev"

        # Keep the parent hub awake too, otherwise it can suspend the
        # whole subtree including the dongle.
        parent="$(parent_of "$dev")"
        if [ -n "$parent" ] && [ -d "$parent" ]; then
            write_if_diff "$parent/power/control" "on"
            write_if_diff "$parent/power/autosuspend_delay_ms" "-1"
        fi
    done
    sleep 5
done
