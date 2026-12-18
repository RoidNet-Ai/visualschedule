#!/usr/bin/env python3
"""Read-only AdMob verification: prove the committed app/unit ids belong to
this app's own AdMob records (package/bundle com.roidnet.visualschedule).
Secrets from env only, never printed. No writes."""
import json, os, re, sys, urllib.parse, urllib.request, urllib.error

PKG = "com.roidnet.visualschedule"

def http(method, url, data=None, headers=None):
    body = urllib.parse.urlencode(data).encode() if data else None
    req = urllib.request.Request(url, data=body, method=method, headers=headers or {})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            return r.status, json.loads(r.read().decode() or "{}")
    except urllib.error.HTTPError as e:
        raw = e.read().decode(errors="replace")
        try: return e.code, json.loads(raw or "{}")
        except json.JSONDecodeError: return e.code, {"raw": raw[:300]}

def committed_ids():
    dart = open("lib/ads/ad_config.dart", encoding="utf-8").read()
    ids = dict(re.findall(r"static const String (\w+) =\s*'(ca-app-pub-[^']+)'", dart))
    gradle = open("android/gradle.properties", encoding="utf-8").read()
    xc = open("ios/Flutter/AdMob.xcconfig", encoding="utf-8").read()
    ids["_gradle"] = re.search(r"ADMOB_APP_ID_ANDROID=(\S+)", gradle).group(1)
    ids["_xcconfig"] = re.search(r"ADMOB_APP_ID\s*=\s*(\S+)", xc).group(1)
    return ids

def main():
    ids = committed_ids()
    print("COMMITTED", json.dumps(ids, sort_keys=True))
    assert len([v for k, v in ids.items() if not k.startswith("_") and k != "testPublisher"]) == 12, "expected 12 ids"
    assert ids["_gradle"] == ids["androidAppId"], "gradle app id mismatch"
    assert ids["_xcconfig"] == ids["iosAppId"], "xcconfig app id mismatch"
    missing = [n for n in ("ADMOB_CLIENT_ID", "ADMOB_CLIENT_SECRET", "ADMOB_REFRESH_TOKEN") if not os.environ.get(n, "").strip()]
    if missing:
        print("RESULT missing_secrets", ",".join(missing)); return 1
    st, tok = http("POST", "https://oauth2.googleapis.com/token", data={
        "client_id": os.environ["ADMOB_CLIENT_ID"].strip(),
        "client_secret": os.environ["ADMOB_CLIENT_SECRET"].strip(),
        "refresh_token": os.environ["ADMOB_REFRESH_TOKEN"].strip(),
        "grant_type": "refresh_token"})
    print("TOKEN_EXCHANGE", st)
    if st != 200 or "access_token" not in tok:
        print("RESULT token_exchange_failed", tok.get("error")); return 1
    H = {"Authorization": "Bearer " + tok["access_token"]}
    st, accounts = http("GET", "https://admob.googleapis.com/v1/accounts", headers=H)
    print("ACCOUNTS", st)
    if st != 200:
        print("RESULT accounts_failed", json.dumps(accounts)[:400]); return 1
    ok = True
    for acc in accounts.get("account", []):
        name = acc["name"]  # accounts/pub-XXXX
        apps, page = [], ""
        while True:
            q = {"pageSize": "1000"}
            if page: q["pageToken"] = page
            st, d = http("GET", f"https://admob.googleapis.com/v1/{name}/apps?" + urllib.parse.urlencode(q), headers=H)
            if st != 200:
                print("APPS", st, json.dumps(d)[:400]); return 1
            apps += d.get("apps", []); page = d.get("nextPageToken", "")
            if not page: break
        mine = [a for a in apps if (a.get("linkedAppInfo") or {}).get("appStoreId") == PKG
                or (a.get("manualAppInfo") or {}).get("displayName", "").lower().find("visual schedule") >= 0]
        print("ACCOUNT_APPS_TOTAL", len(apps), "MATCHING", len(mine))
        for a in mine:
            print("APP", a.get("appId"), a.get("platform"), json.dumps(a.get("linkedAppInfo") or a.get("manualAppInfo") or {}))
        units, page = [], ""
        while True:
            q = {"pageSize": "1000"}
            if page: q["pageToken"] = page
            st, d = http("GET", f"https://admob.googleapis.com/v1/{name}/adUnits?" + urllib.parse.urlencode(q), headers=H)
            if st != 200:
                print("ADUNITS", st, json.dumps(d)[:400]); return 1
            units += d.get("adUnits", []); page = d.get("nextPageToken", "")
            if not page: break
        by_id = {u.get("adUnitId"): u for u in units}
        app_ids = {a.get("appId") for a in apps}
        by_app = {a.get("appId"): a for a in apps}
        for key in ("androidAppId", "iosAppId"):
            rec = by_app.get(ids[key])
            present = rec is not None
            print("VERIFY_APP", key, ids[key], "in_account=", present)
            if rec:
                print("APP_RECORD", key, rec.get("platform"),
                      json.dumps(rec.get("linkedAppInfo") or rec.get("manualAppInfo") or {}),
                      "displayName=", rec.get("displayName"))
            ok = ok and present
        for key, uid in sorted(ids.items()):
            if "UnitId" not in key: continue
            u = by_id.get(uid)
            if not u:
                print("VERIFY_UNIT", key, uid, "NOT_FOUND"); ok = False; continue
            owner = u.get("appId")
            expect = ids["androidAppId"] if key.startswith("android") else ids["iosAppId"]
            match = owner == expect
            print("VERIFY_UNIT", key, uid, "format=", u.get("adFormat"), "name=", u.get("displayName"), "owner_matches=", match)
            ok = ok and match
    print("RESULT", "all_ids_verified" if ok else "mismatch")
    return 0 if ok else 1

if __name__ == "__main__":
    sys.exit(main())
