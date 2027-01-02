"""Exercise the installed release APK through Android's accessibility tree."""
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET


def adb(*args):
    return subprocess.check_output(["adb", *args], text=True, timeout=30)


def wait_for(label, *, editable=False, tap=False):
    deadline = time.monotonic() + 90
    while time.monotonic() < deadline:
        adb("shell", "uiautomator", "dump", "/sdcard/window.xml")
        xml = adb("shell", "cat", "/sdcard/window.xml")
        for node in ET.fromstring(xml).iter("node"):
            if editable:
                matches = node.get("class") == "android.widget.EditText"
            else:
                matches = any(label.lower() in node.get(key, "").lower()
                              for key in ("text", "content-desc"))
            if matches:
                if tap:
                    x1, y1, x2, y2 = map(int, re.findall(r"\d+", node.attrib["bounds"]))
                    adb("shell", "input", "tap", str((x1+x2)//2), str((y1+y2)//2))
                return
        time.sleep(1)
    raise RuntimeError(f"Timed out waiting for {label}")


adb("install", "-r", sys.argv[1])
adb("shell", "am", "start", "-W", "-n", "com.example.umdeutsch/.MainActivity")
wait_for("display name", editable=True, tap=True)
adb("shell", "input", "text", "Learner")
adb("shell", "input", "keyevent", "KEYCODE_BACK")
wait_for("Get started", tap=True)
wait_for("Start lesson", tap=True)
wait_for("Read the dialogue")
