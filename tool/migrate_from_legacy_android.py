#!/usr/bin/env python3
"""One-shot ADB migration: old Onyx DataStore -> Flutter SharedPreferences."""

from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from xml.sax.saxutils import escape

ADB = os.environ.get(
    "ADB",
    str(Path(os.environ.get("ANDROID_HOME", r"C:\Users\konec\AppData\Local\Android\Sdk"))
        / "platform-tools"
        / "adb.exe"),
)
OLD_PKG = "com.onyx.fitnessapp"
NEW_PKG = "com.onyx.onyx_fitapp"
ROOT = Path(__file__).resolve().parent.parent
BACKUP = Path(__file__).resolve().parent / "migration_backup"

# LocalStore keys that should be copied as-is (scalars / JSON blobs).
DIRECT_STRING_KEYS = {
    "user_email",
    "user_password",
    "user_name",
    "user_weight",
    "user_height",
    "user_age",
    "fitness_goal",
    "experience_level",
    "weight_unit",
    "exercise_list",
    "workout_list",
    "automation_configs",
    "active_workout_id",
    "active_workout_name",
    "active_workout_sets",
    "active_workout_completed_sets",
    "exercise_sort_type",
}
DIRECT_BOOL_KEYS = {
    "is_first_launch",
    "is_logged_in",
    "is_setup_completed",
}
SKIP_PREFIXES = (
    "fitpin_",
    "workout_stats_",
    "workout_sets_",
    "last_sets_",
    "last_stats_",
    "sync_",
)


# --- minimal protobuf wire reader for Preferences Map ---

def _read_varint(buf: bytes, i: int) -> tuple[int, int]:
    result = 0
    shift = 0
    while True:
        b = buf[i]
        i += 1
        result |= (b & 0x7F) << shift
        if not (b & 0x80):
            return result, i
        shift += 7


def _read_bytes(buf: bytes, i: int) -> tuple[bytes, int]:
    length, i = _read_varint(buf, i)
    return buf[i : i + length], i + length


def _parse_value(buf: bytes) -> object:
    i = 0
    value: object = None
    while i < len(buf):
        tag, i = _read_varint(buf, i)
        field = tag >> 3
        wire = tag & 7
        if wire == 0:  # varint
            v, i = _read_varint(buf, i)
            if field == 1:
                value = bool(v)
            elif field in (3, 4):
                value = v
            else:
                value = v
        elif wire == 1:  # 64-bit
            raw = buf[i : i + 8]
            i += 8
            if field == 7:
                import struct

                value = struct.unpack("<d", raw)[0]
            else:
                value = raw
        elif wire == 2:  # length-delimited
            raw, i = _read_bytes(buf, i)
            if field == 5:
                value = raw.decode("utf-8", errors="replace")
            elif field == 6:
                # StringSet { repeated string strings = 1; }
                strings: list[str] = []
                j = 0
                while j < len(raw):
                    t, j = _read_varint(raw, j)
                    if (t >> 3) == 1 and (t & 7) == 2:
                        s, j = _read_bytes(raw, j)
                        strings.append(s.decode("utf-8", errors="replace"))
                    else:
                        # skip unknown
                        w = t & 7
                        if w == 0:
                            _, j = _read_varint(raw, j)
                        elif w == 1:
                            j += 8
                        elif w == 2:
                            _, j = _read_bytes(raw, j)
                        elif w == 5:
                            j += 4
                        else:
                            break
                value = strings
            elif field == 8:
                value = raw
            else:
                value = raw.decode("utf-8", errors="replace")
        elif wire == 5:  # 32-bit
            raw = buf[i : i + 4]
            i += 4
            if field == 2:
                import struct

                value = struct.unpack("<f", raw)[0]
            else:
                value = raw
        else:
            break
    return value


def decode_preferences_pb(data: bytes) -> dict[str, object]:
    """Decode androidx.datastore.preferences.PreferencesProto PreferenceMap."""
    prefs: dict[str, object] = {}
    i = 0
    while i < len(data):
        tag, i = _read_varint(data, i)
        field = tag >> 3
        wire = tag & 7
        if field == 1 and wire == 2:
            entry, i = _read_bytes(data, i)
            key = None
            val = None
            j = 0
            while j < len(entry):
                etag, j = _read_varint(entry, j)
                ef = etag >> 3
                ew = etag & 7
                if ef == 1 and ew == 2:
                    kb, j = _read_bytes(entry, j)
                    key = kb.decode("utf-8", errors="replace")
                elif ef == 2 and ew == 2:
                    vb, j = _read_bytes(entry, j)
                    val = _parse_value(vb)
                elif ew == 0:
                    _, j = _read_varint(entry, j)
                elif ew == 1:
                    j += 8
                elif ew == 2:
                    _, j = _read_bytes(entry, j)
                elif ew == 5:
                    j += 4
                else:
                    break
            if key is not None:
                prefs[key] = val
        elif wire == 0:
            _, i = _read_varint(data, i)
        elif wire == 1:
            i += 8
        elif wire == 2:
            _, i = _read_bytes(data, i)
        elif wire == 5:
            i += 4
        else:
            break
    return prefs


def adb(*args: str, check: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run([ADB, *args], check=check, capture_output=True)


def adb_out(*args: str) -> bytes:
    return subprocess.check_output([ADB, "exec-out", *args])


def pull_datastore() -> tuple[dict[str, object], dict[str, object]]:
    BACKUP.mkdir(parents=True, exist_ok=True)
    settings_raw = adb_out("run-as", OLD_PKG, "cat", "files/datastore/settings.preferences_pb")
    workout_raw = adb_out(
        "run-as", OLD_PKG, "cat", "files/datastore/workout_settings.preferences_pb"
    )
    (BACKUP / "settings.preferences_pb").write_bytes(settings_raw)
    (BACKUP / "workout_settings.preferences_pb").write_bytes(workout_raw)
    settings = decode_preferences_pb(settings_raw)
    workouts = decode_preferences_pb(workout_raw)
    print(f"Decoded settings keys: {len(settings)}")
    print(f"Decoded workout_settings keys: {len(workouts)}")
    return settings, workouts


def build_history(settings: dict[str, object]) -> list[dict]:
    stats: dict[str, dict] = {}
    sets: dict[str, dict] = {}
    for key, value in settings.items():
        if not isinstance(value, str):
            continue
        if key.startswith("workout_stats_"):
            suffix = key[len("workout_stats_") :]
            try:
                stats[suffix] = json.loads(value)
            except json.JSONDecodeError:
                print(f"WARN: bad stats JSON for {key}")
        elif key.startswith("workout_sets_"):
            suffix = key[len("workout_sets_") :]
            try:
                sets[suffix] = json.loads(value)
            except json.JSONDecodeError:
                print(f"WARN: bad sets JSON for {key}")

    entries: list[dict] = []
    for suffix, st in stats.items():
        if "::" in suffix:
            date, workout_id = suffix.split("::", 1)
        else:
            date, workout_id = suffix, st.get("workoutId") or ""
        wid = str(st.get("workoutId") or workout_id or "")
        composite = f"{date}::{wid}" if wid else date
        exercise_sets = sets.get(composite) or sets.get(suffix) or sets.get(date) or {}
        # normalize WorkoutSet maps
        normalized: dict[str, list] = {}
        if isinstance(exercise_sets, dict):
            for eid, arr in exercise_sets.items():
                if not isinstance(arr, list):
                    continue
                normalized[eid] = [
                    {
                        "weight": float(s.get("weight", 0) or 0),
                        "reps": int(s.get("reps", 0) or 0),
                    }
                    if isinstance(s, dict)
                    else {"weight": 0, "reps": 0}
                    for s in arr
                ]
        entries.append(
            {
                "date": date,
                "workoutId": wid,
                "workoutName": str(st.get("workoutName") or "Workout"),
                "totalReps": int(float(st.get("totalReps") or 0)),
                "totalVolume": float(st.get("totalVolume") or 0),
                "topWeight": float(st.get("topWeight") or 0),
                "elapsedSeconds": int(float(st.get("elapsedSeconds") or 0)),
                "exerciseSets": normalized,
            }
        )
    entries.sort(key=lambda e: (e["date"], e["workoutId"]), reverse=True)
    return entries


def to_flutter_map(
    settings: dict[str, object], workouts: dict[str, object], history: list[dict]
) -> dict[str, object]:
    out: dict[str, object] = {}

    # merge workout_list from workout_settings
    merged = dict(settings)
    if "workout_list" in workouts:
        merged["workout_list"] = workouts["workout_list"]
    # any other overlapping keys: settings wins unless empty
    for k, v in workouts.items():
        if k not in merged or merged[k] in (None, "", "[]"):
            merged[k] = v

    for k in DIRECT_BOOL_KEYS:
        if k in merged and merged[k] is not None:
            out[k] = bool(merged[k])

    for k in DIRECT_STRING_KEYS:
        if k not in merged or merged[k] is None:
            continue
        v = merged[k]
        if isinstance(v, (dict, list)):
            out[k] = json.dumps(v, ensure_ascii=False, separators=(",", ":"))
        else:
            out[k] = str(v)

    # active_workout_start_time: Android string key -> Flutter int
    start = merged.get("active_workout_start_time")
    if start is not None and str(start).strip() != "":
        try:
            out["active_workout_start_time"] = int(float(str(start)))
        except ValueError:
            print(f"WARN: cannot parse active_workout_start_time={start!r}")

    out["history_entries"] = json.dumps(history, ensure_ascii=False, separators=(",", ":"))

    # Land on the new Welcome screen after migration; keep credentials + setup data.
    out["is_first_launch"] = True
    out["is_logged_in"] = False
    out.setdefault("weight_unit", "kg")
    out.setdefault("exercise_sort_type", "name")

    return out


def build_flutter_xml(prefs: dict[str, object]) -> str:
    lines = [
        '<?xml version=\'1.0\' encoding=\'utf-8\' standalone=\'yes\' ?>',
        '<map>',
    ]
    for key, value in sorted(prefs.items(), key=lambda x: x[0]):
        fkey = f"flutter.{key}"
        if isinstance(value, bool):
            lines.append(
                f'    <boolean name="{escape(fkey)}" value="{"true" if value else "false"}" />'
            )
        elif isinstance(value, int) and not isinstance(value, bool):
            lines.append(f'    <long name="{escape(fkey)}" value="{value}" />')
        else:
            # Flutter SharedPreferences stores strings with a leading space/marker sometimes?
            # On Android plugin: string values are stored as-is in <string> tags.
            s = str(value)
            lines.append(f'    <string name="{escape(fkey)}">{escape(s)}</string>')
    lines.append("</map>")
    lines.append("")
    return "\n".join(lines)


def backup_new_prefs() -> None:
    BACKUP.mkdir(parents=True, exist_ok=True)
    try:
        raw = adb_out("run-as", NEW_PKG, "cat", "shared_prefs/FlutterSharedPreferences.xml")
        (BACKUP / "FlutterSharedPreferences.before.xml").write_bytes(raw)
        print(f"Backed up existing Flutter prefs ({len(raw)} bytes)")
    except subprocess.CalledProcessError:
        print("No existing Flutter prefs to back up (ok)")


def push_flutter_xml(xml_text: str) -> None:
    local = BACKUP / "FlutterSharedPreferences.xml"
    # Android SharedPreferences XML must be LF; avoid Windows CRLF.
    local.write_bytes(xml_text.replace("\r\n", "\n").encode("utf-8"))

    remote_tmp = "/data/local/tmp/onyx_flutter_prefs.xml"
    subprocess.check_call([ADB, "push", str(local), remote_tmp])
    subprocess.check_call([ADB, "shell", "chmod", "644", remote_tmp])

    # run-as can read /data/local/tmp on this device; avoid sh -c redirects (broken on Windows adb).
    r = adb(
        "shell",
        "run-as",
        NEW_PKG,
        "cp",
        remote_tmp,
        "shared_prefs/FlutterSharedPreferences.xml",
        check=False,
    )
    if r.returncode != 0:
        err = (r.stderr or b"").decode(errors="replace")
        raise RuntimeError(f"Failed to copy prefs into app sandbox: {err}")

    adb("shell", "run-as", NEW_PKG, "chmod", "660", "shared_prefs/FlutterSharedPreferences.xml")
    adb("shell", "am", "force-stop", NEW_PKG)
    verify = adb_out("run-as", NEW_PKG, "wc", "-c", "shared_prefs/FlutterSharedPreferences.xml")
    print(f"Pushed Flutter prefs, size on device: {verify.decode().strip()}")


def summarize(prefs: dict[str, object], history: list[dict]) -> None:
    def count_json(key: str) -> int:
        raw = prefs.get(key)
        if not isinstance(raw, str) or not raw:
            return 0
        try:
            data = json.loads(raw)
            return len(data) if isinstance(data, list) else 0
        except json.JSONDecodeError:
            return 0

    print("--- migration summary ---")
    print(f"exercises:   {count_json('exercise_list')}")
    print(f"workouts:    {count_json('workout_list')}")
    print(f"history:     {len(history)}")
    print(f"automations: {count_json('automation_configs')}")
    print(f"logged_in:   {prefs.get('is_logged_in')}")
    print(f"setup_done:  {prefs.get('is_setup_completed')}")
    print(f"email:       {prefs.get('user_email')}")
    print(f"name:        {prefs.get('user_name')}")


def main() -> int:
    devices = subprocess.check_output([ADB, "devices"]).decode()
    if "\tdevice" not in devices:
        print("ERROR: no adb device connected")
        return 1

    print("Pulling + decoding DataStore…")
    settings, workouts = pull_datastore()
    # dump key names for debug
    (BACKUP / "settings_keys.txt").write_text(
        "\n".join(sorted(settings.keys())), encoding="utf-8"
    )

    print("Converting history…")
    history = build_history(settings)
    print(f"History entries: {len(history)}")

    prefs = to_flutter_map(settings, workouts, history)
    summarize(prefs, history)

    xml_text = build_flutter_xml(prefs)
    (BACKUP / "FlutterSharedPreferences.xml").write_text(xml_text, encoding="utf-8")
    print(f"XML size: {len(xml_text.encode('utf-8'))} bytes")

    print("Backing up + pushing into new app…")
    backup_new_prefs()
    push_flutter_xml(xml_text)

    print("Done. Launch the new app (com.onyx.onyx_fitapp) to verify.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
