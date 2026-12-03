import re, struct, hashlib, sys
from pathlib import Path
game=Path(sys.argv[1]); b=(game/'tinkerlands.exe').read_bytes(); d=(game/'data.win').read_bytes()
assert hashlib.sha256(b).hexdigest() == '03d7850a3a9387a76be094271d1bf8a8966bad039e69b5d70f402a1061a10bd2'
assert hashlib.sha256(d).hexdigest() == '7f994dd255f2bd00f8c4303b5ef3fd6a5cecb8f3f98825724db01e8256611be1'; p=8; chunks={}
while p+8<=len(d):
 n=d[p:p+4];z=struct.unpack_from('<I',d,p+4)[0];chunks[n]=(p+8,z);p+=8+z

def names(n):
 p,z=chunks[n];count=struct.unpack_from('<I',d,p)[0];out=[]
 for off in struct.unpack_from('<'+'I'*count,d,p+4):
  noff=struct.unpack_from('<I',d,off)[0];name=d[noff:d.find(b'\0',noff)].decode(errors='replace');out.append(name)
 return out
objs=sorted(set(x for x in names(b'OBJT') if re.search(r'GUI|Inventory|Container|Chest|Craft|Storage|Bank|Shop|Forge|Furnace|CookingMinigame|FishingMinigame',x,re.I)))
script_candidates = {x.removeprefix('gml_Script_') for x in names(b'SCPT')}
script_candidates.update(x.decode() for x in re.findall(rb'(?<![A-Za-z0-9_])gml_Script_([A-Za-z_][A-Za-z0-9_]*)(?=\x00)', b) if b'_40_' not in x)
scripts=sorted(x for x in script_candidates if re.fullmatch(r'[A-Za-z_][A-Za-z0-9_]*',x) and not x.startswith('gml_') and re.search(r'container|inventory|^gui_|^input_|^__input_|gamepad|hotbar|^item_|^sound$|^chest_|^mod_',x,re.I))
globs=sorted(set(x.decode() for x in re.findall(rb'(?<![A-Za-z0-9_])__[A-Z][A-Z_0-9]{2,100}(?=\x00)',b)))
# Inventory/GUI-only roots; avoid unrelated account, save, player identity and databases.
roots=sorted(x for x in globs if x.startswith(('__CONTAINER','__K_','__GAMEPAD','__GUI_','__MOUSE_','__AUDIO_GLOBAL_','__CUSTOMIZATION_GUI','__MODCLASS_GUI_')) or x in ['__INVENTORY','__EQUIPMENT','__PLAYER_INFO','__NPC_CONTAINER','__INPUT_DONE','__QUICKSLOT'])
funcs=['variable_instance_get_names','variable_struct_get_names','ds_map_find_first','ds_map_find_next','ds_map_size','ds_list_size','ds_list_find_value','ds_grid_width','ds_grid_height','ds_grid_get','is_method','method_get_self','method_get_index','is_string','typeof','static_get','string_pos','string_copy','instance_number','instance_find','asset_get_index','variable_global_exists','variable_global_get','variable_instance_get','variable_struct_get','string_lower','ds_exists','ds_map_find_value']
assert all(x.encode()+b'\0' in b for x in funcs)
with (Path(__file__).resolve().parents[1] / 'src/scan_catalog.gml').open('w', encoding='utf-8', newline='\n') as f:
 f.write('// Symbol candidates extracted from Seas of Fortune EXE and data.win asset tables.\n// Presence in the catalogue is not proof of runtime accessibility.\n')
 for name,arr in [('Globals',globs),('Roots',roots),('Objects',objs),('Scripts',scripts),('Builtins',funcs)]:
  f.write('function MT_Scan'+name+'() {\n    return [\n')
  for i in range(0,len(arr),5):f.write('        '+', '.join('"'+x+'"' for x in arr[i:i+5])+(',' if i+5<len(arr) else '')+'\n')
  f.write('    ];\n}\n')
 print('catalog',len(globs),len(roots),len(objs),len(scripts),len(funcs))
