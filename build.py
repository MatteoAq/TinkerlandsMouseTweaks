import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parent
version = '1.0.10'
key = 'MouseTweaks@main'
source = '\n'.join((root / p).read_text(encoding='utf-8') for p in ('src/scan_catalog.gml', 'src/runtime_scan.gml', 'src/diagnostics.gml', 'src/compat.gml', 'src/geometry.gml', 'src/main.gml'))
record = {'key': key, 'id': 5731, 'event': 'E_CS_EVENT.None', 'code': source.replace(',', '#$#').replace('"', '%$%')}
output = root / f'MouseTweaks_{version}.zip'
with ZipFile(output, 'w', ZIP_DEFLATED) as package:
    package.comment = f'Mouse Tweaks {version}'.encode()
    package.writestr(f'scripts/{key}.json', json.dumps(record, ensure_ascii=False))
with ZipFile(output) as package:
    assert package.testzip() is None
    assert package.namelist() == [f'scripts/{key}.json']
    assert json.loads(package.read(f'scripts/{key}.json'))['code'].replace('#$#', ',').replace('%$%', '"') == source
print(output)
