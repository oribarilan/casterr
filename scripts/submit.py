#!/usr/bin/env python3
"""Submits a Casterr build for App Store review through the App Store Connect API.

    scripts/submit.py <version> <build>     wait for the build, attach it, set What's New, submit for review
    scripts/submit.py <version> --check     print what it would do, and change nothing

Needs ASC_KEY_PATH, ASC_KEY_ID and ASC_ISSUER_ID in the environment, and PyJWT with cryptography
(pip install 'pyjwt[crypto]'). The version goes live as soon as Apple approves it.
"""

import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

import jwt

ROOT = Path(__file__).resolve().parent.parent
API = "https://api.appstoreconnect.apple.com"
# States in which Apple lets a version be edited and submitted.
EDITABLE = {"PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED"}
# States that mean a version reached the App Store at some point.
# appVersionState says READY_FOR_DISTRIBUTION where the older appStoreState said READY_FOR_SALE.
RELEASED = {"READY_FOR_SALE", "READY_FOR_DISTRIBUTION", "REPLACED_WITH_NEW_VERSION", "DEVELOPER_REMOVED_FROM_SALE",
            "REMOVED_FROM_SALE"}
PROCESSING_LIMIT = 60 * 60


def fail(message):
    sys.exit(f"submit.py: {message}")


def token():
    key = Path(os.path.expanduser(os.environ["ASC_KEY_PATH"])).read_text()
    now = int(time.time())
    claims = {"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 1200, "aud": "appstoreconnect-v1"}
    return jwt.encode(claims, key, algorithm="ES256", headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})


def call(method, path, body=None):
    request = urllib.request.Request(
        API + path,
        method=method,
        data=json.dumps(body).encode() if body is not None else None,
        headers={"Authorization": f"Bearer {token()}", "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            text = response.read()
    except urllib.error.HTTPError as error:
        details = error.read().decode(errors="replace")
        fail(f"{method} {path} failed with {error.code}: {details}")
    return json.loads(text) if text else {}


def bundle_id():
    prefix = re.search(r"^\s*bundleIdPrefix:\s*(\S+)", (ROOT / "project.yml").read_text(), re.M)
    if not prefix:
        fail("project.yml has no bundleIdPrefix")
    return f"{prefix.group(1)}.Casterr"


def whats_new(version, since):
    """The lines of the CHANGELOG.md sections from the version down to, not including, the released one, without their
    dashes, so listeners on the App Store version hear about every version they skipped."""
    lines, inside = [], False
    for line in (ROOT / "CHANGELOG.md").read_text().splitlines():
        if line.startswith("## "):
            heading = line[3:].strip()
            if heading == since:
                break
            inside = inside or heading == version
        elif inside and line.startswith("- "):
            lines.append(line[2:].strip())
    if not lines:
        fail(f"CHANGELOG.md has no lines under ## {version}")
    return "\n".join(lines)


def state(version):
    attributes = version["attributes"]
    return attributes.get("appVersionState") or attributes.get("appStoreState")


def released(existing):
    """The newest version that reached the App Store, or None before the first release."""
    shipped = [c["attributes"]["versionString"] for c in existing if state(c) in RELEASED]
    return max(shipped, key=lambda v: [int(part) for part in v.split(".")], default=None)


def find_app():
    apps = call("GET", f"/v1/apps?filter[bundleId]={bundle_id()}")["data"]
    if not apps:
        fail(f"no app with bundle ID {bundle_id()} in App Store Connect")
    return apps[0]["id"]


def versions(app):
    return call("GET", f"/v1/apps/{app}/appStoreVersions?filter[platform]=IOS&limit=200")["data"]


def find_build(app, version, build):
    query = f"/v1/builds?filter[app]={app}&filter[preReleaseVersion.version]={version}&filter[version]={build}"
    found = call("GET", query)["data"]
    return found[0] if found else None


def wait_for_build(app, version, build):
    deadline = time.time() + PROCESSING_LIMIT
    while True:
        found = find_build(app, version, build)
        processing = found["attributes"]["processingState"] if found else "NOT_FOUND"
        print(f"Build {version} ({build}): {processing}")
        if processing == "VALID":
            return found["id"]
        if processing in {"FAILED", "INVALID"}:
            fail(f"Apple couldn't process build {build}: {processing}")
        if time.time() > deadline:
            fail(f"build {build} wasn't ready after 60 minutes. Run scripts/submit.py {version} {build} again later.")
        time.sleep(60)


def editable_version(app, version, existing):
    for candidate in existing:
        if candidate["attributes"]["versionString"] == version:
            if state(candidate) not in EDITABLE:
                fail(f"App Store version {version} is {state(candidate)}, so it can't be submitted again")
            call("PATCH", f"/v1/appStoreVersions/{candidate['id']}", {
                "data": {"type": "appStoreVersions", "id": candidate["id"],
                         "attributes": {"releaseType": "AFTER_APPROVAL"}}})
            print(f"Using App Store version {version} ({state(candidate)})")
            return candidate["id"]
    created = call("POST", "/v1/appStoreVersions", {
        "data": {"type": "appStoreVersions",
                 "attributes": {"platform": "IOS", "versionString": version, "releaseType": "AFTER_APPROVAL"},
                 "relationships": {"app": {"data": {"type": "apps", "id": app}}}}})
    print(f"Created App Store version {version}")
    return created["data"]["id"]


def set_whats_new(version_id, text):
    localizations = call("GET", f"/v1/appStoreVersions/{version_id}/appStoreVersionLocalizations")["data"]
    for localization in localizations:
        if localization["attributes"]["locale"] == "en-US":
            call("PATCH", f"/v1/appStoreVersionLocalizations/{localization['id']}", {
                "data": {"type": "appStoreVersionLocalizations", "id": localization["id"],
                         "attributes": {"whatsNew": text}}})
            print("Set What's New")
            return
    fail("the version has no en-US localization")


def submit_for_review(app, version_id):
    open_submissions = call(
        "GET", f"/v1/reviewSubmissions?filter[app]={app}&filter[platform]=IOS&filter[state]=READY_FOR_REVIEW")["data"]
    if open_submissions:
        submission = open_submissions[0]["id"]
    else:
        submission = call("POST", "/v1/reviewSubmissions", {
            "data": {"type": "reviewSubmissions", "attributes": {"platform": "IOS"},
                     "relationships": {"app": {"data": {"type": "apps", "id": app}}}}})["data"]["id"]
    call("POST", "/v1/reviewSubmissionItems", {
        "data": {"type": "reviewSubmissionItems",
                 "relationships": {
                     "reviewSubmission": {"data": {"type": "reviewSubmissions", "id": submission}},
                     "appStoreVersion": {"data": {"type": "appStoreVersions", "id": version_id}}}}})
    call("PATCH", f"/v1/reviewSubmissions/{submission}", {
        "data": {"type": "reviewSubmissions", "id": submission, "attributes": {"submitted": True}}})
    print("Submitted for review. The version goes live when Apple approves it.")


def check(version):
    app = find_app()
    existing = versions(app)
    print(f"App {bundle_id()}: {app}")
    for candidate in existing:
        print(f"  App Store version {candidate['attributes']['versionString']}: {state(candidate)}")
    since = released(existing)
    print(f"What's New since {since}:\n{whats_new(version, since)}" if since else
          "What's New: none, because this is the first release")
    latest = call("GET", f"/v1/builds?filter[app]={app}&sort=-uploadedDate&limit=1")["data"]
    if latest:
        print(f"Latest build: {latest[0]['attributes']['version']}, {latest[0]['attributes']['processingState']}")


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    version, build = sys.argv[1], sys.argv[2]
    if build == "--check":
        check(version)
        return
    app = find_app()
    existing = versions(app)
    since = released(existing)
    text = whats_new(version, since) if since else None
    build_id = wait_for_build(app, version, build)
    version_id = editable_version(app, version, existing)
    call("PATCH", f"/v1/appStoreVersions/{version_id}/relationships/build",
         {"data": {"type": "builds", "id": build_id}})
    print(f"Attached build {build}")
    if text:
        set_whats_new(version_id, text)
    submit_for_review(app, version_id)


if __name__ == "__main__":
    main()
