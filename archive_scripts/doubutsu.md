
# どうぶつの森

## テキスト

基本Shift-JIS、以下、特殊記法

```
コマンド "1A"

1A <len> <args>
※lenは"1A"から数えたバイト数。

<args>一覧:
- FF 00 00 <id> => 色変更
    - <id:0>: 黒(デフォ)
    - <id:1>: オレンジ
    - <id:2>: やや薄い青
    - <id:3>: 紫
    - <id:4>: 灰色
    - <id:5>: 青
    - <id:6>: 赤
- FF 02 00 01 <args>
    - 漢字のふりがな
    - その直後に漢字が続く
- 04 <id> 00 => 名前
    - <id:0>: 主人公名
    - <id:1>: 「うんてんしゅ」
    - <id:3>: 村名
- 01 00 00 <time(unsigned 2byte LE)>
    - 少し待機してから続きの文字を表示する
    - 待機時間は大体time/20秒
- 01 01 00 00 00
    - 一旦カーソルを表示し、タッチしたら続きの文字を表示する
- 01 02 00 00 00
    - 文字送り処理をスキップして一気に表示する分まで表示する

基本的に、3行分表示したら次のページ。
※2行目でページ送りするには\n\nと2回入れる
```

```
0x0238C646
                  82 B1 82 B1 82 AA 81 40 1A 06
                   こ    こ     が   　  <色変更>
FF 00 00 05 1A 05 04 00 00 82 C1 82 D8 1A 06 FF
             <主人公名>     っ    ぺ    <色変更>
00 00 00 82 AA 1A 07 01 00 00 05 00 0A 83 7D 83
           が     <少し間をおく>     \n   マ  ド
68 83 93 83 69 82 C9 81 40 1A 08 FF 02 00 01 82
    ン    ナ     に   　    <ふりがな>       か
A9 95 CF 82 ED 82 E9 1A 0A FF 02 00 01 82 DE 82
     変   わ     る     <ふりがな>       む  ら
E7 91 BA 0A 1A 05 04 03 00 1A 0A FF 02 00 01 82
     村  \n   <村名>        <ふりがな>       む
DE 82 E7 91 BA 82 BE 82 D7
     ら    村   だ     べ
```

## video6 タイトル画面

```lua
local function set_utsu()
    lib.fill_in(0x06200400, 0x06200bff)
    lib.fill_in(0x06202000, 0x062035ff)
    for i = 0x06203500, 0x06205fff, 4 do
        if within(i, 0x06204a00, 0x06205fff) then w32(i, 0) end
        if within(i & 0xff, 0x80, 0xff) then w32(i, 0)
        else
            local _i = (i >> 8) & 0x3
            if _i == 0 or _i == 3 then w32(i, 0) end
        end
    end
end

local update_move_r = RL(600)
local function update_move()
    if not update_move_r() then return end
    w16(0x023847AC, rand(0, 0xffff))
    -- for i = 0x02384000, 0x0238438f, 4 do
    for i = 0x02384000, 0x023846ff, 4 do
        w32(i, stou32(r32(i) + rand(-0x1000, 0x1000)))
    end
end
local function update_gra()
    local vs1 = {0x8b, 0x80, 0x9b}
    w8(0x04000240, vs1[rand(1, #vs1)])
    local vs = {0x83, 0x80, 0x11}
    w8(0x04000241, vs[rand(1, #vs)])
end

local music_mode = RL(360)
local head = 0x0213F820
local head2 = 0x0214C800
local width = 0x1000
local scale = 1.1
local scale_r = RC(60)
local step = 14
local step_r = RC(30)
local function round(x) return math.floor(x + 0.5) end
local _i = 0
local function update_music()
    _i = _i + 1
    if step_r() then step = rand(8, 30) end
    if music_mode() then
        scale = round(math.sin(_i * 2 * math.pi / 30) * 2 + 103) / 100
    else
        scale = round(math.sin(_i * 2 * math.pi / 30) * 50 + 153) / 100
    end
    for i = 0, width-1, 4 do
        local _i = (round(i * scale) & 0xfffffffc) % width
        w32(head + i, r32(head + _i))
        w32(head2 + i, r32(head2 + _i))
    end
end

local meses = {
    "82a882cd82e682a482b282b482a282dc82b782b582cb",
    "975682d182c98140978882bd82f182c582b782b582cb",
    "975682d182b582cb814082a882cd82b582cb814082b582cb8140814082b582cb"
}
local mes = table.concat(meses, "")
local function update_text()
    local mes = lib.htob(mes)
    lib.warr(0x0238C0E4, mes)
end

local touch_colors = {
    {0, 0, 0, 0},
    {0, 0, 0x00ff0000, 0},
    {0x00ff0000, 0x00ff0000, 0x00ff0000, 0x00ff0000},
    {0, 0, 0xffffffff, 0},
}
local touch_color_r = RC(5)
local touch_color = touch_colors[1]
local function update_touch_icon()
    if touch_color_r() then
        touch_color = touch_colors[rand(1, #touch_colors)]
    end
    for i = 1, 4 do
        w32(0x05000020 + 4 * (i-1), touch_color[i])
    end
end

function loop()
    set_utsu()
    update_move()
    update_gra()
    update_music()
    update_text()
    update_touch_icon()
end
```

video6 運転手との会話パート

```lua
-- w8(0x0236D840, 0x22) -- 無人運転
-- w8(0x02370F6F, 0x01) -- 通知みたいのが鳴る
-- motion idx: 0x022A483D
-- x座標: 0x022A4708 (0xd000 -- 0x13100)
-- z座標: 0x022A4710 (0x13300 -- 0x1C000)
-- 回転: 0x022A4739
-- y回転: 0x022A4741

local update_move = (function()
    local r = RC(60)
    local rot_y_speed = 16
    local rot_y_speed_r = RC(30)
    local ready = RL(240)
    local rot_y = lib.at(0x022A4741)
    local rot_x = lib.at(0x022A4739)
    local rot_x_active = false
    local rot_x_active_r = RC(60)
    local rot_x_speed = 2
    local rot_x_speed_r = RC(90)
    local pos_x = lib.at(0x022A4708)
    local pos_z = lib.at(0x022A4710)
    local pos_x_r = RC(40)
    local pos_z_r = RC(40)
    return function()
        rot_y:add8(rot_y_speed)
        if not ready() then return end
        if rot_y_speed_r() then rot_y_speed = rand(0, 32) end
        if rot_x_speed_r() then rot_x_speed = rand(0, 4) end
        if rot_x_active_r() then rot_x_active = not rot_x_active end
        if rot_x_active then rot_x:add8(rot_x_speed)
        else rot_x:w8(0)
        end
        if pos_x_r() then
            pos_x:w32(rand(0xd000, 0x13100))
        end
        if pos_z_r() then
            pos_z:w32(rand(0x13300, 0x1c000))
        end
    end
end)()

local update_move2 = (function()
    local ready = RL(1000)
    local m = lib.at(0x022A4268)
    local v = 0
    -- min: -0x2000 -- 0x2a00
    return function()
        if not ready() then return end
        v = math.max(math.min(v + rand(-0x200, 0x200), 0x2a00), -0x2000)
        if within(v, -0x2000, -0x1d00) and rand(1, 30) == 1 then
            v = 0x1000
        elseif within(v, 0x2800, 0x2a00) and rand(1, 30) == 1 then
            v = -0x1000
        end
        m:w32(stou32(v))
    end
end)()


local update_cursor = (function()
    local m_x = lib.at(0x02370F80)
    local m_y = lib.at(0x02370F84)
    local _i = 0
    local span = 30
    local spanx = 100
    local spanx_r = RC(60)
    local spany_r = RC(60)
    local x_min = -0xd0
    local x_max = 0x20
    return function()
        if spanx_r() then spanx = rand(10, 90) end
        if spany_r() then span = rand(10, 90) end
        _i = _i + 1
        local v
        v = math.floor(math.sin((_i % span) * math.pi / span) * 0xb0) - 0xa0
        m_y:w32(stou32(v))
        v = math.abs((_i % spanx) / spanx - 0.5) * 2 * (x_max - x_min) + x_min
        m_x:w32(stou32(v))
    end
end)()

local update_music = (function()
    local m = lib.at(0x03EC8652)
    local r = RC(40)
    local c = 120
    return function()
        if c > 0 then c = c - 1 end
        if r() or c == 0 then
            c = 120
            local v1 = rand(0x10, 0x7F)
            local v2 = rand(0x10, 0x7F)
            m:w16((v1 << 8) | v2)
        end
    end
end)()

local update_zoom = (function()
    local ready = RL(2800)
    local lerp = function(v, t, sc)
        if v == t then return v end
        if v < t then
            return v + math.ceil((t-v) * sc)
        else
            return v - math.ceil((v-t) * sc)
        end
    end
    local m = lib.at(0x022A4FA0)
    local r = RC(40)
    local cnt = -1
    local v = 0
    local target = 0
    -- min: 0x0300 -- 0x6000
    return function()
        if not ready() then return end
        if cnt > 0 then cnt = cnt - 1 end
        if r() or cnt == 0 then
            cnt = 60
            target = rand(0x0300, 0x6000)
        end
        if target ~= v then
            v = lerp(v, target, 0.1)
            m:w16(v)
        end
    end
end)()

local update_width = (function()
    local ready = RL(3600)
    local m = lib.at(0x022A4F89)
    local r = Cnt(15)
    return function()
        if not ready() then return end
        if r() then
            local x = rand(0, 1000) / 1000
            local v = math.floor(x * x * 0xf0) + 0x05
            m:w8(v)
        end
    end
end)()

function loop()
    update_cursor()
    update_move()
    update_music()
    update_move2()
    update_zoom()
    update_width()
end
```

- `0x23564D0`: 自分キャラのポリゴン頂点リスト?

```lua
-- ピーナッツマリオぽくなる?
local begin = 0x02346000
local inclusiveEnd = 0x02347fFF
function loop()
    local i = begin
    while i <= inclusiveEnd do
        local v = r32(i)
        i = i + 4
        local _v = v & 0xffff
        if _v == 0x3b38 or _v == 0x03a38 then
            w32(i - 8, 0)
            i = i + 12
        end
    end
end
```

```lua
-- ポリゴン頂点をいじる
local function found(v)
    local vs = {
        0x2621,
        0x2122,
        0x2223,
        0x2321,
        0x2821,
        0x2226,
    }
    local function ok(_v)
        for _, v in pairs(vs) do
            if v == _v then return true end
        end
        return false
    end
    local v1 = v & 0xffff
    local v2 = (v >> 16) & 0xffff
    return ok(v1) and ok(v2)
end

local begin = 0x02356600
local inclusiveEnd = 0x02357fFF
function loop()
    local i = begin
    while i <= inclusiveEnd do
        local v = r32(i)
        i = i + 4
        if found(v) then
            for j = 0, 3 do
                add32(i, rand(-0x400, 0x400))
                i = i + 4
            end
        end
    end
end
```

## 運転手

```
22a483c アニメーション

2351E88, 胴の長さ
2351E8c, 90, 胴のx, z

2351e98, 左腕 y
2351e9c, a0, 左腕x, z
ac, b0, b4: 左手

2351ecc, 右腕 y
2351ed0, d4, 右腕x, z
e0, e4, e8: 右手

f00: 顔y
f04, f08: 顔x, z

=== POLYGON ===
local begin = 0x02352000
local inclusiveEnd = 0x02354fff

local function found(v)
    local vs = {0x21, 0x22, 0x23, 0x24, 0x25, 0x40}
    local function ok2(_v)
        for _, v in pairs(vs) do
            if _v == v then return true end
        end
        return false
    end
    local function ok(_v)
        return ok2(_v & 0xff) and ok2((_v >> 8) & 0xff)
    end
    return ok(v & 0xffff) and ok((v >> 16) & 0xffff)
end
```

波形?: 0213F820 -- 0214081f (bound: 0x1000)

## video14 ドレミ音 & 回転 & 首すっ飛び

```lua
local cursor_y = ValueUpdater(60, -0x30, 0xd, "lerp")
:x_reverseParabola()
:w32(0x02370F84)

local mus_r = CntOnce(240)
local update_mus = function()
if mus_r() then
lib.irume.start(function()
    local head = 0x03ec8640
    local time = 0x2c
    local p1 = 0x12
    local p2 = 0x13
    local vib_speed = 0x25
    local vib_depth = 0x27
    local ps = {
        0x26, 0x2c, 0x30, 0x33,
        0x39, 0x3e, 0x44, 0x47,
    }
    local c = Cnt(5, #ps)
    return function()
        w8(head + p1, 0x30)
        w8(head + p2, ps[c:next() + 1])
        w16(head + time, 0x100)
    end
end)
end
end

local rot_ready = RL(300)
local rot_speed_c = Cnt(60)
local rot_speed = 1

local rot = ValueUpdater(1)
:calc(function(obj)
    if not rot_ready then return end
    if rot_speed_c() then
        rot_speed = rot_speed + 2
    end
    return obj.v + rot_speed
end)
:init(8)
:w8(0x022A4741)

local facey_ready = RL(900)
local facey_d = 0x20
local facey_c = Cnt(2)

local facey = ValueUpdater(1, 0, 0x1f7c)
:calc(function(obj)
    if not facey_ready() then return end
    if facey_c() then facey_d = math.min(facey_d * 2, 0x1000) end
    return obj.v + facey_d
end)
:init(0x066c)
:w32(0x02351f00)

local setup_kappa = function()
    w32(0x22A4708, 0x011000)
    w32(0x22A4710, 0x1000)
    w32(0x22A4ee4, 0x24EC)
    if not rot_ready.fired then
        w8(0x022A4741, 0x08)
    end
    w8(0x025c209f, 0x01)
    -- w8(0x02370F80, 0x30) -- カーソルを画面外にやる
    if r32(0x06000230) == 0xeeeee1ee then
    -- 吹き出しを消す
    lib.fill_in(0x06000000, 0x06002fff)
    end
end

function loop()
    rot_ready()
    update_mus()
    facey()
    cursor_y()
    rot()
    setup_kappa()
end
```

## video14 辻先生ボイス混入 & 運転手荒ぶり

```lua
local update_voice = (function()
    -- どう森 音楽をバグらせる(辻先生まみれにする)
    -- ryori.luaを読み込むこと！！！
    local ready = RL(220)

    local r = RC(60)
    local r2 = RC(45)
    local c = Cnt(90)
    local active = false
    local i = 0

    local data = {
        DATA_Piman_hi,
        DATA_Piman_norm,
        DATA_Piman_fast,
        DATA_Piman_low_slow,
        -- DATA_AAAAAAAA,
        -- DATA_kujikesou,
        -- DATA_last,
    }
    local data_n = #data
    local cdata

    local head = 0x0213F820
    local width = 0x1000

    return function()
        if not ready() then return end
        if (not active) or r() or c() then
            cdata = data[rand(1, data_n)]
            n = #cdata
            c.i = 0
            active = true
            i = 0
        end
        if active then
            i = i + 1
            if i <= n then
                lib.fill_in_arr(head, head + width - 1, cdata[i])
            else active = false
            end
            -- active = not r2()
        end
    end
end)()

local setup_kappa = function()
    w32(0x22A4708, 0x011000)
    w32(0x22A4710, 0x1000)
    w32(0x22A4ee4, 0x24EC)
    w8(0x022A4741, 0x08)
    w8(0x025c209f, 0x01)
    w8(0x02370F80, 0x30) -- カーソルを画面外にやる
    if r32(0x06000230) == 0xeeeee1ee then
    -- 吹き出しを消す
    lib.fill_in(0x06000000, 0x06002fff)
    end
end

local update_move = (function()
    local time = 0x22a483c
    local time_d = 0x1000
    local times_i = 1
    local times = {
        Cnt(120),
        Cnt(60),
        Cnt(90),
        function() return false end,
    }
    return function()
        if times[times_i]() then
            times_i = times_i + 1
            print("update times_i:" .. tostring(times_i))
            time_d = math.min(time_d*2, 0x6000)
        end
        w32(time, (r32(time) + time_d) % 0x28000)
    end
end)()




local update_bodies = (function()
---@type table<string, bool>
local actives = {
    dou_x = true,
    dou_z = true,
}

---@type table<string, [int, int, ValueUpdaterObj]>
local bodies = {
    -- dou_y = {
    --     RL(60), ValueUpdater()
    -- }
    dou_x = {
        0x02351E8C, 0, ValueUpdater(40, -0x2000, 0x2000, "icos")
    },
    dou_xz = {
        0x02351E90, 0, ValueUpdater(40, -0xf000, 0x1000, "isin")
    },
    face_y = {
        0x02351F00, 0x066C, ValueUpdater(1, -0x400, 0x1600)
        :overflow_behavior("loop")
        :calc(function(obj)
            return obj.v + rand(-5, 5) * 0x40
        end)
    },
}

-- default: 1e14
local camera_y_r = RL(500)
local camera_y = ValueUpdater(25, 0x1814, 0x1e14, "lerp")
:x_reverseParabola()
:w32(0x022a4ee0)

local body_ready = RL(640)

local r = RC(30)

local addrs = {
{0x02351e98, 0x0333},
{0x02351e9c, -0x400},
{0x02351ea0, 0},
{0x02351eac, 0x0332},
{0x02351eb0, 0},
{0x02351eb4, 0},
{0x02351ecc, 0x0333},
{0x02351ed0, 0x0400},
{0x02351ed4, 0},
{0x02351ee0, 0x0336},
{0x02351ee4, 0},
{0x02351ee8, 0},
}
local reset_r = RC(60)
return function()
    if not body_ready() then return end
    if camera_y_r() then camera_y() end
    for _, v in pairs(addrs) do
        add32(v[1], rand(-8, 8) * 0x40)
        if reset_r() then
            w32(v[1], v[2])
        end
    end
    for k, v in pairs(bodies) do
        if actives[k] == nil then
            actives[k] = false
        end
        if actives[k] then
            w32(v[1], v[3]:next())
        else
            v[3].i = 0
            w32(v[1], v[2])
        end
        if r() then
            actives[k] = not actives[k]
        end
    end
end
end)()

function loop()
    setup_kappa()
    update_move()
    update_voice()
    update_bodies()
end
```

## video14 首だけ & 口を変える

```lua
-- animation: 22a483c
-- camera y: 22a4ee0  z: 4ee4 x 4edc

-- 22a4F4C -> 一瞬カメラが回転?
-- 22a4f88: worldの太さ
-- 22a4f8c: near clip?

-- lib.fill_in(0x2333600, 0x233363f, 0x44)

SET_LOOP("setup_kappa", function()
    w32(0x22A4708, 0x011000)
    w32(0x22A4710, 0x1000)
    w32(0x22A4ee4, 0x24EC)
    w8(0x022A4741, 0x08)
    w8(0x025c209f, 0x01)
    w8(0x02370F80, 0x30) -- カーソルを画面外にやる
    -- if r32(0x06000230) == 0xeeeee1ee then
    -- 吹き出しを消す
    lib.fill_in(0x06000000, 0x06002fff)
    -- end
end)

function loop()
    w32(0x022a4ee0, 0x1414)
    w32(0x02351f00, 0xfffff700)
end

-- ↓適当なタイミングで実行
w8(0x23522AA, 0x02) -- 口が上に移動
w32(0x023522A8, 0x0d60040c)
```

## video23 プレスのようにもちもち

```lua
local f16 = FixFloatConverter(3, 12)
local cnt = {}
local xmin, xmax = 100000000, -100000000
local ymin, ymax = 100000000, -100000000
local zmin, zmax = 100000000, -100000000
Nitro.filter_mesh(0x02352410, 0x02354B6F, nil, function(addr, cmd, pnum, name)
    if name == MESH_COMMANDS.NORMAL then
        w32(addr, 0x000080ff)
        return
    end
    if name == MESH_COMMANDS.VTX_16 then
        local x = f16:tof(r16(addr+0))
        local y = f16:tof(r16(addr+2))
        local z = f16:tof(r16(addr+4))
        xmin = math.min(xmin, x)
        xmax = math.max(xmax, x)
        ymin = math.min(ymin, y)
        ymax = math.max(ymax, y)
        zmin = math.min(zmin, z)
        zmax = math.max(zmax, z)
        -- y=y*2 -- 横幅
        -- x=x*2 -- 縦
    end
    -- cnt[name] = (cnt[name] or 0) + 1
end)
local vs = {}
local ys = {}
local zs = {}
Nitro.filter_mesh(0x02352410, 0x02354B6F, function(addr, cmd, pnum, name)
    if name ~= MESH_COMMANDS.VTX_16 then return end
    local x = f16:tof(r16(addr+0))
    local y = f16:tof(r16(addr+2))
    local z = f16:tof(r16(addr+4))
    local dx = invlerp(x, xmin, xmax)
    if within(dx, 0.29, 0.95) then
        vs[addr] = dx
        ys[addr+2] = y
        zs[addr+4] = z
    end
end)
local v = ValueUpdater(45, 100, 1000, "rpingpong")
function loop()
    v()
    local t = v.v/1000
    for a, dx in pairs(vs) do
        x = lerp(xmin, xmax, 0.45-(0.45-dx) * t)
        w16(a, f16:toi(x))
    end
    local scl = 1 + (1-t)*0.5
    for a, y in pairs(ys) do
        w16(a, f16:toi(y*scl))
    end
    for a, z in pairs(zs) do
        w16(a, f16:toi(z*scl))
    end
end
```

## video23 顔を逆三角形に

```lua
local f16 = FixFloatConverter(3, 12)
local cnt = {}
local xmin, xmax = 100000000, -100000000
local ymin, ymax = 100000000, -100000000
local zmin, zmax = 100000000, -100000000
Nitro.filter_mesh(0x02352410, 0x02354B6F, nil, function(addr, cmd, pnum, name)
    if name == MESH_COMMANDS.NORMAL then
        w32(addr, 0x000080ff)
        return
    end
    if name == MESH_COMMANDS.VTX_16 then
        local x = f16:tof(r16(addr+0))
        local y = f16:tof(r16(addr+2))
        local z = f16:tof(r16(addr+4))
        xmin = math.min(xmin, x)
        xmax = math.max(xmax, x)
        ymin = math.min(ymin, y)
        ymax = math.max(ymax, y)
        zmin = math.min(zmin, z)
        zmax = math.max(zmax, z)
        -- y=y*2 -- 横幅
        -- x=x*2 -- 縦
    end
    -- cnt[name] = (cnt[name] or 0) + 1
end)
Nitro.filter_mesh(0x02352410, 0x02354B6F, function(addr, cmd, pnum, name)
    if name ~= MESH_COMMANDS.VTX_16 then return end
    local x = f16:tof(r16(addr+0))
    local y = f16:tof(r16(addr+2))
    local z = f16:tof(r16(addr+4))
    local dx = invlerp(x, xmin, xmax)
    if within(dx, 0.20, 1.000) then
        -- x = lerp(xmin, xmax, 0.45-(0.45-dx) * 0.3)
    y=y*dx*dx*dx*5
    z=z*dx*dx*dx*5
    -- if within(dx, 0.5, 1) then
    else
    end
    w16(addr+0, f16:toi(x))
    w16(addr+2, f16:toi(y))
    w16(addr+4, f16:toi(z))
end)
for name, c in pairs(cnt) do
    printf("%s: %d", name, c)
end
```

## メッシュいじり(video28で使おうか検討したがボツにした)

```lua
-- どう森 出入りするたびにmeshをスケーリングする
local vtx16 = MESH_LIB.VTX_16
local vtxxy = MESH_LIB.VTX_XY
local vtxxz = MESH_LIB.VTX_XZ
local vtxyz = MESH_LIB.VTX_YZ
local vtxd = MESH_LIB.VTX_DIFF


local doing = false
local smaller_scales = {
    1, 5, 10, 20, 40, 50, 80,
}
local bigger_scales = {
    100, 120, 140, 160, 180, 200,
    250, 300, 350, 400,
}
local function random_scale()
    if rand(1, 2) == 1 then
        return smaller_scales[rand(1, #smaller_scales)]
    else return bigger_scales[rand(1, #bigger_scales)]
    end
end


local function go()
local xscl = random_scale() / 100
local yscl = random_scale() / 100
local zscl = random_scale() / 100
local r = RC(10)


    doing = false
local _, addrs = lib.find_all(0x02000000, 0x023fffff, ascii("Lfoot1"), nil, nil, true)

for _, addr in pairs(addrs) do
if r() then
    xscl = random_scale() / 100
    yscl = random_scale() / 100
    zscl = random_scale() / 100
end
local i = addr
for _ = 1, 30 do
local mesh = Nitro.find_mesh_range(i, 0x2fff)
if mesh then
    i = mesh.iend + 1
    -- printf("FOUND (from 0x%08X): 0x%08X, 0x%08X", addr, mesh.begin, mesh.iend)
Nitro.filter_mesh(mesh.begin, mesh.iend, function(addr, info)
    if info.name == vtx16.name then
        local pos = vtx16.read(addr)
        pos.x = pos.x * xscl
        pos.y = pos.y * yscl
        pos.z = pos.z * zscl
        vtx16.write(addr, pos)
    elseif info.name == vtxd.name then
        local pos = vtxd.read(addr)
        pos.x = pos.x * xscl
        pos.y = pos.y * yscl
        pos.z = pos.z * zscl
        vtxd.write(addr, pos)
    elseif info.name == vtxxy.name then
        local pos = vtxxy.read(addr)
        pos.x = pos.x * xscl
        pos.y = pos.y * yscl
        vtxxy.write(addr, pos)
    elseif info.name == vtxyz.name then
        local pos = vtxyz.read(addr)
        pos.y = pos.y * yscl
        pos.z = pos.z * zscl
        vtxyz.write(addr, pos)
    elseif info.name == vtxxz.name then
        local pos = vtxxz.read(addr)
        pos.x = pos.x * xscl
        pos.z = pos.z * zscl
        vtxxz.write(addr, pos)
    end
end)
else break
end
end

end

end

local waiting = true
function loop()
    if doing then return end
    if waiting then
        local addr = r32(0x021C5F70)
        if within(addr, 0x02000000, 0x023f0000) then
            local chunk = r32(addr + 0x38)
            -- check chunk "grl\0"
            if chunk == 0x006C7267 then
                waiting = false
                doing = true
                print("GO!!")
                lib.timer.setTimeout(10, go)
            end
        end
    else
        if r32(0x021C5F70) == 0 then
            waiting = true
        end
    end
end
```


### その2 時間経過でも変わるようにする? (やはりボツ)

```lua
local vtx16 = MESH_LIB.VTX_16
local vtxxy = MESH_LIB.VTX_XY
local vtxxz = MESH_LIB.VTX_XZ
local vtxyz = MESH_LIB.VTX_YZ
local vtxd = MESH_LIB.VTX_DIFF


local doing = false
local smaller_scales = {
    1, 5, 10, 20, 40, 50, 80,
}
local bigger_scales = {
    100, 120, 140, 160, 180, 200,
    250, 300, 350, 400,
}
local function random_scale()
    if rand(1, 2) == 1 then
        return smaller_scales[rand(1, #smaller_scales)]
    else return bigger_scales[rand(1, #bigger_scales)]
    end
end

---@type {type: "16"|"xy"|"yz"|"xz"|"diff", x: int, y: int, z: int, addr: int}[][]
local vals = {}

local function go()
vals = {}

-- local xscl = 2.0
-- local yscl = 4.0
-- local zscl = 4.0
local xscl = random_scale() / 100
local yscl = random_scale() / 100
local zscl = random_scale() / 100
local r = RC(10)


    doing = false
local _, addrs = lib.find_all(0x02000000, 0x023fffff, ascii("Lfoot1"), nil, nil, true)

for _, addr in pairs(addrs) do
if r() then
    xscl = random_scale() / 100
    yscl = random_scale() / 100
    zscl = random_scale() / 100
end
local i = addr
local _vals = {}
for _ = 1, 30 do
local mesh = Nitro.find_mesh_range(i, 0x2fff)
if mesh then
    i = mesh.iend + 1
    -- printf("FOUND (from 0x%08X): 0x%08X, 0x%08X", addr, mesh.begin, mesh.iend)
Nitro.filter_mesh(mesh.begin, mesh.iend, function(addr, info)
    local vx, vy, vz, T = 0, 0, 0, nil
    if info.name == vtx16.name then
        local pos = vtx16.read(addr)
        vx=pos.x vy=pos.y vz=pos.z T="16"
        pos.x = pos.x * xscl
        pos.y = pos.y * yscl
        pos.z = pos.z * zscl
        vtx16.write(addr, pos)
    elseif info.name == vtxd.name then
        local pos = vtxd.read(addr)
        vx=pos.x vy=pos.y vz=pos.z T="diff"
        pos.x = pos.x * xscl
        pos.y = pos.y * yscl
        pos.z = pos.z * zscl
        vtxd.write(addr, pos)
    elseif info.name == vtxxy.name then
        local pos = vtxxy.read(addr)
        vx=pos.x vy=pos.y T="xy"
        pos.x = pos.x * xscl
        pos.y = pos.y * yscl
        vtxxy.write(addr, pos)
    elseif info.name == vtxyz.name then
        local pos = vtxyz.read(addr)
        vy=pos.y vz=pos.z T="yz"
        pos.y = pos.y * yscl
        pos.z = pos.z * zscl
        vtxyz.write(addr, pos)
    elseif info.name == vtxxz.name then
        local pos = vtxxz.read(addr)
        vx=pos.x vz=pos.z T="xz"
        pos.x = pos.x * xscl
        pos.z = pos.z * zscl
        vtxxz.write(addr, pos)
    end
    if T then
        table.insert(_vals, {type=T, x=vx,y=vy,z=vz,addr=addr})
    end
end)
else break
end
table.insert(vals, _vals)
end

end

-- 23FA7E0

end

local waiting = true
local v_r = RC(600)
function loop()
    if doing then return end
    if waiting then
        local addr = r32(0x021C5F70)
        if within(addr, 0x02000000, 0x023f0000) then
            local chunk = r32(addr + 0x38)
            -- grl\0
            if chunk == 0x006C7267 then
                waiting = false
                doing = true
                print("GO!!")
                lib.timer.setTimeout(10, go)
            end
        end
    else
        if r32(0x021C5F70) == 0 then
            waiting = true
        end
    end
    for _, _vals in pairs(vals) do
        local xscl = random_scale() / 100
        local yscl = random_scale() / 100
        local zscl = random_scale() / 100
    if v_r() then
        for _, d in pairs(_vals) do
            if d.type == "16" then
                vtx16.write(d.addr, {x=d.x*xscl, y=d.y*yscl, z=d.z*zscl})
            elseif d.type == "diff" then
                vtxd.write(d.addr, {x=d.x*xscl, y=d.y*yscl, z=d.z*zscl})
            elseif d.type == "xy" then
                vtxxy.write(d.addr, {x=d.x*xscl, y=d.y*yscl})
            elseif d.type == "yz" then
                vtxyz.write(d.addr, {y=d.y*yscl, z=d.z*zscl})
            elseif d.type == "xz" then
                vtxxz.write(d.addr, {x=d.x*xscl, z=d.z*zscl})
            end
        end
    end
    end
end
```

## video28 バイト終わり

```lua
local waiting = true
local doing = false

local vtx16 = MESH_LIB.VTX_16
local vtxxy = MESH_LIB.VTX_XY
local vtxxz = MESH_LIB.VTX_XZ
local vtxyz = MESH_LIB.VTX_YZ
local vtxd = MESH_LIB.VTX_DIFF

local function go()
doing = false
local _, addrs = lib.find_all(0x02000000, 0x023fffff, ascii("Lfoot1"), nil, nil, true)

local xscl = 200 / 100
local yscl = 200 / 100
local zscl = 200 / 100
local xtr, ytr, ztr = 0, 0, 0

for _, addr in pairs(addrs) do
xscl = 400 xtr=-1
-- xscl = 450
-- yscl = 250
local i = addr
for _ = 1, 30 do
local mesh = Nitro.find_mesh_range(i, 0x2fff)
if mesh then
    i = mesh.iend + 1
Nitro.filter_mesh(mesh.begin, mesh.iend, function(addr, info)
    if info.name == vtx16.name then
        local pos = vtx16.read(addr)
        local _x = math.abs(pos.x)
        pos.x = pos.x * xscl+xtr
        pos.y = pos.y * yscl+ytr
        pos.z = pos.z * zscl+ztr
        vtx16.write(addr, pos)
    elseif info.name == vtxd.name then
        local pos = vtxd.read(addr)
        pos.x = pos.x * xscl+xtr
        pos.y = pos.y * yscl+ytr
        pos.z = pos.z * zscl+ztr
        vtxd.write(addr, pos)
    elseif info.name == vtxxy.name then
        local pos = vtxxy.read(addr)
        pos.x = pos.x * xscl+xtr
        pos.y = pos.y * yscl+ytr
        vtxxy.write(addr, pos)
    elseif info.name == vtxyz.name then
        local pos = vtxyz.read(addr)
        pos.y = pos.y * yscl+ytr
        pos.z = pos.z * zscl+ztr
        vtxyz.write(addr, pos)
    elseif info.name == vtxxz.name then
        local pos = vtxxz.read(addr)
        pos.x = pos.x * xscl+xtr
        pos.z = pos.z * zscl+ztr
        vtxxz.write(addr, pos)
    end
end)
else break
end
end

end

local __found, addr = lib.find(0x02000000, 0x023fffff, ascii("head11a"))


xscl = 400 xtr=-1
ztr = 1.0
-- xscl = 450
-- yscl = 250
local i = addr
for _ = 1, 30 do
local mesh = Nitro.find_mesh_range(i, 0x2fff)
if mesh then
    i = mesh.iend + 1
Nitro.filter_mesh(mesh.begin, mesh.iend, function(addr, info)
    if info.name == vtx16.name then
        local pos = vtx16.read(addr)
        local _x = math.abs(pos.x)
        pos.x = pos.x * xscl+xtr
        pos.y = pos.y * yscl+ytr
        pos.z = pos.z * zscl+ztr
        vtx16.write(addr, pos)
    elseif info.name == vtxd.name then
        local pos = vtxd.read(addr)
        pos.x = pos.x * xscl+xtr
        pos.y = pos.y * yscl+ytr
        pos.z = pos.z * zscl+ztr
        vtxd.write(addr, pos)
    elseif info.name == vtxxy.name then
        local pos = vtxxy.read(addr)
        pos.x = pos.x * xscl+xtr
        pos.y = pos.y * yscl+ytr
        vtxxy.write(addr, pos)
    elseif info.name == vtxyz.name then
        local pos = vtxyz.read(addr)
        pos.y = pos.y * yscl+ytr
        pos.z = pos.z * zscl+ztr
        vtxyz.write(addr, pos)
    elseif info.name == vtxxz.name then
        local pos = vtxxz.read(addr)
        pos.x = pos.x * xscl+xtr
        pos.z = pos.z * zscl+ztr
        vtxxz.write(addr, pos)
    end
end)
else break
end
end

end

local rl = RL(220)
local v = ValueUpdater(29, -2000, 0x1000, "parabola"):w16(0x02347906)
function loop()
    if waiting then
        local addr = r32(0x021C5F70)
        if within(addr, 0x02000000, 0x023f0000) then
            local chunk = r32(addr + 0x38)
            -- grl\0
            if chunk == 0x006C7267 then
                waiting = false
                doing = true
                print("GO!!")
                lib.timer.setTimeout(10, go)
            end
        end
    end
    if waiting or doing then
        return
    end
    if rl() then
        w16(0x0234794E, 0x3000)
        v()
    end
end
```

## video28 巨大化 ほかメッシュいじり試行錯誤の痕跡

```lua
local vtx16 = MESH_LIB.VTX_16
local vtxxy = MESH_LIB.VTX_XY
local vtxxz = MESH_LIB.VTX_XZ
local vtxyz = MESH_LIB.VTX_YZ
local vtxd = MESH_LIB.VTX_DIFF


local doing = false
local smaller_scales = {
    1, 5, 10, 20, 40, 50, 80,
}
local bigger_scales = {
    100, 120, 140, 160, 180, 200,
    250, 300, 350, 400,
}
local function random_scale()
    return 200
    -- if rand(1, 6) == 1 then
    --     return smaller_scales[rand(1, #smaller_scales)]
    -- else return bigger_scales[rand(1, #bigger_scales)]
    -- end
end


local function go()

-- local xscl = 2.0
-- local yscl = 4.0
-- local zscl = 4.0
local xscl = random_scale() / 100
local yscl = random_scale() / 100
local zscl = random_scale() / 100
local r = RC(10)


    doing = false
local _, addrs = lib.find_all(0x02000000, 0x023fffff, ascii("Lfoot1"), nil, nil, true)
local __found, addr = lib.find(0x02000000, 0x023fffff, ascii("head11a"))
if __found then
    table.insert(addrs, addr)
end

for _, addr in pairs(addrs) do
if r() then
    xscl = random_scale() / 100
    yscl = random_scale() / 100
    zscl = random_scale() / 100
end
-- xscl = 400
xscl = 400
yscl = 250
local i = addr
for _ = 1, 30 do
local mesh = Nitro.find_mesh_range(i, 0x2fff)
if mesh then
    i = mesh.iend + 1
    -- printf("FOUND (from 0x%08X): 0x%08X, 0x%08X", addr, mesh.begin, mesh.iend)
Nitro.filter_mesh(mesh.begin, mesh.iend, function(addr, info)
    if info.name == vtx16.name then
        local pos = vtx16.read(addr)
        local _x = math.abs(pos.x)
        pos.x = pos.x * xscl
        pos.y = pos.y * yscl
        pos.z = pos.z * zscl
        vtx16.write(addr, pos)
    elseif info.name == vtxd.name then
        local pos = vtxd.read(addr)
        pos.x = pos.x * xscl
        pos.y = pos.y * yscl
        pos.z = pos.z * zscl
        vtxd.write(addr, pos)
    elseif info.name == vtxxy.name then
        local pos = vtxxy.read(addr)
        pos.x = pos.x * xscl
        pos.y = pos.y * yscl
        vtxxy.write(addr, pos)
    elseif info.name == vtxyz.name then
        local pos = vtxyz.read(addr)
        pos.y = pos.y * yscl
        pos.z = pos.z * zscl
        vtxyz.write(addr, pos)
    elseif info.name == vtxxz.name then
        local pos = vtxxz.read(addr)
        pos.x = pos.x * xscl
        pos.z = pos.z * zscl
        vtxxz.write(addr, pos)
    end
end)
else break
end
end

end

end

local waiting = true
function loop()
    if doing then return end
    if waiting then
        local addr = r32(0x021C5F70)
        if within(addr, 0x02000000, 0x023f0000) then
            local chunk = r32(addr + 0x38)
            -- grl\0
            if chunk == 0x006C7267 then
                waiting = false
                doing = true
                print("GO!!")
                lib.timer.setTimeout(10, go)
            end
        end
    else
        if r32(0x021C5F70) == 0 then
            waiting = true
        end
    end
end

-- video28で使ったイルーム
lib.irume.start(function()
    local head = 0x03ec8640
    local as = {}
    local prevs = {}
    local ps = {}
    local spd = {}
    local spd_r = RC(40)
    for i = 0, 15 do
        as[i] = head + 0x40*i
        prevs[i] = 0
        ps[i] = 0
        spd[i] = 1
    end
    local time = 0x2c
    local p1 = 0x12
    local p2 = 0x13
    local vib_speed = 0x25
    local vib_depth = 0x27
    local vol = 0x16
    local c = Cnt(5, #ps)
    return function()
        c()
        for i, a in pairs(as) do
            if spd_r() then
                spd[i] = rand(5, 15)/10
            end
            w16(a+vol, 0x100)
            ps[i] = math.mod(ps[i]+0x10+rand(-1,1), -0x800, 0x800)
            local _p = ps[i]
            _p = _p - 0x1000
            if _p < 0 then
                _p = 0x10000+_p
            end
            w16(a+p1, (_p>>8) | ((_p&0xff)<<8))
            local t = r8(a+time)
            if t > prevs[i] then
                t = round(t*spd[i]) + rand(-1, 1)
                t = clamp(t, 1, 0x20)
            end
            prevs[i] = t
            w8(a+time, t)
        end
    end
end)
```
