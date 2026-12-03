
---@param addr int
---@return string
local function read_name(addr)
    local ret = ""
    local i = addr
    while true do
        local v = r8(i)
        if v == 0 then return ret end
        if not within(v, 0x20, 0x7E) then
            error(string.format("not printable char 0x%X (at 0x%08X)", v, i))
        end
        ret = ret .. string.char(v)
        i = i + 1
    end
end

---@param addr int
---@param q WriterQuery
---@param num? int
---@return int[]
local function read_DICT(addr, q, num)
    local w = lib.path.w(q)
    -- check chunk "DICT"
    if r32(addr) ~= 0x54434944 then
        w:wl("!!ERROR!! NOT DICT (0x%08X)", addr)
        return {}
    end
    local _num = r32(addr+8)
    num = num or _num
    if _num ~= num then
        w:wl("!!WARN!! Wrong num %X (expected %X)", _num, num)
    end
    local dict_size = r32(addr+4)
    if dict_size ~= 0x1c+num*0x10 then
        w:wl("!!WARN!! Wrong size %X (expected %X)", dict_size, 0x1c+num*0x10)
    end
    addr = addr + 12

    --RootEntryをスキップ
    addr = addr + 0x10

    local addrs = {}
    for i = 1, num do
        addr = addr + 8
        local name = read_name(addr + r32(addr))
        addr = addr + 4
        local obj_addr = addr + r32(addr)
        addr = addr + 4
        w:wl("- obj \"%s\" at 0x%08X", name, obj_addr)
        table.insert(addrs, obj_addr)
    end

    return addrs
end

local function ent_off(addr)
    local num = r32(addr)
    local offset = r32(addr + 4)
    local a = addr+4+offset
    return {num = num, addr = a}
end

---@param addr int
---@param w Writer
local function read_one_CMDL(addr, w)
    local flags = r32(addr)
    local has_skeleton_info = (flags&0x80) ~= 0
    addr = addr + 4
    -- check chunk "CMDL"
    if r32(addr) ~= 0x4C444D43 then
        w:wl("!!ERROR!! NOT CMDL (0x%08X)", addr)
        return
    end
    addr = addr + 8
    local self_name = read_name(addr + r32(addr))
    w:wl("name: \"%s\"", self_name)
    addr = addr + 4
    addr = addr + 24 -- skip unknown area

    w:wl("\n### Animation Types:")
    local anim = ent_off(addr)
    read_DICT(anim.addr, w, anim.num)
    addr = addr + 8

    -- skip Rotation, Translation, Local/World Matrix
    addr = addr + 0xc*3+0x30*2

    local SOBJ_mesh_vert = ent_off(addr)
    w:wl("\n### SOBJ_mesh_verts:")
    for i = 1, SOBJ_mesh_vert.num do
        local a = SOBJ_mesh_vert.addr + 4*(i-1)
        local target = a + r32(a)
        local ok = r32(target+4) == 0x4A424F53 -- check chunk "SOBJ"
        w:wl("mesh %d (at 0x%08X) => 0x%08X%s", i, a, target, ok and "" or " (NG)")
    end
    addr = addr + 8

    local MTOB = ent_off(addr)
    w:wl("\n### MTOB(Materials):")
    read_DICT(MTOB.addr, w, MTOB.num)
    addr = addr + 8

    local SOBJ_shape_vert = ent_off(addr)
    w:wl("\n### SOBJ_shape_verts:")
    for i = 1, SOBJ_shape_vert.num do
        local a = SOBJ_shape_vert.addr + 4*(i-1)
        local target = a + r32(a)
        local ok = r32(target+4) == 0x4A424F53 -- check chunk "SOBJ"
        w:wl("mesh %d (at 0x%08X) => 0x%08X%s", i, a, target, ok and "" or " (NG)")
    end
    addr = addr + 8

    local mesh_nodes = ent_off(addr)
    w:wl("\n### Mesh Nodes:")
    read_DICT(mesh_nodes.addr, w, mesh_nodes.num)
    addr = addr + 8

    addr = addr + 12 -- skip unknown area

    w:wl("\n### SkeletonInfo")
    if has_skeleton_info then
        local SklInfo = addr + r32(addr)
        w:wl("has info => 0x%08X", SklInfo)
    else
        w:wl("\nno info")
    end
    w:wl("")
end

---@param addr int
---@param num int
---@param w Writer
local function read_CMDL(addr, num, w)
    local addrs = read_DICT(addr, w, num)
    for i, a in pairs(addrs) do
        w:wl("\n## CMDL %d (0x%08X)", i, a)
        read_one_CMDL(a, w)
    end
end

---@param addr int
---@param num int
---@param w Writer
local function read_TXOB(addr, num, w)
    local addrs = read_DICT(addr, w, num)
end

---@param addr int
---@param num int
---@param w Writer
local function read_LUTS(addr, num, w)
    local addrs = read_DICT(addr, w, num)
end

---@param addr int
---@param num int
---@param w Writer
local function read_Materials(addr, num, w)
    local addrs = read_DICT(addr, w, num)
end

---@param addr int
---@param num int
---@param w Writer
local function read_SHDR(addr, num, w)
    local addrs = read_DICT(addr, w, num)
end

---@param addr int
---@param num int
---@param w Writer
local function read_CCAM(addr, num, w)
    local addrs = read_DICT(addr, w, num)
end

---@param addr int
---@param num int
---@param w Writer
local function read_Lights(addr, num, w)
    local addrs = read_DICT(addr, w, num)
end

---@param addr int
---@param num int
---@param w Writer
local function read_CFOG(addr, num, w)
    local addrs = read_DICT(addr, w, num)
end

---@param addr int
---@param num int
---@param w Writer
local function read_CENV(addr, num, w)
    local addrs = read_DICT(addr, w, num)
end

---@param addr int
---@param w Writer
local function read_CANM(addr, w)
    -- check chunk "CANM"
    if r32(addr) ~= 0x4D4E4143 then
        w:wl("!!ERROR!! NOT CANM (0x%08X)", addr)
        return
    end
    addr = addr + 8
    local self_name = read_name(addr + r32(addr))
    addr = addr + 4
    local anm_name = read_name(addr + r32(addr))
    w:wl("name: \"%s\", anm_name: \"%s\"", self_name, anm_name)
    addr = addr + 12
    local dict_n = r32(addr)
    local dict_a = addr+4+r32(addr+4)
    w:wl("========== DICT ==========")
    read_DICT(dict_a, w, dict_n)
    w:wl("==========================")
end

---@param addr int
---@param num int
---@param w Writer
local function read_SklAnm(addr, num, w)
    local addrs = read_DICT(addr, w, num)
    for i, a in pairs(addrs) do
        w:wl("\n## SklAnm %d (0x%08X)", i, a)
        read_CANM(a, w)
    end
end

---@param addr int
---@param num int
---@param w Writer
local function read_TexAnm(addr, num, w)
end

---@param addr int
---@param writer_query WriterQuery ファイル名(`string`)または標準出力(`bool?`)
local function read_CGFX(addr, writer_query)
    addr = addr & 0xfffffffc
    -- check chunk "CGFX"
    if r32(addr) ~= 0x58464743 then
        printf("!!ERROR!! NOT FGFX (0x%08X)", addr)
        return
    end
    local header_size = r16(addr+6)
    if header_size ~= 0x14 then
        printf("!!WARN!! not 0x14 header size: 0x%X", header_size)
    end
    addr = addr + header_size
    -- check chunk "DATA"
    if r32(addr) ~= 0x41544144 then
        printf("!!ERROR!! NOT DATA (0x%08X)", addr)
        return
    end
    local w = lib.path.w(writer_query)
    local bar = "================================="
    w:wl("\n%s\n%s\n\n# CGFX 0x%08X", bar, bar, addr-header_size)
    local block_size = r32(addr + 4)
    addr = addr + 8

    local CMDL_n = r32(addr)
    local CMDL_a = addr+4+r32(addr+4)
    if CMDL_n == 0 then
        w:wl("- NO CMDL")
    else
        w:wl("\n== CMDL at 0x%08X (from 0x%08X)", CMDL_a, addr)
        read_CMDL(CMDL_a, CMDL_n, w)
    end
    addr = addr + 8

    local TXOB_n = r32(addr)
    local TXOB_a = addr+4+r32(addr+4)
    if TXOB_n == 0 then
        w:wl("- NO TXOB")
    else
        w:wl("\n== TXOB at 0x%08X (from 0x%08X)", TXOB_a, addr)
        read_TXOB(TXOB_a, TXOB_n, w)
    end
    addr = addr + 8

    local LUTS_n = r32(addr)
    local LUTS_a = addr+4+r32(addr+4)
    if LUTS_n == 0 then
        w:wl("- NO LUTS")
    else
        w:wl("\n== LUTS at 0x%08X (from 0x%08X)", LUTS_a, addr)
        read_LUTS(LUTS_a, LUTS_n, w)
    end
    addr = addr + 8

    local MATS_n = r32(addr)
    local MATS_a = addr+4+r32(addr+4)
    if MATS_n == 0 then
        w:wl("- NO Materials")
    else
        w:wl("\n== Materials at 0x%08X (from 0x%08X)", MATS_a, addr)
        read_Materials(MATS_a, MATS_n, w)
    end
    addr = addr + 8

    local SHDR_n = r32(addr)
    local SHDR_a = addr+4+r32(addr+4)
    if SHDR_n == 0 then
        w:wl("- NO SHDR")
    else
        w:wl("\n== SHDR at 0x%08X (from 0x%08X)", SHDR_a, addr)
        read_SHDR(SHDR_a, SHDR_n, w)
    end
    addr = addr + 8

    local CCAM_n = r32(addr)
    local CCAM_a = addr+4+r32(addr+4)
    if CCAM_n == 0 then
        w:wl("- NO CCAM")
    else
        w:wl("\n== CCAM at 0x%08X (from 0x%08X)", CCAM_a, addr)
        read_CCAM(CCAM_a, CCAM_n, w)
    end
    addr = addr + 8

    local CFLT_n = r32(addr)
    local CFLT_a = addr+4+r32(addr+4)
    if CFLT_n == 0 then
        w:wl("- NO Lights")
    else
        w:wl("\n== Lights at 0x%08X (from 0x%08X)", CFLT_a, addr)
        read_Lights(CFLT_a, CFLT_n, w)
    end
    addr = addr + 8

    local CFOG_n = r32(addr)
    local CFOG_a = addr+4+r32(addr+4)
    if CFOG_n == 0 then
        w:wl("- NO CFOG")
    else
        w:wl("\n== CFOG at 0x%08X (from 0x%08X)", CFOG_a, addr)
        read_CFOG(CFOG_a, CFOG_n, w)
    end
    addr = addr + 8

    local CENV_n = r32(addr)
    local CENV_a = addr+4+r32(addr+4)
    if CENV_n == 0 then
        w:wl("- NO CENV")
    else
        w:wl("\n== CENV at 0x%08X (from 0x%08X)", CENV_a, addr)
        read_CENV(CENV_a, CENV_n, w)
    end
    addr = addr + 8

    local SklAnm_n = r32(addr)
    local SklAnm_a = addr+4+r32(addr+4)
    if SklAnm_n == 0 then
        w:wl("- NO Skeleton Anm")
    else
        w:wl("\n== Skeleton Anm at 0x%08X (from 0x%08X)", SklAnm_a, addr)
        read_SklAnm(SklAnm_a, SklAnm_n, w)
    end
    addr = addr + 8

    local TexAnm_n = r32(addr)
    local TexAnm_a = addr+4+r32(addr+4)
    if TexAnm_n == 0 then
        w:wl("- NO Texture Anm")
    else
        w:wl("\n== Texture Anm at 0x%08X (from 0x%08X)", TexAnm_a, addr)
        read_TexAnm(TexAnm_a, TexAnm_n, w)
    end
    addr = addr + 8
end

return {
    read_DICT = read_DICT,
    read_CGFX = read_CGFX,
}
