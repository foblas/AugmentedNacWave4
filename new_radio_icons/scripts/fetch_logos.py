#!/usr/bin/env python3
"""
Récupère les logos officiels des 68 stations françaises uniques (94 codes PI)
depuis Wikipedia/Wikimedia Commons, Radio Browser et les sites officiels des stations.
"""
import io
import json
import os
import re
import urllib.parse
import urllib.request
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = ROOT / "sources_raw"
RAW_DIR.mkdir(parents=True, exist_ok=True)

HEADERS = {"User-Agent": "NAC-Radio-Logos/1.0 (https://github.com/psa-nac)"}

# Sources directes vérifiées (Wikipedia Commons / Sites officiels / Indés Radios)
WIKI_PAGES = {
    "FR_F201_INTER": "France Inter",
    "FR_F202_CULTURE": "France Culture",
    "FR_F203_MUSIQUE": "France Musique",
    "FR_F204_FIP": "FIP (radio)",
    "FR_F205_BLEU": "Ici (radio)",
    "FR_F206_INFO": "Franceinfo (radio)",
    "FR_F208_LE_MOUV": "Mouv'",
    "FR_F211_RTL": "RTL",
    "FR_F213_EUROPE1": "Europe 1",
    "FR_F214_SKYROCK": "Skyrock",
    "FR_F215_RTL2": "RTL2",
    "FR_F218_NOSTALGI": "Nostalgie (France)",
    "FR_F219_VIRGIN": "Europe 2",
    "FR_F21D_OUIFM": "Oüi FM",
    "FR_F220_NRJ": "NRJ",
    "FR_F221_CLASSIQ": "Radio Classique",
    "FR_F222_107_7_FM": "Autoroute Info",
    "FR_F223_TSF_JAZZ": "TSF Jazz",
    "FR_F224_CHERIEFM": "Chérie FM",
    "FR_F225_MFMRADIO": "M Radio",
    "FR_F226_RIRE": "Rire et Chansons",
    "FR_F229_BEUR_FM": "Beur FM",
    "FR_F22B_ORIENT": "Radio Orient",
    "FR_F22C_RADIO_FG": "Radio FG",
    "FR_F22F_JAZZ": "Jazz Radio",
    "FR_F433_VITAMINE": "Radio Vitamine",
    "FR_F440_STAR": "Radio Star (Marseille)",
    "FR_F552_FORUM": "Forum (radio)",
    "FR_F560_VIBRA": "Vibration (radio)",
    "FR_F650_SUDRADIO": "Sud Radio (France)",
    "FR_F6D7_MTAILLOU": "Pyrénées FM",
    "FR_F7AD_PHARE_FM": "Phare FM",
    "FR_F832_PLUS": "La Radio Plus",
    "FR_F837_FC_RADIO": "FC Radio",
    "FR_F838_ODS": "ODS Radio",
    "FR_F851_RCF": "Radio chrétienne francophone",
    "FR_F864_ESPERANC": "Radio Espérance",
    "FR_F865_SCOOP": "Radio Scoop",
    "FR_FA31_HIT_WEST": "Hit West",
    "FR_FA61_ALOUETTE": "Alouette (radio)",
    "FR_FB38_TENDANCE": "Tendance Ouest",
    "FR_FB89_SWEET_FM": "Sweet FM",
    "FR_FD38_MIXX": "Mixx FM",
    "FR_FF45_FUSION": "Fusion FM",
}

# Sites officiels pour scraper apple-touch-icon / og:image si pas de Wiki ou basse rés
OFFICIAL_SITES = {
    "FR_F206_INFO": "https://www.francetvinfo.fr/",
    "FR_F212_RFM": "https://www.rfm.fr/",
    "FR_F216_RMC_INFO": "https://rmc.bfmtv.com/",
    "FR_F227_BFM": "https://www.bfmtv.com/economie/",
    "FR_F22A_NOVA": "https://www.nova.fr/",
    "FR_F431_ALPES1": "https://www.alpes1.com/",
    "FR_F631_TOTEM": "https://www.radiototem.net/",
    "FR_F633_MENERGY": "https://www.radiomenergy.fr/",
    "FR_F640_CFM": "https://www.cfmradio.fr/",
    "FR_F644_PRESENCE": "https://www.radiopresence.com/",
    "FR_F645_RTS": "https://www.rtsfm.com/",
    "FR_F692_100_100": "https://www.centpourcent.com/",
    "FR_F696_ANT_D_OC": "https://www.antenne-d-oc.fr/",
    "FR_F734_TOPMUSIC": "https://www.topmusic.fr/",
    "FR_F73B_MAGNUM": "https://www.magnumlaradio.com/",
    "FR_F748_CHAMP_FM": "https://www.champagnefm.com/",
    "FR_F845_MONTAGNE": "https://www.montagnefm.com/",
    "FR_F8AA_OXYGENE": "https://www.radiooxygene.com/",
    "FR_F931_CONTACT": "https://www.radiocontact.fr/",
    "FR_FA43_CAROLINE": "https://www.radiocaroline.bzh/",
    "FR_FB39_CRISTAL": "https://www.radiocristal.org/",
    "FR_FC34_F_PLUS": "https://www.frequenceplus.fr/",
    "FR_FE35_EVASION": "https://www.evasionfm.com/",
    "FR_FF63_JORDANNE": "https://www.jordannefm.fr/",
}


def http_get(url: str, timeout: int = 15) -> bytes:
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read()


def fetch_wiki_map() -> dict[str, str]:
    out: dict[str, str] = {}
    keys = list(WIKI_PAGES.keys())
    for i in range(0, len(keys), 20):
        batch = keys[i : i + 20]
        titles = "|".join(WIKI_PAGES[k] for k in batch)
        url = (
            "https://fr.wikipedia.org/w/api.php?action=query&format=json"
            "&prop=pageimages&pithumbsize=512&pilicense=any&redirects=1&titles="
            + urllib.parse.quote(titles)
        )
        data = json.loads(http_get(url).decode("utf-8"))
        norm = {n["from"]: n["to"] for n in data.get("query", {}).get("normalized", [])}
        redir = {r_["from"]: r_["to"] for r_ in data.get("query", {}).get("redirects", [])}
        pages = {p.get("title", ""): p for p in data.get("query", {}).get("pages", {}).values()}
        for k in batch:
            t = WIKI_PAGES[k]
            t = norm.get(t, t)
            t = redir.get(t, t)
            thumb = pages.get(t, {}).get("thumbnail", {}).get("source")
            if thumb:
                out[k] = thumb
    return out


def scrape_site_icons(site_url: str) -> list[str]:
    candidates = []
    try:
        html = http_get(site_url, timeout=10).decode("utf-8", errors="ignore")
    except Exception:
        return candidates
    # apple-touch-icon, icon, og:image
    patterns = [
        r'<link[^>]+rel=["\'][^"\']*apple-touch-icon[^"\']*["\'][^>]+href=["\']([^"\']+)["\']',
        r'<link[^>]+href=["\']([^"\']+)["\'][^>]+rel=["\'][^"\']*apple-touch-icon[^"\']*["\']',
        r'<meta[^>]+property=["\']og:image["\'][^>]+content=["\']([^"\']+)["\']',
        r'<meta[^>]+content=["\']([^"\']+)["\'][^>]+property=["\']og:image["\']',
        r'<link[^>]+rel=["\'][^"\']*icon["\'][^>]+href=["\']([^"\']+)["\']',
    ]
    for pat in patterns:
        for m in re.findall(pat, html, flags=re.IGNORECASE):
            full = urllib.parse.urljoin(site_url, m)
            if full not in candidates:
                candidates.append(full)
    return candidates


def try_download_image(url: str) -> tuple[bytes, int, int] | None:
    if not url or "ui-avatars.com" in url:
        return None
    try:
        raw = http_get(url, timeout=12)
        im = Image.open(io.BytesIO(raw))
        im.load()
        return raw, im.width, im.height
    except Exception:
        return None


def main() -> None:
    wiki_urls = fetch_wiki_map()
    rb_path = Path("scratch/rb_matches.json")
    rb_matches = json.loads(rb_path.read_text(encoding="utf-8")) if rb_path.exists() else {}

    all_keys = sorted(set(WIKI_PAGES.keys()) | set(OFFICIAL_SITES.keys()) | set(rb_matches.keys()))
    report = {}

    for k in all_keys:
        candidates = []
        if k in wiki_urls:
            candidates.append(("wikipedia", wiki_urls[k]))
        if k in rb_matches and rb_matches[k].get("favicon"):
            candidates.append(("radiobrowser", rb_matches[k]["favicon"]))
        if k in OFFICIAL_SITES:
            for icon_url in scrape_site_icons(OFFICIAL_SITES[k]):
                candidates.append(("official_site", icon_url))

        best = None
        for src_name, url in candidates:
            res = try_download_image(url)
            if res is None:
                continue
            raw, w, h = res
            score = min(w, h)
            # Prefer square-ish high-res logos over wide og:image banners
            if w > 0 and h > 0 and max(w / h, h / w) > 2.2:
                score = int(score * 0.4)
            if best is None or score > best[0]:
                best = (score, src_name, url, raw, w, h)
            if score >= 256 and src_name == "wikipedia":
                break

        if best:
            _, src_name, url, raw, w, h = best
            ext = Path(urllib.parse.urlparse(url).path).suffix.lower()
            if ext not in {".png", ".jpg", ".jpeg", ".webp", ".ico"}:
                ext = ".png"
            out_file = RAW_DIR / f"{k}{ext}"
            out_file.write_bytes(raw)
            report[k] = {"status": "ok", "source": src_name, "url": url, "size": [w, h], "file": str(out_file)}
            print(f"OK   {k:20s} {w}x{h} ({src_name})")
        else:
            report[k] = {"status": "missing"}
            print(f"MISS {k:20s}")

    Path("scratch/fetch_report.json").write_text(json.dumps(report, indent=2, ensure_ascii=False), encoding="utf-8")
    ok_cnt = sum(1 for v in report.values() if v["status"] == "ok")
    print(f"\nDone: {ok_cnt}/{len(all_keys)} logos downloaded.")


if __name__ == "__main__":
    main()
