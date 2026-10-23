"""Refresh public JPL Horizons vectors and NASA Exoplanet Archive snapshot."""
import csv
import io
import json
import pathlib
import urllib.parse
import urllib.request
from datetime import datetime, timezone

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / 'dist' / 'data'
OUT.mkdir(parents=True, exist_ok=True)

def fetch(url):
    with urllib.request.urlopen(url, timeout=120) as response:
        return response.read().decode('utf-8')

def write(name, value):
    (OUT/name).write_text(json.dumps(value, separators=(',', ':')), encoding='utf-8')

stamp = datetime.now(timezone.utc).isoformat()
planets = {}
for name, code in [('Earth', '399'), ('Mars', '499'), ('Jupiter', '599'),
                   ('Saturn', '699'), ('Uranus', '799'), ('Neptune', '899')]:
    params = dict(format='json', COMMAND=f"'{code}'", OBJ_DATA="'NO'",
                  MAKE_EPHEM="'YES'", EPHEM_TYPE="'VECTORS'", CENTER="'500@10'",
                  START_TIME="'2026-01-01'", STOP_TIME="'2048-01-01'",
                  STEP_SIZE="'7 d'", OUT_UNITS="'AU-D'", REF_PLANE="'ECLIPTIC'",
                  REF_SYSTEM="'ICRF'", VEC_TABLE="'2'", VEC_CORR="'NONE'", CSV_FORMAT="'YES'")
    url = 'https://ssd.jpl.nasa.gov/api/horizons.api?' + urllib.parse.urlencode(params)
    cache = OUT / (name.lower() + '-horizons.json')
    if cache.exists():
        data = json.loads(cache.read_text(encoding='utf-8'))
    else:
        raw = json.loads(fetch(url))
        text = raw.get('result', '')
        if '$$SOE' not in text:
            raise RuntimeError(f'{name}: Horizons did not return vectors')
        rows = []
        for row in csv.reader(io.StringIO(text.split('$$SOE')[1].split('$$EOE')[0].strip())):
            rows.append([float(row[0])] + [float(v) for v in row[2:8]])
        data = dict(name=name, request=url, retrieved_utc=stamp, rows=rows,
                    frame='Sun-centred ICRF ecliptic J2000', time_scale='TDB', units='AU, AU/day')
        write(cache.name, data)
    planets[name] = data
    print(name, len(data['rows']), flush=True)
write('ephemerides.json', dict(source='JPL Horizons', retrieved_utc=stamp, planets=planets))

query = ('select pl_name,hostname,ra,dec,sy_dist,sy_disterr1,sy_disterr2,sy_pnum,'
         'pl_orbper,pl_orbsmax,pl_rade,pl_bmasse,pl_eqt,disc_year,discoverymethod,st_teff '
         'from pscomppars where sy_dist > 0 and sy_dist < 100 '
         'and ra is not null and dec is not null order by sy_dist asc')
url = 'https://exoplanetarchive.ipac.caltech.edu/TAP/sync?' + urllib.parse.urlencode(dict(query=query, format='json'))
rows = json.loads(fetch(url))
if not isinstance(rows, list) or not rows:
    raise RuntimeError('No exoplanets returned')
write('exoplanets.json', dict(source='NASA Exoplanet Archive / pscomppars', request=url,
                            retrieved_utc=stamp, limit_pc=100, rows=rows))
print('Confirmed planet rows', len(rows), flush=True)
