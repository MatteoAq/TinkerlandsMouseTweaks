// Read-only diagnostics. No native input/slot writes; bounded in-memory history.
function MT_DiagState() {
    return {enabled: true, ring: [], next: 0, count: 0, seq: 0, dropped: 0,
        last: {}, errors: 0, exportError: "", exports: 0, faultSaved: false, checkpointPending: false, cursorText: "not observed", tracePending: [], traceStarted: false, traceChars: 0, traceDropped: 0, traceError: "", traceLimit: 32000000};
}

function MT_DiagText(_value, _limit) {
    var _str = string(_value);
    if (string_length(_str) > _limit) return string_copy(_str, 1, _limit) + " [truncated]";
    return _str;
}

function MT_DiagRecord(_s, _kind, _value, _distinct) {
    var _d = _s.diag;
    if (!_d.enabled) return;
    var _msg = MT_DiagText(_value, 1800);
    if (_distinct && variable_struct_exists(_d.last, _kind) && variable_struct_get(_d.last, _kind) == _msg) return;
    if (_distinct) variable_struct_set(_d.last, _kind, _msg);
    _d.seq += 1;
    var _line = "[" + string(_s.frame) + "/" + string(_d.seq) + "] " + _kind + " " + _msg;
    if (array_length(_d.tracePending) < 512 && _d.traceChars < _d.traceLimit) array_push(_d.tracePending, _line);
    else _d.traceDropped += 1;
    if (_d.count < 4096) {
        array_push(_d.ring, _line);
        _d.count += 1;
    } else {
        var _index = _d.next;
        _d.ring[_index] = _line;
        _d.next += 1;
        if (_d.next >= 4096) _d.next = 0;
        _d.dropped += 1;
    }
}

function MT_DiagItemBody(_s, _item) {
    if (is_undefined(_item)) return "undefined";
    if (!MT_Map(_item)) return "not-item-map=" + string(_item);
    var _out = "map=" + string(_item);
    if (ds_map_exists(_item, 0)) _out += " id=" + string(ds_map_find_value(_item, 0));
    if (ds_map_exists(_item, _s.quantityKey)) _out += " qty=" + string(ds_map_find_value(_item, _s.quantityKey));
    if (ds_map_exists(_item, 6)) _out += " cap=" + string(ds_map_find_value(_item, 6));
    return _out;
}

function MT_DiagItem(_s, _item) {
    try { return MT_DiagItemBody(_s, _item); }
    catch (_e) { return "describe-error map=" + string(_item) + " error=" + MT_DiagText(_e, 200); }
}

function MT_DiagSlotBody(_s, _slot) {
    return MT_SlotKey(_slot) + " {" + MT_DiagItem(_s, _slot.item) + "} geometry=" + string(variable_struct_exists(_slot, "geometry"));
}

function MT_DiagSlot(_s, _slot) {
    if (is_undefined(_slot)) return "none";
    try { return MT_DiagSlotBody(_s, _slot); } catch (_e) { return "slot-error " + MT_DiagText(_e, 200); }
}

function MT_DiagSignals() {
    var _keys = ["__K_MENU_LEFT_CLICK", "__K_MENU_LEFT_CLICK_PRESSED", "__K_MENU_LEFT_CLICK_RELEASED", "__K_MENU_RIGHT_CLICK", "__K_MENU_RIGHT_CLICK_PRESSED", "__K_MENU_RIGHT_CLICK_RELEASED", "__K_SELECT_ITEM_LEFT_PRESSED", "__K_SELECT_ITEM_RIGHT_PRESSED", "__K_CONTEXT_ACTION_1", "__K_CONTEXT_ACTION_2", "__K_CONTEXT_ACTION_3", "__K_INVENTORY_PICKUP_ITEM_PRESSED", "__K_INVENTORY_PICKUP_ITEM_RELEASED", "__K_INVENTORY_DROP_ITEM_PRESSED", "__K_INVENTORY_PRESSED"];
    var _out = "";
    for (var _i = 0; _i < array_length(_keys); _i++) {
        var _k = _keys[_i];
        _out += " " + _k + "=" + (variable_global_exists(_k) ? string(variable_global_get(_k)) : "missing");
    }
    return _out;
}

function MT_DiagSampleBody(_s, _phase) {
    var _l = mouse_check_button(mb_left);
    var _r = mouse_check_button(mb_right);
    var _up = _s.rawWheelUp;
    var _down = _s.rawWheelDown;
    if (_phase != "update-exit") {
        _up = mouse_wheel_up();
        _down = mouse_wheel_down();
    }
    var _shift = keyboard_check(vk_shift);
    var _alt = keyboard_check(vk_alt);
    var _ctrl = keyboard_check(vk_control);
    var _active = _l || _r || _up || _down || _s.mode != 0 || _s.wheel != 0 || !is_undefined(_s.wheelSlot);
    var _out = "L/R/Shift/Alt/Ctrl/Up/Down=" + string(_l) + "/" + string(_r) + "/" + string(_shift) + "/" + string(_alt) + "/" + string(_ctrl) + "/" + string(_up) + "/" + string(_down);
    _out += " focus=" + string(window_has_focus()) + " status=" + _s.status + " init=" + _s.initPhase + " route=" + _s.route + " gamepad=" + string(_s.gamepadBlocked) + " releaseGate=" + string(_s.gamepadRelease) + " owner=" + _s.compatOwner;
    _out += " mode=" + string(_s.mode) + " active=" + string(_s.active) + " pending=" + string(_s.pending) + " captured=" + string(_s.captured) + " spreadCaptured=" + string(_s.spreadCaptured) + " spreadCells=" + string(array_length(_s.spread)) + " lastSlot=" + _s.lastSlot;
    _out += " wheel=" + string(_s.wheel) + " queuedWheel=" + string(_s.wheelDirection) + " wheelOwner=" + string(_s.wheelOwnedFrame == _s.frame) + " hotbar=" + MT_HotbarSelection();
    _out += " cursorObserved=" + _s.diag.cursorText;
    _out += " hover=" + (is_undefined(_s.hover) ? "none" : MT_DiagSlot(_s, _s.hover.slot));
    _out += " first=" + MT_DiagSlot(_s, _s.firstSlot) + " queued=" + MT_DiagSlot(_s, _s.queuedSlot) + " wheelSlot=" + MT_DiagSlot(_s, _s.wheelSlot);
    _out += " anchors=" + string(array_length(_s.anchors)) + " grids=" + string(array_length(_s.grids)) + " preThisFrame=" + string(_s.preFrame == _s.frame) + " drawThisFrame=" + string(_s.currentFrame == _s.frame);
    if (_active) _out += " mouse=" + string(device_mouse_x_to_gui(0)) + ":" + string(device_mouse_y_to_gui(0));
    MT_DiagRecord(_s, _phase + "-signals", MT_DiagSignals(), !(_up || _down));
    // Sample actual callbacks in order; record every wheel pulse even if it equals the previous frame.
    MT_DiagRecord(_s, _phase, _out, !(_up || _down));
}

function MT_DiagSample(_s, _phase) {
    if (!_s.diag.enabled) return;
    try { MT_DiagSampleBody(_s, _phase); } catch (_e) { _s.diag.errors += 1; MT_DiagRecord(_s, "sample-error", _phase + " " + MT_DiagText(_e, 300), true); }
}

function MT_DiagLayoutBody(_s) {
    var _a = _s.anchors;
    var _g = _s.grids;
    var _summary = "gui=" + string(display_get_gui_width()) + "x" + string(display_get_gui_height()) + " scale=" + string(MT_Global("__CUSTOMIZATION_GUI_SCALE")) + " anchors=" + string(array_length(_a)) + " grids=" + string(array_length(_g)) + " known=" + string(array_length(_s.gridKnown));
    var _coords = "";
    for (var _i = 0; _i < array_length(_a); _i++) _coords += " " + string(_a[_i].x) + ":" + string(_a[_i].y);
    for (var _i = 0; _i < array_length(_g); _i++) _summary += " [" + MT_GridSignature(_g[_i], _g[_i].c, _g[_i].row) + "]";
    var _sig = _summary + _coords;
    var _d = _s.diag;
    if (variable_struct_exists(_d.last, "layoutSignature") && variable_struct_get(_d.last, "layoutSignature") == _sig) return;
    variable_struct_set(_d.last, "layoutSignature", _sig);
    MT_DiagRecord(_s, "layout", _summary, false);
    var _len = string_length(_coords);
    for (var _p = 1; _p <= _len; _p += 1500) MT_DiagRecord(_s, "anchor-coordinates", string(_p) + " " + string_copy(_coords, _p, 1500), false);
}

function MT_DiagLayout(_s) {
    if (!_s.diag.enabled) return;
    try { MT_DiagLayoutBody(_s); } catch (_e) { _s.diag.errors += 1; }
}

function MT_DiagSnapshotBody(_s, _label) {
    MT_DiagRecord(_s, "snapshot", _label + " route=" + _s.route + " controller=" + string(_s.controller) + " GUI=" + string(_s.guiDepth) + " renderer=" + string(_s.instanceDepth) + " pre=" + string(_s.preRenderer), false);
    if (!_s.ready || _s.initPhase != "ready") return;
    var _out = MT_ReportSnapshot(_s);
    var _n = string_length(_out);
    for (var _i = 1; _i <= _n; _i += 1500) MT_DiagRecord(_s, "snapshot-data", string(_i) + " " + string_copy(_out, _i, 1500), false);
    MT_DiagLayout(_s);
}

function MT_DiagSnapshot(_s, _label) {
    if (!_s.diag.enabled) return;
    try { MT_DiagSnapshotBody(_s, _label); } catch (_e) { _s.diag.errors += 1; MT_DiagRecord(_s, "snapshot-error", MT_DiagText(_e, 400), false); }
}

function MT_DiagNativeBody(_s, _name, _phase, _slot) {
    // Do not call game getters from diagnostic instrumentation. Gameplay result checks log actual deltas.
    MT_DiagRecord(_s, "native", _name + " " + _phase + " op=" + string(_s.operation) + " slot=" + MT_DiagSlot(_s, _slot) + " cachedCursor=" + _s.diag.cursorText + MT_DiagSignals(), false);
}

function MT_DiagNative(_s, _name, _phase, _slot) {
    if (!_s.diag.enabled) return;
    try { MT_DiagNativeBody(_s, _name, _phase, _slot); } catch (_e) { _s.diag.errors += 1; }
}

function MT_DiagOpen(_name, _append) {
    var _file = -1;
    if (_append) {
        try { _file = file_text_open_append(_name); } catch (_e) { return -1; }
    } else {
        try { _file = file_text_open_write(_name); } catch (_e) { return -1; }
    }
    return _file;
}

function MT_DiagWrite(_file, _out) {
    try { file_text_write_string(_file, _out); } catch (_e) { MT_CloseTrace(_file); return false; }
    try { file_text_close(_file); } catch (_e) { return false; }
    return true;
}

function MT_DiagFlush(_s, _force) {
    var _d = _s.diag;
    if (array_length(_d.tracePending) == 0) return;
    if (!_force && (array_length(_d.tracePending) < 128 || _d.traceError != "")) return;
    var _out = "";
    if (!_d.traceStarted) _out = "Mouse Tweaks 1.0.10 diagnostic trace" + chr(10);
    var _written = 0;
    for (var _i = 0; _i < array_length(_d.tracePending); _i++) {
        var _line = _d.tracePending[_i] + chr(10);
        if (_d.traceChars + string_length(_out) + string_length(_line) > _d.traceLimit) break;
        _out += _line;
        _written += 1;
    }
    if (_written == 0) {
        _d.traceDropped += array_length(_d.tracePending);
        _d.tracePending = [];
        _d.traceChars = _d.traceLimit;
        return;
    }
    var _file = MT_DiagOpen("MouseTweaks-trace.txt", _d.traceStarted);
    if (!is_numeric(_file) || _file < 0) { _d.traceError = "file open failed"; return; }
    if (!MT_DiagWrite(_file, _out)) { _d.traceError = "file write failed"; return; }
    _d.traceStarted = true;
    _d.traceChars += string_length(_out);
    _d.traceDropped += array_length(_d.tracePending) - _written;
    _d.tracePending = [];
    _d.traceError = "";
}

function MT_DiagExport(_s, _header, _copy) {
    var _d = _s.diag;
    MT_DiagFlush(_s, true);
    var _nl = chr(10);
    var _out = _header + "--- Detailed diagnostic v1 ---" + _nl;
    _out += "enabled=" + string(_d.enabled) + " stored=" + string(_d.count) + " total=" + string(_d.seq) + " overwritten=" + string(_d.dropped) + " instrumentationErrors=" + string(_d.errors) + " previousExportError=" + _d.exportError + " traceChars=" + string(_d.traceChars) + " traceDropped=" + string(_d.traceDropped) + " traceError=" + _d.traceError + _nl;
    var _index = _d.next;
    for (var _i = 0; _i < _d.count; _i++) {
        _out += _d.ring[_index] + _nl;
        _index += 1;
        if (_index >= _d.count) _index = 0;
    }
    _d.exportError = "";
    var _file = MT_DiagOpen("MouseTweaks-diagnostics.txt", false);
    if (!is_numeric(_file) || _file < 0) _d.exportError = "file open failed";
    else if (!MT_DiagWrite(_file, _out)) _d.exportError = "file write failed";
    else _d.exports += 1;
    if (_copy) {
        var _path = "MouseTweaks-diagnostics.txt";
        if (_d.exportError != "") _path = _d.exportError;
        var _clip = _out + "Export file: " + _path + _nl;
        try { clipboard_set_text(_clip); } catch (_e) { _d.exportError += " clipboard: " + MT_DiagText(_e, 200); }
    }
    var _message = "exported MouseTweaks-diagnostics.txt";
    if (_d.exportError != "") _message = _d.exportError;
    try { show_debug_message("[Mouse Tweaks] Diagnostics: " + _message); } catch (_e) { return; }
}
