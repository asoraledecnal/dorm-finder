"""Makes the search data from OpenStreetMap: assets/data/dorms.tsv, places.tsv and companies.tsv.

Run from the project folder:  python3 tool/fetch_places.py
Downloads are kept in build/osm. Delete that folder to get new data.
The data is (c) OpenStreetMap contributors, under the ODbL.
"""
import csv
import datetime
import io
import json
import math
import pathlib
import re
import subprocess
import sys
import unicodedata
from concurrent.futures import ThreadPoolExecutor

SERVER = "https://overpass-api.de/api/interpreter"
CACHE = pathlib.Path("build/osm")
OUT = pathlib.Path("assets/data")
AREA = 'area["ISO3166-1"="PH"][admin_level=2]->.p;'
COLUMNS = '::type,::id,::lat,::lon,name,short_name,alt_name,"addr:city","addr:town","addr:municipality"'
DORM_COLUMNS = COLUMNS + (
    ',"addr:housenumber","addr:street",phone,"contact:phone","contact:mobile",website,"contact:website",'
    '"contact:facebook",access,disused,abandoned,highway,office'
)
COMPANY_COLUMNS = DORM_COLUMNS.replace(",highway", "")
# Which cities and towns each place is in, by the real borders. Limiting the
# area test to a named set (.all) keeps this quick.
IN_CITY = (
    f'[out:json][timeout:55];{AREA}(%s)->.all;'
    'rel["boundary"="administrative"]["admin_level"="6"](area.p);map_to_area->.x;'
    "foreach.x->.a(.a out tags;nwr.all(area.a);out ids;);"
)

# Named like a dorm, but not a place to rent.
NOT_A_DORM = re.compile(
    r"\b(jail|bjmp|prison|penal|barracks?|drive|driveway|road|walkway|office|admin|mess hall|monastery|convent|"
    r"quarters|parking|canteen|chapel|guard ?house|police|pnp\w*|army|navy|hospital|training|dirty kitchen|cr)\b", re.I)

# The field of a company, from its office tag. Other tags are left out, such as churches, notaries and couriers.
FIELD_OF_TAG = {
    tag: field
    for field, tags in {
        "it": "it telecommunication",
        "engineering": "engineer architect construction_company surveyor energy_supplier water_utility power_utility "
        "utility",
        "finance": "accountant financial insurance consulting tax_advisor employment_agency",
        "media": "advertising_agency graphic_design newspaper cable_television",
        "research": "research ngo foundation charity",
        "other": "logistics coworking property_management estate_agent cooperative security travel_agent",
    }.items()
    for tag in tags.split()
}
# For offices tagged only "company" or "yes", the name decides. The first match counts.
FIELD_OF_NAME = [
    ("engineering", re.compile(
        r"\b(engineer\w*|construct\w*|builders?|architect\w*|electric\w*|power|energy|water district|"
        r"(air|building|powertech\w*) systems?)\b", re.I)),
    ("it", re.compile(
        r"\b(software|info ?tech|computers?|cyber|digital|data ?\w*|tele(com\w*|services|tech)|call cent(er|re)|"
        r"technolog(y|ies)|networks|bpo)\b", re.I)),
    ("it", re.compile(r"\b(IT|I\.T\.|ICT)(?![\w])")),
    ("finance", re.compile(r"\b(financ\w*|accounting|insurance|lending|credit|bank\w*|capital|audit\w*)\b", re.I)),
    ("media", re.compile(r"\b(media|broadcast\w*|advertising|printing|publishing|studios?|films?)\b", re.I)),
]
# Most government offices in the data are barangay halls. These names are agencies, cities and provinces.
AGENCY = re.compile(
    r"\b(department of|bureau of|commission|authority|administration|philippine|national|regional|provincial|"
    r"city (government|engineer\w*|planning|treasurer\w*|accountant\w*|information|social|health)|"
    r"DICT|DOST|DTI|DPWH|DENR|DILG|DSWD|DOLE|DOH|DAR|DA|DBM|DFA|DOTr|DOE|DOT|DepEd|TESDA|CHED|BIR|SSS|GSIS|LTO|LTFRB|"
    r"NBI|NIA|NFA|NEDA|NTC|PSA|PRC|PEZA|PCA|BFAR|COA|CSC|COMELEC|PhilHealth|Pag-?ibig|PhilRice)\b", re.I)
LOCAL = re.compile(
    r"\b(barangay|brgy|bgy|sk|sangguniang|kabataan|purok|tanod|day ?care|senior citizens?|bhw|police|fire|jail|"
    r"army|navy|scouts?|\w*drrm\w*|disaster)\b", re.I)
# Tagged as an office, but nobody could work there as a trainee.
NOT_A_COMPANY = re.compile(
    r"\b(cell ?sites?|towers? site|signal tower|antenna|bts|parking|guard ?house|gate|warehouse|bodega|store ?room|"
    r"comfort room|dormitor\w*|chapel|terminal|court|condominium|residences?|poultry|piggery|farm)\b|"
    r"\bcellsite|^\W*\w{0,3}\d+\W*$|^[^A-Za-z]*$", re.I)
# One person's office. The app does not list private people.
PERSON = re.compile(r"^(atty|engr|engineer|arch|ar|dra?|mr|mrs|ms)\b\.?|\b(atty|cpa|mba|rmt|law)\b", re.I)


def field(row):
    """The field of a company, or an empty text to leave it out."""
    tag, name = row["office"], row["name"]
    if row["disused"] or row["abandoned"] or row["access"] in ("private", "no") or PERSON.search(name):
        return ""
    if LOCAL.search(name) or NOT_A_COMPANY.search(name):
        return ""
    if tag == "government":
        return "government" if AGENCY.search(name) else ""
    if tag in ("company", "yes"):
        for found, words in FIELD_OF_NAME:
            if words.search(name):
                return found
        return "other" if tag == "company" else ""
    return FIELD_OF_TAG.get(tag, "")


# Names people type that OpenStreetMap does not have: (name, city) to short names.
# These are also shown first.
POPULAR = {
    ("University of the Philippines Diliman", "Quezon City"): "UP; UP Diliman; UPD",
    ("University of the Philippines Los Baños", "Los Baños"): "UPLB; UP Los Baños; UP",
    ("Ateneo de Manila University", "Quezon City"): "ADMU; Ateneo",
    ("De La Salle University Manila", "Manila"): "DLSU; La Salle; DLSU Taft",
    ("University of Santo Tomas", "Manila"): "UST",
    ("Far Eastern University", "Manila"): "FEU",
    ("Polytechnic University of the Philippines", "Manila"): "PUP; PUP Main; PUP Santa Mesa",
    ("Adamson University", "Manila"): "AdU",
    ("Mapúa University", "Manila"): "Mapua; MIT",
    ("University of the East", "Manila"): "UE; UE Recto",
    ("National University", "Manila"): "NU; NU Manila",
    ("Arellano University", "Manila"): "AU",
    ("Bulacan State University (BSU) Main Campus", "Malolos"): "BulSU; BSU",
    ("Batangas State University", "Batangas City"): "BatStateU; BSU",
    ("Cavite State University", "Indang"): "CvSU",
    ("Saint Louis University", "Baguio"): "SLU",
    ("Ateneo de Davao University", "Davao City"): "AdDU; Ateneo",
    ("Cebu Technological University", "Cebu City"): "CTU",
    ("University of San Carlos Downtown Campus", "Cebu City"): "USC; USC Downtown",
    ("Philippine General Hospital", "Manila"): "PGH",
    ("First Philippine Industrial Park", "near Tanauan"): "FPIP",
    ("LIMA Estate", "near Lipa"): "LIMA; Lima Technology Center",
    ("SM Mall of Asia", "Pasay"): "MOA; Mall of Asia; SM MOA",
    ("SM Megamall", "Mandaluyong"): "Megamall; SM",
    ("SM City North Edsa", "Quezon City"): "SM North; SM North EDSA; SM",
    ("SM City Manila", "Manila"): "SM Manila; SM",
    ("SM City Fairview", "Quezon City"): "SM Fairview; SM",
    ("SM City Cebu", "Cebu City"): "SM Cebu; SM",
    ("Bonifacio Global City", "Taguig"): "BGC; The Fort; Global City",
    ("Department of Information and Communications Technology", "Quezon City"): "DICT; DICT Main",
}

QUERIES = {
    "dorms": f"[out:csv({DORM_COLUMNS})][timeout:50];{AREA}("
    'nwr["building"="dormitory"]["name"](area.p);'
    'nwr["amenity"~"^(dormitory|student_accommodation)$"]["name"](area.p);'
    f'nwr["name"~"dormitory|dormitel|boarding ?house|bed ?space|dorm$|dorm ",i](area.p););out center;',
    "schools": f'[out:csv({COLUMNS})][timeout:50];{AREA}nwr["amenity"~"^(university|college)$"]["name"](area.p);out center;',
    "towns": f'[out:csv({COLUMNS},place)][timeout:50];{AREA}'
    'node["place"~"^(city|town|municipality|suburb|quarter|borough)$"]["name"](area.p);out;',
    "companies": f'[out:csv({COMPANY_COLUMNS})][timeout:50];{AREA}nwr["office"]["name"](area.p);out center;',
    "public": f'[out:csv({COLUMNS})][timeout:50];{AREA}('
    'nwr["amenity"~"^(hospital|courthouse|townhall)$"]["name"](area.p);'
    'nwr["shop"="mall"]["name"](area.p);nwr["railway"="station"]["name"](area.p);'
    # Large parks are often relations, such as First Philippine Industrial Park.
    'wr["landuse"~"^(industrial|commercial)$"]["name"~"park|zone|estate|complex|hub|center|centre|district",i](area.p);'
    ");out center;",
    "cities": IN_CITY % (
        'node["place"~"^(suburb|quarter|borough)$"]["name"](area.p);'
        'nwr["amenity"~"^(university|college|dormitory|student_accommodation|hospital|courthouse|townhall)$"]["name"](area.p);'
        'nwr["shop"="mall"]["name"](area.p);nwr["railway"="station"]["name"](area.p);'
        'nwr["building"="dormitory"]["name"](area.p);'
        'nwr["name"~"dorm|boarding ?house|bed ?space",i](area.p);'
    ),
    "office_cities": IN_CITY % 'nwr["office"]["name"](area.p);',
    # Which cities and towns are in each province, and in Metro Manila.
    "provinces": f'[out:json][timeout:50];{AREA}('
    'rel["boundary"="administrative"]["admin_level"="4"](area.p);'
    'rel["boundary"="administrative"]["admin_level"="3"]["name"="Metro Manila"](area.p););'
    'map_to_area->.x;foreach.x->.a(.a out tags;node["place"~"^(city|town|municipality)$"](area.a);out ids;);',
}


def download(name):
    path = CACHE / name
    if not path.exists():
        part = path.with_suffix(".part")
        subprocess.run(
            ["curl", "-sS", "--fail", "--compressed", "--max-time", "58", "--retry", "2", "--retry-delay", "8",
             "-A", "dorm-finder-data-tool/1.0", "--data-urlencode", "data=" + QUERIES[name], SERVER, "-o", str(part)],
            check=True,
        )
        part.rename(path)
    return path.read_text()


def rows(name):
    found = []
    for row in csv.DictReader(io.StringIO(download(name)), delimiter="\t"):
        try:
            row["at"] = (float(row["@lat"]), float(row["@lon"]))
        except (TypeError, ValueError):
            continue
        row = {k: clean(v) if isinstance(v, str) else v for k, v in row.items()}
        for key in ("name", "short_name", "alt_name"):
            row[key] = public_name(row[key])
        if row["name"]:
            found.append(row)
    if not found:
        sys.exit(f"No data for {name}. Delete {CACHE / name} and try again.")
    return found


def clean(text):
    """One line, with no control or direction characters."""
    text = "".join(" " if unicodedata.category(c)[0] in "CZ" else c for c in text)
    text = " ".join(text.split())[:120]
    return text


def public_name(text):
    """Removes phone numbers that some people put in a name, and letters that the app's font does not have."""
    text = re.sub(r"[(\[]?\+?(?:63|0)[\d ()./-]{8,}\d[)\]]?", " ", text)
    text = re.sub(r"[^\u0020-\u024f\u1e00-\u1eff\u2010-\u2027\u20b1]", " ", unicodedata.normalize("NFC", text))
    text = re.sub(r"\(\s*\)|\[\s*\]", " ", text)
    return " ".join(text.split()).strip(" -–|/,;:·")


def plain(text):
    text = unicodedata.normalize("NFD", text.lower())
    return re.sub(r"[^a-z0-9]+", "", text)


def km(a, b):
    x = math.radians(b[1] - a[1]) * math.cos(math.radians((a[0] + b[0]) / 2))
    return 6371 * math.hypot(x, math.radians(b[0] - a[0]))


def once(items, near=1.0):
    """Removes a second entry with the same name close by."""
    kept, by_name = [], {}
    for item in items:
        same = by_name.setdefault(plain(item["name"]), [])
        if any(km(item["at"], other) < near for other in same):
            continue
        same.append(item["at"])
        kept.append(item)
    return kept


def web_link(row):
    for key in ("website", "contact:website", "contact:facebook"):
        link = row[key]
        if link and not link.startswith("http"):
            link = ("https://www.facebook.com/" if key == "contact:facebook" and "." not in link else "https://") + link
        if re.fullmatch(r"https?://[A-Za-z0-9.-]+\.[A-Za-z]{2,}(/[^\s\"<>]*)?", link):
            return link
    return ""


def phone(row):
    for key in ("contact:mobile", "phone", "contact:phone"):
        number = re.split(r"[;,/]", row[key])[0].strip()
        if re.fullmatch(r"\+?[0-9 ()-]{7,20}", number):
            return number
    return ""


def main():
    CACHE.mkdir(parents=True, exist_ok=True)
    OUT.mkdir(parents=True, exist_ok=True)
    # The server allows two requests at a time.
    with ThreadPoolExecutor(2) as pool:
        list(pool.map(download, QUERIES))

    province, current = {}, ""
    for item in json.loads(download("provinces"))["elements"]:
        if item["type"] == "area":
            current = clean(item["tags"].get("name:en") or item["tags"]["name"])
        else:
            province[str(item["id"])] = current

    city_of, current = {}, ""
    for source in ("cities", "office_cities"):
        found = json.loads(download(source))
        if "remark" in found:
            sys.exit(f"{source} is not complete. Delete {CACHE / source} and try again.")
        for item in found["elements"]:
            if item["type"] == "area":
                current = clean(item["tags"].get("name:en") or item["tags"].get("name", ""))
            else:
                city_of.setdefault((item["type"], str(item["id"])), current)

    areas = rows("towns")
    towns = [t for t in areas if t["place"] in ("city", "town", "municipality")]
    grid = {}
    for town in towns:
        grid.setdefault((int(town["at"][0] * 4), int(town["at"][1] * 4)), []).append(town)

    # Places inside a known border. The nearest five decide the town of a place without one, because
    # the nearest town center is often across the border, such as Mandaue for Cebu IT Park.
    town_names = {t["name"] for t in towns}
    known = {}
    for source in ("towns", "schools", "public", "companies"):
        for row in rows(source):
            city = city_of.get((row["@type"], row["@id"]))
            if city in town_names:
                known.setdefault((int(row["at"][0] * 20), int(row["at"][1] * 20)), []).append((row["at"], city))

    def likely_town(at):
        y, x = int(at[0] * 20), int(at[1] * 20)
        close = sorted((km(at, other), city) for dy in (-1, 0, 1) for dx in (-1, 0, 1)
                       for other, city in known.get((y + dy, x + dx), []))[:5]
        votes = {}
        for far, city in close:
            votes[city] = votes.get(city, 0) + 1 / (far + 0.05)
        return max(votes, key=votes.get, default="")

    def town_label(row):
        city = city_of.get((row["@type"], row["@id"])) or row["addr:city"] or row["addr:town"] or row["addr:municipality"]
        y, x = int(row["at"][0] * 4), int(row["at"][1] * 4)
        close = [t for dy in (-1, 0, 1) for dx in (-1, 0, 1) for t in grid.get((y + dy, x + dx), [])]
        nearest = min(close, key=lambda t: km(row["at"], t["at"]), default=None)
        if city:
            return city
        # A town without a border in the data has no votes, so its neighbors would win.
        has_votes = nearest and any(
            c == nearest["name"] for dy in range(-6, 7) for dx in range(-6, 7)
            for _, c in known.get((int(row["at"][0] * 20) + dy, int(row["at"][1] * 20) + dx), []))
        if has_votes and (likely := likely_town(row["at"])):
            return "near " + likely
        return "near " + nearest["name"] if nearest and km(row["at"], nearest["at"]) < 25 else ""

    def other_names(row):
        names = [n.strip() for n in f'{row["short_name"]};{row["alt_name"]}'.split(";")]
        return "; ".join(dict.fromkeys(n for n in names if n and n != row["name"]))

    places, used = [], set()

    def add(kind, items, label):
        for row in items:
            key = (row["name"], label(row))
            others = other_names(row)
            if key in POPULAR and key not in used:
                used.add(key)
                names = [n.strip() for n in f"{POPULAR[key]};{others}".split(";")]
                others = "; ".join(dict.fromkeys(n for n in names if n))
                top = "1"
            else:
                top = ""
            places.append((kind, row["name"], others, key[1], *[f"{v:.5f}" for v in row["at"]], top))

    add("town", towns, lambda row: province.get(row["@id"], ""))
    add("area", once([a for a in areas if a not in towns]), town_label)
    add("school", once(rows("schools")), town_label)
    public = once(rows("public"))
    add("landmark", public, town_label)
    listed = {(plain(p["name"]), town_label(p)) for p in public}
    add("work", [o for o in once(rows("companies")) if (plain(o["name"]), town_label(o)) not in listed], town_label)
    for key in POPULAR.keys() - used:
        print("Not found, so without its short names:", key)

    dorms, left_out = [], []
    for row in once(rows("dorms"), near=0.1):
        if row["disused"] or row["abandoned"] or row["highway"] or row["access"] in ("private", "no"):
            continue
        if NOT_A_DORM.search(row["name"]):
            left_out.append(row["name"])
            continue
        street = " ".join(filter(None, [row["addr:housenumber"], row["addr:street"]]))
        dorms.append((
            row["@type"][0] + row["@id"], row["name"], street, town_label(row), phone(row), web_link(row),
            *[f"{v:.5f}" for v in row["at"]],
        ))

    companies = []
    for row in once([r for r in rows("companies") if field(r)], near=0.1):
        street = " ".join(filter(None, [row["addr:housenumber"], row["addr:street"]]))
        companies.append((
            row["@type"][0] + row["@id"], row["name"], field(row), street, town_label(row), phone(row), web_link(row),
            *[f"{v:.5f}" for v in row["at"]],
        ))

    for name, lines in (
        ("places", sorted(places)),
        ("dorms", sorted(dorms, key=lambda d: d[1])),
        ("companies", sorted(companies, key=lambda c: c[1])),
    ):
        path = OUT / f"{name}.tsv"
        path.write_text("".join("\t".join(line) + "\n" for line in lines))
        print(f"{name}: {len(lines)} lines, {path.stat().st_size / 1000:.0f} kB")
    (OUT / "date.txt").write_text(datetime.date.fromtimestamp((CACHE / "dorms").stat().st_mtime).isoformat() + "\n")
    print("dorms with street", sum(bool(d[2]) for d in dorms), "phone", sum(bool(d[4]) for d in dorms),
          "link", sum(bool(d[5]) for d in dorms))
    print("left out:", "; ".join(left_out))
    kinds = [p[0] for p in places]
    print({k: kinds.count(k) for k in set(kinds)}, "towns without province", sum(p[0] == "town" and not p[3] for p in places))


main()
