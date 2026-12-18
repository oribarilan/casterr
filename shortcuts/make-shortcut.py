"""Writes the Casterr shortcut, "Send My Shows to Casterr", as a readable plist, and signs it for sharing.

    python3 shortcuts/make-shortcut.py            # writes shortcuts/Send My Shows to Casterr.plist
    python3 shortcuts/make-shortcut.py --sign OUT # also signs it to OUT.shortcut (macOS only)

The shortcut reads every show in the Apple Podcasts library and hands Casterr's Import Shows action one JSON text:
{"version": VERSION, "count": N, "shows": [{"name": ..., "feed": ..., "id": ...}, ...]}.
Raise VERSION whenever the shortcut changes, so the phone check can tell an old copy. Then add the signed file on
the iPhone, make its iCloud link from Shortcuts (Share, Copy iCloud Link), and put that in ApplePodcastsImport.getLink.
"""

import argparse
import plistlib
import shutil
import subprocess
import tempfile
from pathlib import Path

VERSION = 1
HERE = Path(__file__).parent
NAME = "Send My Shows to Casterr"
OBJ = "￼"  # Where a variable sits inside a text field.


def uuid(n: int) -> str:
    """Fixed IDs, so the file only changes when the shortcut does."""
    return f"CA57E220-0000-4000-8000-{n:012d}"


def output(name: str, n: int) -> dict:
    return {"Type": "ActionOutput", "OutputName": name, "OutputUUID": uuid(n)}


def attachment(value: dict) -> dict:
    return {"WFSerializationType": "WFTextTokenAttachment", "Value": value}


def text(string: str, *values: dict) -> dict:
    """A text field: each OBJ in the string is replaced by the next value."""
    ranges, at = {}, 0
    for value in values:
        at = string.index(OBJ, at)
        ranges[f"{{{at}, 1}}"] = value
        at += 1
    return {"WFSerializationType": "WFTextTokenString", "Value": {"string": string, "attachmentsByRange": ranges}}


def action(identifier: str, **parameters) -> dict:
    return {"WFWorkflowActionIdentifier": identifier, "WFWorkflowActionParameters": parameters}


REPEAT_ITEM = {"Type": "Variable", "VariableName": "Repeat Item"}
PODCASTS, COUNT, NAME_OUT, FEED_OUT, ID_OUT, SHOW, LOOP, JOINED, PAYLOAD = range(1, 10)


def detail(prop: str, n: int) -> dict:
    return action(
        "is.workflow.actions.properties.podcastshow",
        WFInput=attachment(REPEAT_ITEM), WFContentItemPropertyName=prop, UUID=uuid(n), CustomOutputName=prop)


def field(key: str, value: dict) -> dict:
    return {"WFItemType": 0, "WFKey": text(key), "WFValue": text(OBJ, value)}


ACTIONS = [
    action("is.workflow.actions.getpodcastsfromlibrary", UUID=uuid(PODCASTS), CustomOutputName="Podcasts"),
    action(
        "is.workflow.actions.count", Input=attachment(output("Podcasts", PODCASTS)), WFCountType="Items",
        UUID=uuid(COUNT), CustomOutputName="Count"),
    action(
        "is.workflow.actions.repeat.each", WFInput=attachment(output("Podcasts", PODCASTS)),
        GroupingIdentifier=uuid(LOOP), WFControlFlowMode=0),
    detail("Name", NAME_OUT),
    detail("Feed URL", FEED_OUT),
    detail("Store ID", ID_OUT),
    action(
        "is.workflow.actions.dictionary",
        WFItems={
            "WFSerializationType": "WFDictionaryFieldValue",
            "Value": {"WFDictionaryFieldValueItems": [
                field("name", output("Name", NAME_OUT)),
                field("feed", output("Feed URL", FEED_OUT)),
                field("id", output("Store ID", ID_OUT)),
            ]},
        },
        UUID=uuid(SHOW), CustomOutputName="Show"),
    action("is.workflow.actions.appendvariable", WFInput=attachment(output("Show", SHOW)), WFVariableName="shows"),
    action("is.workflow.actions.repeat.each", GroupingIdentifier=uuid(LOOP), WFControlFlowMode=2, UUID=uuid(100)),
    # Each show's dictionary becomes its JSON text; commas join them into a JSON list.
    action(
        "is.workflow.actions.text.combine", text=attachment({"Type": "Variable", "VariableName": "shows"}),
        WFTextSeparator="Custom", WFTextCustomSeparator=",", UUID=uuid(JOINED), CustomOutputName="Shows"),
    action(
        "is.workflow.actions.gettext",
        WFTextActionText=text(
            f'{{"version": {VERSION}, "count": {OBJ}, "shows": [{OBJ}]}}', output("Count", COUNT),
            output("Shows", JOINED)),
        UUID=uuid(PAYLOAD), CustomOutputName="Payload"),
    action(
        "sh.oribi.Casterr.ImportShowsIntent",
        AppIntentDescriptor={
            "TeamIdentifier": "LP7V4Q4SRT", "BundleIdentifier": "sh.oribi.Casterr", "Name": "Casterr",
            "AppIntentIdentifier": "ImportShowsIntent",
        },
        shows=text(OBJ, output("Payload", PAYLOAD)), ShowWhenRun=False),
]

SHORTCUT = {
    "WFWorkflowActions": ACTIONS,
    "WFWorkflowClientVersion": "5114.0.8.3",
    "WFWorkflowMinimumClientVersion": 900,
    "WFWorkflowMinimumClientVersionString": "900",
    "WFWorkflowIcon": {"WFWorkflowIconStartColor": 4271458815, "WFWorkflowIconGlyphNumber": 61440},
    "WFWorkflowImportQuestions": [],
    "WFWorkflowTypes": [],
    "WFWorkflowInputContentItemClasses": [],
}


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--sign", metavar="OUT", help="also sign it to this .shortcut file")
    args = parser.parse_args()
    source = HERE / f"{NAME}.plist"
    source.write_bytes(plistlib.dumps(SHORTCUT, fmt=plistlib.FMT_XML, sort_keys=True))
    print(f"wrote {source}")
    if args.sign:
        # shortcuts sign reads only files named .shortcut.
        with tempfile.TemporaryDirectory() as scratch:
            unsigned = Path(scratch) / f"{NAME}.shortcut"
            shutil.copy(source, unsigned)
            subprocess.run(
                ["shortcuts", "sign", "--mode", "anyone", "-i", str(unsigned), "-o", args.sign], check=True)
        print(f"signed {args.sign}")


if __name__ == "__main__":
    main()
