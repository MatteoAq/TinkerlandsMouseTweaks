function MT_State() {
    if (!variable_global_exists("__MouseTweaks") || is_undefined(variable_global_get("__MouseTweaks"))) {
        variable_global_set("__MouseTweaks", {
            diag: MT_DiagState(), scan: MT_ScanState(), soundFn: undefined, soundRequests: 0, soundErrors: 0, rawWheelUp: false, rawWheelDown: false, rawWheel: 0, wheelCandidate: undefined, ready: false, stopped: false, gamepadFn: undefined, gamepadBlocked: false, gamepadRelease: false, navFn: undefined, anchorNav: undefined, anchorOwner: undefined, anchorSaved: undefined, anchorCalls: 0, anchorInstalls: 0, anchorLastCount: -1, preFrame: -1, preRenderer: noone, preRequested: false, anchorOriginal: undefined, anchorProxy: undefined, anchorCapture: false, anchorUnavailable: true, anchors: [], anchorFrame: -1, grids: [], gridKnown: [], gridFrame: -1, gridWidth: 0, gridHeight: 0, gridScale: undefined, spread: [], spreadQty: 0, spreadCaptured: false, initPhase: "waiting", initAttempts: 0, loadEvents: 0, worldEvents: 0, renderer: noone, rendererRequested: false, rendererFrame: -1, startupLog: false, compatOwner: "", compatHeld: false, compatDelegations: 0, compatSettingsApi: undefined, compatSettings: false, quantityKey: 125, operation: 0, opFailed: false, failures: [0, 0, 0, 0, 0, 0], gestures: [0, 0, 0, 0, 0, 0], completed: [0, 0, 0, 0, 0, 0], wheelMisses: 0, wheelCaptured: 0, wheelKeyClears: 0, wheelOwnedFrame: -1, wheelSelected: "", wheelTransfer: false, lastFailure: "", wheelX: 0, wheelY: 0, frame: 0, updateCount: 0, drawCount: 0,
            queueCount: 0, slotCount: 0, moves: 0, report: [], status: "Loaded", traceCount: 0, discarded: 0, sessionFaults: 0, reasons: {}, reasonNames: [], lastTrace: "", lastContext: "", lastInput: "", lastHoverKey: "", iniOpened: false, mark: 0,
            inventory: undefined, equipment: undefined, chest: undefined, special: [], specialController: noone, specialSpecs: [], route: "", controller: noone, lastQueue: undefined, hover: undefined,
            active: false, mode: 0, filter: undefined, right: false, firstSlot: undefined, captured: false, captureKey: "", snapshot: [], wheel: 0, wheelSlot: undefined, wheelDirection: 0, pendingCollect: false, lastSlot: "", lastHoverX: 0, lastHoverY: 0, left: false,
            pending: false, pressX: 0, pressY: 0, pressFrame: -1, queuedSlot: undefined, x: 0, y: 0, currentFrame: -1, guiDepth: undefined,
            instanceDepth: undefined, moveFn: undefined, chestFn: undefined,
            openFn: undefined, pickedFn: undefined, connectedFn: undefined,
            positionFn: undefined, pickupFn: undefined, dropFn: undefined, hoverContainerFn: undefined, hoverIFn: undefined, hoverJFn: undefined, inContainerFn: undefined, verifiedHover: [], settings: {shift: true, matching: true, collect: true, spread: true, right: true, wheel: true, reverse: false, reverseSearch: true}, widthFn: undefined, heightFn: undefined, coinFn: undefined, forbiddenIdsFn: undefined, forbiddenTypesFn: undefined, bankObject: -1, storageObject: -1, backpackObject: -1, npcObject: -1, modalObjects: [], rejected: 0, backpackItem: undefined, interactableFn: undefined
        });
    }
    return variable_global_get("__MouseTweaks");
}

function MT_Native(_name) {
    var _s = MT_State();
    if (_s.initPhase == "native-api") MT_BootTrace(_s, "Bind " + _name);
    var _index = asset_get_index(_name);
    MT_DiagRecord(_s, "bind", _name + " index=" + string(_index), false);
    if (_index < 0) return undefined;
    return method(undefined, _index);
}

function MT_Log(_s, _msg) {
    MT_DiagRecord(_s, "trace", _msg, false);
    _s.traceCount += 1;
    if (array_length(_s.report) >= 600) {
        array_delete(_s.report, 0, 1);
        _s.discarded += 1;
    }
    array_push(_s.report, "[" + string(_s.frame) + "/" + string(_s.traceCount) + "] " + _msg);
}

function MT_Reason(_s, _reason) {
    if (!variable_struct_exists(_s.reasons, _reason)) {
        variable_struct_set(_s.reasons, _reason, 0);
        array_push(_s.reasonNames, _reason);
    }
    var _n = variable_struct_get(_s.reasons, _reason) + 1;
    variable_struct_set(_s.reasons, _reason, _n);
    if (_s.mode != 0 || _s.operation != 0 || _s.wheel != 0) MT_DiagRecord(_s, "reject", _reason, true);
    if (_n <= 3 || _n mod 25 == 0) MT_Log(_s, "Skip " + _reason + " count=" + string(_n));
    return false;
}

function MT_Describe(_item) {
    return MT_DiagItem(MT_State(), _item);
}

function MT_EventFault(_s, _where, _message) {
    MT_DiagRecord(_s, "fault", _where + ": " + _message, false);
    _s.sessionFaults += 1;
    if (_s.sessionFaults <= 5 || _s.sessionFaults mod 60 == 0) MT_Log(_s, "Event fault " + _where + ": " + _message);
    if (_s.operation != 0 || _s.mode != 0) MT_Fault(_s, _where + ": " + _message);
    MT_Reset(_s);
    _s.operation = 0;
    _s.status = "Event fault " + _where;
    if (_s.diag.enabled && !_s.diag.faultSaved) {
        _s.diag.faultSaved = true;
        _s.diag.checkpointPending = true;
    }
}

function MT_Reset(_s) {
    _s.active = false;
    _s.mode = 0;
    _s.filter = undefined;
    _s.firstSlot = undefined;
    _s.captured = false;
    _s.captureKey = "";
    _s.wheel = 0;
    _s.wheelOwnedFrame = -1;
    _s.wheelSlot = undefined;
    _s.wheelCandidate = undefined;
    _s.wheelDirection = 0;
    _s.snapshot = [];
    _s.pendingCollect = false;
    _s.spread = [];
    _s.spreadQty = 0;
    _s.spreadCaptured = false;
    _s.lastSlot = "";
    _s.pending = false;
    _s.queuedSlot = undefined;
}

function MT_Stop(_s, _msg) {
    MT_Reset(_s);
    _s.stopped = true;
    _s.status = "Stopped: " + _msg;
    MT_Log(_s, _s.status);
}

function MT_Fault(_s, _msg) {
    var _kind = _s.operation;
    if (_kind == 0) _kind = _s.mode;
    if (_kind < 1 || _kind > 5) {
        MT_Stop(_s, _msg);
        return;
    }
    _s.opFailed = true;
    _s.failures[_kind] += 1;
    var _names = ["", "Shift drag", "Collect", "Right drag", "Wheel", "Even distribution"];
    _s.lastFailure = _names[_kind] + ": " + _msg;
    _s.status = _s.lastFailure;
    MT_Log(_s, _s.lastFailure);
    _s.active = false;
    _s.pending = false;
    _s.firstSlot = undefined;
    _s.queuedSlot = undefined;
}

function MT_Map(_v) {
    if (is_undefined(_v) || !is_numeric(_v) || _v < 0) return false;
    return ds_exists(_v, ds_type_map);
}

function MT_ItemValid(_v) {
    if (!MT_Map(_v) || !ds_map_exists(_v, 0)) return false;
    var _key = MT_State().quantityKey;
    if (!ds_map_exists(_v, _key)) return false;
    var _qty = ds_map_find_value(_v, _key);
    return is_numeric(_qty) && _qty > 0;
}

function MT_Quantity(_v) {
    return MT_ItemValid(_v) ? ds_map_find_value(_v, MT_State().quantityKey) : 0;
}

function MT_Open(_s, _c) {
    if (!MT_Map(_c) || !Container.Exists(_c)) return false;
    var _fn = _s.openFn;
    return _fn(_c);
}

function MT_Modal(_s) {
    for (var _i = 0; _i < array_length(_s.modalObjects); _i++) {
        var _obj = _s.modalObjects[_i];
        if (_obj == _s.npcObject && (_s.route == "bank" || _s.route == "storage" || _s.route == "special")) continue;
        if (_s.route == "special" && instance_exists(_s.specialController) && MT_Controller(_obj) == _s.specialController) continue;
        if (instance_exists(_obj)) return true;
    }
    return false;
}

function MT_Global(_name) {
    if (!variable_global_exists(_name)) return undefined;
    return variable_global_get(_name);
}

function MT_Controller(_obj) {
    if (_obj < 0 || !instance_exists(_obj)) return noone;
    return instance_find(_obj, 0);
}

function MT_Container(_c) {
    return MT_Map(_c) && Container.Exists(_c);
}

function MT_Equipment() {
    var _info = MT_Global("__PLAYER_INFO");
    if (is_struct(_info) && variable_struct_exists(_info, "container")) {
        var _c = variable_struct_get(_info, "container");
        if (MT_Container(_c)) return _c;
    }
    return undefined;
}

function MT_SpecialLive(_s, _c) {
    if (!instance_exists(_s.specialController)) return false;
    for (var _i = 0; _i < array_length(_s.special); _i++) {
        var _entry = _s.special[_i];
        if (_entry.c != _c || !variable_instance_exists(_s.specialController, _entry.field)) continue;
        if (variable_instance_get(_s.specialController, _entry.field) != _c) continue;
        var _interact = _s.interactableFn;
        if (!is_undefined(_interact) && _interact(_c)) return true;
    }
    return false;
}

function MT_Available(_s, _c) {
    if (!MT_Container(_c)) return false;
    if (_c == _s.inventory) return MT_Open(_s, _c);
    if (_c == _s.equipment) return _c == MT_Equipment() && MT_Open(_s, _s.inventory);
    if (MT_SpecialLive(_s, _c)) return MT_Open(_s, _s.inventory);
    if (_c != _s.chest) return false;
    if (_s.route == "bank") return instance_exists(_s.controller) && _s.controller == MT_Controller(_s.bankObject) && _c == MT_Global("__CONTAINER_BANK__");
    if (_s.route == "storage" || _s.route == "backpack") {
        var _obj = _s.route == "storage" ? _s.storageObject : _s.backpackObject;
        if (!instance_exists(_s.controller) || _s.controller != MT_Controller(_obj) || !variable_instance_exists(_s.controller, "container")) return false;
        if (_c != variable_instance_get(_s.controller, "container")) return false;
        if (_s.route == "backpack" && (!variable_instance_exists(_s.controller, "itemMap") || variable_instance_get(_s.controller, "itemMap") != _s.backpackItem || !MT_ItemValid(_s.backpackItem))) return false;
        return true;
    }
    if (_s.route == "inventory" || _s.route == "special") return false;
    var _fn = _s.chestFn;
    return _c == _fn() && MT_Open(_s, _c);
}

function MT_Pair(_s) {
    var _inv = MT_Global("__INVENTORY");
    if (!MT_Open(_s, _inv)) return false;
    var _equip = MT_Equipment();
    var _special = [];
    var _specialController = noone;
    for (var _k = 0; _k < array_length(_s.specialSpecs); _k++) {
        var _spec = _s.specialSpecs[_k];
        var _ctrl = MT_Controller(_spec.obj);
        if (!instance_exists(_ctrl)) continue;
        if (instance_exists(_specialController) && _specialController != _ctrl) return false;
        _specialController = _ctrl;
        for (var _f = 0; _f < array_length(_spec.fields); _f++) {
            var _field = _spec.fields[_f];
            if (!variable_instance_exists(_ctrl, _field)) continue;
            var _v = variable_instance_get(_ctrl, _field);
            if (!MT_Container(_v) || _v == _inv || _v == _equip) continue;
            var _known = false;
            for (var _n = 0; _n < array_length(_special); _n++) if (_special[_n].c == _v) _known = true;
            if (!_known) array_push(_special, {c: _v, field: _field});
        }
    }
    var _bank = MT_Controller(_s.bankObject);
    var _storage = MT_Controller(_s.storageObject);
    var _backpack = MT_Controller(_s.backpackObject);
    var _backpackItem = undefined;
    var _c = undefined;
    var _route = "";
    var _controller = noone;
    if ((instance_exists(_bank) && instance_exists(_storage)) || (instance_exists(_backpack) && (instance_exists(_bank) || instance_exists(_storage)))) return false;
    if (instance_exists(_specialController)) {
        if (instance_exists(_bank) || instance_exists(_storage) || instance_exists(_backpack)) return false;
        _route = "special";
        _controller = _specialController;
    } else if (instance_exists(_bank)) {
        _c = MT_Global("__CONTAINER_BANK__");
        if (is_undefined(_s.coinFn)) { _s.status = "Bank coin API unavailable"; return false; }
        _route = "bank";
        _controller = _bank;
    } else if (instance_exists(_storage)) {
        if (!variable_instance_exists(_storage, "container")) return false;
        _c = variable_instance_get(_storage, "container");
        _route = "storage";
        _controller = _storage;
    } else if (instance_exists(_backpack)) {
        if (!variable_instance_exists(_backpack, "container") || !variable_instance_exists(_backpack, "itemMap")) return false;
        _c = variable_instance_get(_backpack, "container");
        _backpackItem = variable_instance_get(_backpack, "itemMap");
        if (!MT_ItemValid(_backpackItem)) return false;
        _route = "backpack";
        _controller = _backpack;
    } else {
        var _fn = _s.chestFn;
        _c = _fn();
        if (MT_Open(_s, _c) && _c != _inv) {
            _route = "chest";
        } else {
            _c = _equip;
            _route = "inventory";
        }
    }
    if (_route != "inventory" && _route != "special" && (!MT_Container(_c) || _c == _inv)) return false;
    if (_c == _inv) return false;
    var _specialChanged = _specialController != _s.specialController || array_length(_special) != array_length(_s.special);
    if (!_specialChanged) {
        for (var _k = 0; _k < array_length(_special); _k++) {
            var _current = _special[_k];
            var _previous = _s.special[_k];
            if (_current.c != _previous.c || _current.field != _previous.field) _specialChanged = true;
        }
    }
    if (_inv != _s.inventory || _equip != _s.equipment || _c != _s.chest || _route != _s.route || _controller != _s.controller || _backpackItem != _s.backpackItem || _specialChanged) {
        MT_Reset(_s);
        _s.hover = undefined;
        _s.lastQueue = undefined;
        _s.verifiedHover = [];
        _s.gridKnown = [];
        _s.grids = [];
        _s.gridFrame = -1;
        _s.inventory = _inv;
        _s.equipment = _equip;
        _s.special = _special;
        _s.specialController = _specialController;
        _s.chest = _c;
        _s.route = _route;
        _s.controller = _controller;
        _s.backpackItem = _backpackItem;
        MT_Log(_s, "Open " + _route + " inventory=" + string(_inv) + " target=" + string(_c) + " equipment=" + string(_equip) + " special=" + string(array_length(_special)));
        MT_DiagRecord(_s, "snapshot-request", "container-route-changed", false);

    }
    return true;
}

function MT_Containers(_s) {
    var _result = [_s.inventory];
    if (!is_undefined(_s.chest) && _s.chest != _s.inventory) array_push(_result, _s.chest);
    if (!is_undefined(_s.equipment) && _s.equipment != _s.chest && _s.equipment != _s.inventory) array_push(_result, _s.equipment);
    for (var _k = 0; _k < array_length(_s.special); _k++) {
        var _entry = _s.special[_k];
        var _c = _entry.c;
        if (!MT_ListContains(_result, _c)) array_push(_result, _c);
    }
    return _result;
}

function MT_Slot(_s, _map) {
    if (!MT_ItemValid(_map)) return undefined;
    var _containers = MT_Containers(_s);
    var _wf = _s.widthFn;
    var _hf = _s.heightFn;
    var _found = undefined;
    for (var _n = 0; _n < array_length(_containers); _n++) {
        var _c = _containers[_n];
        if (!MT_Available(_s, _c)) continue;
        var _w = _wf(_c);
        var _h = _hf(_c);
        if (!is_numeric(_w) || !is_numeric(_h) || _w < 1 || _h < 1 || _w * _h > 10000) continue;
        for (var _j = 0; _j < _h; _j++) {
            for (var _i = 0; _i < _w; _i++) {
                if (Container.GetItem(_c, _i, _j) != _map) continue;
                if (!is_undefined(_found)) return undefined;
                _found = {c: _c, i: _i, j: _j, item: _map};
            }
        }
    }
    return _found;
}

function MT_NativeHoverSlot(_s) {
    // Native hover receiver/arguments have not been verified. No speculative invocation.
    return undefined;
}

function MT_ResolveSlot(_s) {
    var _slot = MT_FreshSlot(_s);
    if (_s.diag.enabled) MT_DiagRecord(_s, "resolve-candidates", "tooltip=" + MT_DiagSlot(_s, _slot) + " native-hover=disabled anchor-hook=disabled", true);
    return _slot;
}

function MT_FreshSlot(_s) {
    if (!variable_global_exists("__CONTAINER_SURFACE_ITEM_QUEUE")) {
        MT_DiagRecord(_s, "tooltip", "global missing", true);
        _s.status = "Tooltip queue unavailable";
        return undefined;
    }
    var _queue = variable_global_get("__CONTAINER_SURFACE_ITEM_QUEUE");
    if (!is_struct(_queue)) { MT_DiagRecord(_s, "tooltip", "no struct", true); return undefined; }
    if (!variable_struct_exists(_queue, "itemMap")) { MT_DiagRecord(_s, "tooltip", "no itemMap", true); return undefined; }
    if (!is_undefined(_s.lastQueue) && _queue == _s.lastQueue) { MT_DiagRecord(_s, "tooltip", "same queue", true); return undefined; }
    if (_s.diag.enabled) MT_DiagRecord(_s, "tooltip", "new " + MT_DiagItem(_s, _queue.itemMap), true);
    _s.lastQueue = _queue;
    _s.queueCount += 1;
    var _map = _queue.itemMap;
    if (!MT_ItemValid(_map)) { MT_Reason(_s, "queue-invalid-item"); return undefined; }
    if (variable_struct_exists(_queue, "itemID") && _queue.itemID != _map[? 0]) return undefined;
    var _slot = MT_Slot(_s, _map);
    if (is_undefined(_slot)) { MT_Reason(_s, "queue-item-not-in-pair"); return undefined; }
    _s.slotCount += 1;
    return _slot;
}

function MT_Favorite(_map) {
    if (!MT_ItemValid(_map)) return false;
    var _value = Item.GetProperty(_map, E_ITEM_DATA.favorite);
    return _value == true || _value == 1 || _value == "1" || _value == "true";
}

function MT_Movable(_map) {
    if (!MT_ItemValid(_map)) return false;
    var _s = MT_State();
    if (_s.route == "backpack" && _map == _s.backpackItem) return false;
    return !MT_Favorite(_map);
}

function MT_ListContains(_list, _value) {
    if (is_undefined(_list)) return false;
    if (!is_array(_list)) return true;
    for (var _i = 0; _i < array_length(_list); _i++) {
        if (_list[_i] == _value) return true;
    }
    return false;
}

function MT_Accepts(_s, _dst, _item) {
    if (!MT_Available(_s, _dst) || !MT_ItemValid(_item)) return false;
    if (_s.route == "bank" && _dst == _s.chest) {
        var _coin = _s.coinFn;
        if (is_undefined(_coin) || !_coin(_item[? 0])) return MT_Reason(_s, "bank-not-coin");
    }
    if (_s.route == "backpack" && _item == _s.backpackItem) return false;
    if (_dst == _s.equipment) return MT_Reason(_s, "equipment-requires-native-slot");
    if (MT_SpecialLive(_s, _dst)) return MT_Reason(_s, "special-slot-native-placement-only");
    if (is_undefined(_s.forbiddenIdsFn) || is_undefined(_s.forbiddenTypesFn)) return false;
    var _ids = _s.forbiddenIdsFn;
    var _types = _s.forbiddenTypesFn;
    var _blockedIds = _ids(_dst);
    var _blockedTypes = _types(_dst);
    if (_s.route == "backpack" && _dst == _s.chest && !is_array(_blockedTypes)) return false;
    if (MT_ListContains(_blockedIds, _item[? 0])) return MT_Reason(_s, "forbidden-item-id");
    if (MT_ListContains(_blockedTypes, Item.GetProperty(_item, E_ITEM_DATA.type))) return MT_Reason(_s, "forbidden-item-type");
    return true;
}

function MT_SlotKey(_slot) {
    return string(_slot.c) + ":" + string(_slot.i) + ":" + string(_slot.j);
}

function MT_Observe(_s, _slot, _x, _y) {
    if (is_undefined(_slot)) {
        if (abs(_x - _s.lastHoverX) > 1 || abs(_y - _s.lastHoverY) > 1) _s.lastSlot = "";
        return;
    }
    var _key = MT_SlotKey(_slot);
    _s.lastHoverX = _x;
    _s.lastHoverY = _y;
    if (_s.pending) {
        _s.pending = false;
        _s.active = true;
        MT_Log(_s, "Drag start " + _key);
        if (_s.frame == _s.pressFrame || (abs(_x - _s.pressX) <= 1 && abs(_y - _s.pressY) <= 1)) {
            _s.lastSlot = _key;
            return;
        }
    }
    if (!_s.active || _key == _s.lastSlot) return;
    _s.lastSlot = _key;
    _s.queuedSlot = _slot;
}

function MT_SameStack(_a, _b) {
    if (!MT_ItemValid(_a) || !MT_ItemValid(_b) || _a[? 0] != _b[? 0]) return false;
    if (Item.GetProperty(_a, E_ITEM_DATA.affix) != Item.GetProperty(_b, E_ITEM_DATA.affix)) return false;
    var _ad = Item.GetProperty(_a, E_ITEM_DATA.data);
    var _bd = Item.GetProperty(_b, E_ITEM_DATA.data);
    if (_ad == _bd) return true;
    if (is_struct(_ad) && is_struct(_bd)) {
        try { return json_stringify(_ad) == json_stringify(_bd); } catch (_e) { return false; }
    }
    return false;
}

function MT_Capacity(_s, _item) {
    if (!MT_ItemValid(_item) || !ds_map_exists(_item, 6)) return 0;
    var _q = _item[? 6];
    return is_numeric(_q) && _q >= MT_Quantity(_item) ? _q : 0;
}

function MT_Cursor(_s) {
    var _fn = _s.pickedFn;
    return is_undefined(_fn) ? undefined : _fn();
}

function MT_At(_slot) {
    return Container.GetItem(_slot.c, _slot.i, _slot.j);
}

function MT_Empty(_item) {
    return is_undefined(_item) || _item == -1;
}

function MT_SlotLive(_s, _slot) {
    if (is_undefined(_slot) || !MT_Available(_s, _slot.c)) return false;
    var _w = _s.widthFn;
    var _h = _s.heightFn;
    return is_numeric(_slot.i) && is_numeric(_slot.j) && _slot.i == floor(_slot.i) && _slot.j == floor(_slot.j) && _slot.i >= 0 && _slot.j >= 0 && _slot.i < _w(_slot.c) && _slot.j < _h(_slot.c);
}

function MT_DestinationSlots(_s, _slot) {
    var _same = (_s.route == "inventory" || _s.route == "special") && _slot.c == _s.inventory;
    var _dst = _same ? _s.inventory : (_slot.c == _s.inventory ? _s.chest : _s.inventory);
    var _result = [];
    if (!MT_Available(_s, _dst)) return _result;
    var _wf = _s.widthFn;
    var _hf = _s.heightFn;
    var _w = _wf(_dst);
    var _h = _hf(_dst);
    if (!is_numeric(_w) || !is_numeric(_h) || _w < 1 || _h < 1 || _w * _h > 10000) return _result;
    var _from = _same && _slot.j == 0 ? 1 : 0;
    var _to = _same && _slot.j > 0 ? 1 : _h;
    for (var _j = _from; _j < _to; _j++) {
        for (var _i = 0; _i < _w; _i++) {
            array_push(_result, {c: _dst, i: _i, j: _j, item: Container.GetItem(_dst, _i, _j)});
        }
    }
    return _result;
}

function MT_RawPickup(_s, _slot) {
    var _fn = _s.pickupFn;
    if (is_undefined(_fn)) return false;
    var _has = variable_global_exists("__K_CONTEXT_ACTION_1");
    var _old = _has ? MT_Global("__K_CONTEXT_ACTION_1") : undefined;
    MT_DiagNative(_s, "container_item_pickup", "before", _slot);
    if (_has) variable_global_set("__K_CONTEXT_ACTION_1", false);
    try {
        _fn(_slot.i, _slot.j, _slot.c, true);
    } catch (_e) {
        if (_has) variable_global_set("__K_CONTEXT_ACTION_1", _old);
        MT_Fault(_s, string(_e));
        return false;
    }
    if (_has) variable_global_set("__K_CONTEXT_ACTION_1", _old);
    MT_DiagNative(_s, "container_item_pickup", "after", _slot);
    return true;
}

function MT_Pick(_s, _slot) {
    if (!MT_SlotLive(_s, _slot) || !MT_Empty(MT_Cursor(_s))) return false;
    var _item = MT_At(_slot);
    if (!MT_Movable(_item)) return false;
    var _qty = MT_Quantity(_item);
    var _id = _item[? 0];
    if (!MT_RawPickup(_s, _slot)) return false;
    var _held = MT_Cursor(_s);
    MT_Log(_s, "Pickup result slot=" + MT_SlotKey(_slot) + " expected=" + string(_qty) + " cursor=" + MT_Describe(_held));
    if (MT_Empty(_held) && MT_Quantity(MT_At(_slot)) == _qty) return MT_Reason(_s, "native-pickup-no-change");
    if (!MT_ItemValid(_held) || _held[? 0] != _id || MT_Quantity(_held) != _qty || !MT_Empty(MT_At(_slot))) {
        MT_Fault(_s, "Unexpected pickup " + MT_SlotKey(_slot));
        return false;
    }
    return true;
}

function MT_Return(_s, _slot) {
    var _held = MT_Cursor(_s);
    if (MT_Empty(_held)) return true;
    if (!MT_ItemValid(_held) || !MT_SlotLive(_s, _slot) || !MT_Empty(MT_At(_slot))) return false;
    var _id = _held[? 0];
    var _qty = MT_Quantity(_held);
    if (!MT_RawPickup(_s, _slot)) return false;
    var _at = MT_At(_slot);
    if (!MT_Empty(MT_Cursor(_s)) || !MT_ItemValid(_at) || _at[? 0] != _id || MT_Quantity(_at) != _qty) {
        MT_Fault(_s, "Could not return remainder to " + MT_SlotKey(_slot));
        return false;
    }
    return true;
}

function MT_OrdinarySlot(_s, _slot) {
    if (_slot.c == _s.inventory) return true;
    if (_slot.c == _s.equipment || MT_SpecialLive(_s, _slot.c)) return false;
    return _slot.c == _s.chest && (_s.route == "chest" || _s.route == "backpack" || _s.route == "bank" || _s.route == "storage");
}

function MT_StackSlot(_s, _slot) {
    if (MT_OrdinarySlot(_s, _slot)) return true;
    if (_slot.c != _s.equipment) return false;
    var _at = MT_At(_slot);
    return MT_ItemValid(_at) && MT_Capacity(_s, _at) > 1;
}

function MT_AcceptsSlot(_s, _slot, _item) {
    if (!MT_SlotLive(_s, _slot)) return false;
    if (_slot.c != _s.equipment) {
        if (!MT_Accepts(_s, _slot.c, _item)) return false;
        if (_s.route == "bank" && _slot.c == _s.chest) {
            var _bankAt = MT_At(_slot);
            if (!MT_Movable(_bankAt) || !MT_SameStack(_item, _bankAt)) return MT_Reason(_s, "bank-requires-matching-denomination");
        }
        return true;
    }
    var _at = MT_At(_slot);
    if (!MT_Movable(_at) || !MT_SameStack(_item, _at)) return MT_Reason(_s, "personal-special-slot-mismatch");
    if (is_undefined(_s.forbiddenIdsFn) || is_undefined(_s.forbiddenTypesFn)) return false;
    var _ids = _s.forbiddenIdsFn;
    var _types = _s.forbiddenTypesFn;
    if (MT_ListContains(_ids(_slot.c), _item[? 0])) return false;
    if (MT_ListContains(_types(_slot.c), Item.GetProperty(_item, E_ITEM_DATA.type))) return false;
    return true;
}

function MT_DropOne(_s, _slot) {
    if (!MT_StackSlot(_s, _slot)) return false;
    if (!MT_SlotLive(_s, _slot) || is_undefined(_s.dropFn)) return false;
    var _held = MT_Cursor(_s);
    var _at = MT_At(_slot);
    if (MT_Favorite(_held) || MT_Favorite(_at)) return MT_Reason(_s, "favorite-right-protected");
    if (!MT_Movable(_held) || !MT_AcceptsSlot(_s, _slot, _held)) return false;
    if (!MT_Empty(_at) && (!MT_Movable(_at) || !MT_SameStack(_at, _held) || MT_Quantity(_at) >= MT_Capacity(_s, _at))) return false;
    var _id = _held[? 0];
    var _before = MT_Quantity(_held);
    var _qty = MT_Quantity(_at);
    var _fn = _s.dropFn;
    MT_DiagNative(_s, "container_item_drop_one", "before", _slot);
    try { _fn(_slot.i, _slot.j, _slot.c, true); }
    catch (_e) { MT_Fault(_s, "Drop call: " + string(_e)); return false; }
    MT_DiagNative(_s, "container_item_drop_one", "after", _slot);
    var _after = MT_At(_slot);
    var _left = MT_Cursor(_s);
    MT_Log(_s, "Drop one result slot=" + MT_SlotKey(_slot) + " target=" + string(_qty) + "->" + string(MT_Quantity(_after)) + " cursor=" + string(_before) + "->" + string(MT_Quantity(_left)));
    if (MT_Quantity(_after) == _qty && MT_Quantity(_left) == _before) return MT_Reason(_s, "native-drop-no-change");
    if (!MT_ItemValid(_after) || _after[? 0] != _id || MT_Quantity(_after) != _qty + 1 || MT_Quantity(_left) != _before - 1 || (MT_ItemValid(_left) && _left[? 0] != _id)) {
        MT_Fault(_s, "Drop " + MT_SlotKey(_slot) + " id=" + string(_id) + " target=" + string(_qty) + "->" + string(MT_Quantity(_after)) + " cursor=" + string(_before) + "->" + string(MT_Quantity(_left)));
        return false;
    }
    return true;
}

function MT_TransferOne(_s, _src, _dst) {
    if (!MT_SlotLive(_s, _src) || !MT_SlotLive(_s, _dst) || !MT_Empty(MT_Cursor(_s))) return MT_Reason(_s, "wheel-transfer-stale-or-cursor-busy");
    if ((!MT_OrdinarySlot(_s, _src) && _src.c != _s.equipment && !MT_SpecialLive(_s, _src.c)) || !MT_StackSlot(_s, _dst)) return MT_Reason(_s, "wheel-transfer-slot-type");
    var _item = MT_At(_src);
    var _at = MT_At(_dst);
    if (MT_Favorite(_item) || MT_Favorite(_at)) return MT_Reason(_s, "favorite-wheel-protected");
    if (!MT_Movable(_item) || !MT_AcceptsSlot(_s, _dst, _item)) return MT_Reason(_s, "wheel-transfer-source-or-restriction");
    if (!MT_Empty(_at) && (!MT_Movable(_at) || !MT_SameStack(_item, _at) || MT_Quantity(_at) >= MT_Capacity(_s, _at))) return MT_Reason(_s, "wheel-transfer-incompatible-or-full");
    var _sourceId = _item[? 0];
    var _sourceQty = MT_Quantity(_item);
    if (!MT_Pick(_s, _src)) return MT_Reason(_s, "wheel-transfer-pickup-failed");
    var _ok = MT_DropOne(_s, _dst);
    var _remainder = MT_Cursor(_s);
    if (!MT_Empty(_remainder)) {
        if (MT_ItemValid(_remainder) && _remainder[? 0] == _sourceId && MT_Quantity(_remainder) <= _sourceQty && MT_SlotLive(_s, _src) && MT_Empty(MT_At(_src))) {
            if (!MT_Return(_s, _src)) MT_Fault(_s, "Wheel remainder left on cursor");
        } else MT_Fault(_s, "Unexpected cursor after wheel; left untouched");
    }
    return _ok && !_s.stopped && !_s.opFailed;
}

function MT_Collect(_s, _slot) {
    if (!MT_SlotLive(_s, _slot) || !MT_StackSlot(_s, _slot)) return;
    var _held = MT_Cursor(_s);
    var _at = MT_At(_slot);
    if (MT_Favorite(_held) || MT_Favorite(_at)) { MT_Reason(_s, "favorite-collect-protected"); return; }
    if (!MT_Movable(_held) || !MT_Movable(_at) || !MT_SameStack(_held, _at) || !MT_AcceptsSlot(_s, _slot, _held)) return;
    var _heldQty = MT_Quantity(_held);
    var _slotQty = MT_Quantity(_at);
    var _total = _heldQty + _slotQty;
    if (_total > MT_Capacity(_s, _held)) { MT_Reason(_s, "collect-capacity"); return; }
    var _id = _held[? 0];
    if (!MT_RawPickup(_s, _slot)) return;
    var _merged = MT_At(_slot);
    var _cursor = MT_Cursor(_s);
    if (MT_ItemValid(_cursor) && _cursor[? 0] == _id && MT_Quantity(_cursor) == _total && MT_Empty(_merged)) {
        _s.moves += 1;
        MT_Log(_s, "Collect " + MT_SlotKey(_slot) + " total=" + string(_total));
        return;
    }
    if (_cursor == _held && _merged == _at && MT_Quantity(_cursor) == _heldQty && MT_Quantity(_merged) == _slotQty) return;
    if (!MT_Empty(_cursor) || !MT_ItemValid(_merged) || _merged[? 0] != _id || MT_Quantity(_merged) != _total) {
        MT_Fault(_s, "Collect " + MT_SlotKey(_slot) + " cursor=" + string(_heldQty) + "->" + string(MT_Quantity(_cursor)) + " target=" + string(_slotQty) + "->" + string(MT_Quantity(_merged)));
        return;
    }
    if (!MT_Pick(_s, _slot)) return;
    _s.moves += 1;
    MT_Log(_s, "Collect " + MT_SlotKey(_slot) + " total=" + string(_total));
}

function MT_Wheel(_s, _slot, _direction) {
    if (!MT_SlotLive(_s, _slot) || !MT_Empty(MT_Cursor(_s))) { MT_Reason(_s, "wheel-slot-stale-or-cursor-busy"); return; }
    var _personal = _slot.c == _s.equipment;
    if (_personal && MT_Capacity(_s, MT_At(_slot)) <= 1) {
        var _take = _direction > 0;
        if (_s.settings.reverse) _take = !_take;
        if (!_take) MT_Visit(_s, _slot);
        else MT_Reason(_s, "personal-slot-full");
        return;
    }
    var _specialSource = MT_SpecialLive(_s, _slot.c);
    if (!MT_OrdinarySlot(_s, _slot) && !_specialSource && !_personal) { MT_Reason(_s, "wheel-slot-unsupported"); return; }
    var _item = MT_At(_slot);
    if (MT_Favorite(_item)) { MT_Reason(_s, "favorite-wheel-source-protected"); return; }
    var _empty = MT_Empty(_item);
    if ((!_empty && !MT_Movable(_item)) || is_undefined(_s.pickupFn) || is_undefined(_s.dropFn)) { MT_Reason(_s, "wheel-item-or-api-unavailable"); return; }
    var _list = MT_DestinationSlots(_s, _slot);
    var _pull = _direction > 0;
    if (_s.settings.reverse) _pull = !_pull;
    if (_empty && (!_pull || _s.route != "inventory" || _slot.c != _s.inventory)) { MT_DiagRecord(_s, "wheel-reject", "empty target direction=" + string(_direction) + " route=" + _s.route, false); return; }
    if (_pull && _specialSource) { MT_Reason(_s, "special-slot-native-placement-only"); return; }
    var _n = array_length(_list);
    if (_s.diag.enabled) MT_DiagRecord(_s, "wheel-route", "direction=" + string(_direction) + " pull=" + string(_pull) + " candidates=" + string(_n) + " target=" + MT_DiagSlot(_s, _slot) + " reverse=" + string(_s.settings.reverse) + " reverseSearch=" + string(_s.settings.reverseSearch), false);
    if (_pull) {
        if (!_empty && MT_Quantity(_item) >= MT_Capacity(_s, _item)) { MT_Reason(_s, "wheel-pull-target-full"); return; }
        for (var _k = 0; _k < _n; _k++) {
            var _index = _s.settings.reverseSearch ? _n - 1 - _k : _k;
            var _src = _list[_index];
            if (_s.diag.enabled) MT_DiagRecord(_s, "wheel-pull-candidate", MT_DiagSlot(_s, _src), false);
            if (MT_Movable(MT_At(_src)) && (_empty || MT_SameStack(_item, MT_At(_src))) && MT_TransferOne(_s, _src, _slot)) {
                _s.moves += 1; MT_Log(_s, "Wheel pull " + MT_SlotKey(_slot)); return;
            }
            if (_s.stopped || _s.opFailed) return;
        }
    } else {
        for (var _pass = 0; _pass < 2; _pass++) {
            for (var _k = 0; _k < _n; _k++) {
                var _dst = _list[_k];
                var _at = MT_At(_dst);
                if (_s.diag.enabled) MT_DiagRecord(_s, "wheel-push-candidate", "pass=" + string(_pass) + " " + MT_DiagSlot(_s, _dst), false);
                if (_pass == 0 && (!MT_ItemValid(_at) || !MT_SameStack(_item, _at))) continue;
                if (_pass == 1 && !MT_Empty(_at)) continue;
                if (MT_TransferOne(_s, _slot, _dst)) {
                    _s.moves += 1; MT_Log(_s, "Wheel push " + MT_SlotKey(_slot)); return;
                }
                if (_s.stopped || _s.opFailed) return;
            }
        }
    }
}

function MT_LocalMove(_s, _slot, _item) {
    if (is_undefined(_s.positionFn) || !MT_Accepts(_s, _s.inventory, _item)) return false;
    var _list = MT_DestinationSlots(_s, _slot);
    var _fn = _s.positionFn;
    var _qty = MT_Quantity(_item);
    var _id = _item[? 0];
    var _moved = false;
    if (MT_Empty(MT_Cursor(_s)) && !is_undefined(_s.pickupFn)) {
        for (var _k = 0; _k < array_length(_list); _k++) {
            var _dst = _list[_k];
            var _at = MT_At(_dst);
            if (!MT_Movable(_at) || !MT_SameStack(_item, _at)) continue;
            var _before = MT_Quantity(_at);
            var _capacity = MT_Capacity(_s, _at);
            if (_capacity <= _before) continue;
            if (!MT_Pick(_s, _slot)) return _moved;
            if (!MT_RawPickup(_s, _dst)) return _moved;
            var _after = MT_At(_dst);
            var _held = MT_Cursor(_s);
            var _delta = MT_Quantity(_after) - _before;
            if (MT_ItemValid(_after) && _after[? 0] == _id && _delta >= 0 && _delta <= _qty && MT_Quantity(_held) == _qty - _delta && (MT_Empty(_held) || MT_ItemValid(_held) && _held[? 0] == _id)) {
                if (_delta > 0) _moved = true;
                if (MT_Empty(_held)) return true;
                if (!MT_Return(_s, _slot)) { MT_Fault(_s, "Could not return local stack"); return _moved; }
                _item = MT_At(_slot);
                _qty = MT_Quantity(_item);
                continue;
            }
            MT_Fault(_s, "Unexpected local merge");
            return _moved;
        }
    }
    for (var _k = 0; _k < array_length(_list); _k++) {
        var _dst = _list[_k];
        if (!MT_Empty(MT_At(_dst))) continue;
        MT_DiagNative(_s, "container_item_move_position source", "before", _slot);
        MT_DiagNative(_s, "container_item_move_position target", "before", _dst);
        _fn(_item, _dst.c, _dst.i, _dst.j);
        MT_DiagNative(_s, "container_item_move_position source", "after", _slot);
        MT_DiagNative(_s, "container_item_move_position target", "after", _dst);
        var _after = MT_At(_dst);
        if (MT_At(_slot) == _item && MT_Empty(_after)) continue;
        if (!MT_Empty(MT_At(_slot)) || !MT_ItemValid(_after) || _after[? 0] != _id || MT_Quantity(_after) != _qty) {
            MT_Fault(_s, "Unexpected position move " + MT_SlotKey(_slot));
            return _moved;
        }
        return true;
    }
    return _moved;
}

function MT_MoveEmpty(_s, _slot, _dst, _mainOnly) {
    if (is_undefined(_s.positionFn)) return false;
    if (!MT_SlotLive(_s, _slot) || !MT_Available(_s, _dst)) return false;
    var _item = MT_At(_slot);
    if (!MT_Movable(_item) || !MT_Accepts(_s, _dst, _item)) return false;
    var _id = _item[? 0];
    var _qty = MT_Quantity(_item);
    var _wf = _s.widthFn;
    var _hf = _s.heightFn;
    var _w = _wf(_dst);
    var _h = _hf(_dst);
    if (!is_numeric(_w) || !is_numeric(_h) || _w < 1 || _h < 1 || _w * _h > 10000) return false;
    var _fn = _s.positionFn;
    var _from = _mainOnly && _h > 1 ? 1 : 0;
    for (var _j = _from; _j < _h; _j++) {
        for (var _i = 0; _i < _w; _i++) {
            if (!MT_Empty(Container.GetItem(_dst, _i, _j))) continue;
            var _diagDst = {c: _dst, i: _i, j: _j, item: Container.GetItem(_dst, _i, _j)};
            MT_DiagNative(_s, "container_item_move_position source", "before", _slot);
            MT_DiagNative(_s, "container_item_move_position target", "before", _diagDst);
            _fn(_item, _dst, _i, _j);
            MT_DiagNative(_s, "container_item_move_position source", "after", _slot);
            MT_DiagNative(_s, "container_item_move_position target", "after", _diagDst);
            var _after = Container.GetItem(_dst, _i, _j);
            if (MT_At(_slot) == _item && MT_Empty(_after)) continue;
            if (!MT_Empty(MT_At(_slot)) || !MT_ItemValid(_after) || _after[? 0] != _id || MT_Quantity(_after) != _qty) {
                MT_Fault(_s, "Unexpected exact-slot transfer " + MT_SlotKey(_slot));
                return false;
            }
            return true;
        }
    }
    return MT_Reason(_s, "no-free-destination-slot");
}

function MT_FavoriteTarget(_s, _dst, _item) {
    if (!MT_Available(_s, _dst)) return false;
    var _wf = _s.widthFn;
    var _hf = _s.heightFn;
    var _w = _wf(_dst);
    var _h = _hf(_dst);
    if (!is_numeric(_w) || !is_numeric(_h) || _w < 1 || _h < 1 || _w * _h > 10000) return false;
    for (var _j = 0; _j < _h; _j++) {
        for (var _i = 0; _i < _w; _i++) {
            var _at = Container.GetItem(_dst, _i, _j);
            if (MT_Favorite(_at) && MT_SameStack(_at, _item)) return true;
        }
    }
    return false;
}

function MT_Visit(_s, _slot) {
    if (!MT_SlotLive(_s, _slot)) return;
    var _key = MT_SlotKey(_slot);
    var _item = MT_At(_slot);
    if (_item != _slot.item || !MT_ItemValid(_item)) { MT_Reason(_s, "shift-stale-item"); return; }
    if (MT_Favorite(_item)) { MT_Reason(_s, "favorite-source-protected"); return; }
    if (_s.route == "backpack" && _item == _s.backpackItem) return;
    if (!is_undefined(_s.filter) && (!MT_Movable(_s.filter) || !MT_SameStack(_s.filter, _item) || !MT_SameStack(_s.filter, MT_Cursor(_s)))) { MT_Reason(_s, "shift-filter-mismatch"); return; }
    if (is_undefined(_s.filter) && !MT_Empty(MT_Cursor(_s))) return;
    if ((_s.route == "inventory" || _s.route == "special") && _slot.c == _s.inventory) {
        if (MT_LocalMove(_s, _slot, _item)) {
            _s.moves += 1;
            MT_Log(_s, "Move " + (_slot.j == 0 ? "hotbar -> inventory " : "inventory -> hotbar ") + _key);
        }
        return;
    }
    var _dst = _slot.c == _s.inventory ? _s.chest : _s.inventory;
    var _interact = _s.interactableFn;
    if (!is_undefined(_interact) && _s.route == "backpack" && !_interact(_s.chest)) return;
    if (!MT_Accepts(_s, _dst, _item)) {
        _s.rejected += 1;
        MT_Log(_s, "Rejected " + _s.route + " item=" + string(_item[? 0]));
        return;
    }
    var _coin = _s.coinFn;
    var _personalCoin = _slot.c == _s.equipment && !is_undefined(_coin) && _coin(_item[? 0]);
    if (_personalCoin || MT_FavoriteTarget(_s, _dst, _item)) {
        if (_dst == _s.chest && _s.route == "bank") { MT_Reason(_s, "bank-native-transfer-only"); return; }
        if (MT_MoveEmpty(_s, _slot, _dst, _dst == _s.inventory)) {
            _s.moves += 1;
            MT_Log(_s, "Exact move " + _key + " -> " + string(_dst));
        }
        return;
    }
    var _before = MT_Quantity(_item);
    var _id = _item[? 0];
    var _fn = _s.moveFn;
    MT_DiagNative(_s, "container_item_move destination=" + string(_dst), "before", _slot);
    _fn(_item, _dst);
    MT_DiagNative(_s, "container_item_move destination=" + string(_dst), "after", _slot);
    var _afterItem = MT_At(_slot);
    var _after = MT_Quantity(_afterItem);
    if (MT_ItemValid(_afterItem) && _afterItem[? 0] != _id || _after > _before) {
        MT_Fault(_s, "Unexpected source after move");
        return;
    }
    if (_after < _before) _s.moves += 1;
    MT_Log(_s, "Move " + _s.route + " " + _key + " -> " + string(_dst) + " item=" + string(_id) + " " + string(_before) + " -> " + string(_after));
}

// YYC container_get_sound_pickup/drop read keys 45/46; native item_move calls sound(asset).
// Request feedback once for each verified logical operation, not on mouse-down or rejection.
function MT_MoveFeedback(_s, _container, _drop) {
    if (is_undefined(_s.soundFn) || !MT_Map(_container)) return;
    var _key = 45;
    if (_drop) _key = 46;
    if (!ds_map_exists(_container, _key)) {
        MT_DiagRecord(_s, "move-sound", "container sound field missing", true);
        return;
    }
    var _asset = ds_map_find_value(_container, _key);
    if (is_undefined(_asset)) return;
    if (is_numeric(_asset) && _asset < 0) return;
    if (is_array(_asset) && array_length(_asset) == 0) return;
    var _fn = _s.soundFn;
    try {
        _fn(_asset);
        _s.soundRequests += 1;
        MT_DiagRecord(_s, "move-sound", "request=" + string(_s.soundRequests) + " container=" + string(_container) + " key=" + string(_key), false);
    } catch (_e) {
        _s.soundErrors += 1;
        _s.soundFn = undefined;
        MT_Log(_s, "Move sound disabled after error: " + string(_e));
    }
}

function MT_ShiftDestination(_s, _slot) {
    if ((_s.route == "inventory" || _s.route == "special") && _slot.c == _s.inventory) return _s.inventory;
    if (_slot.c == _s.inventory) return _s.chest;
    return _s.inventory;
}

function MT_Execute(_s, _slot) {
    if (!MT_CompatGate(_s)) return;
    if (!MT_SlotLive(_s, _slot)) { MT_Reason(_s, "gesture-slot-closed"); return; }
    var _current = MT_At(_slot);
    if (_current != _slot.item && !(MT_Empty(_current) && MT_Empty(_slot.item))) { MT_Reason(_s, "gesture-slot-changed"); return; }
    _s.operation = _s.mode;
    MT_DiagNative(_s, "gesture", "before", _slot);
    MT_Log(_s, "Attempt mode=" + string(_s.mode) + " route=" + _s.route + " slot=" + MT_SlotKey(_slot) + " source=" + MT_Describe(_slot.item) + " cursor=" + MT_Describe(MT_Cursor(_s)));
    var _kind = _s.mode;
    var _before = _s.moves;
    _s.opFailed = false;
    try {
        if (_s.mode == 1) MT_Visit(_s, _slot);
        else if (_s.mode == 2) MT_Collect(_s, _slot);
        else if (_s.mode == 3 && MT_DropOne(_s, _slot)) {
            _s.moves += 1;
            MT_Log(_s, "Right drag " + MT_SlotKey(_slot));
        }
    } catch (_e) { MT_Fault(_s, string(_e)); }
    MT_DiagNative(_s, "gesture", "after", _slot);
    if (_kind >= 1 && _kind <= 3 && _s.moves > _before) {
        _s.completed[_kind] += _s.moves - _before;
        var _soundContainer = _slot.c;
        if (_kind == 1) _soundContainer = MT_ShiftDestination(_s, _slot);
        MT_MoveFeedback(_s, _soundContainer, _kind == 3);
    }
    if (_s.moves == _before && !_s.opFailed) MT_Reason(_s, "gesture-no-change-" + string(_kind));
    _s.operation = 0;
    if (_s.opFailed) MT_Reset(_s);
}

function MT_RunWheel(_s, _slot, _direction) {
    if (!MT_CompatGate(_s)) return;
    if (!MT_SlotLive(_s, _slot) || MT_At(_slot) != _slot.item) { MT_Reason(_s, "wheel-slot-changed"); return; }
    _s.operation = 4;
    MT_DiagNative(_s, "wheel", "before", _slot);
    MT_Log(_s, "Wheel request direction=" + string(_direction) + " route=" + _s.route + " slot=" + MT_SlotKey(_slot) + " item=" + MT_Describe(_slot.item));
    var _before = _s.moves;
    _s.opFailed = false;
    try { MT_Wheel(_s, _slot, _direction); }
    catch (_e) { MT_Fault(_s, string(_e)); }
    MT_DiagNative(_s, "wheel", "after", _slot);
    if (_s.moves > _before) {
        _s.completed[4] += _s.moves - _before;
        var _pull = _direction > 0;
        if (_s.settings.reverse) _pull = !_pull;
        var _soundContainer = _slot.c;
        if (!_pull) _soundContainer = MT_ShiftDestination(_s, _slot);
        MT_MoveFeedback(_s, _soundContainer, false);
    }
    else if (!_s.opFailed) MT_Reason(_s, "wheel-no-change");
    _s.operation = 0;
}


function MT_Snapshot(_s) {
    var _result = [];
    var _containers = MT_Containers(_s);
    var _wf = _s.widthFn;
    var _hf = _s.heightFn;
    for (var _k = 0; _k < array_length(_containers); _k++) {
        var _c = _containers[_k];
        if (!MT_Available(_s, _c)) continue;
        var _w = _wf(_c);
        var _h = _hf(_c);
        if (!is_numeric(_w) || !is_numeric(_h) || _w < 1 || _h < 1 || _w * _h > 10000) continue;
        for (var _j = 0; _j < _h; _j++) {
            for (var _i = 0; _i < _w; _i++) {
                var _at = Container.GetItem(_c, _i, _j);
                if (MT_ItemValid(_at)) array_push(_result, {c: _c, i: _i, j: _j, item: _at, qty: MT_Quantity(_at), favorite: MT_Favorite(_at)});
            }
        }
    }
    return _result;
}

// Inspect the snapshot taken BEFORE the native click, in the next update.
// A decreased source means the first click has already changed inventory; do not
// dispatch a stale tooltip pointing at the map's new location back across the pair.
function MT_FirstNativeChanged(_s, _held) {
    if (_s.mode != 1 || !is_undefined(_s.filter) || !MT_Empty(_held) || _s.frame != _s.pressFrame + 1) return false;
    var _n = array_length(_s.snapshot);
    for (var _i = 0; _i < _n; _i++) {
        var _old = _s.snapshot[_i];
        if (!MT_SlotLive(_s, _old)) continue;
        var _now = MT_At(_old);
        if (_now == _old.item && MT_Quantity(_now) >= _old.qty) continue;
        _s.firstSlot = undefined;
        _s.queuedSlot = undefined;
        _s.pending = false;
        _s.captured = false;
        _s.active = true;
        _s.lastSlot = MT_SlotKey(_old);
        var _h = _s.hover;
        if (!is_undefined(_h) && _h.frame == _s.pressFrame) _s.lastSlot = MT_SlotKey(_h.slot);
        _s.lastHoverX = _s.pressX;
        _s.lastHoverY = _s.pressY;
        MT_Log(_s, "Native first click changed source=" + MT_SlotKey(_old) + "; redundant dispatch skipped");
        return true;
    }
    return false;
}

function MT_RecoverFirst(_s) {
    if (_s.mode != 1 || !_s.pending || !is_undefined(_s.filter)) return false;
    var _held = MT_Cursor(_s);
    if (!MT_ItemValid(_held)) return false;
    for (var _k = 0; _k < array_length(_s.snapshot); _k++) {
        var _src = _s.snapshot[_k];
        if (_src.item != _held || _src.qty != MT_Quantity(_held) || !MT_SlotLive(_s, _src) || !MT_Empty(MT_At(_src))) continue;
        if (!MT_Return(_s, _src)) return false;
        _src.item = MT_At(_src);
        _s.pending = false;
        _s.active = true;
        _s.lastSlot = MT_SlotKey(_src);
        _s.lastHoverX = _s.pressX;
        _s.lastHoverY = _s.pressY;
        if (_src.favorite || MT_Favorite(_src.item)) {
            MT_Reason(_s, "favorite-native-pickup-restored");
            _s.firstSlot = undefined;
        } else _s.firstSlot = _src;
        return true;
    }
    return false;
}

function MT_HotbarSelection() {
    var _q = MT_Global("__QUICKSLOT");
    if (!is_struct(_q)) return "unavailable";
    var _selected = variable_struct_exists(_q, "selected") ? variable_struct_get(_q, "selected") : undefined;
    var _shown = variable_struct_exists(_q, "selectedShow") ? variable_struct_get(_q, "selectedShow") : undefined;
    return string(_selected) + "/" + string(_shown);
}

function MT_ConsumeWheelKeys(_s) {
    var _keys = ["__K_SELECT_ITEM_LEFT_PRESSED", "__K_SELECT_ITEM_RIGHT_PRESSED"];
    for (var _k = 0; _k < array_length(_keys); _k++) {
        var _key = _keys[_k];
        if (variable_global_exists(_key) && variable_global_get(_key)) {
            variable_global_set(_key, false);
            _s.wheelKeyClears += 1;
        }
    }
}

function MT_CaptureWheel(_s) {
    _s.rawWheelUp = mouse_wheel_up();
    _s.rawWheelDown = mouse_wheel_down();
    _s.rawWheel = 0;
    if (_s.rawWheelUp && !_s.rawWheelDown) _s.rawWheel = 1;
    if (_s.rawWheelDown && !_s.rawWheelUp) _s.rawWheel = -1;
    if (_s.rawWheelUp || _s.rawWheelDown) MT_DiagRecord(_s, "wheel-raw", "up=" + string(_s.rawWheelUp) + " down=" + string(_s.rawWheelDown) + " status=" + _s.status, false);
}

function MT_WheelTarget(_s, _fresh, _x, _y) {
    var _candidate = _s.wheelCandidate;
    if (is_undefined(_candidate)) return _fresh;
    if (_s.wheelOwnedFrame != _s.frame || abs(_s.wheelX - _x) > 1 || abs(_s.wheelY - _y) > 1 || !MT_SlotLive(_s, _candidate) || MT_At(_candidate) != _candidate.item) return _fresh;
    if (!is_undefined(_fresh) && MT_SlotKey(_fresh) != MT_SlotKey(_candidate)) {
        MT_Reason(_s, "wheel-hover-disagreement");
        return undefined;
    }
    if (is_undefined(_fresh)) MT_DiagRecord(_s, "wheel-target", "retained pre-GUI candidate " + MT_SlotKey(_candidate), false);
    return _candidate;
}

function MT_ClaimWheel(_s, _slot) {
    if (_s.diag.enabled) MT_DiagRecord(_s, "wheel-claim", MT_DiagSlot(_s, _slot) + " direction=" + string(_s.wheel), false);
    if (!_s.settings.wheel || !MT_SlotLive(_s, _slot) || (!MT_ItemValid(_slot.item) && !(MT_Empty(_slot.item) && variable_struct_exists(_slot, "geometry") && _s.route == "inventory" && _slot.c == _s.inventory)) || MT_At(_slot) != _slot.item) return false;
    if (_s.wheelOwnedFrame != _s.frame) {
        _s.wheelOwnedFrame = _s.frame;
        _s.wheelCaptured += 1;
        _s.wheelSelected = MT_HotbarSelection();
        MT_Log(_s, "Wheel captured " + MT_SlotKey(_slot) + " favorite=" + string(MT_Favorite(_slot.item)) + " hotbar=" + _s.wheelSelected);
    }
    MT_ConsumeWheelKeys(_s);
    return true;
}

function MT_PreDraw() {
    var _s = MT_State();
    if (_s.scan.passive || _s.scan.resumeGate) return;
    if (!_s.ready || _s.stopped || _s.status != "Inventory open" || _s.preFrame == _s.frame) return;
    if (!MT_CompatGate(_s)) return;
    _s.preFrame = _s.frame;
    MT_BeginAnchors(_s);
    if (_s.mode == 3 || _s.mode == 5 || (_s.mode == 1 && !is_undefined(_s.filter))) {
        MT_PreDrawHeld(_s);
        return;
    }
    if (_s.wheelOwnedFrame == _s.frame && window_has_focus()) MT_ConsumeWheelKeys(_s);
    if (_s.mode != 1 || _s.pressFrame != _s.frame || !window_has_focus()) return;
    if (!mouse_check_button(mb_left) || !keyboard_check(vk_shift) || keyboard_check(vk_alt) || keyboard_check(vk_control) || MT_Modal(_s)) return;
    var _slot = MT_PressSlot(_s, device_mouse_x_to_gui(0), device_mouse_y_to_gui(0));
    if (is_undefined(_slot) || !MT_ItemValid(_slot.item)) return;
    var _protect = MT_Favorite(_slot.item) || MT_Favorite(MT_Cursor(_s));
    var _dest = _slot.c == _s.inventory ? _s.chest : _s.inventory;
    if (MT_FavoriteTarget(_s, _dest, _slot.item)) _protect = true;
    var _local = _s.route == "inventory" || _s.route == "special" || _slot.c == _s.equipment || MT_SpecialLive(_s, _slot.c);
    if (!_protect && !_local && is_undefined(_s.filter)) return;
    if (!variable_global_exists("__K_MENU_LEFT_CLICK_PRESSED") || !MT_Global("__K_MENU_LEFT_CLICK_PRESSED")) return;
    variable_global_set("__K_MENU_LEFT_CLICK_PRESSED", false);
    _s.captured = true;
    _s.captureKey = MT_SlotKey(_slot);
    if (_protect) MT_Reason(_s, "favorite-first-click-consumed");
    _s.pending = true;
    _s.active = false;
}

function MT_ReportContainer(_s, _c, _label) {
    var _nl = chr(10);
    if (!MT_Container(_c) || is_undefined(_s.widthFn) || is_undefined(_s.heightFn)) return _label + ": unavailable" + _nl;
    var _wf = _s.widthFn;
    var _hf = _s.heightFn;
    var _w = _wf(_c);
    var _h = _hf(_c);
    var _out = _label + " " + string(_c) + " grid=" + string(_w) + "x" + string(_h) + _nl;
    if (!is_numeric(_w) || !is_numeric(_h) || _w < 1 || _h < 1 || _w * _h > 10000) return _out;
    var _count = 0;
    for (var _j = 0; _j < _h; _j++) {
        for (var _i = 0; _i < _w; _i++) {
            var _at = Container.GetItem(_c, _i, _j);
            if (!MT_ItemValid(_at)) continue;
            _count += 1;
            if (_count <= 512) _out += "  " + string(_i) + ":" + string(_j) + " " + MT_DiagItem(_s, _at) + _nl;
        }
    }
    return _out + "occupied=" + string(_count) + " emptyOrInvalid=" + string(_w * _h - _count) + " omitted=" + string(max(0, _count - 512)) + _nl;
}

function MT_ReportSnapshot(_s) {
    var _out = "Cursor " + MT_DiagItem(_s, MT_Cursor(_s)) + chr(10);
    _out += MT_ReportContainer(_s, _s.inventory, "Inventory");
    if (_s.chest != _s.inventory) _out += MT_ReportContainer(_s, _s.chest, "Target");
    if (_s.equipment != _s.chest) _out += MT_ReportContainer(_s, _s.equipment, "Equipment");
    for (var _k = 0; _k < array_length(_s.special); _k++) {
        var _entry = _s.special[_k];
        _out += MT_ReportContainer(_s, _entry.c, "Special " + _entry.field);
    }
    return _out;
}

function MT_Report(_s, _copy = true) {
    var _out = "Mouse Tweaks 1.0.10" + chr(10) + "Status: " + _s.status + chr(10);
    _out += "Init=" + _s.initPhase + " ready=" + string(_s.ready) + " stopped=" + string(_s.stopped) + " attempts=" + string(_s.initAttempts) + " loadEvents=" + string(_s.loadEvents) + " worldEvents=" + string(_s.worldEvents) + " renderer=" + string(_s.renderer) + chr(10);
    _out += "Compatibility owner=" + _s.compatOwner + " delegations=" + string(_s.compatDelegations) + " QoL settings=" + string(_s.compatSettings) + chr(10);
    try { _out += MT_CompatReport() + chr(10); } catch (_e) { _out += "Compatibility detection unavailable" + chr(10); }
    _out += "Gamepad=" + string(_s.gamepadBlocked) + " anchors=" + string(array_length(_s.anchors)) + " grids=" + string(array_length(_s.grids)) + " even=" + string(_s.completed[5]) + chr(10);
    _out += "Anchor installs=" + string(_s.anchorInstalls) + " calls=" + string(_s.anchorCalls) + " last=" + string(_s.anchorLastCount) + " confirmed=" + string(array_length(_s.gridKnown)) + " preRenderer=" + string(_s.preRenderer) + " preFrame=" + string(_s.preFrame) + chr(10);
    _out += "Target=Seas of Fortune quantityKey=" + string(_s.quantityKey) + chr(10);
    _out += "Faults: shift=" + string(_s.failures[1]) + " collect=" + string(_s.failures[2]) + " right=" + string(_s.failures[3]) + " wheel=" + string(_s.failures[4]) + chr(10);
    _out += "Last fault: " + _s.lastFailure + chr(10);
    _out += "Gestures shift/collect/right/wheel=" + string(_s.gestures[1]) + "/" + string(_s.gestures[2]) + "/" + string(_s.gestures[3]) + "/" + string(_s.gestures[4]) + chr(10);
    _out += "Completed shift/collect/right/wheel=" + string(_s.completed[1]) + "/" + string(_s.completed[2]) + "/" + string(_s.completed[3]) + "/" + string(_s.completed[4]) + " wheelNoSlot=" + string(_s.wheelMisses) + " wheelCaptured=" + string(_s.wheelCaptured) + " hotbarKeysCleared=" + string(_s.wheelKeyClears) + chr(10);
    _out += "Update=" + string(_s.updateCount) + " GUI=" + string(_s.drawCount) + " queue=" + string(_s.queueCount) + " slots=" + string(_s.slotCount) + " moves=" + string(_s.moves) + chr(10);
    _out += "GUI depth=" + string(_s.guiDepth) + " mod depth=" + string(_s.instanceDepth) + chr(10);
    _out += "Inventory=" + string(_s.inventory) + " target=" + string(_s.chest) + " equipment=" + string(_s.equipment) + " route=" + _s.route + " rejected=" + string(_s.rejected) + chr(10);
    _out += "Events=" + string(_s.traceCount) + " discarded=" + string(_s.discarded) + " eventFaults=" + string(_s.sessionFaults) + chr(10);
    _out += "Settings shift/matching/collect/spread/right/wheel/reverse/reverseSearch=" + string(_s.settings.shift) + "/" + string(_s.settings.matching) + "/" + string(_s.settings.collect) + "/" + string(_s.settings.spread) + "/" + string(_s.settings.right) + "/" + string(_s.settings.wheel) + "/" + string(_s.settings.reverse) + "/" + string(_s.settings.reverseSearch) + chr(10);
    _out += "Last press frame=" + string(_s.pressFrame) + " position=" + string(_s.pressX) + ":" + string(_s.pressY) + " GUI=" + string(display_get_gui_width()) + "x" + string(display_get_gui_height()) + " scale=" + string(MT_Global("__CUSTOMIZATION_GUI_SCALE")) + chr(10);
    for (var _i = 0; _i < array_length(_s.reasonNames); _i++) {
        var _name = _s.reasonNames[_i];
        _out += _name + "=" + string(variable_struct_get(_s.reasons, _name)) + chr(10);
    }
    _out += "Input mode=" + string(_s.mode) + " active=" + string(_s.active) + " pending=" + string(_s.pending) + " lastSlot=" + _s.lastSlot + " mouse=" + string(_s.x) + ":" + string(_s.y) + chr(10);
    _out += "--- Current containers ---" + chr(10);
    if (_s.ready && _s.initPhase == "ready" && !_s.scan.passive && !_s.scan.resumeGate) {
        try { _out += MT_ReportSnapshot(_s); } catch (_e) { _out += "Snapshot error: " + string(_e) + chr(10); }
    } else _out += "Initialization incomplete; native inventory not queried" + chr(10);
    _out += "--- Native anchor coordinates ---" + chr(10);
    for (var _i = 0; _i < min(160, array_length(_s.anchors)); _i++) _out += string(_i) + ": " + string(_s.anchors[_i].x) + "," + string(_s.anchors[_i].y) + chr(10);
    _out += "Move sound requests=" + string(_s.soundRequests) + " errors=" + string(_s.soundErrors) + chr(10);
    _out += "Runtime scanner passive=" + string(_s.scan.passive) + " saved=" + string(_s.scan.count) + " chars=" + string(_s.scan.bytes) + " error=" + _s.scan.error + chr(10);
    if (_copy && _s.scan.lastSnapshot != "") _out += _s.scan.lastSnapshot + chr(10);
    _out += "--- Trace ---" + chr(10);
    for (var _i = 0; _i < array_length(_s.report); _i++) _out += _s.report[_i] + chr(10);
    MT_DiagExport(_s, _out, _copy);
}

function MT_SettingsBody(_s) {
    var _exists = file_exists("MouseTweaks.ini");
    ini_open("MouseTweaks.ini");
    _s.iniOpened = true;
    if (_exists) {
        _s.settings.shift = ini_read_real("MouseTweaks", "ShiftDrag", 1) != 0;
        _s.settings.matching = ini_read_real("MouseTweaks", "MatchingShiftDrag", 1) != 0;
        _s.settings.collect = ini_read_real("MouseTweaks", "Collect", 1) != 0;
        _s.settings.spread = ini_read_real("MouseTweaks", "EvenSpread", 1) != 0;
        _s.settings.right = ini_read_real("MouseTweaks", "RightDrag", 1) != 0;
        _s.settings.wheel = ini_read_real("MouseTweaks", "Wheel", 1) != 0;
        _s.settings.reverse = ini_read_real("MouseTweaks", "ReverseWheel", 0) != 0;
        _s.settings.reverseSearch = ini_read_real("MouseTweaks", "ReverseSearch", 1) != 0;
    } else {
        ini_write_real("MouseTweaks", "ShiftDrag", 1);
        ini_write_real("MouseTweaks", "MatchingShiftDrag", 1);
        ini_write_real("MouseTweaks", "Collect", 1);
        ini_write_real("MouseTweaks", "EvenSpread", 1);
        ini_write_real("MouseTweaks", "RightDrag", 1);
        ini_write_real("MouseTweaks", "Wheel", 1);
        ini_write_real("MouseTweaks", "ReverseWheel", 0);
        ini_write_real("MouseTweaks", "ReverseSearch", 1);
    }
    ini_close();
    _s.iniOpened = false;
}

function MT_CloseSettings(_s) {
    if (!_s.iniOpened) return;
    _s.iniOpened = false;
    try {
        ini_close();
    } catch (_e) {
        MT_Log(_s, "Could not close settings: " + string(_e));
    }
}

function MT_LoadSettings(_s) {
    try {
        MT_SettingsBody(_s);
    } catch (_e) {
        MT_CloseSettings(_s);
        MT_Log(_s, "Settings unavailable; defaults used: " + string(_e));
    }
}

function MT_Setup(_s) {
    _s.ready = false;
    if (asset_get_index("gui_chest_view_full") < 0) {
        MT_Stop(_s, "Unsupported inventory API: Seas of Fortune required");
        return;
    }
    _s.moveFn = MT_Native("container_item_move");
    _s.soundFn = MT_Native("sound");
    _s.positionFn = MT_Native("container_item_move_position");
    _s.pickupFn = MT_Native("container_item_pickup");
    _s.dropFn = MT_Native("container_item_drop_one");
    _s.hoverContainerFn = undefined;
    MT_DiagRecord(_s, "unbound-symbol", "container_get_global_hover_container index=" + string(asset_get_index("container_get_global_hover_container")), false);
    _s.hoverIFn = undefined;
    MT_DiagRecord(_s, "unbound-symbol", "container_get_cell_hover_i index=" + string(asset_get_index("container_get_cell_hover_i")), false);
    _s.hoverJFn = undefined;
    MT_DiagRecord(_s, "unbound-symbol", "container_get_cell_hover_j index=" + string(asset_get_index("container_get_cell_hover_j")), false);
    _s.inContainerFn = undefined;
    MT_DiagRecord(_s, "unbound-symbol", "container_mouse_in_container index=" + string(asset_get_index("container_mouse_in_container")), false);
    _s.chestFn = MT_Native("chest_get_open");
    _s.openFn = MT_Native("container_get_open");
    _s.pickedFn = MT_Native("container_get_global_picked_item");
    _s.connectedFn = MT_Native("net_is_connected");
    _s.gamepadFn = MT_Native("input_gamepad_is_any_connected");
    _s.navFn = undefined;
    MT_DiagRecord(_s, "unbound-symbol", "get_gamepad index=" + string(asset_get_index("get_gamepad")), false);
    _s.widthFn = MT_Native("container_get_grid_width");
    _s.heightFn = MT_Native("container_get_grid_height");
    _s.coinFn = MT_Native("item_is_coin");
    _s.forbiddenIdsFn = MT_Native("container_get_forbidden_item_ids");
    _s.forbiddenTypesFn = MT_Native("container_get_forbidden_item_types");
    _s.bankObject = asset_get_index("objGUIBank");
    _s.storageObject = asset_get_index("objGUINPCStorageController");
    _s.backpackObject = asset_get_index("objGUIBackpack");
    _s.interactableFn = MT_Native("container_get_interactable");
    _s.npcObject = asset_get_index("objGUINPCController");
    var _specs = [["objGUICube", ["container"]], ["objGUIReforgeController", ["container"]], ["objGUIEnchant", ["container", "container2"]], ["objGUIItemEnchant", ["container"]], ["objGUIRecyclerController", ["container"]], ["objGUIRecycler", ["container"]], ["objGUIFuelRecyclerController", ["container"]], ["objGUINPCGiftController", ["container"]], ["objGUIGuideController", ["container"]], ["objGUIMapChartController", ["container"]], ["objGUIShipNavigationController", ["container"]], ["objCookingMinigameController", ["ingredient1", "ingredient2", "spicesContainer"]]];
    _s.specialSpecs = [];
    for (var _k = 0; _k < array_length(_specs); _k++) {
        var _spec = _specs[_k];
        var _obj = asset_get_index(_spec[0]);
        if (_obj >= 0) array_push(_s.specialSpecs, {obj: _obj, fields: _spec[1]});
    }
    var _names = ["objGUIMenuController", "objGUITextInput", "objGUINPCController", "objGUIShopController", "objGUIReforgeController", "objGUIRecyclerController", "objGUIRecycler", "objGUIFuelRecyclerController", "objGUIEnchant", "objGUIItemEnchant", "objGUINPCGiftController", "objGUIGuideController", "objCookingMinigameController", "objFishingMinigameController", "objGUICodexController", "objGUIMapChartController", "objGUIShipNavigationController", "objGUICube", "objGUICubeRecipe", "objGUICommunityController", "objGUICommunityController_1", "objGUICodexController_Old", "objGUI", "objGUIEndlessContainer", "objGUIContract", "objGUIMirror", "objGUIBardBuffs", "objGUICompletionList", "objGUIStructureCreator"];
    _s.modalObjects = [];
    for (var _i = 0; _i < array_length(_names); _i++) {
        var _id = asset_get_index(_names[_i]);
        if (_id >= 0) array_push(_s.modalObjects, _id);
    }
    if (is_undefined(_s.moveFn) || is_undefined(_s.positionFn) || is_undefined(_s.pickupFn) || is_undefined(_s.dropFn) || is_undefined(_s.connectedFn) || is_undefined(_s.chestFn) || is_undefined(_s.openFn) || is_undefined(_s.pickedFn) || is_undefined(_s.widthFn) || is_undefined(_s.heightFn) || is_undefined(_s.forbiddenIdsFn) || is_undefined(_s.forbiddenTypesFn)) {
        MT_Stop(_s, "Required native function unavailable");
        return;
    }
    MT_Log(_s, "Native move/position/pickup/drop/hover=" + string(!is_undefined(_s.moveFn)) + "/" + string(!is_undefined(_s.positionFn)) + "/" + string(!is_undefined(_s.pickupFn)) + "/" + string(!is_undefined(_s.dropFn)) + "/" + string(!is_undefined(_s.hoverContainerFn)));
    _s.ready = true;
    _s.status = "Ready";
    MT_Log(_s, "Unsafe native hover and anchor hooks disabled");
    MT_Log(_s, "Target=Seas of Fortune Backpack=" + string(_s.backpackObject >= 0));
    MT_Log(_s, "Bank=" + string(!is_undefined(_s.coinFn) && _s.bankObject >= 0) + " Storage=" + string(_s.storageObject >= 0) + " Restrictions=" + string(!is_undefined(_s.forbiddenIdsFn) && !is_undefined(_s.forbiddenTypesFn)));
}

function MT_ObserveContainerFields(_s) {
    if (!_s.diag.enabled) return;
    var _c = MT_Global("__CONTAINER__HOVER_CONTAINER");
    var _out = "hover=" + string(_c);
    if (MT_Map(_c) && (_c == _s.inventory || _c == _s.chest || _c == _s.equipment)) {
        var _keys = [0, 1, 3, 4, 7, 8, 9, 10, 19, 45, 46];
        for (var _i = 0; _i < array_length(_keys); _i++) {
            var _k = _keys[_i];
            if (ds_map_exists(_c, _k)) _out += " k" + string(_k) + "=" + string(ds_map_find_value(_c, _k));
        }
    }
    MT_DiagRecord(_s, "native-container-fields", _out, true);
}

function MT_UpdateBody(_s) {
    var _gui = instance_find(objGUIIngameController, 0);
    if (!instance_exists(_gui)) {
        MT_Reset(_s);
        _s.hover = undefined;
        return;
    }
    var _probe = _s.renderer;
    if (!instance_exists(_probe)) {
        MT_Reset(_s);
        return;
    }
    _s.guiDepth = _gui.depth;
    var _preDepth = _gui.depth + 1;
    var _depth = _gui.depth - 1;
    var _bank = MT_Controller(_s.bankObject);
    var _storage = MT_Controller(_s.storageObject);
    if (instance_exists(_bank)) { _depth = min(_depth, _bank.depth - 1); _preDepth = max(_preDepth, _bank.depth + 1); }
    if (instance_exists(_storage)) { _depth = min(_depth, _storage.depth - 1); _preDepth = max(_preDepth, _storage.depth + 1); }
    var _backpack = MT_Controller(_s.backpackObject);
    if (instance_exists(_backpack)) { _depth = min(_depth, _backpack.depth - 1); _preDepth = max(_preDepth, _backpack.depth + 1); }
    for (var _k = 0; _k < array_length(_s.specialSpecs); _k++) {
        var _spec = _s.specialSpecs[_k];
        var _ctrl = MT_Controller(_spec.obj);
        if (instance_exists(_ctrl)) { _depth = min(_depth, _ctrl.depth - 1); _preDepth = max(_preDepth, _ctrl.depth + 1); }
    }
    if (_depth < -16000) {
        MT_Stop(_s, "No valid GUI drawing depth");
        return;
    }
    if (instance_exists(_s.preRenderer)) _s.preRenderer.depth = _preDepth;
    if (_probe.depth != _depth) _probe.depth = _depth;
    _s.instanceDepth = _probe.depth;
    var _left = mouse_check_button(mb_left);
    var _right = mouse_check_button(mb_right);
    var _pressed = _left && !_s.left;
    var _rightPressed = _right && !_s.right;
    _s.left = _left;
    _s.right = _right;
    var _net = _s.connectedFn;
    var _context = "";
    if (!window_has_focus()) _context = "Window inactive";
    else if (is_undefined(_net) || _net()) _context = "Singleplayer only";
    else if (!MT_Pair(_s)) _context = "No supported open container pair";
    else if (MT_Modal(_s)) _context = "Other interface open";
    if (_context != _s.lastContext) {
        MT_Log(_s, "Context: " + (_context == "" ? "inventory active" : _context));
        _s.lastContext = _context;
    }
    if (_context != "") {
        MT_Reset(_s);
        _s.hover = undefined;
        _s.lastQueue = undefined;
        _s.status = _context;
        return;
    }
    _s.status = "Inventory open";
    if (!MT_CompatGate(_s)) return;
    MT_ObserveContainerFields(_s);
    _s.x = device_mouse_x_to_gui(0);
    _s.y = device_mouse_y_to_gui(0);
    var _held = MT_Cursor(_s);
    _s.diag.cursorText = MT_DiagItem(_s, _held);
    var _shift = keyboard_check(vk_shift);
    var _blocked = keyboard_check(vk_control) || keyboard_check(vk_alt) || (_left && _right);
    var _input = string(_left) + "/" + string(_right) + "/" + string(_shift) + "/" + string(_blocked);
    if (_input != _s.lastInput) {
        _s.lastInput = _input;
        MT_Log(_s, "Input L/R/Shift/Blocked=" + _input + " x=" + string(_s.x) + " y=" + string(_s.y) + " cursor=" + MT_Describe(_held));
    }
    if (!_blocked && _s.mode == 1 && _s.pending && MT_ItemValid(_held) && is_undefined(_s.filter)) {
        if (MT_RecoverFirst(_s)) _held = MT_Cursor(_s);
    }
    if (_blocked) { MT_Reset(_s); return; }
    MT_FirstNativeChanged(_s, _held);
    if (!is_undefined(_s.wheelSlot)) {
        var _ws = _s.wheelSlot;
        var _wd = _s.wheelDirection;
        _s.wheelSlot = undefined;
        _s.wheelDirection = 0;
        if (!_left && !_right && !_shift && !_blocked && MT_SlotLive(_s, _ws) && MT_At(_ws) == _ws.item) MT_RunWheel(_s, _ws, _wd);
        if (_s.stopped) return;
    }
    if (!is_undefined(_s.firstSlot)) {
        var _first = _s.firstSlot;
        _s.firstSlot = undefined;
        MT_Execute(_s, _first);
        if (_s.stopped || _s.opFailed) return;
    }
    if (_s.mode == 5 && !_left && !_right) {
        MT_SpreadCommit(_s);
        MT_Reset(_s);
        return;
    }
    if ((_s.mode == 1 || _s.mode == 2 || _s.mode == 3) && !_left && !_right && !is_undefined(_s.queuedSlot)) {
        var _last = _s.queuedSlot;
        _s.queuedSlot = undefined;
        MT_Execute(_s, _last);
    }
    if (_pressed || _rightPressed) {
        MT_Reset(_s);
        _s.pressX = _s.x;
        _s.pressY = _s.y;
        _s.pressFrame = _s.frame;
        if (_pressed && _shift && ((MT_Empty(_held) && _s.settings.shift) || (MT_ItemValid(_held) && _s.settings.matching))) {
            _s.mode = 1;
            if (MT_ItemValid(_held)) {
                _s.filter = _held;
            }
            if (MT_Empty(_held)) _s.snapshot = MT_Snapshot(_s);
        } else if (_pressed && !_shift && _s.settings.collect && MT_Empty(_held)) {
            _s.mode = 2;
            _s.pendingCollect = true;
        } else if (_pressed && !_shift && _s.settings.spread && MT_Movable(_held)) {
            MT_DiagRecord(_s, "spread-disabled", "no verified slot geometry; native click unchanged", false);
        } else if (_rightPressed && !_shift && _s.settings.right && MT_ItemValid(_held)) {
            _s.mode = 3;
            _s.filter = _held;
        }
        if (_s.mode == 0) return;
        _s.gestures[_s.mode] += 1;
        MT_Log(_s, "Gesture " + string(_s.mode) + " cursorQty=" + string(MT_Quantity(_held)) + " filtered=" + string(!is_undefined(_s.filter)));
        MT_DiagRecord(_s, "gesture-start", "mode=" + string(_s.mode), false);
        var _h = _s.hover;
        _s.pending = true;
        if (_s.mode == 5 || _s.mode == 3 || (_s.mode == 1 && !is_undefined(_s.filter))) return;
        if (!is_undefined(_h) && _h.frame == _s.frame - 1 && abs(_h.x - _s.x) <= 1 && abs(_h.y - _s.y) <= 1) {
            _s.active = true;
            _s.lastSlot = MT_SlotKey(_h.slot);
            _s.lastHoverX = _s.x;
            _s.lastHoverY = _s.y;
            var _nativeOnly = _s.route != "inventory" && _s.route != "special" && _h.slot.c != _s.equipment && !MT_SpecialLive(_s, _h.slot.c) && !MT_Favorite(_h.slot.item) && is_undefined(_s.filter);
            if (_s.mode != 1 || _nativeOnly) _s.pending = false;
        }
        return;
    }
    if (!_left && !_right) {
        MT_Reset(_s);
        if (_s.settings.wheel) {
            _s.wheelTransfer = !_shift && MT_Empty(_held);
            _s.wheel = _s.rawWheel;
            if (_s.wheel != 0) {
                _s.gestures[4] += 1;
                var _wheelHover = MT_PressSlot(_s, _s.x, _s.y);
                if (!is_undefined(_wheelHover)) {
                    if (MT_ClaimWheel(_s, _wheelHover)) {
                        _s.wheelCandidate = _wheelHover;
                        _s.wheelX = _s.x;
                        _s.wheelY = _s.y;
                    }
                }
                MT_Log(_s, "Wheel input=" + string(_s.wheel) + " x=" + string(_s.x) + " y=" + string(_s.y));
            }
        } else _s.wheel = 0;
        return;
    }
    _s.wheel = 0;
    if (_s.mode == 5) {
        if (!_left || _shift || _held != _s.filter || MT_Quantity(_held) != _s.spreadQty) MT_Reset(_s);
        return;
    }
    if (_s.mode == 2 && _left && _shift && _s.settings.matching && MT_ItemValid(_held)) {
        _s.mode = 1;
        _s.filter = _held;
        _s.queuedSlot = undefined;
    } else if (_s.mode == 1 && _left && !_shift && _s.settings.collect && !is_undefined(_s.filter) && MT_ItemValid(_held)) {
        _s.mode = 2;
        _s.filter = undefined;
        _s.queuedSlot = undefined;
    }
    if ((_s.mode == 1 && (!_left || !_shift)) || (_s.mode == 2 && (!_left || _shift)) || (_s.mode == 3 && (!_right || _shift))) { MT_Reset(_s); return; }
    if (_s.mode == 1 && MT_ItemValid(_held) && is_undefined(_s.filter)) {
        if (!MT_RecoverFirst(_s)) { MT_Reset(_s); return; }
    }
    if (_s.mode == 1 && !is_undefined(_s.filter) && (!MT_ItemValid(_held) || !MT_SameStack(_s.filter, _held))) { MT_Reset(_s); return; }
    if (_s.mode == 2 && !MT_ItemValid(_held)) {
        if (_s.pendingCollect && _s.frame <= _s.pressFrame + 2) return;
        MT_Reset(_s); return;
    }
    if (_s.mode == 3 && (!MT_ItemValid(_held) || !MT_SameStack(_s.filter, _held))) { MT_Reset(_s); return; }
    if (_s.active && !is_undefined(_s.queuedSlot)) {
        var _queued = _s.queuedSlot;
        _s.queuedSlot = undefined;
        MT_Execute(_s, _queued);
    }
}

function MT_BootTrace(_s, _message) {
    MT_Log(_s, "Init: " + _message);
    var _line = "[Mouse Tweaks 1.0.10] " + _message;
    var _file = -1;
    try {
        show_debug_message(_line);
        if (_s.startupLog) _file = file_text_open_append("MouseTweaks-startup.log");
        else _file = file_text_open_write("MouseTweaks-startup.log");
        if (is_numeric(_file) && _file >= 0) {
            file_text_write_string(_file, _line);
            file_text_writeln(_file);
            file_text_close(_file);
            _file = -1;
            _s.startupLog = true;
        }
    } catch (_e) {
        if (is_numeric(_file) && _file >= 0) MT_CloseTrace(_file);
    }
}

function MT_CloseTrace(_file) {
    try { file_text_close(_file); } catch (_e) { return; }
}

function MT_FindRenderer() {
    var _obj = ModInstance.Find("MouseTweaks");
    if (is_undefined(_obj) || !ModInstance.Exists(_obj) || !instance_exists(_obj)) return noone;
    return _obj;
}

function MT_FindPreRenderer() {
    var _obj = noone;
    try { _obj = ModInstance.Find("MouseTweaks.PreDraw"); } catch (_e) { return noone; }
    if (is_undefined(_obj) || !ModInstance.Exists(_obj) || !instance_exists(_obj)) return noone;
    return _obj;
}

function MT_EnsurePreRenderer(_s) {
    if (instance_exists(_s.preRenderer)) return;
    _s.preRenderer = MT_FindPreRenderer();
    if (instance_exists(_s.preRenderer) || _s.preRequested) return;
    _s.preRequested = true;
    try {
        ModInstance.Create("MouseTweaks.PreDraw", undefined, undefined, undefined, "MT_PreRender", undefined);
        _s.preRenderer = MT_FindPreRenderer();
        MT_Log(_s, "Pre-GUI renderer=" + string(_s.preRenderer));
    } catch (_e) { MT_Log(_s, "Pre-GUI renderer unavailable: " + string(_e)); }
}

function MT_PreRender() {
    MT_ScanHover(MT_State(), "renderer-pre");
    MT_OnDrawEnd();
}

function MT_EnsureReady(_s) {
    if (_s.stopped) return false;
    if (!instance_exists(objGUIIngameController)) {
        if (_s.initPhase != "waiting-world") {
            MT_Reset(_s);
            _s.hover = undefined;
            _s.lastQueue = undefined;
            _s.initPhase = "waiting-world";
            _s.status = "Waiting for game world";
            MT_BootTrace(_s, "Waiting for game world");
        }
        _s.renderer = noone;
        _s.rendererRequested = false;
        _s.preRenderer = noone;
        _s.preRequested = false;
        return false;
    }
    if (!_s.ready) {
        _s.initAttempts += 1;
        _s.initPhase = "native-api";
        MT_BootTrace(_s, "Resolving native functions");
        MT_Setup(_s);
        if (!_s.ready || _s.stopped) {
            MT_BootTrace(_s, _s.status);
            return false;
        }
        _s.initPhase = "settings";
        MT_BootTrace(_s, "Loading settings");
        MT_LoadSettings(_s);
    }
    if (!instance_exists(_s.renderer)) {
        _s.renderer = MT_FindRenderer();
        if (!instance_exists(_s.renderer)) {
            if (!_s.rendererRequested) {
                _s.initPhase = "renderer";
                _s.status = "Creating GUI instance";
                _s.rendererRequested = true;
                _s.rendererFrame = _s.frame;
                MT_BootTrace(_s, "Creating GUI instance");
                ModInstance.Create("MouseTweaks", undefined, undefined, undefined, "MT_Draw", undefined);
                _s.renderer = MT_FindRenderer();
            }
            if (!instance_exists(_s.renderer)) {
                if (_s.frame - _s.rendererFrame > 120) {
                    MT_Stop(_s, "GUI instance not created");
                    MT_BootTrace(_s, _s.status);
                }
                return false;
            }
        }
    }
    _s.rendererRequested = false;
    MT_EnsurePreRenderer(_s);
    if (_s.initPhase != "ready") {
        _s.initPhase = "ready";
        _s.status = "Ready";
        MT_BootTrace(_s, "Ready; renderer=" + string(_s.renderer));
        _s.diag.checkpointPending = true;
    }
    return true;
}

function MT_UpdateFrame(_s) {
    MT_EndAnchors(_s);
    _s.updateCount += 1;
    _s.frame += 1;
    MT_CaptureWheel(_s);
    MT_ScanHover(_s, "update-entry");
    if (_s.updateCount == 1) MT_BootTrace(_s, "First update; loadEvents=" + string(_s.loadEvents));
    if (keyboard_check_pressed(vk_f10)) MT_ScanToggle(_s);
    if (keyboard_check_pressed(vk_f9)) {
        if (instance_exists(objGUIIngameController)) MT_ScanCapture(_s, "F9-full", true, true);
        else MT_Log(_s, "Runtime scan: enter a world first");
    }
    if (keyboard_check_pressed(vk_f6)) {
        if (_s.diag.enabled) {
            if (!_s.scan.passive && !_s.scan.resumeGate) MT_DiagSnapshot(_s, "capture-paused");
            _s.diag.enabled = false;
            MT_Report(_s, false);
        } else {
            _s.diag.enabled = true;
            _s.diag.last = {};
            if (!_s.scan.passive && !_s.scan.resumeGate) MT_DiagSnapshot(_s, "capture-resumed");
        }
    }
    if (keyboard_check_pressed(vk_f7)) {
        _s.mark += 1;
        MT_Log(_s, "Test marker " + string(_s.mark));
        if (_s.scan.catalogWritten && instance_exists(objGUIIngameController)) MT_ScanCapture(_s, "marker " + string(_s.mark), false, false);
        if (!_s.scan.passive && !_s.scan.resumeGate) MT_DiagSnapshot(_s, "marker " + string(_s.mark));
        MT_Report(_s, false);
    }
    if (keyboard_check_pressed(vk_f8)) {
        if (_s.scan.catalogWritten && instance_exists(objGUIIngameController)) MT_ScanCapture(_s, "F8-export", false, false);
        if (!_s.scan.passive && !_s.scan.resumeGate) MT_DiagSnapshot(_s, "export");
        MT_Report(_s);
    }
    if (_s.scan.passive) {
        _s.status = "Runtime scan: native-only";
        MT_ScanAuto(_s);
        if (_s.scan.catalogWritten) MT_ScanEnsureObservers(_s);
        return;
    }
    if (_s.scan.resumeGate) {
        if (mouse_check_button(mb_left) || mouse_check_button(mb_right) || keyboard_check(vk_shift)) return;
        _s.scan.resumeGate = false;
        _s.left = false;
        _s.right = false;
        return;
    }
    if (!MT_EnsureReady(_s)) return;
    MT_CompatSettings(_s);
    if (_s.wheelOwnedFrame == _s.frame - 1) {
        var _selected = MT_HotbarSelection();
        if (_s.wheelSelected != _selected) MT_Log(_s, "Hotbar changed during wheel " + _s.wheelSelected + " -> " + _selected);
        else MT_Log(_s, "Hotbar unchanged during wheel " + _selected);
    }
    MT_UpdateBody(_s);
    MT_ScanAuto(_s);
}

function MT_Update() {
    var _s = MT_State();
    try {
        MT_UpdateFrame(_s);
        MT_ScanHover(_s, "update-exit");
        MT_DiagSample(_s, "update-exit");
        if (_s.diag.checkpointPending) {
            _s.diag.checkpointPending = false;
            MT_DiagFlush(_s, true);
        }
        MT_DiagFlush(_s, false);
    } catch (_e) {
        if (_s.initPhase != "ready") {
            MT_Stop(_s, "Initialization failed at " + _s.initPhase + ": " + string(_e));
            MT_BootTrace(_s, _s.status);
        } else MT_EventFault(_s, "update", string(_e));
    }
}

function MT_DrawBody(_s) {
    var _slot = MT_ResolveSlot(_s);
    if (_s.diag.enabled) MT_DiagRecord(_s, "resolved-slot", MT_DiagSlot(_s, _slot), true);
    var _x = device_mouse_x_to_gui(0);
    var _y = device_mouse_y_to_gui(0);
    _s.hover = is_undefined(_slot) ? undefined : {slot: _slot, frame: _s.frame, x: _x, y: _y};
    var _hoverKey = is_undefined(_slot) ? "none" : MT_SlotKey(_slot);
    if (_hoverKey != _s.lastHoverKey && (_s.mode != 0 || _s.wheel != 0)) {
        MT_Log(_s, "Hover " + _hoverKey + " mode=" + string(_s.mode) + " x=" + string(_x) + " y=" + string(_y));
    }
    _s.lastHoverKey = _hoverKey;
    if (_s.mode == 5) {
        if (_s.spreadCaptured && mouse_check_button(mb_left)) MT_SpreadSelect(_s, _slot);
        MT_SpreadPreview(_s);
        return;
    }
    if (_s.wheel != 0) {
        var _direction = _s.wheel;
        _slot = MT_WheelTarget(_s, _slot, _x, _y);
        _s.wheelCandidate = undefined;
        if (!is_undefined(_slot) && MT_ClaimWheel(_s, _slot)) {
            if (_s.wheelTransfer) {
                _s.wheelSlot = _slot;
                _s.wheelDirection = _direction;
                _s.wheelX = _x;
                _s.wheelY = _y;
            } else MT_Reason(_s, "wheel-claimed-no-transfer-cursor-or-modifier");
        } else { _s.wheelMisses += 1; MT_Reason(_s, "wheel-no-slot"); }
        _s.wheel = 0;
        return;
    }
    if (_s.mode == 0) return;
    if (_s.mode == 1 && _s.captured) {
        _s.captured = false;
        _s.pending = false;
        if (!is_undefined(_slot) && MT_SlotKey(_slot) == _s.captureKey && MT_ItemValid(_slot.item)) {
            _s.firstSlot = _slot;
            _s.lastSlot = MT_SlotKey(_slot);
            _s.lastHoverX = _x;
            _s.lastHoverY = _y;
            _s.active = true;
        } else MT_Reset(_s);
        return;
    }
    if (_s.mode == 1 && _s.pending && MT_ItemValid(MT_Cursor(_s)) && is_undefined(_s.filter)) {
        return;
    }
    if (_s.mode == 1 && _s.pending && _s.pressFrame == _s.frame && !is_undefined(_slot) && (_s.route == "inventory" || _s.route == "special" || _slot.c == _s.equipment || MT_SpecialLive(_s, _slot.c))) {
        _s.pending = false;
        _s.active = true;
        _s.lastSlot = MT_SlotKey(_slot);
        _s.lastHoverX = _x;
        _s.lastHoverY = _y;
        _s.firstSlot = _slot;
        return;
    }
    if (_s.mode == 2 && _s.pendingCollect) {
        if (MT_ItemValid(MT_Cursor(_s))) { _s.pendingCollect = false; _s.active = true; _s.pending = false; if (!is_undefined(_slot)) _s.lastSlot = MT_SlotKey(_slot); }
        return;
    }
    if (_s.mode == 2 && !mouse_check_button(mb_left)) return;
    if (_s.mode == 3 && !mouse_check_button(mb_right)) return;
    MT_Observe(_s, _slot, _x, _y);
}

function MT_Draw() {
    var _s = MT_State();
    MT_ScanHover(_s, "renderer-post");
    if (_s.scan.passive || _s.scan.resumeGate) return;
    MT_EndAnchors(_s);
    _s.drawCount += 1;
    if (!_s.ready || _s.stopped || _s.currentFrame == _s.frame || _s.status != "Inventory open" || !window_has_focus()) { MT_DiagRecord(_s, "draw-skipped", "ready=" + string(_s.ready) + " stopped=" + string(_s.stopped) + " sameFrame=" + string(_s.currentFrame == _s.frame) + " status=" + _s.status, true); return; }
    _s.currentFrame = _s.frame;
    try {
        if (!MT_CompatGate(_s)) return;
        MT_DiagRecord(_s, "draw-enter", "mode=" + string(_s.mode), true);
        MT_DrawBody(_s);
        MT_DiagRecord(_s, "draw-exit", "mode=" + string(_s.mode), true);
    } catch (_e) {
        MT_EventFault(_s, "draw", string(_e));
    }
}

function MT_OnLoad() {
    var _s = MT_State();
    _s.loadEvents += 1;
    MT_BootTrace(_s, "OnModLoad " + string(_s.loadEvents));
}

OnModLoad(function() { MT_OnLoad(); });

function MT_OnWorldEnd() {
    var _s = MT_State();
    MT_EndAnchors(_s);
    _s.grids = [];
    _s.gridFrame = -1;
    _s.worldEvents += 1;
    MT_BootTrace(_s, "World generation ended " + string(_s.worldEvents));
    _s.renderer = noone;
    _s.rendererRequested = false;
    _s.preRenderer = noone;
    _s.preRequested = false;
    _s.preFrame = -1;
    _s.initPhase = "waiting-world";
    _s.status = "Waiting for game world";
    _s.compatOwner = "";
    _s.compatHeld = false;
    MT_Reset(_s);
    _s.hover = undefined;
    _s.lastQueue = undefined;
    _s.inventory = undefined;
    _s.equipment = undefined;
    _s.special = [];
    _s.specialController = noone;
    _s.verifiedHover = [];
        _s.gridKnown = [];
        _s.grids = [];
    _s.wheelOwnedFrame = -1;
    _s.chest = undefined;
    _s.route = "";
    _s.controller = noone;
    _s.backpackItem = undefined;
    _s.left = false;
    _s.right = false;
    _s.wheel = 0;
}

OnWorldGenerationEnd(function() { MT_OnWorldEnd(); });

OnModUpdate(function() {
    MT_Update();
});

function MT_OnDrawEnd() {
    try { MT_DiagRecord(MT_State(), "pre-enter", "mode=" + string(MT_State().mode) + " wheel=" + string(MT_State().wheel), true); MT_PreDraw(); MT_DiagRecord(MT_State(), "pre-exit", "mode=" + string(MT_State().mode), true); } catch (_e) { MT_EndAnchors(MT_State()); MT_EventFault(MT_State(), "pre-draw", string(_e)); }
}

OnModDrawEnd(function() {
    MT_ScanHover(MT_State(), "mod-draw-end");
    if (!instance_exists(MT_State().preRenderer)) MT_OnDrawEnd();
});
