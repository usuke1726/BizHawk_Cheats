

---@param v int
---@return bool
local function is_maybe_float(v)
    if v == 0 then return false end
    if within(v, 0x03e000000, 0x3fffffff) then return true end
    if within(v, 0xBB000000, 0xC0000000) then return true end
    return false
end

---@param begin int
---@param iend int
---@param is_float? fun(v: int, addr: int): bool?
---@return table<int, number> vs
local function find_float(begin, iend, is_float)
    begin = begin & 0xfffffffc
    iend = iend | 3
    is_float = is_float or is_maybe_float
    local vs = {}
    for addr = begin, iend, 4 do
        local v = r32(addr)
        if is_float(v, addr) then
            vs[addr] = v
        end
    end
    return vs
end

---@alias FilterFloatFuncType (fun(v: number, addr: int): number?) |"1.5x"|"2x"|"3x"|"4x"|"+0.1"|"+1"|"-0.1"|"-1"

---@type table<string, fun(v: number): number>
local filter_func_presets = {
    ["1.5x"] = function(v) return 1.5*v end,
    ["2x"] = function(v) return 1.5*v end,
    ["3x"] = function(v) return 1.5*v end,
    ["4x"] = function(v) return 1.5*v end,
    ["+0.1"] = function(v) return v+0.1 end,
    ["+1"] = function(v) return v+1 end,
    ["-0.1"] = function(v) return v-0.1 end,
    ["-1"] = function(v) return v-1 end,
}

---@param func FilterFloatFuncType
---@return fun(v: number, addr: int): number?
local function resolve_filter_float_func_type(func)
    if type(func) == "function" then return func end
    local ret = filter_func_presets[func]
    if not ret then
        error("unknown FilterFloatFuncType: " .. tostring(func))
    end
    return ret
end

---@param begin int
---@param iend int
---@param is_float fun(v: int, addr: int): bool?
---@param filter_func FilterFloatFuncType
---@return table<int, number> origs
---@overload fun(begin: int, iend: int, filter_func: FilterFloatFuncType): table<int, number>
local function filter_float(begin, iend, is_float, filter_func)
    begin = begin & 0xfffffffc
    iend = iend | 3
    if not filter_func then
        filter_func = is_float
        is_float = is_maybe_float--[[@as fun(v: int, addr: int): bool?]]
    end
    filter_func = resolve_filter_float_func_type(filter_func)
    local origs = {}
    for addr = begin, iend, 4 do
        local v = r32(addr)
        if is_float(v, addr) then
            v = itof32(v)
            local v2 = filter_func(v, addr)
            if v2 then
                origs[addr] = v
                w32(addr, ftoi32(v2))
            end
        end
    end
    return origs
end

return {
    is_maybe_float = is_maybe_float,
    find_float = find_float,
    filter_float = filter_float,
}
