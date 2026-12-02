function MT_GamepadBlocked(_s) {
    var _fn = _s.gamepadFn;
    var _connected = false;
    if (!is_undefined(_fn)) {
        try { _connected = _fn(); } catch (_e) { _connected = true; }
    }
    if (_connected) {
        if (!_s.gamepadBlocked) MT_Log(_s, "Gamepad connected; mouse gestures suspended");
        _s.gamepadBlocked = true;
        _s.gamepadRelease = true;
        MT_EndAnchors(_s);
        MT_Reset(_s);
        _s.hover = undefined;
        _s.grids = [];
        _s.status = "Gamepad connected";
        return true;
    }
    if (_s.gamepadBlocked) {
        _s.gamepadBlocked = false;
        MT_Log(_s, "Gamepad disconnected");
    }
    if (_s.gamepadRelease) {
        if (mouse_check_button(mb_left) || mouse_check_button(mb_right)) return true;
        _s.gamepadRelease = false;
        _s.left = false;
        _s.right = false;
    }
    return false;
}

function MT_AnchorProxy(_x, _y) {
    var _s = MT_State();
    if (_s.anchorCapture && is_numeric(_x) && is_numeric(_y) && array_length(_s.anchors) < 1200) {
        array_push(_s.anchors, {x: _x, y: _y});
        _s.anchorCalls += 1;
    }
    var _original = _s.anchorOriginal;
    if (!is_undefined(_original)) return _original(_x, _y);
    return undefined;
}

function MT_AnchorOwner(_nav) {
    if (!is_struct(_nav)) return undefined;
    try {
        var _static = static_get(_nav);
        if (is_struct(_static) && variable_struct_exists(_static, "anchor_add")) return _static;
    } catch (_e) { MT_Reason(MT_State(), "anchor-static-unavailable"); }
    if (variable_struct_exists(_nav, "anchor_add")) return _nav;
    return undefined;
}

function MT_EndAnchors(_s) {
    _s.anchorCapture = false;
    if (is_struct(_s.anchorOwner) && variable_struct_exists(_s.anchorOwner, "anchor_add")) {
        if (variable_struct_get(_s.anchorOwner, "anchor_add") == _s.anchorProxy) variable_struct_set(_s.anchorOwner, "anchor_add", _s.anchorSaved);
    }
    if (_s.anchorFrame == _s.frame && _s.anchorLastCount != array_length(_s.anchors)) {
        _s.anchorLastCount = array_length(_s.anchors);
        MT_Log(_s, "Native anchor calls in GUI pass=" + string(_s.anchorLastCount));
    }
    _s.anchorNav = undefined;
    _s.anchorOwner = undefined;
    _s.anchorProxy = undefined;
}

function MT_InstallAnchorHook(_s, _nav, _owner) {
    var _original = _nav.anchor_add;
    var _saved = variable_struct_get(_owner, "anchor_add");
    if (!is_callable(_original)) return MT_Reason(_s, "anchor-original-not-callable");
    var _proxy = MT_AnchorProxy;
    if (!is_callable(_proxy)) return MT_Reason(_s, "anchor-proxy-not-callable");
    _s.anchorNav = _nav;
    _s.anchorOwner = _owner;
    _s.anchorOriginal = _original;
    _s.anchorSaved = _saved;
    _s.anchorProxy = _proxy;
    variable_struct_set(_owner, "anchor_add", _proxy);
    if (variable_struct_get(_owner, "anchor_add") != _proxy) {
        MT_EndAnchors(_s);
        return MT_Reason(_s, "anchor-install-rejected");
    }
    _s.anchorCapture = true;
    _s.anchorFrame = _s.frame;
    _s.anchorInstalls += 1;
    if (_s.anchorInstalls == 1) MT_Log(_s, "Native anchor method hooked on " + (_owner == _nav ? "instance" : "constructor static struct"));
    return true;
}

function MT_BeginAnchors(_s) {
    if (_s.anchorCapture && _s.anchorFrame == _s.frame) return;
    MT_EndAnchors(_s);
    _s.anchors = [];
    if (_s.anchorUnavailable || is_undefined(_s.navFn)) return;
    var _nav = _s.navFn();
    var _owner = MT_AnchorOwner(_nav);
    if (is_undefined(_owner)) { MT_Reason(_s, "anchor-owner-unavailable"); return; }
    MT_InstallAnchorHook(_s, _nav, _owner);
}

function MT_AnchorNear(_points, _x, _y) {
    for (var _i = 0; _i < array_length(_points); _i++) {
        var _p = _points[_i];
        if (abs(_p.x - _x) <= 2 && abs(_p.y - _y) <= 2) return _p;
    }
    return undefined;
}

function MT_RectCandidates(_points, _w, _h) {
    var _result = [];
    if (_w < 2 || _h < 2 || _w * _h > 500) return _result;
    for (var _k = 0; _k < array_length(_points); _k++) {
        var _p = _points[_k];
        var _dx = 100000;
        var _dy = 100000;
        for (var _q = 0; _q < array_length(_points); _q++) {
            var _b = _points[_q];
            if (abs(_b.y - _p.y) <= 2 && _b.x - _p.x >= 12) _dx = min(_dx, _b.x - _p.x);
            if (abs(_b.x - _p.x) <= 2 && _b.y - _p.y >= 12) _dy = min(_dy, _b.y - _p.y);
        }
        if (_dx > 180 || _dy > 180 || _dx / _dy < 0.8 || _dx / _dy > 1.25) continue;
        var _last = MT_AnchorNear(_points, _p.x + (_w - 1) * _dx, _p.y + (_h - 1) * _dy);
        if (is_undefined(_last)) continue;
        _dx = (_last.x - _p.x) / (_w - 1);
        _dy = (_last.y - _p.y) / (_h - 1);
        var _valid = true;
        var _cells = [];
        for (var _j = 0; _j < _h; _j++) {
            for (var _i = 0; _i < _w; _i++) {
                var _a = MT_AnchorNear(_points, _p.x + _i * _dx, _p.y + _j * _dy);
                if (is_undefined(_a)) _valid = false;
                else array_push(_cells, _a);
            }
        }
        if (!_valid) continue;
        var _duplicate = false;
        for (var _r = 0; _r < array_length(_result); _r++) if (abs(_result[_r].x - _p.x) <= 2 && abs(_result[_r].y - _p.y) <= 2) _duplicate = true;
        if (!_duplicate) array_push(_result, {x: _p.x, y: _p.y, w: _w, h: _h, dx: _dx, dy: _dy, cells: _cells});
    }
    return _result;
}

function MT_GridSlot(_g, _x, _y) {
    var _n = array_length(_g.cells);
    for (var _k = 0; _k < _n; _k++) {
        var _p = _g.cells[_k];
        if (abs(_p.x - _x) > _g.dx * 0.42 || abs(_p.y - _y) > _g.dy * 0.42) continue;
        var _i = _k mod _g.w;
        var _j = floor(_k / _g.w) + _g.row;
        return {c: _g.c, i: _i, j: _j, item: Container.GetItem(_g.c, _i, _j), x: _p.x, y: _p.y, dx: _g.dx, dy: _g.dy, geometry: true};
    }
    return undefined;
}

function MT_GridSignature(_g, _c, _row) {
    var _key = string(_c) + ":" + string(_row) + ":" + string(_g.w) + ":" + string(_g.h);
    for (var _i = 0; _i < array_length(_g.cells); _i++) {
        var _p = _g.cells[_i];
        _key += ":" + string(_p.x) + ":" + string(_p.y);
    }
    return _key;
}

function MT_GridMatches(_s, _g, _c, _row, _fresh, _x, _y) {
    _g.c = _c;
    _g.row = _row;
    var _at = MT_GridSlot(_g, _x, _y);
    if (!is_undefined(_fresh) && !is_undefined(_at) && MT_SlotKey(_fresh) != MT_SlotKey(_at)) {
        var _bad = MT_GridSignature(_g, _c, _row);
        for (var _i = array_length(_s.gridKnown) - 1; _i >= 0; _i--) if (_s.gridKnown[_i] == _bad) array_delete(_s.gridKnown, _i, 1);
        return false;
    }
    if (!is_undefined(_fresh) && !is_undefined(_at) && MT_SlotKey(_fresh) == MT_SlotKey(_at)) return true;
    return MT_ListContains(_s.gridKnown, MT_GridSignature(_g, _c, _row));
}

function MT_BindGrid(_s, _g, _c, _row, _fresh, _x, _y) {
    _g.c = _c;
    _g.row = _row;
    var _at = MT_GridSlot(_g, _x, _y);
    if (!is_undefined(_fresh) && !is_undefined(_at) && MT_SlotKey(_fresh) != MT_SlotKey(_at)) {
        var _bad = MT_GridSignature(_g, _c, _row);
        for (var _i = array_length(_s.gridKnown) - 1; _i >= 0; _i--) if (_s.gridKnown[_i] == _bad) array_delete(_s.gridKnown, _i, 1);
        return false;
    }
    var _key = MT_GridSignature(_g, _c, _row);
    if (!is_undefined(_fresh) && !is_undefined(_at) && MT_SlotKey(_fresh) == MT_SlotKey(_at)) {
        if (!MT_ListContains(_s.gridKnown, _key)) {
            if (array_length(_s.gridKnown) >= 24) array_delete(_s.gridKnown, 0, 1);
            array_push(_s.gridKnown, _key);
            MT_Log(_s, "Grid confirmed container=" + string(_c) + " row=" + string(_row) + " size=" + string(_g.w) + "x" + string(_g.h) + " origin=" + string(_g.x) + ":" + string(_g.y));
        }
    }
    if (!MT_ListContains(_s.gridKnown, _key)) return false;
    array_push(_s.grids, _g);
    return true;
}

function MT_FindGrid(_s, _candidates, _c, _row, _fresh, _x, _y) {
    var _chosen = undefined;
    for (var _i = 0; _i < array_length(_candidates); _i++) {
        var _g = _candidates[_i];
        if (!MT_GridMatches(_s, _g, _c, _row, _fresh, _x, _y)) continue;
        if (!is_undefined(_chosen)) { MT_Reason(_s, "ambiguous-native-grid"); return undefined; }
        _chosen = _g;
    }
    if (!is_undefined(_chosen)) MT_BindGrid(_s, _chosen, _c, _row, _fresh, _x, _y);
    return _chosen;
}

function MT_HotbarGrid(_points, _main, _w) {
    var _best = undefined;
    var _bestGap = 100000;
    for (var _k = 0; _k < array_length(_points); _k++) {
        var _p = _points[_k];
        var _gap = _main.y - _p.y;
        if (_gap < _main.dy * 0.8 || _gap > _main.dy * 4) continue;
        var _row = [];
        for (var _q = 0; _q < array_length(_points); _q++) {
            var _a = _points[_q];
            if (abs(_a.y - _p.y) > 2 || _a.x < _main.x - _main.dx || _a.x > _main.x + _main.dx * _main.w) continue;
            if (!is_undefined(MT_AnchorNear(_row, _a.x, _a.y))) continue;
            var _pos = array_length(_row);
            array_push(_row, _a);
            while (_pos > 0 && _row[_pos - 1].x > _a.x) {
                _row[_pos] = _row[_pos - 1];
                _pos -= 1;
            }
            _row[_pos] = _a;
        }
        var _n = array_length(_row);
        if (_n != _w && _n != _w - 1) continue;
        var _valid = true;
        for (var _i = 1; _i < _n; _i++) {
            var _step = _row[_i].x - _row[_i - 1].x;
            if (_step < _main.dx * 0.65 || _step > _main.dx * 1.7) _valid = false;
        }
        if (_valid && _gap < _bestGap) {
            _bestGap = _gap;
            _best = {w: _n, h: 1, dx: _main.dx, dy: _main.dy, cells: _row, x: _row[0].x, y: _p.y};
        }
    }
    return _best;
}

function MT_RebuildGrids(_s, _fresh, _x, _y) {
    _s.grids = [];
    if (_s.anchorFrame != _s.frame || array_length(_s.anchors) < 4) {
        MT_Reason(_s, "no-native-anchor-layout");
        return;
    }
    var _wf = _s.widthFn;
    var _hf = _s.heightFn;
    var _w = _wf(_s.inventory);
    var _h = _hf(_s.inventory);
    var _candidates = MT_RectCandidates(_s.anchors, _w, _h - 1);
    var _main = MT_FindGrid(_s, _candidates, _s.inventory, 1, _fresh, _x, _y);
    var _bars = [];
    for (var _k = 0; _k < array_length(_candidates); _k++) {
        var _g = _candidates[_k];
        var _bar = MT_HotbarGrid(_s.anchors, _g, _w);
        if (is_undefined(_bar)) continue;
        var _duplicate = false;
        for (var _j = 0; _j < array_length(_bars); _j++) if (MT_GridSignature(_bars[_j], _s.inventory, 0) == MT_GridSignature(_bar, _s.inventory, 0)) _duplicate = true;
        if (!_duplicate) array_push(_bars, _bar);
    }
    MT_FindGrid(_s, _bars, _s.inventory, 0, _fresh, _x, _y);
    if ((_s.route == "chest" || _s.route == "storage" || _s.route == "backpack") && MT_Available(_s, _s.chest)) {
        var _others = MT_RectCandidates(_s.anchors, _wf(_s.chest), _hf(_s.chest));
        MT_FindGrid(_s, _others, _s.chest, 0, _fresh, _x, _y);
    }
    _s.gridFrame = _s.frame;
    _s.gridWidth = display_get_gui_width();
    _s.gridHeight = display_get_gui_height();
    _s.gridScale = MT_Global("__CUSTOMIZATION_GUI_SCALE");
    if (array_length(_s.grids) == 0) MT_Reason(_s, "native-layout-not-yet-identified");
    if (!is_undefined(_fresh)) {
        var _at = MT_GeometrySlot(_s, _x, _y);
        if (!is_undefined(_at) && MT_SlotKey(_fresh) != MT_SlotKey(_at)) {
            _s.grids = [];
            _s.gridKnown = [];
            MT_Reason(_s, "anchor-layout-mismatch");
        }
    }
}

function MT_GeometrySlot(_s, _x, _y) {
    if (_s.gridFrame < _s.frame - 1 || _s.gridWidth != display_get_gui_width() || _s.gridHeight != display_get_gui_height() || _s.gridScale != MT_Global("__CUSTOMIZATION_GUI_SCALE")) return undefined;
    var _found = undefined;
    for (var _k = 0; _k < array_length(_s.grids); _k++) {
        var _g = _s.grids[_k];
        if (!MT_Available(_s, _g.c)) continue;
        var _slot = MT_GridSlot(_g, _x, _y);
        if (is_undefined(_slot) || !MT_SlotLive(_s, _slot)) continue;
        if (!is_undefined(_found)) return undefined;
        _found = _slot;
    }
    return _found;
}

function MT_SpreadRoom(_s, _slot, _held) {
    if (!MT_SlotLive(_s, _slot) || !MT_StackSlot(_s, _slot) || !MT_Movable(_held) || !MT_AcceptsSlot(_s, _slot, _held)) return 0;
    var _at = MT_At(_slot);
    if (MT_Empty(_at)) return MT_Capacity(_s, _held);
    if (!MT_Movable(_at) || !MT_SameStack(_held, _at)) return 0;
    return max(0, MT_Capacity(_s, _at) - MT_Quantity(_at));
}

function MT_SpreadSelect(_s, _slot) {
    var _held = MT_Cursor(_s);
    if (is_undefined(_slot) || MT_SpreadRoom(_s, _slot, _held) <= 0) return;
    var _key = MT_SlotKey(_slot);
    for (var _k = 0; _k < array_length(_s.spread); _k++) if (_s.spread[_k].key == _key) return;
    if (array_length(_s.spread) >= _s.spreadQty) return;
    array_push(_s.spread, {key: _key, slot: _slot, qty: MT_Quantity(MT_At(_slot))});
    if (_s.diag.enabled) MT_DiagRecord(_s, "spread-selected", MT_DiagSlot(_s, _slot), false);
}

function MT_SpreadCommit(_s) {
    if (_s.mode != 5 || !_s.spreadCaptured || !MT_CompatGate(_s)) return false;
    var _held = MT_Cursor(_s);
    var _n = array_length(_s.spread);
    if (!MT_ItemValid(_held) || _held != _s.filter || MT_Quantity(_held) != _s.spreadQty || _n < 1) return false;
    var _each = floor(_s.spreadQty / _n);
    MT_DiagRecord(_s, "spread-commit", "slots=" + string(_n) + " each=" + string(_each) + " quantity=" + string(_s.spreadQty), false);
    for (var _k = 0; _k < _n; _k++) {
        var _entry = _s.spread[_k];
        if (!MT_SlotLive(_s, _entry.slot) || MT_At(_entry.slot) != _entry.slot.item || MT_Quantity(MT_At(_entry.slot)) != _entry.qty || MT_SpreadRoom(_s, _entry.slot, _held) <= 0) return false;
    }
    _s.operation = 5;
    _s.opFailed = false;
    for (var _k = 0; _k < _n; _k++) {
        var _entry = _s.spread[_k];
        var _left = MT_Cursor(_s);
        var _count = min(_each, MT_SpreadRoom(_s, _entry.slot, _left));
        for (var _j = 0; _j < _count; _j++) {
            if (!MT_DropOne(_s, _entry.slot)) { _s.operation = 0; return false; }
        }
        if (_count > 0) { _s.moves += 1; _s.completed[5] += 1; }
    }
    _s.operation = 0;
    MT_Log(_s, "Even distribution slots=" + string(_n) + " each=" + string(_each));
    return true;
}

function MT_SpreadPreview(_s) {
    var _n = array_length(_s.spread);
    if (_n < 1 || !_s.spreadCaptured || _s.mode != 5) return;
    var _each = floor(_s.spreadQty / _n);
    var _held = MT_Cursor(_s);
    if (!MT_ItemValid(_held)) return;
    var _oldColor = draw_get_color();
    var _oldAlpha = draw_get_alpha();
    var _oldH = draw_get_halign();
    var _oldV = draw_get_valign();
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    for (var _k = 0; _k < _n; _k++) {
        var _entry = _s.spread[_k];
        var _slot = _entry.slot;
        if (!variable_struct_exists(_slot, "geometry")) continue;
        var _count = min(_each, MT_SpreadRoom(_s, _slot, _held));
        draw_set_color(c_white);
        draw_set_alpha(0.28);
        draw_rectangle(_slot.x - _slot.dx * 0.42, _slot.y - _slot.dy * 0.42, _slot.x + _slot.dx * 0.42, _slot.y + _slot.dy * 0.42, false);
        draw_set_alpha(1);
        draw_text(_slot.x, _slot.y, string(_entry.qty + _count));
    }
    draw_set_halign(_oldH);
    draw_set_valign(_oldV);
    draw_set_color(_oldColor);
    draw_set_alpha(_oldAlpha);
}

function MT_PressSlot(_s, _x, _y) {
    var _slot = MT_GeometrySlot(_s, _x, _y);
    if (!is_undefined(_slot)) { MT_DiagRecord(_s, "press-slot", "geometry " + MT_DiagSlot(_s, _slot), true); return _slot; }
    var _h = _s.hover;
    if (!is_undefined(_h) && _h.frame == _s.frame - 1 && abs(_h.x - _x) <= 1 && abs(_h.y - _y) <= 1 && MT_SlotLive(_s, _h.slot) && MT_At(_h.slot) == _h.slot.item) { MT_DiagRecord(_s, "press-slot", "previous-frame " + MT_DiagSlot(_s, _h.slot), true); return _h.slot; }
    if (_s.diag.enabled) MT_DiagRecord(_s, "press-slot", "miss x=" + string(_x) + " y=" + string(_y) + " prior=" + (is_undefined(_h) ? "none" : MT_DiagSlot(_s, _h.slot) + " age=" + string(_s.frame - _h.frame) + " delta=" + string(_x - _h.x) + ":" + string(_y - _h.y)), true);
    return undefined;
}

function MT_PreDrawHeld(_s) {
    if (_s.pressFrame != _s.frame || !window_has_focus() || MT_Modal(_s) || keyboard_check(vk_alt) || keyboard_check(vk_control)) return;
    if (_s.mode == 3) { MT_DiagRecord(_s, "held-press", "RMB native first press", true); return; }
    if (!mouse_check_button(mb_left)) return;
    var _x = device_mouse_x_to_gui(0);
    var _y = device_mouse_y_to_gui(0);
    var _slot = MT_PressSlot(_s, _x, _y);
    if (is_undefined(_slot)) {
        MT_Reason(_s, "held-press-no-verified-slot");
        MT_Reset(_s);
        return;
    }
    var _held = MT_Cursor(_s);
    if (!variable_global_exists("__K_MENU_LEFT_CLICK_PRESSED") || !MT_Global("__K_MENU_LEFT_CLICK_PRESSED")) {
        MT_Reason(_s, "held-native-press-already-consumed");
        MT_Reset(_s);
        return;
    }
    if (_s.mode == 5 && (!variable_struct_exists(_slot, "geometry") || MT_SpreadRoom(_s, _slot, _held) <= 0)) { MT_DiagRecord(_s, "held-press", "spread rejected geometry/room " + MT_DiagSlot(_s, _slot), false); MT_Reset(_s); return; }
    if (_s.mode == 1 && !MT_Movable(_held)) { MT_Reset(_s); return; }
    variable_global_set("__K_MENU_LEFT_CLICK_PRESSED", false);
    _s.active = true;
    _s.pending = false;
    _s.lastSlot = MT_SlotKey(_slot);
    _s.lastHoverX = _x;
    _s.lastHoverY = _y;
    MT_Log(_s, "Native left press captured mode=" + string(_s.mode) + " slot=" + _s.lastSlot);
    if (_s.mode == 5) {
        _s.spreadCaptured = true;
        MT_SpreadSelect(_s, _slot);
    } else _s.queuedSlot = _slot;
}
