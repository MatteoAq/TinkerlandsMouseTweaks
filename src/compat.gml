function MT_CompatInstance(_name) {
    var _obj = ModInstance.Find(_name);
    if (is_undefined(_obj) || !ModInstance.Exists(_obj)) return noone;
    return _obj;
}

function MT_CompatField(_obj, _key) {
    if (!instance_exists(_obj) || !variable_instance_exists(_obj, _key)) return undefined;
    return variable_instance_get(_obj, _key);
}

function MT_CompatFlag(_obj, _key) {
    return MT_CompatField(_obj, _key) == true;
}

function MT_CompatRect(_rect, _x, _y) {
    if (!is_array(_rect) || array_length(_rect) != 4) return false;
    return _x >= _rect[0] && _x <= _rect[2] && _y >= _rect[1] && _y <= _rect[3];
}

function MT_CompatFunction(_name) {
    var _fn = MT_Global(_name);
    if (is_undefined(_fn) || !is_callable(_fn)) return undefined;
    return _fn;
}

function MT_CompatCall(_fn, _args) {
    if (is_method(_fn)) return method_call(_fn, _args);
    return script_execute_ext(_fn, _args);
}

function MT_CompatEnabled(_key) {
    var _obj = MT_CompatInstance("ModList");
    if (!instance_exists(_obj)) return true;
    var _files = MT_CompatField(_obj, "mlFiles");
    var _enabled = MT_CompatField(_obj, "mlOn");
    var _scan = MT_Global("__ML_SCAN__");
    if (!is_array(_files) || !is_array(_enabled) || !is_struct(_scan) || array_length(_files) != array_length(_enabled)) return true;
    for (var _i = 0; _i < array_length(_files); _i++) {
        if (_enabled[_i] || !variable_struct_exists(_scan, _files[_i])) continue;
        var _entry = variable_struct_get(_scan, _files[_i]);
        if (!is_struct(_entry) || !variable_struct_exists(_entry, "ok") || !_entry.ok || !variable_struct_exists(_entry, "skeys")) continue;
        if (is_array(_entry.skeys) && MT_ListContains(_entry.skeys, _key)) return false;
    }
    return true;
}

function MT_CompatJEI(_s, _x, _y) {
    var _obj = MT_CompatInstance("jei");
    if (!instance_exists(_obj) || !MT_CompatFlag(_obj, "open") || !MT_CompatEnabled("JEI@cs_jei_on_mod_update")) return false;
    if (MT_CompatFlag(_obj, "frameCapture") || MT_CompatFlag(_obj, "shielded") || MT_CompatFlag(_obj, "captureLeft") || MT_CompatFlag(_obj, "captureRight") || MT_CompatFlag(_obj, "searchFocused")) return true;
    var _binding = MT_CompatField(_obj, "binding");
    var _drag = MT_CompatField(_obj, "dragTarget");
    if (!is_undefined(_binding) && _binding != "") return true;
    if (!is_undefined(_drag) && _drag != "") return true;
    if (MT_CompatFlag(_obj, "configOpen") || MT_CompatFlag(_obj, "detailOpen")) return true;
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _scale = min(_gw / 1920, _gh / 1080);
    var _width = 428 * _scale;
    var _fn = MT_CompatFunction("JEI_SidebarWidth");
    if (!is_undefined(_fn)) {
        var _w = MT_CompatCall(_fn, [_scale]);
        if (is_numeric(_w) && _w > 0 && _w <= _gw) _width = _w;
    }
    return _x >= 0 && _x <= _width && _y >= 0 && _y <= _gh;
}

function MT_CompatOrganizer(_s, _x, _y) {
    var _obj = MT_CompatInstance("BO");
    if (!instance_exists(_obj) || !MT_CompatEnabled("telles0808_id5003_bo")) return false;
    if (MT_CompatFlag(_obj, "busy")) return true;
    var _open = MT_CompatField(_obj, "open_chest_container");
    if (MT_Container(_open) && MT_Open(_s, _open)) {
        var _filter = MT_CompatFunction("BO_HoveredFilterIndex");
        if (!is_undefined(_filter)) {
            var _index = MT_CompatCall(_filter, []);
            if (is_numeric(_index) && _index >= 0) return true;
        } else {
            var _index = MT_CompatField(_obj, "hovered_filter_index");
            if (is_numeric(_index) && _index >= 0) return true;
        }
    }
    if (!MT_CompatFlag(_obj, "button_ready")) return false;
    var _geometry = MT_CompatFunction("BO_ButtonGeometry");
    if (is_undefined(_geometry)) return MT_CompatFlag(_obj, "feedback_active");
    var _button = MT_CompatCall(_geometry, []);
    if (!is_struct(_button) || !variable_struct_exists(_button, "x") || !variable_struct_exists(_button, "y") || !variable_struct_exists(_button, "hit_size")) return false;
    var _half = _button.hit_size / 2;
    return abs(_x - _button.x) <= _half && abs(_y - _button.y) <= _half;
}

function MT_CompatNetwork(_s) {
    var _view = MT_Global("__cn_native_view");
    if (!is_struct(_view) || !variable_struct_exists(_view, "slot_ready") || _view.slot_ready != true) return false;
    if (!variable_struct_exists(_view, "failed") || _view.failed || !MT_CompatEnabled("id16051_chest_network_probe")) return false;
    var _anchor = variable_struct_exists(_view, "anchor") ? _view.anchor : undefined;
    if (is_struct(_anchor) && variable_struct_exists(_anchor, "container") && MT_Open(_s, _anchor.container)) return true;
    if (_s.route == "chest" && MT_Open(_s, _s.chest)) return true;
    return false;
}

function MT_CompatReforge(_s, _x, _y) {
    var _id = asset_get_index("objGUIReforgeController");
    if (_id < 0 || !instance_exists(_id)) return false;
    var _obj = MT_CompatInstance("SiRansQoL.TargetReforge");
    if (!instance_exists(_obj) || !MT_CompatEnabled("SiRansQoL@main")) return false;
    if (MT_CompatFlag(_obj, "running") || MT_CompatFlag(_obj, "dragging") || MT_CompatFlag(_obj, "shielded")) return true;
    return MT_CompatRect(MT_CompatField(_obj, "panel"), _x, _y);
}

function MT_CompatOwner(_s) {
    try { if (!MT_CompatEnabled("MouseTweaks@main")) return "ModList"; }
    catch (_e) { MT_Reason(_s, "compat-modlist-read-failed"); }
    try { if (MT_CompatNetwork(_s)) return "Chest Network"; }
    catch (_e) { MT_Reason(_s, "compat-chest-network-read-failed"); return "Chest Network"; }
    var _x = device_mouse_x_to_gui(0);
    var _y = device_mouse_y_to_gui(0);
    try { if (MT_CompatJEI(_s, _x, _y)) return "JEI"; }
    catch (_e) { MT_Reason(_s, "compat-jei-read-failed"); }
    try { if (MT_CompatOrganizer(_s, _x, _y)) return "Better Organizer"; }
    catch (_e) { MT_Reason(_s, "compat-organizer-read-failed"); }
    try { if (MT_CompatReforge(_s, _x, _y)) return "Target Reforge"; }
    catch (_e) { MT_Reason(_s, "compat-reforge-read-failed"); }
    return "";
}

function MT_CompatGate(_s) {
    if (MT_GamepadBlocked(_s)) return false;
    var _owner = MT_CompatOwner(_s);
    if (_owner != "") {
        if (_owner != _s.compatOwner) {
            MT_Log(_s, "Input delegated to " + _owner);
            _s.compatDelegations += 1;
        }
        _s.compatOwner = _owner;
        _s.compatHeld = mouse_check_button(mb_left) || mouse_check_button(mb_right);
    } else if (_s.compatHeld) {
        if (!mouse_check_button(mb_left) && !mouse_check_button(mb_right)) _s.compatHeld = false;
        else _owner = "Previous interface gesture";
    }
    if (_owner != "") {
        MT_Reset(_s);
        _s.hover = undefined;
        _s.lastQueue = undefined;
        _s.status = "Input owned by " + _owner;
        return false;
    }
    if (_s.compatOwner != "") MT_Log(_s, "Input returned from " + _s.compatOwner);
    _s.compatOwner = "";
    return true;
}

function MT_CompatReport() {
    var _jei = MT_CompatInstance("jei");
    var _bo = MT_CompatInstance("BO");
    var _reforge = MT_CompatInstance("SiRansQoL.TargetReforge");
    var _ml = MT_CompatInstance("ModList");
    var _network = MT_Global("__cn_native_view");
    return "Detected JEI=" + string(instance_exists(_jei)) + " BO=" + string(instance_exists(_bo)) + " QoL=" + string(is_struct(MT_Global("__SIRAN_MOD_SETTINGS"))) + " TargetReforge=" + string(instance_exists(_reforge)) + " ChestNetwork=" + string(is_struct(_network)) + " ModList=" + string(instance_exists(_ml));
}

function MT_CompatWrite(_field, _key, _value) {
    var _s = MT_State();
    var _enabled = _value == true;
    try {
        ini_open("MouseTweaks.ini");
        _s.iniOpened = true;
        ini_write_real("MouseTweaks", _key, _enabled ? 1 : 0);
        ini_close();
        _s.iniOpened = false;
        variable_struct_set(_s.settings, _field, _enabled);
        MT_Reset(_s);
        _s.hover = undefined;
        MT_Log(_s, "Settings " + _key + "=" + string(_enabled));
    } catch (_e) {
        MT_CloseSettings(_s);
        MT_Log(_s, "Settings write failed: " + string(_e));
    }
}

function MT_ReadShift() { return MT_State().settings.shift; }
function MT_WriteShift(_v) { MT_CompatWrite("shift", "ShiftDrag", _v); }
function MT_ReadMatching() { return MT_State().settings.matching; }
function MT_WriteMatching(_v) { MT_CompatWrite("matching", "MatchingShiftDrag", _v); }
function MT_ReadCollect() { return MT_State().settings.collect; }
function MT_WriteCollect(_v) { MT_CompatWrite("collect", "Collect", _v); }
function MT_ReadSpread() { return MT_State().settings.spread; }
function MT_WriteSpread(_v) { MT_CompatWrite("spread", "EvenSpread", _v); }
function MT_ReadRight() { return MT_State().settings.right; }
function MT_WriteRight(_v) { MT_CompatWrite("right", "RightDrag", _v); }
function MT_ReadWheel() { return MT_State().settings.wheel; }
function MT_WriteWheel(_v) { MT_CompatWrite("wheel", "Wheel", _v); }
function MT_ReadReverse() { return MT_State().settings.reverse; }
function MT_WriteReverse(_v) { MT_CompatWrite("reverse", "ReverseWheel", _v); }
function MT_ReadSearch() { return MT_State().settings.reverseSearch; }
function MT_WriteSearch(_v) { MT_CompatWrite("reverseSearch", "ReverseSearch", _v); }

function MT_CompatOption(_id, _name, _description, _read, _write) {
    return {id: _id, name: [_name, _name, _name], description: [_description, _description, _description], read: _read, write: _write};
}

function MT_CompatRegisterSettings(_s) {
    var _api = MT_Global("__SIRAN_MOD_SETTINGS");
    if (!is_struct(_api) || !variable_struct_exists(_api, "version") || _api.version != 1 || !variable_struct_exists(_api, "register")) return;
    if (!MT_CompatEnabled("SiRansQoL@main") || _s.compatSettingsApi == _api) return;
    _s.compatSettingsApi = _api;
    var _options = [
        MT_CompatOption("shift", "Shift drag", "Transfer stacks between inventories.", MT_ReadShift, MT_WriteShift),
        MT_CompatOption("matching", "Matching shift drag", "Transfer matching items while carrying a stack.", MT_ReadMatching, MT_WriteMatching),
        MT_CompatOption("collect", "Left drag", "Collect matching stacks on the cursor.", MT_ReadCollect, MT_WriteCollect),
        MT_CompatOption("spread", "Even distribution", "Divide the carried stack among selected slots.", MT_ReadSpread, MT_WriteSpread),
        MT_CompatOption("right", "Right drag", "Place one item in each compatible slot.", MT_ReadRight, MT_WriteRight),
        MT_CompatOption("wheel", "Wheel transfer", "Move one item with the mouse wheel.", MT_ReadWheel, MT_WriteWheel),
        MT_CompatOption("reverse", "Reverse wheel", "Reverse push and pull directions.", MT_ReadReverse, MT_WriteReverse),
        MT_CompatOption("search", "Reverse search order", "Pull from the last matching stack first.", MT_ReadSearch, MT_WriteSearch)
    ];
    var _provider = {id: "mousetweaks.settings", name: ["Mouse Tweaks", "Mouse Tweaks", "Mouse Tweaks"], options: _options};
    _s.compatSettings = _api.register(_provider) == true;
    MT_Log(_s, "QoL settings registration=" + string(_s.compatSettings));
}

function MT_CompatSettings(_s) {
    try { MT_CompatRegisterSettings(_s); }
    catch (_e) { MT_Log(_s, "QoL settings registration failed: " + string(_e)); }
}
