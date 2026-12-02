import bisect
import hashlib
import mmap
import re
import struct
import sys
from pathlib import Path

root = Path(__file__).resolve().parents[1]
path = Path(sys.argv[1])
source = (root / 'src/main.gml').read_text(encoding='utf-8')
with (path / 'tinkerlands.exe').open('rb') as exe, mmap.mmap(exe.fileno(), 0, access=mmap.ACCESS_READ) as data:
    pe = struct.unpack_from('<I', data, 0x3c)[0]
    count = struct.unpack_from('<H', data, pe + 6)[0]
    optsize = struct.unpack_from('<H', data, pe + 20)[0]
    base = struct.unpack_from('<Q', data, pe + 48)[0]
    sections = {}
    for i in range(count):
        at = pe + 24 + optsize + i * 40
        name = data[at:at + 8].rstrip(b'\0').decode()
        _, rva, size, offset = struct.unpack_from('<IIII', data, at + 8)
        sections[name] = (rva, size, offset)
    def rva_to_offset(rva):
        for start, size, offset in sections.values():
            if start <= rva < start + size:
                return offset + rva - start
        raise ValueError(hex(rva))
    def offset_to_rva(offset):
        for start, size, pos in sections.values():
            if pos <= offset < pos + size:
                return start + offset - pos
        raise ValueError(hex(offset))
    native = re.findall(r'MT_Native\("([^"]+)"\)', source)
    symbols = {name: data.find(('gml_Script_' + name + '\0').encode()) for name in native}
    assert all(offset >= 0 for offset in symbols.values()), symbols
    print(f'{len(symbols)} native script symbols found')
    for name in ('gui_chest_view_full', '__CONTAINER_SURFACE_ITEM_QUEUE', '__PLAYER_INFO', '__K_SELECT_ITEM_LEFT_PRESSED', '__K_SELECT_ITEM_RIGHT_PRESSED'):
        assert data.find((name + '\0').encode()) >= 0, name
    print('Inventory API markers found')
    known_hash = '03d7850a3a9387a76be094271d1bf8a8966bad039e69b5d70f402a1061a10bd2'
    digest = hashlib.sha256(data).hexdigest()
    print('EXE SHA-256:', digest)
    if digest == known_hash:
        for rva, expected in ((0xbb3a610, 125), (0xbb3a5a0, 6)):
            offset = rva_to_offset(rva)
            assert struct.unpack_from('<QII', data, offset) == (expected, 0, 10)
        # The supplied build's drop-one routine references the two constants.
        for rva, expected in ((0x10ef3be, 0xbb3a610), (0x10ef4b2, 0xbb3a5a0), (0x10ef7cf, 0xbb3a610), (0x10ef7e8, 0xbb3a610)):
            offset = rva_to_offset(rva)
            assert data[offset:offset+3] == b'\x48\x8d\x15'
            assert rva + 7 + struct.unpack_from('<i', data, offset+3)[0] == expected
        print('Drop-one quantity and stack capacity references verified: 125 / 6')
    else:
        print('Unknown EXE: item-map layout not verified')
        sys.exit(1)

with (path / 'data.win').open('rb') as win, mmap.mmap(win.fileno(), 0, access=mmap.ACCESS_READ) as data:
    assert data[:4] == b'FORM' and struct.unpack_from('<I', data, 4)[0] + 8 == len(data)
    pos = 8
    objects = set()
    while pos + 8 <= len(data):
        chunk, size = struct.unpack_from('<4sI', data, pos)
        if chunk == b'OBJT':
            count = struct.unpack_from('<I', data, pos + 8)[0]
            for i in range(count):
                offset = struct.unpack_from('<I', data, pos + 12 + i * 4)[0]
                name = struct.unpack_from('<I', data, offset)[0]
                objects.add(data[name:data.find(b'\0', name)].decode())
        pos += 8 + size
    required = set(re.findall(r'"(objGUI\w*|obj\w+MinigameController)"', source))
    assert required <= objects, sorted(required - objects)
    print(f'{len(required)} referenced GUI object names found')
    print('data.win SHA-256:', hashlib.sha256(data).hexdigest())
