
local to_char = sjis.to_char
local invalid_char = "_"

---@alias SJisIterSpecialReader fun(addr: integer, first_char_found: boolean): {t: string, len: integer, valid?: boolean, is_char?: boolean}?

---@alias SJisAddrIterObj {valid: boolean, len: int, addr: int, first_addr: int, next: (fun(self: SJisAddrIterObj): string?), it: (fun(self: SJisAddrIterObj): (fun(self: SJisAddrIterObj): string?))}
---@alias SJisArrayIterObj {valid: boolean, len: int, idx: int, next: (fun(self: SJisArrayIterObj): string?), it: (fun(self: SJisArrayIterObj): (fun(self: SJisArrayIterObj): string?))}

---@class SJISReaderOptions
---@field special_reader SJisIterSpecialReader
---@field silent bool
---@field is_char fun(code: integer): boolean
local options = {
    special_reader = function() end,
    silent = false,
    is_char = function(code) return code ~= 0 end,
}

---@param data int[]
---@return SJisArrayIterObj
local function iter_array(data)
    local special_reader = options.special_reader
    local v, c, v2
    ---@param self SJisArrayIterObj
    local next = function(self)
        self.valid = true
        self.len = 1
        local s = special_reader(self.idx, false)
        if s then
            self.idx = self.idx + s.len
            return s.valid and s.t or invalid_char
        end
        v = data[self.idx]
        self.idx = self.idx + 1
        if not v then
            return nil
        end
        c = to_char(v)
        if c then return c end
        v2 = data[self.idx]
        self.idx = self.idx + 1
        if not v2 then
            return nil
        end
        v = (v << 8) | v2
        c = to_char(v)
        self.len = 2
        if c then return c end
        if not options.silent then
            print(string.format("[unknown] %04X", v))
        end
        self.valid = false
        return invalid_char
    end
    ---@param self SJisArrayIterObj
    local it = function(self) return self end
    return setmetatable({
        next = next,
        idx = 1,
        len = 1,
        valid = true,
        it = it,
    }, {
        ---@param obj SJisArrayIterObj
        __call = function(obj)
            return obj:next()
        end
    })
end

---@param addr int
---@param is_ram? bool
---@return SJisAddrIterObj
local function iter_addr(addr, is_ram)
    local special_reader = options.special_reader
    local is_char = options.is_char
    local count = 0
    local first_char_found = false
    local is_first = true
    local _r = is_ram and r8 or r8r
    local v, c, _is_char
    local ending = function()
        is_first = true
        first_char_found = false
        count = 0
        return nil
    end
    ---@param self SJisAddrIterObj
    local next = function(self)
        count = count + 1
        assert(count < 10000, "TOO LONG")
        self.valid = true
        self.len = 1
        if not is_first then
            self.addr = self.addr + 1
        end
        is_first = false
        local s = special_reader(self.addr, first_char_found)
        if s then
            self.valid = s.valid ~= false
            self.len = s.len
            _is_char = s.is_char ~= false
            if _is_char and (not first_char_found) then
                self.first_addr = self.addr
                first_char_found = true
            elseif first_char_found and (not _is_char) then
                return ending()
            end
            self.addr = self.addr + s.len - 1
            return self.valid and s.t or invalid_char
        end
        v = _r(self.addr)
        _is_char = is_char(v)
        if first_char_found and (not _is_char) then
            return ending()
        end
        c = to_char(v)
        if c then
            if (not first_char_found) and _is_char then
                self.first_addr = self.addr
                first_char_found = true
            end
            return c
        end
        self.addr = self.addr + 1
        self.len = 2
        v = (v << 8) | _r(self.addr)
        c = to_char(v)
        _is_char = is_char(v)
        if c then
            if (not first_char_found) and _is_char then
                self.first_addr = self.addr - 1
                first_char_found = true
            end
            return c
        end
        if not options.silent then
            print(string.format("[unknown] %04X", v))
        end
        self.valid = false
        return invalid_char
    end
    ---@param self SJisArrayIterObj
    local it = function(self) return self end
    return setmetatable({
        next = next,
        addr = addr,
        len = 1,
        first_addr = addr,
        valid = true,
        it = it,
    }, {
        ---@param obj SJisAddrIterObj
        __call = function(obj)
            return obj:next()
        end
    })
end

--- 実行例:
--- ```lua
--- local buf = ""
--- local i = 0
--- for char, stat in iter(addr) do
---     buf = buf .. char
---     i = i + stat.len
---     if i >= 16 then
---         print(buf) buf = ""
---         i = i - 16
---     end
--- end
--- ```
--- 
---@param addr int
---@param is_ram? bool
---@return SJisAddrIterObj
---@overload fun(data: int[]): SJisArrayIterObj
local function iter(addr, is_ram)
    if type(addr) == "number" then
        return iter_addr(addr, is_ram)
    else
        return iter_array(addr--[[@as (int[])]])
    end
end

return {
    options = options,
    to_char = to_char,
    iter = iter,
}
