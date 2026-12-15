
local output_path_env = "BizHawk_UOutputPath"

local output_path_cache = nil

---`_out`フォルダ上のファイルのパスを取得する
---@param filename string
---@return string
local function output(filename)
    output_path_cache = output_path_cache or os.getenv(output_path_env)
    if output_path_cache == nil then
        error("FAILED TO GET OutputPath Env")
    end
    return output_path_cache .. "/" .. filename
end

---@class Writer
---@field write fun(self: Writer, s: string, ...)
---@field writeraw fun(self: Writer, s: string)
---@field wl fun(self: Writer, s: string, ...)
---@field close fun(self: Writer)
---@field flush fun(self: Writer)
---@field protected depth int
local WriterObj = {}

---@package
function WriterObj:incr_depth()
    if self.depth > 0 then
        self.depth = self.depth + 1
    end
    return self
end
function WriterObj:release()
    if self.depth <= 0 then return end
    self.depth = self.depth - 1
    if self.depth == 0 then
        self:close()
    end
end

---何も出力しないWriterを用意する。
---@return Writer
local function dummy_writer()
    return setmetatable({
        write = function(self, s) end,
        writeraw = function(self, s) end,
        wl = function(self, s) end,
        close = function(self) end,
        flush = function(self) end,
        depth = 0,
    }, {__index = WriterObj})
end

---@alias WriterQuery string | boolean | Writer | number | nil

--- ファイル出力か標準出力を容易に切り替えられるファイルオブジェクトのラッパーを生成する。
--- 
--- 例:
--- ```lua
--- local use_file = true -- or false
--- local file = lib.path.w(use_file and "output.txt")
--- -- 以後、画一的に file:write("...") -> file:close() と実行できる。
--- ```
---@param filename WriterQuery `string`型なら`io.open`、`true/false/nil`なら標準出力、`number`型ならダミー(何も出力しない)
---@return Writer
local function writer(filename)
    local t = type(filename)
    if t == "string" then
        local f = assert(io.open(output(filename), "w"), "ファイル " .. filename .. "のオープンに失敗しました")
        return setmetatable({
            write = function(self, s, ...) f:write(string.format(s, ...)) end,
            writeraw = function(self, s) f:write(s) end,
            wl = function(self, s, ...) f:write(string.format(s, ...) .. "\n") end,
            close = function(self) f:close() end,
            flush = function(self) f:flush() end,
            depth = 1,
        }, {__index = WriterObj})
    elseif t == "boolean" or filename == nil then
        return setmetatable({
            write = function(self, s, ...) console.write(string.format(s, ...)) end,
            writeraw = function(self, s) console.write(s) end,
            wl = function(self, s, ...) print(string.format(s, ...)) end,
            close = function(self) end,
            flush = function(self) end,
            depth = 0,
        }, {__index = WriterObj})
    elseif t == "number" then return dummy_writer()
    else return filename:incr_depth()
    end
end

__path_lib = {
    output = output,
    w = writer,
    dummy = dummy_writer,
}

return __path_lib
