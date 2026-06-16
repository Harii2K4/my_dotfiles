import subprocess

MOD = "Super"

# keybit maps
KEYBIT_MAP = {
    "Shift": 1,
    "Caps": 2,
    "Ctrl": 4,
    "Alt": 8,
    "Super": 64,
}
KEYBIT_INVMAP = {
    0: "",
    1: "Shift",
    2: "Caps",
    4: "Ctrl",
    8: "Alt",
    6: "Super",
}


def getKeybinds():
    result = subprocess.run(["hyprctl"] + ["binds"], capture_output=True)
    errorBuffer = result.stderr.decode().lstrip(" ").rstrip("\n")
    outputBuffer = result.stdout.decode().lstrip(" ").rstrip("\n")

    if errorBuffer:
        # Figure out what to do in case of error
        print(errorBuffer)

    keybinds = outputBuffer.split("\n\n")

    keybindsWithDescription = []
    for bind in keybinds:
        bindLines = bind.split("\n")
        if bindLines[0] == "bindd":
            modMask = bindLines[1].split(":")[-1].strip(" ")
            key = bindLines[3].split(":")[-1].strip(" ")
            description = bindLines[-3].split(":")[-1].strip(" ")

            offset = int(modMask) - KEYBIT_MAP[MOD]
            key = (
                MOD + "+" + KEYBIT_INVMAP[offset] + "+" + key
                if KEYBIT_INVMAP[offset]
                else MOD + "+" + key
            )

            keybindsWithDescription.append([key, description])
    maxKeyLength = len(max(keybindsWithDescription, key=lambda x: len(x[0]))[0])
    rofiText = ""
    for bind in keybindsWithDescription:
        padding = maxKeyLength - len(bind[0]) + 2
        rofiText += bind[0] + (" " * padding) + bind[1] + "\n"
    print(rofiText)


if __name__ == "__main__":
    getKeybinds()
