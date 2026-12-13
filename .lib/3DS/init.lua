
local cgfx_lib = require "3DS/CGFX"
local lib_for_3ds = require "3DS/lib"

CGFX = cgfx_lib

_3DS = {
    CGFX = cgfx_lib,
    lib = lib_for_3ds,
    find_float = lib_for_3ds.find_float,
    filter_float = lib_for_3ds.filter_float,
}

return _3DS
