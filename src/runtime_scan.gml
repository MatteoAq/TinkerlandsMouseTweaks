// Runtime introspection only. Never invoke a discovered game method or write its fields.
function MT_ScanState() {
    return {passive: true, started: false, bytes: 0, count: 0, lastContext: "", lastHover: "", error: "", catalogWritten: false, resumeGate: false, observerFrame: -100, lastSnapshot: "", observedWorld: false, contextFrame: -1, contextObjects: [], catalogChecked: false, snapshotPending: false};
}

// Do not treat legacy integer IDs as a typed reference: an unrelated numeric field
// can coincide with a live DS identifier. The observed runner prints typed refs.
function MT_ScanTypedRef(_v, _prefix) {
    if (is_undefined(_v) || !is_numeric(_v)) return false;
    return string_pos(_prefix, string(_v)) == 1;
}

function MT_ScanMapRef(_v) {
    if (!MT_ScanTypedRef(_v, "ref ds_map ")) return false;
    return ds_exists(_v, ds_type_map);
}

function MT_ScanHoverItem(_s, _v) {
    if (is_undefined(_v)) return "undefined";
    if (!MT_ScanMapRef(_v)) return "unverified reference";
    return MT_DiagItem(_s, _v);
}

// Persist the first entry into each reflection primitive before calling it.
// A native fatal error cannot be caught by an interpreted try/catch.
function MT_ScanProbe(_q, _api, _path) {
    if (MT_ListContains(_q.probes, _api)) return;
    array_push(_q.probes, _api);
    MT_BootTrace(_q.owner, "Scan probe BEGIN " + _api + " at " + _path);
}

function MT_ScanLine(_q, _line) {
    if (_q.cut) return;
    if (string_length(_q.out) + string_length(_line) > 1600000) { _q.cut = true; return; }
    _q.out += _line + chr(10);
}

function MT_ScanSensitive(_name) {
    var _n = string_lower(_name);
    if (string_pos("password", _n) > 0) return true;
    if (string_pos("token", _n) > 0) return true;
    if (string_pos("credential", _n) > 0) return true;
    if (string_pos("account", _n) > 0) return true;
    if (string_pos("steam", _n) > 0) return true;
    if (string_pos("userid", _n) > 0 || string_pos("user_id", _n) > 0) return true;
    if (string_pos("playername", _n) > 0 || string_pos("player_name", _n) > 0) return true;
    if (string_pos("email", _n) > 0) return true;
    if (string_pos("chat", _n) > 0) return true;
    if (string_pos("auth", _n) > 0) return true;
    return false;
}

function MT_ScanEnqueue(_q, _path, _v, _level, _hint) {
    if (_q.cut) return;
    if (array_length(_q.nodes) >= 6500) { _q.omitted += 1; return; }
    array_push(_q.nodes, {path: _path, value: _v, level: _level, hint: _hint});
}

function MT_ScanMethodIndex(_q, _v, _path) {
    MT_ScanProbe(_q, "method_get_index", _path);
    try { return string(method_get_index(_v)); } catch (_e) { return "unavailable"; }
}

function MT_ScanMethodReceiverBody(_v) {
    var _r = method_get_self(_v);
    if (is_struct(_r)) return "struct";
    if (is_array(_r)) return "array";
    if (is_undefined(_r)) return "undefined";
    if (is_numeric(_r)) return string(_r);
    return typeof(_r);
}

function MT_ScanMethodReceiver(_q, _v, _path) {
    MT_ScanProbe(_q, "method_get_self", _path);
    try { return MT_ScanMethodReceiverBody(_v); } catch (_e) { return "unavailable"; }
}

function MT_ScanStatic(_q, _v, _path) {
    MT_ScanProbe(_q, "static_get", _path);
    try { return static_get(_v); } catch (_e) { return undefined; }
}

function MT_ScanStructField(_q, _n, _name) {
    var _path = _n.path + "." + _name;
    if (MT_ScanSensitive(_name)) { MT_ScanLine(_q, _path + " = redacted"); return; }
    // The player-info struct is only a route to the equipment container.
    if (_n.path == "global.__PLAYER_INFO" && _name != "container") { MT_ScanLine(_q, _path + " = not read"); return; }
    var _v = variable_struct_get(_n.value, _name);
    var _hint = "";
    if (_name == "container" || _name == "itemMap") _hint = "map";
    MT_ScanEnqueue(_q, _path, _v, _n.level + 1, _hint);
}

function MT_ScanStructFieldSafe(_q, _n, _name) {
    try { MT_ScanStructField(_q, _n, _name); } catch (_e) { MT_ScanLine(_q, _n.path + "." + _name + " = read-error"); _q.errors += 1; }
}

function MT_ScanStruct(_q, _n) {
    MT_ScanProbe(_q, "variable_struct_get_names", _n.path);
    var _names = variable_struct_get_names(_n.value);
    if (!is_array(_names)) { MT_ScanLine(_q, _n.path + " = struct names unavailable"); return; }
    var _count = array_length(_names);
    MT_ScanLine(_q, _n.path + " = struct fields=" + string(_count));
    if (_n.level >= 5) { _q.omitted += _count; return; }
    var _limit = min(_count, 160);
    for (var _i = 0; _i < _limit; _i++) MT_ScanStructFieldSafe(_q, _n, _names[_i]);
    _q.omitted += _count - _limit;
    // Only the known navigation root needs constructor-static metadata. No replacement or invocation.
    if ((_n.path == "global.__GAMEPADNAV" || _n.path == "global.Container" || _n.path == "global.Item" || _n.path == "global.Input" || _n.path == "global.ModInstance" || _n.path == "api.Container" || _n.path == "api.Item" || _n.path == "api.ModInstance") && _q.full) {
        var _static = MT_ScanStatic(_q, _n.value, _n.path);
        if (is_struct(_static) && _static != _n.value) MT_ScanEnqueue(_q, _n.path + ".<static>", _static, _n.level + 1, "");
    }
}

function MT_ScanMap(_q, _n) {
    var _map = _n.value;
    if (!MT_ScanMapRef(_map)) { MT_ScanLine(_q, _n.path + " = unverified map reference"); return; }
    MT_ScanProbe(_q, "ds_map_size", _n.path);
    var _size = ds_map_size(_map);
    MT_ScanProbe(_q, "ds_map_find_first", _n.path);
    var _key = ds_map_find_first(_map);
    MT_ScanLine(_q, _n.path + " = " + string(_map) + " map size=" + string(_size));
    if (_n.level >= 5) { _q.omitted += _size; return; }
    var _count = min(_size, 384);
    for (var _i = 0; _i < _count; _i++) {
        if (is_undefined(_key)) break;
        var _label = "string-key#" + string(_i);
        if (is_numeric(_key)) _label = string(_key);
        var _read = true;
        if (is_string(_key) && MT_ScanSensitive(_key)) _read = false;
        if (_read) {
            var _v = ds_map_find_value(_map, _key);
            MT_ScanEnqueue(_q, _n.path + "[" + _label + "]", _v, _n.level + 1, "");
        } else MT_ScanLine(_q, _n.path + "[" + _label + "] = redacted");
        MT_ScanProbe(_q, "ds_map_find_next", _n.path);
        _key = ds_map_find_next(_map, _key);
    }
    _q.omitted += _size - _i;
}

function MT_ScanGrid(_q, _n) {
    if (!MT_ScanTypedRef(_n.value, "ref ds_grid ") || !ds_exists(_n.value, ds_type_grid)) return;
    MT_ScanProbe(_q, "ds_grid_width", _n.path);
    var _w = ds_grid_width(_n.value);
    MT_ScanProbe(_q, "ds_grid_height", _n.path);
    var _h = ds_grid_height(_n.value);
    MT_ScanLine(_q, _n.path + " = " + string(_n.value) + " grid " + string(_w) + "x" + string(_h));
    if (_n.level >= 5) { _q.omitted += _w * _h; return; }
    var _limit = min(512, _w * _h);
    for (var _i = 0; _i < _limit; _i++) {
        var _x = _i mod _w;
        var _y = floor(_i / _w);
        MT_ScanProbe(_q, "ds_grid_get", _n.path);
        MT_ScanEnqueue(_q, _n.path + "[" + string(_x) + ":" + string(_y) + "]", ds_grid_get(_n.value, _x, _y), _n.level + 1, "");
    }
    _q.omitted += _w * _h - _limit;
}

function MT_ScanList(_q, _n) {
    if (!MT_ScanTypedRef(_n.value, "ref ds_list ") || !ds_exists(_n.value, ds_type_list)) return;
    MT_ScanProbe(_q, "ds_list_size", _n.path);
    var _size = ds_list_size(_n.value);
    MT_ScanLine(_q, _n.path + " = " + string(_n.value) + " list size=" + string(_size));
    if (_n.level >= 5) { _q.omitted += _size; return; }
    var _limit = min(384, _size);
    for (var _i = 0; _i < _limit; _i++) {
        MT_ScanProbe(_q, "ds_list_find_value", _n.path);
        MT_ScanEnqueue(_q, _n.path + "[" + string(_i) + "]", ds_list_find_value(_n.value, _i), _n.level + 1, "");
    }
    _q.omitted += _size - _limit;
}

function MT_ScanSeen(_q, _v, _kind, _path) {
    // Compare identity only for actual containers, structs and lists/grids; never dereference a raw number.
    for (var _i = 0; _i < array_length(_q.seen); _i++) {
        var _e = _q.seen[_i];
        if (_e.kind == _kind && _e.value == _v) { MT_ScanLine(_q, _path + " = alias of " + _e.path); return true; }
    }
    array_push(_q.seen, {value: _v, kind: _kind, path: _path});
    return false;
}

function MT_ScanValue(_q, _n) {
    var _v = _n.value;
    var _p = _n.path;
    if (is_undefined(_v)) { MT_ScanLine(_q, _p + " = undefined"); return; }
    if (is_method(_v)) {
        MT_ScanLine(_q, _p + " = method index=" + MT_ScanMethodIndex(_q, _v, _p) + " receiver=" + MT_ScanMethodReceiver(_q, _v, _p));
        return;
    }
    if (is_array(_v)) {
        var _size = array_length(_v);
        MT_ScanLine(_q, _p + " = array size=" + string(_size));
        if (_n.level >= 5) { _q.omitted += _size; return; }
        var _limit = min(_size, 384);
        for (var _i = 0; _i < _limit; _i++) MT_ScanEnqueue(_q, _p + "[" + string(_i) + "]", _v[_i], _n.level + 1, "");
        _q.omitted += _size - _limit;
        return;
    }
    if (is_struct(_v)) {
        if (!MT_ScanSeen(_q, _v, "struct", _p)) MT_ScanStruct(_q, _n);
        return;
    }
    if (is_string(_v)) { MT_ScanLine(_q, _p + " = string length=" + string(string_length(_v)) + " (value omitted)"); return; }
    if (is_numeric(_v)) {
        var _repr = string(_v);
        if (MT_ScanMapRef(_v)) {
            if (!MT_ScanSeen(_q, _v, "map", _p)) MT_ScanMap(_q, _n);
            return;
        }
        if (string_pos("ref ds_grid ", _repr) == 1 && ds_exists(_v, ds_type_grid)) {
            if (!MT_ScanSeen(_q, _v, "grid", _p)) MT_ScanGrid(_q, _n);
            return;
        }
        if (string_pos("ref ds_list ", _repr) == 1 && ds_exists(_v, ds_type_list)) {
            if (!MT_ScanSeen(_q, _v, "list", _p)) MT_ScanList(_q, _n);
            return;
        }
        if (_n.hint == "map") _repr += " (not a verified typed map reference)";
        MT_ScanLine(_q, _p + " = " + _repr);
        return;
    }
    MT_ScanLine(_q, _p + " = type " + typeof(_v));
}

function MT_ScanValueSafe(_q, _n) {
    try { MT_ScanValue(_q, _n); } catch (_e) { _q.errors += 1; MT_ScanLine(_q, _n.path + " = scan-error " + MT_DiagText(_e, 220)); }
}

function MT_ScanGlobal(_q, _name, _root) {
    if (!variable_global_exists(_name)) { if (_q.full) MT_ScanLine(_q, "global." + _name + " = absent"); return; }
    if (!_root) { if (_q.full) MT_ScanLine(_q, "global." + _name + " = present (value not read)"); return; }
    var _hint = "";
    if (_name == "__INVENTORY" || _name == "__CONTAINER_BANK__" || _name == "__CONTAINER__HOVER_CONTAINER" || _name == "__CONTAINER__HOVER_ITEM_MAP" || _name == "__CONTAINER__PICKED_ITEM_MAP" || _name == "__NPC_CONTAINER") _hint = "map";
    MT_ScanEnqueue(_q, "global." + _name, variable_global_get(_name), 0, _hint);
}

function MT_ScanGlobalSafe(_q, _name, _root) {
    try { MT_ScanGlobal(_q, _name, _root); } catch (_e) { _q.errors += 1; MT_ScanLine(_q, "global." + _name + " = read-error"); }
}

function MT_ScanInstanceField(_q, _inst, _path, _name) {
    if (MT_ScanSensitive(_name)) { MT_ScanLine(_q, _path + "." + _name + " = redacted"); return; }
    var _hint = "";
    if (_name == "container" || _name == "itemMap") _hint = "map";
    MT_ScanEnqueue(_q, _path + "." + _name, variable_instance_get(_inst, _name), 0, _hint);
}

function MT_ScanInstanceFieldSafe(_q, _inst, _path, _name) {
    try { MT_ScanInstanceField(_q, _inst, _path, _name); } catch (_e) { _q.errors += 1; MT_ScanLine(_q, _path + "." + _name + " = read-error"); }
}

function MT_ScanInstance(_q, _inst, _path) {
    if (!instance_exists(_inst)) return;
    MT_ScanProbe(_q, "variable_instance_get_names", _path);
    var _names = variable_instance_get_names(_inst);
    if (!is_array(_names)) { MT_ScanLine(_q, _path + " = instance fields unavailable"); return; }
    var _count = array_length(_names);
    MT_ScanLine(_q, _path + " = instance fields=" + string(_count));
    var _limit = min(_count, 256);
    for (var _i = 0; _i < _limit; _i++) MT_ScanInstanceFieldSafe(_q, _inst, _path, _names[_i]);
    _q.omitted += _count - _limit;
}

function MT_ScanObject(_q, _name) {
    var _obj = asset_get_index(_name);
    if (_obj < 0) { if (_q.full) MT_ScanLine(_q, "object." + _name + " = unresolved"); return; }
    MT_ScanProbe(_q, "instance_number", _name);
    var _count = instance_number(_obj);
    if (_q.full || _count > 0) MT_ScanLine(_q, "object." + _name + " index=" + string(_obj) + " instances=" + string(_count));
    // World interactables can be numerous. GUI/controller state has priority.
    var _limit = min(_count, 4);
    if (string_pos("objInteractable", _name) == 1) _limit = min(_count, 1);
    if (_q.instances >= 64) _limit = 0;
    for (var _i = 0; _i < _limit; _i++) {
        if (_q.instances >= 64) break;
        var _inst = instance_find(_obj, _i);
        _q.instances += 1;
        MT_ScanInstance(_q, _inst, "instance." + _name + "#" + string(_inst));
    }
    _q.omitted += _count - _i;
}

function MT_ScanObjectSafe(_q, _name) {
    try { MT_ScanObject(_q, _name); } catch (_e) { _q.errors += 1; MT_ScanLine(_q, "object." + _name + " = scan-error " + MT_DiagText(_e, 220)); }
}

function MT_ScanScript(_q, _name) {
    var _idx = asset_get_index(_name);
    MT_ScanLine(_q, "script." + _name + " index=" + string(_idx));
}

function MT_ScanScriptSafe(_q, _name) {
    try { MT_ScanScript(_q, _name); } catch (_e) { _q.errors += 1; MT_ScanLine(_q, "script." + _name + " = lookup-error"); }
}

function MT_ScanRegistryEntry(_q, _path, _name, _v) {
    if (!is_string(_name) || MT_ScanSensitive(_name)) return;
    if (string_pos("container", string_lower(_name)) > 0 || string_pos("inventory", string_lower(_name)) > 0 || string_pos("gui_", string_lower(_name)) == 1 || string_pos("mouse_", string_lower(_name)) == 1 || string_pos("input_", string_lower(_name)) == 1 || MT_ListContains(_q.builtins, _name)) {
        MT_ScanEnqueue(_q, _path + ".entry." + _name, _v, 3, "");
    }
}

function MT_ScanKnownApi(_name) {
    return _name == "Container" || _name == "Item" || _name == "Input" || _name == "ModInstance";
}

function MT_ScanRegistryKnownGlobal(_q, _path, _name, _v) {
    if (_name == "Container" || _name == "Item" || _name == "Input" || _name == "ModInstance") MT_ScanEnqueue(_q, _path + ".entry." + _name, _v, 0, "");
}

function MT_ScanRegistryBody(_q, _name) {
    var _path = "registry." + _name;
    if (!variable_global_exists(_name)) { MT_ScanLine(_q, _path + " = absent"); return; }
    var _v = variable_global_get(_name);
    if (is_struct(_v)) {
        MT_ScanProbe(_q, "variable_struct_get_names", _path);
        var _names = variable_struct_get_names(_v);
        var _count = array_length(_names);
        MT_ScanLine(_q, _path + " = struct entries=" + string(_count));
        var _limit = min(_count, 12000);
        for (var _i = 0; _i < _limit; _i++) {
            var _nameKey = _names[_i];
            if (MT_ScanSensitive(_nameKey)) continue;
            MT_ScanLine(_q, _path + ".key=" + _nameKey);
            if (_name == "live_api_func_map") MT_ScanRegistryEntry(_q, _path, _nameKey, variable_struct_get(_v, _nameKey));
            if (_name == "live_live_globals" && MT_ScanKnownApi(_nameKey)) MT_ScanRegistryKnownGlobal(_q, _path, _nameKey, variable_struct_get(_v, _nameKey));
        }
        _q.omitted += _count - _limit;
        return;
    }
    if (MT_ScanMapRef(_v)) {
        MT_ScanProbe(_q, "ds_map_size", _path);
        var _size = ds_map_size(_v);
        MT_ScanLine(_q, _path + " = map entries=" + string(_size));
        MT_ScanProbe(_q, "ds_map_find_first", _path);
        var _key = ds_map_find_first(_v);
        var _limit = min(_size, 12000);
        for (var _i = 0; _i < _limit; _i++) {
            if (is_undefined(_key) || _q.cut) break;
            if (is_string(_key) && !MT_ScanSensitive(_key)) {
                MT_ScanLine(_q, _path + ".key=" + _key);
                if (_name == "live_api_func_map") MT_ScanRegistryEntry(_q, _path, _key, ds_map_find_value(_v, _key));
                if (_name == "live_live_globals" && MT_ScanKnownApi(_key)) MT_ScanRegistryKnownGlobal(_q, _path, _key, ds_map_find_value(_v, _key));
            }
            else if (is_numeric(_key)) MT_ScanLine(_q, _path + ".key=" + string(_key));
            MT_ScanProbe(_q, "ds_map_find_next", _path);
            _key = ds_map_find_next(_v, _key);
        }
        _q.omitted += _size - _i;
        return;
    }
    MT_ScanLine(_q, _path + " = present, not a map/struct");
}

function MT_ScanRegistry(_q, _name) {
    try { MT_ScanRegistryBody(_q, _name); } catch (_e) { _q.errors += 1; MT_ScanLine(_q, "registry." + _name + " = read-error " + MT_DiagText(_e, 220)); }
}

function MT_ScanDirectApis(_q) {
    // These are the same API objects referenced by the live-confirmed baseline.
    // Reading the object itself is distinct from calling any of its methods.
    try { MT_ScanEnqueue(_q, "api.Container", Container, 0, ""); } catch (_e) { MT_ScanLine(_q, "api.Container = unavailable"); }
    try { MT_ScanEnqueue(_q, "api.Item", Item, 0, ""); } catch (_e) { MT_ScanLine(_q, "api.Item = unavailable"); }
    try { MT_ScanEnqueue(_q, "api.ModInstance", ModInstance, 0, ""); } catch (_e) { MT_ScanLine(_q, "api.ModInstance = unavailable"); }
}

function MT_ScanBuild(_s, _label, _full) {
    var _q = {out: "", nodes: [], seen: [], omitted: 0, errors: 0, cut: false, full: _full, instances: 0, builtins: MT_ScanBuiltins(), owner: _s, probes: []};
    MT_ScanLine(_q, "=== Mouse Tweaks runtime scan v1 ===");
    MT_ScanLine(_q, "frame=" + string(_s.frame) + " label=" + _label + " passive=" + string(_s.scan.passive) + " status=" + _s.status + " route=" + _s.route);
    MT_ScanLine(_q, "gui=" + string(display_get_gui_width()) + "x" + string(display_get_gui_height()) + " mouse=" + string(device_mouse_x_to_gui(0)) + ":" + string(device_mouse_y_to_gui(0)));
    MT_ScanLine(_q, "raw wheel=" + string(_s.rawWheelUp) + "/" + string(_s.rawWheelDown) + MT_DiagSignals());
    MT_BootTrace(_s, "Scan stage: globals " + _label);
    MT_ScanGlobalSafe(_q, "Container", true);
    MT_ScanGlobalSafe(_q, "Item", true);
    MT_ScanGlobalSafe(_q, "Input", true);
    MT_ScanGlobalSafe(_q, "ModInstance", true);
    if (_full) MT_ScanDirectApis(_q);
    MT_ScanGlobalSafe(_q, "__INVENTORY", true);
    var _roots = MT_ScanRoots();
    for (var _i = 0; _i < array_length(_roots); _i++) {
        if (_roots[_i] != "__INVENTORY") MT_ScanGlobalSafe(_q, _roots[_i], true);
    }
    MT_ScanEnqueue(_q, "mod.observed.inventory", _s.inventory, 0, "map");
    MT_ScanEnqueue(_q, "mod.observed.chest", _s.chest, 0, "map");
    MT_ScanEnqueue(_q, "mod.observed.equipment", _s.equipment, 0, "map");
    MT_ScanEnqueue(_q, "mod.observed.special", _s.special, 0, "");
    MT_BootTrace(_s, "Scan stage: GUI instances");
    var _objects = MT_ScanObjects();
    for (var _i = 0; _i < array_length(_objects); _i++) MT_ScanObjectSafe(_q, _objects[_i]);
    if (_full) {
        MT_BootTrace(_s, "Scan stage: static symbol catalogue");
        var _globals = MT_ScanGlobals();
        for (var _i = 0; _i < array_length(_globals); _i++) if (!MT_ListContains(_roots, _globals[_i])) MT_ScanGlobalSafe(_q, _globals[_i], false);
        var _scripts = MT_ScanScripts();
        for (var _i = 0; _i < array_length(_scripts); _i++) MT_ScanScriptSafe(_q, _scripts[_i]);
        var _builtins = MT_ScanBuiltins();
        for (var _i = 0; _i < array_length(_builtins); _i++) MT_ScanLine(_q, "runner-symbol." + _builtins[_i] + " = present in audited EXE (not a runtime call test)");
    }
    MT_BootTrace(_s, "Scan stage: structured values");
    var _i = 0;
    while (_i < array_length(_q.nodes) && !_q.cut) {
        MT_ScanValueSafe(_q, _q.nodes[_i]);
        _i += 1;
    }
    if (_full) {
        MT_BootTrace(_s, "Scan stage: live registries");
        MT_ScanRegistry(_q, "live_api_func_map");
        MT_ScanRegistry(_q, "live_api_api_var_map");
        MT_ScanRegistry(_q, "live_api_const_map");
        MT_ScanRegistry(_q, "live_live_globals");
        while (_i < array_length(_q.nodes) && !_q.cut) {
            MT_ScanValueSafe(_q, _q.nodes[_i]);
            _i += 1;
        }
    }
    MT_BootTrace(_s, "Scan traversal finished errors=" + string(_q.errors));
    return _q.out + "=== end scan nodes=" + string(_i) + " omitted=" + string(_q.omitted + array_length(_q.nodes) - _i) + " errors=" + string(_q.errors) + " sizeLimited=" + string(_q.cut) + " ===" + chr(10);
}

function MT_ScanSave(_s, _out) {
    var _d = _s.scan;
    if (_d.bytes + string_length(_out) > 24000000) { _d.error = "session size limit reached"; return false; }
    var _file = MT_DiagOpen("MouseTweaks-runtime-scan.txt", _d.started);
    if (!is_numeric(_file) || _file < 0) { _d.error = "file open failed"; return false; }
    if (!MT_DiagWrite(_file, _out)) { _d.error = "file write failed"; return false; }
    _d.started = true;
    _d.bytes += string_length(_out);
    _d.count += 1;
    _d.error = "";
    return true;
}

function MT_ScanCaptureBody(_s, _label, _full, _copy) {
    MT_BootTrace(_s, "Scan BEGIN " + _label);
    var _out = MT_ScanBuild(_s, _label, _full);
    _s.scan.lastSnapshot = _out;
    var _saved = MT_ScanSave(_s, _out);
    if (_saved && _full) _s.scan.catalogWritten = true;
    if (_copy) {
        try { clipboard_set_text(_out); } catch (_e) { _s.scan.error += " clipboard unavailable"; }
    }
    MT_BootTrace(_s, "Scan END " + _label + " saved=" + string(_saved));
    MT_Log(_s, "Runtime scan " + _label + " saved=" + string(_saved) + " chars=" + string(string_length(_out)) + " error=" + _s.scan.error);
}

function MT_ScanCapture(_s, _label, _full, _copy) {
    try { MT_ScanCaptureBody(_s, _label, _full, _copy); } catch (_e) { _s.scan.error = MT_DiagText(_e, 240); MT_Log(_s, "Runtime scan failed: " + _s.scan.error); }
}

function MT_ScanHoverBody(_s, _phase) {
    if (!_s.scan.catalogWritten || !_s.diag.enabled || !instance_exists(objGUIIngameController)) return;
    var _c = MT_Global("__CONTAINER__HOVER_CONTAINER");
    var _hover = MT_Global("__CONTAINER__HOVER_ITEM_MAP");
    var _picked = MT_Global("__CONTAINER__PICKED_ITEM_MAP");
    var _out = "container=" + string(_c) + " hover=" + MT_ScanHoverItem(_s, _hover) + " picked=" + MT_ScanHoverItem(_s, _picked);
    _out += " updated=" + string(MT_Global("__CONTAINER__HOVER_ITEM_MAP_UPDATED"));
    if (MT_ScanMapRef(_c)) {
        if (ds_map_exists(_c, 9)) _out += " i=" + string(ds_map_find_value(_c, 9));
        if (ds_map_exists(_c, 10)) _out += " j=" + string(ds_map_find_value(_c, 10));
    }
    var _queue = MT_Global("__CONTAINER_SURFACE_ITEM_QUEUE");
    if (is_struct(_queue) && variable_struct_exists(_queue, "itemMap")) _out += " queue=" + MT_ScanHoverItem(_s, variable_struct_get(_queue, "itemMap"));
    else _out += " queue=none";
    var _l = mouse_check_button(mb_left);
    var _r = mouse_check_button(mb_right);
    var _up = _s.rawWheelUp;
    var _down = _s.rawWheelDown;
    if (_s.scan.passive && _phase != "update-entry") {
        _up = mouse_wheel_up();
        _down = mouse_wheel_down();
    }
    var _open = MT_Global("__CONTAINER__OPEN");
    if (is_numeric(_open)) _out += " open=" + string(_open);
    else if (is_array(_open)) _out += " open-array=" + string(array_length(_open));
    _out += " L/R/Shift=" + string(_l) + "/" + string(_r) + "/" + string(keyboard_check(vk_shift));
    _out += " wheel-entry=" + string(_s.rawWheelUp) + "/" + string(_s.rawWheelDown) + " wheel-phase=" + string(_up) + "/" + string(_down);
    _out += " hotbar=" + MT_HotbarSelection() + MT_DiagSignals();
    var _active = MT_ScanMapRef(_c) || _l || _r || _up || _down || MT_ScanMapRef(_picked);
    if (_active) {
        // Quantized movement triggers a record; exact coordinate is retained in the record.
        var _x = device_mouse_x_to_gui(0);
        var _y = device_mouse_y_to_gui(0);
        var _signature = _out + " cell=" + string(floor(_x / 8)) + ":" + string(floor(_y / 8));
        var _phaseKey = "runtime-hover-signature-" + _phase;
        if (!_up && !_down && variable_struct_exists(_s.diag.last, _phaseKey) && variable_struct_get(_s.diag.last, _phaseKey) == _signature) return;
        variable_struct_set(_s.diag.last, _phaseKey, _signature);
        _out += " mouse=" + string(_x) + ":" + string(_y);
    } else {
        var _phaseKey = "runtime-hover-signature-" + _phase;
        variable_struct_set(_s.diag.last, _phaseKey, "");
    }
    MT_DiagRecord(_s, "runtime-hover-" + _phase, _out, !(_up || _down));
}

function MT_ScanHover(_s, _phase) {
    try { MT_ScanHoverBody(_s, _phase); } catch (_e) { MT_DiagRecord(_s, "runtime-hover-error", _phase + " " + MT_DiagText(_e, 160), true); }
}

function MT_ScanContextBody(_s) {
    var _d = _s.scan;
    if (array_length(_d.contextObjects) == 0) {
        var _names = MT_ScanObjects();
        for (var _i = 0; _i < array_length(_names); _i++) {
            var _name = _names[_i];
            if (string_pos("objGUI", _name) != 1 && string_pos("MinigameController", _name) == 0) continue;
            var _obj = asset_get_index(_name);
            if (_obj >= 0) array_push(_d.contextObjects, {name: _name, obj: _obj});
        }
    }
    var _ctx = string(_s.worldEvents);
    var _open = MT_Global("__CONTAINER__OPEN");
    if (is_numeric(_open)) _ctx += ":open=" + string(_open);
    if (is_array(_open)) _ctx += ":open-count=" + string(array_length(_open));
    for (var _i = 0; _i < array_length(_d.contextObjects); _i++) {
        var _e = _d.contextObjects[_i];
        if (instance_exists(_e.obj)) _ctx += ":" + _e.name + "#" + string(instance_find(_e.obj, 0));
    }
    if (!_d.passive) _ctx += ":" + _s.status + ":" + _s.route + ":" + string(_s.chest);
    return _ctx;
}

function MT_ScanContext(_s) {
    try { return MT_ScanContextBody(_s); } catch (_e) { MT_DiagRecord(_s, "runtime-context-error", MT_DiagText(_e, 160), true); return ""; }
}

function MT_ScanAuto(_s) {
    if (!_s.scan.catalogWritten || !_s.diag.enabled || !instance_exists(objGUIIngameController)) return;
    if (_s.frame - _s.scan.contextFrame < 15) return;
    _s.scan.contextFrame = _s.frame;
    var _ctx = MT_ScanContext(_s);
    if (_ctx == "" || _ctx == _s.scan.lastContext) return;
    _s.scan.lastContext = _ctx;
    MT_DiagRecord(_s, "runtime-context", _ctx, false);
    // Context changes are recorded without a recursive scan. F7 explicitly saves a snapshot.
}

function MT_ScanToggle(_s) {
    MT_Reset(_s);
    _s.hover = undefined;
    _s.lastQueue = undefined;
    _s.wheelCandidate = undefined;
    _s.scan.passive = !_s.scan.passive;
    _s.scan.resumeGate = !_s.scan.passive;
    _s.scan.lastContext = "";
    if (_s.scan.passive) MT_Log(_s, "Runtime scan: native-only mode; gameplay hooks bypassed");
    else MT_Log(_s, "Runtime scan: experimental gestures enabled after buttons released");
}

function MT_ScanEnsureObserversBody(_s) {
    if (!instance_exists(objGUIIngameController)) return;
    var _gui = instance_find(objGUIIngameController, 0);
    if (!instance_exists(_gui)) return;
    if (!instance_exists(_s.renderer)) {
        _s.renderer = MT_FindRenderer();
        if (!instance_exists(_s.renderer) && !_s.rendererRequested) {
            _s.rendererRequested = true;
            _s.rendererFrame = _s.frame;
            ModInstance.Create("MouseTweaks", undefined, undefined, undefined, "MT_Draw", undefined);
            _s.renderer = MT_FindRenderer();
        }
    }
    if (instance_exists(_s.renderer)) _s.rendererRequested = false;
    MT_EnsurePreRenderer(_s);
    var _before = _gui.depth + 1;
    var _after = _gui.depth - 1;
    for (var _i = 0; _i < array_length(_s.scan.contextObjects); _i++) {
        var _entry = _s.scan.contextObjects[_i];
        if (!instance_exists(_entry.obj)) continue;
        var _inst = instance_find(_entry.obj, 0);
        if (!instance_exists(_inst)) continue;
        var _depth = _inst.depth;
        if (!is_numeric(_depth)) continue;
        _before = max(_before, _depth + 1);
        _after = min(_after, _depth - 1);
    }
    if (_after >= -16000 && instance_exists(_s.renderer) && _s.renderer.depth != _after) _s.renderer.depth = _after;
    if (_before <= 16000 && instance_exists(_s.preRenderer) && _s.preRenderer.depth != _before) _s.preRenderer.depth = _before;
    _s.guiDepth = _gui.depth;
    if (instance_exists(_s.renderer)) _s.instanceDepth = _s.renderer.depth;
    MT_DiagRecord(_s, "runtime-observers", "pre=" + string(_s.preRenderer) + " post=" + string(_s.renderer) + " requested-depths=" + string(_before) + "/" + string(_after), true);
}

function MT_ScanEnsureObservers(_s) {
    if (instance_exists(_s.renderer) && instance_exists(_s.preRenderer) && _s.frame - _s.scan.observerFrame < 15) return;
    _s.scan.observerFrame = _s.frame;
    try { MT_ScanEnsureObserversBody(_s); } catch (_e) { MT_DiagRecord(_s, "runtime-observers-error", MT_DiagText(_e, 200), true); }
}
