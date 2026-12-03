
# FABSTYLE(3DS版)

文字コードはDS版と同じっぽい？


## 11/25 FabStyle15周年記念バグ(Discordにupしたやつ)

```lua
-- 中央位置アキラが登場する前に実行
lib.warr(0x0629196D, htob( -- 15周年… おめでたいですねェ...
"31358efc944e81630ab5d2c3dec0b2c3debdc81b4baa1b488163050505"
))

-- 中央位置アキラが登場した後に実行
local head = 0x00B0B140
local iend = 0x00B0CFFF

local function utof32(v)
    return (string.unpack(">f", string.pack(">I4", v)))
end
local function ftou32(v)
    return (string.unpack(">I4", string.pack(">f", v)))
end

local i = head
while i <= iend do
    i = i + 8
    for j = 1, 3 do
        local x = utof32(r32(i + 0))
        local y = utof32(r32(i + 4))
        local z = utof32(r32(i + 8))
        x = x * 3.0
        y = y * 3.0
        z = z + 1.0

        y = y - 2.0

        local x2 = math.abs(x)
        -- 15回だったどうかは忘れたけど大体その辺り
        local count = 15
        if within(y, -1, 1) and within(x2, 0, 1) then
            y = y + x2 * 0.1 * count
        end
        w32(i + 0, ftou32(x))
        w32(i + 4, ftou32(y))
        w32(i + 8, ftou32(z))
        i = i + 12
    end
end
```


## サウンド

`0x0623B598`や`0x0623B664`が該当?

623B5A0: ディレイ
623B5D3: p2 (ほぼ1byteのみ機能0x40で半音)
623B5DC: p1 (1byte)

## video28 主人公にしきがお

```lua
local function utof32(v)
    return (string.unpack(">f", string.pack(">I4", v)))
end
local function ftou32(v)
    return (string.unpack(">I4", string.pack(">f", v)))
end

local xscl, yscl, zscl = 1, 1, 1
local xd, yd, zd = 0, 0, 0

local function go(head, iend)
local i = head
while i <= iend do
    i = i + 8
    for j = 1, 3 do
        local x = utof32(r32(i + 0))
        local y = utof32(r32(i + 4))
        local z = utof32(r32(i + 8))
        x = x * xscl + xd
        y = y * yscl + yd
        z = z * zscl + zd
        w32(i + 0, ftou32(x))
        w32(i + 4, ftou32(y))
        w32(i + 8, ftou32(z))
        i = i + 12
    end
end
end

local head, iend

xscl, yscl, zscl = 4.0, 4.0, 1.0
go(0x0954D14, 0x0956F9F)

xscl, yscl, zscl = 8, 4, 1
xd, yd, zd = 0, -4, 1
go(0x0957420, 0x09577dF)

xscl, yscl, zscl = 8, 4, 1
xd, yd, zd = 0, -4, 1
go(0x0957800, 0x09590fF)

xscl, yscl, zscl = 8, 4, 1
xd, yd, zd = 0, -4, 1
go(0x0963000, 0x09646ff)
```


## video28 フレミングにしきがお

```lua
local function utof32(v)
    return (string.unpack(">f", string.pack(">I4", v)))
end
local function ftou32(v)
    return (string.unpack(">I4", string.pack(">f", v)))
end

local xscl, yscl, zscl = 1, 1, 1
local xd, yd, zd = 0, 0, 0

local function go(head, iend)
local i = head
while i <= iend do
    i = i + 8
    for j = 1, 3 do
        local x = utof32(r32(i + 0))
        local y = utof32(r32(i + 4))
        local z = utof32(r32(i + 8))
        x = x * xscl + xd
        y = y * yscl + yd
        z = z * zscl + zd
        w32(i + 0, ftou32(x))
        w32(i + 4, ftou32(y))
        w32(i + 8, ftou32(z))
        i = i + 12
    end
end
end

local head, iend

lib.fill_in(0x00a80000, 0x00a8ffff) -- 机を消す

xscl, yscl, zscl = 1, 1, 1.5
xd, yd, zd = -1, 0, 1
go(0xAB1678, 0xAC3fff)

xscl, yscl, zscl = 0.5, 1.5, 4.0
xd, yd, zd = 0, 0, 5
go(0xA906BC, 0xA93FFF)
```



## video28 フレミングボイスランダマイザ

```lua
local begin = 0x061B6538
local iend = 0x061BB7DF
local B, E = begin, iend
begin, iend = 0x061B8000, 0x061B8fff

local kouho = {
0x061BAF18,
0x061BAF40,
0x061BAF78,
0x061BAFB0,
0x061BAFE8,
0x061BAFF8,
0x061BB020,
0x061BB048,
0x061BB070,
0x061BB0B0,
0x061BB1D8,
0x061BAD70,
0x061BADB8,
0x061BADF0,
0x061BABE0,
0x061BAC10,
0x061BAC38,
0x061BAC48,
0x061BAC88,
0x061BAC90,
0x061BACC0,
}
local vs = {}
for i = B, E, 8 do
    vs[i] = r32(i)
    vs[i+4] = r32(i+4)
end

local function go(begin, iend)
    for i = begin, iend, 8 do
        local j = rand(-400, 400)
        local a = clamp(i + j*8, B, E&0xfffffff8)
        if within(j, -100, 200) then
            a = kouho[rand(1, #kouho)]
        end
        w32(i, assert(vs[a]))
        -- w32(i+4, vs[a+4]//4)
        w32(i+4, 0)
    end
end
go(0x061B8000, 0x061B8fff)
go(0x061Ba000, 0x061Baddf)

-- 外国人だわ、英語ダメなの
-- begin, iend = 0x061Ba000, 0x061Bafff

-- カーソル音
w32(0x061BB300, r32(0x061BADF0))

```

## メッシュデータ

ヒープメモリブロックから探す。

```
44 55 00 ** LL LL LL LL F0 4B 94 14 D0 64 95 14
<"DU" chunk> <L:length> <prev addr> <next addr>
00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 10
以降、データが続く
```

前後ブロックアドレスは、System BUSの方のアドレス。FCRAMから見るときは`0x14000000`を引いた値で見ればよい。

データ部分はoffset 0x10から(上の例だと、0が並んでいるところから)

例えば、以下のようにして探す。

```lua
lib.find_all(0x00000000, 0x00ffffff, {
0x44, 0x55, 0x00, nil,
nil, nil, nil, nil,
nil, nil, nil, nil,
nil, nil, nil, nil,
0,0,0,0, 0,0,0,0, 0,0,0,0,
})
```

上のコードで見つかったアドレス候補から、実際にメモリをいじってみて絞り込む。

※ただし、現時点では服や髪の毛などはうまくいかないかも？

```lua
local function test(addr)
    if r16(addr) ~= 0x5544 then
        printf("NOT DU (0x%08X)", addr)
        return
    end
    local length = r32(addr+4)
    local i = addr + 0x10
    local iend = addr + 0x10 + length
    -- 前半0x10 byteは無視
    i = i + 0x010
    while i+44 <= iend do
        -- 最初の12byteは頂点座標データ
        local x = itof32(r32(i + 0))
        local y = itof32(r32(i + 4))
        local z = itof32(r32(i + 8))
        -- 適当に座標をいじる
        x = x * 3.0
        y = y * 3.0
        z = z * 3.0
        y = y - 1

        w32(i + 0, ftoi32(x))
        w32(i + 4, ftoi32(y))
        w32(i + 8, ftoi32(z))
        i = i + 12

        -- その後8byteは無視
        -- 直後2byteをいじるとy座標がずれる?
        -- メッシュIDなどの情報?
        i = i + 8

        -- その直後12byteは影の付け方を決めるデータ?
        -- w32(i + 0, rand(0, 0xffffffff))
        -- w32(i + 4, rand(0, 0xffffffff))
        -- w32(i + 8, rand(0, 0xffffffff))
        i = i + 12

        -- その直後12byteはテクスチャのスケーリング?
        -- 先頭1byteはopacity(80～ff)
        -- add32(i+4, 0x100000) -- x方向
        -- add32(i+8, 0x100000) -- y方向
        i = i + 12
    end
end

local addrs = {
-- ... 事前に入手したアドレス
}

for _, addr in pairs(pick(addrs, {
-- いい感じに絞り込む
})) do
    test(addr)
end
```

## video29 ナルシストフレミング

```lua
-- 先に実行
lib.warr(0x06293123, htob( -- ウッソー！もうみんな、この マ...
"1b4bb3afbf1b48815b8149d3b3d0ddc58141bac90a1b4bcfbcde1b48c3de1b4bb2b91b48c3d91b4bccdad0ddb8de1b4890e690b6976cc60a826A826E8268bcc1acafc3d9ddbcdeacc5b2c98148050505"
))



local B = Nitro.Bound3D()
B:push(-0.862968, -0.330256, -0.735299)
B:push(0.861697, 1.913543, 1.413715)

local num_x = 10
local num_y = 10

---@type {x: number, y: number}[][]
local lat_orig = {}
---@type {x: number, y: number}[][]
local lat = {}

for i = 1, num_y+1 do
    local _yorig = {}
    local _y = {}
    local vy = (i-1)/num_y
    for j = 1, num_x+1 do
        local vx = (j-1)/num_x
        _y[j] = { x=vx, y=vy }
        _yorig[j] = { x=vx, y=vy }
    end
    lat_orig[i] = _yorig
    lat[i] = _y
end

local head = 0x00A90690

local length = r32(head+4)
local i = head + 0x10
local iend = head + 0x10 + length

---@type {x: {addr: int, v: number, orig: number, idx: int}, y: {addr: int, v: number, orig: number, idx: int}}[]
local points = {}

-- 前半0x10 byteは無視
i = i + 0x010
while i+44 <= iend do
    local x = itof32(r32(i+0))
    local y = itof32(r32(i+4))
    local xidx, yidx = num_x, num_y
    local x2 = B:xinv(x)
    local y2 = B:yinv(y)
    for _i = 1, num_y do
        local vy = (_i-1)/num_y
        local vy2 = _i/num_y
        if within(y2, vy, vy2) then
            yidx = _i
            break
        end
    end
    for _i = 1, num_x do
        local vx = (_i-1)/num_x
        local vx2 = _i/num_x
        if within(x2, vx, vx2) then
            xidx = _i
            break
        end
    end

    table.insert(points, {
        x = {addr=i, v=x, orig=x, idx=xidx},
        y = {addr=i+4, v=y, orig=y, idx=yidx},
    })
    -- 最初の12byteは頂点座標データ
    local z = itof32(r32(i + 8))
    z = z * 3.0
    w32(i + 8, ftoi32(z))
    i = i + 12

    i = i + 8
    -- その直後12byteは影の付け方を決めるデータ?
    i = i + 12
    -- その直後12byteはテクスチャのスケーリング?
    -- 先頭1byteはopacity(80～ff)
    -- add32(i+4, 0x100000) -- x方向
    -- add32(i+8, 0x100000) -- y方向
    i = i + 12
end

local function reset()
    lat_orig = {}
    lat = {}
    for i = 1, num_y+1 do
        local _yorig = {}
        local _y = {}
        local vy = (i-1)/num_y
        for j = 1, num_x+1 do
            local vx = (j-1)/num_x
            _y[j] = { x=vx, y=vy }
            _yorig[j] = { x=vx, y=vy }
        end
        lat_orig[i] = _yorig
        lat[i] = _y
    end
    local i = head + 0x10
    local iend = head + 0x10 + length
    for _, P in pairs(points) do
        local X, Y = P.x, P.y
        local xidx, yidx = num_x, num_y
        local x2 = B:xinv(X.orig)
        local y2 = B:yinv(Y.orig)
        for _i = 1, num_y do
            local vy = (_i-1)/num_y
            local vy2 = _i/num_y
            if within(y2, vy, vy2) then
                yidx = _i
                break
            end
        end
        for _i = 1, num_x do
            local vx = (_i-1)/num_x
            local vx2 = _i/num_x
            if within(x2, vx, vx2) then
                xidx = _i
                break
            end
        end
        X.idx = xidx
        Y.idx = yidx
    end
end


local function d_x()
    return rand(-10, 10)/(num_x*100)
end
local function d_y()
    return rand(-10, 10)/(num_y*100)
end

local update_nums = (function()
    local r = RC(60)
    local cx = Cnt(240)
    local cy = Cnt(240)
    return function()
        local changed = false
        if r() or cx() then
            cx.i = 0
            num_x = rand(4, 15)
            changed = true
        end
        if r() or cy() then
            cy.i = 0
            num_y = rand(4, 15)
            changed = true
        end
        if changed then
            reset()
        end
    end
end)()

lib.fill_in(0x00a80000, 0x00a8ffff) -- 机を消す

local r = RC(20)

SET_LOOP("fr_main", function()
    update_nums()
    for i = 2, num_y do
        for j = 2, num_x do
            local x = lat[i][j].x
            local y = lat[i][j].y
            if r() then
                x = lat_orig[i][j].x
                y = lat_orig[i][j].y
            else
                x = clamp(x + d_x(), lat[i][j-1].x, lat[i][j+1].x)
                y = clamp(y + d_y(), lat[i-1][j].y, lat[i+1][j].y)
            end
            lat[i][j].x = x
            lat[i][j].y = y
        end
    end
    for _, P in pairs(points) do
        local X, Y = P.x, P.y
        local xi, yi = X.idx, Y.idx
        local x = lerp(lat[yi][xi].x, lat[yi][xi+1].x, B:xinv(X.v))
        local y = lerp(lat[yi][xi].y, lat[yi+1][xi].y, B:yinv(Y.v))
        x = B:xlerp(x)
        y = B:ylerp(y)
        x = x * 7
        y = y * 5 - 2
        w32(X.addr, ftoi32(x))
        w32(Y.addr, ftoi32(y))
    end
end)

lib.irume.start(function()
    local head = 0x0623B300
    local m = lib.at(head)
    local t = 0x34
    local p1 = 0x78
    local p2 = 0x6f
    local as = {}
    for i = 0, 17 do
        as[i] = head + i*0xcc
    end
    return function()
        for i, a in pairs(as) do
            w8(a+p1, rand(-2,2))
            w8(a+p2, rand(-60, 0x60))
            m:with(a+t):Tadd16(1, rand(-3,2), 1)
        end
    end
end)
```

## video29 アキラ

```lua
local B = Nitro.Bound3D()
B:push(-0.884998, -0.364406, -0.721227)
B:push(0.885128, 1.835434, 1.352261)

local num_x = 10
local num_y = 10

---@type {x: number, y: number}[][]
local lat_orig = {}
---@type {x: number, y: number}[][]
local lat = {}

for i = 1, num_y+1 do
    local _yorig = {}
    local _y = {}
    local vy = (i-1)/num_y
    for j = 1, num_x+1 do
        local vx = (j-1)/num_x
        _y[j] = { x=vx, y=vy }
        _yorig[j] = { x=vx, y=vy }
    end
    lat_orig[i] = _yorig
    lat[i] = _y
end

local head = 0x00B0B090

local length = r32(head+4)
local i = head + 0x10
local iend = head + 0x10 + length

---@type {x: {addr: int, v: number, orig: number, idx: int}, y: {addr: int, v: number, orig: number, idx: int}}[]
local points = {}

-- 前半0x10 byteは無視
i = i + 0x010
while i+44 <= iend do
    local x = itof32(r32(i+0))
    local y = itof32(r32(i+4))
    local xidx, yidx = num_x, num_y
    local x2 = B:xinv(x)
    local y2 = B:yinv(y)
    for _i = 1, num_y do
        local vy = (_i-1)/num_y
        local vy2 = _i/num_y
        if within(y2, vy, vy2) then
            yidx = _i
            break
        end
    end
    for _i = 1, num_x do
        local vx = (_i-1)/num_x
        local vx2 = _i/num_x
        if within(x2, vx, vx2) then
            xidx = _i
            break
        end
    end

    table.insert(points, {
        x = {addr=i, v=x, orig=x, idx=xidx},
        y = {addr=i+4, v=y, orig=y, idx=yidx},
    })
    -- 最初の12byteは頂点座標データ
    local z = itof32(r32(i + 8))
    z = z * 3.0
    w32(i + 8, ftoi32(z))
    i = i + 12

    i = i + 8
    -- その直後12byteは影の付け方を決めるデータ?
    i = i + 12
    -- その直後12byteはテクスチャのスケーリング?
    -- 先頭1byteはopacity(80～ff)
    -- add32(i+4, 0x100000) -- x方向
    -- add32(i+8, 0x100000) -- y方向
    i = i + 12
end

local function reset()
    lat_orig = {}
    lat = {}
    for i = 1, num_y+1 do
        local _yorig = {}
        local _y = {}
        local vy = (i-1)/num_y
        for j = 1, num_x+1 do
            local vx = (j-1)/num_x
            _y[j] = { x=vx, y=vy }
            _yorig[j] = { x=vx, y=vy }
        end
        lat_orig[i] = _yorig
        lat[i] = _y
    end
    local i = head + 0x10
    local iend = head + 0x10 + length
    for _, P in pairs(points) do
        local X, Y = P.x, P.y
        local xidx, yidx = num_x, num_y
        local x2 = B:xinv(X.orig)
        local y2 = B:yinv(Y.orig)
        for _i = 1, num_y do
            local vy = (_i-1)/num_y
            local vy2 = _i/num_y
            if within(y2, vy, vy2) then
                yidx = _i
                break
            end
        end
        for _i = 1, num_x do
            local vx = (_i-1)/num_x
            local vx2 = _i/num_x
            if within(x2, vx, vx2) then
                xidx = _i
                break
            end
        end
        X.idx = xidx
        Y.idx = yidx
    end
end

local xd_scl = 10
local yd_scl = 10

local function d_x()
    return rand(-xd_scl, xd_scl)/(num_x*100)
end
local function d_y()
    return rand(-yd_scl, yd_scl)/(num_y*100)
end

local update_nums = (function()
    local r = RC(40)
    local cx = Cnt(45)
    local cy = Cnt(45)
    return function()
        local changed = false
        if r() or cx() then
            cx.i = 0
            num_x = rand(4, 15)
            changed = true
        end
        if r() or cy() then
            cy.i = 0
            num_y = rand(4, 15)
            changed = true
        end
        if r() then xd_scl = rand(5, 50) end
        if r() then yd_scl = rand(5, 50) end
        if changed then
            reset()
        end
    end
end)()

local r = RC(20)

SET_LOOP("fr_main", function()
    update_nums()
    for i = 2, num_y do
        for j = 2, num_x do
            local x = lat[i][j].x
            local y = lat[i][j].y
            if r() then
                x = lat_orig[i][j].x
                y = lat_orig[i][j].y
            else
                x = clamp(x + d_x(), lat[i][j-1].x, lat[i][j+1].x)
                y = clamp(y + d_y(), lat[i-1][j].y, lat[i+1][j].y)
            end
            lat[i][j].x = x
            lat[i][j].y = y
        end
    end
    for _, P in pairs(points) do
        local X, Y = P.x, P.y
        local xi, yi = X.idx, Y.idx
        local x = lerp(lat[yi][xi].x, lat[yi][xi+1].x, B:xinv(X.v))
        local y = lerp(lat[yi][xi].y, lat[yi+1][xi].y, B:yinv(Y.v))
        x = B:xlerp(x)
        y = B:ylerp(y)
        x = x * 3
        y = y * 3 - 2
        w32(X.addr, ftoi32(x))
        w32(Y.addr, ftoi32(y))
    end
end)
```

## video29 レオ 面長

```lua
local function test(addr)
    if r16(addr) ~= 0x5544 then
        printf("NOT DU (0x%08X)", addr)
        return
    end
    local length = r32(addr+4)
    local i = addr + 0x10
    local iend = addr + 0x10 + length
    -- 前半0x10 byteは無視
    i = i + 0x010
    while i+44 <= iend do
        -- 最初の12byteは頂点座標データ
        local x = itof32(r32(i + 0))
        local y = itof32(r32(i + 4))
        local z = itof32(r32(i + 8))
        -- 適当に座標をいじる
        x = x * 3.0
        y = y * 4.0
        z = z * 3.0
        y = y - 1

        w32(i + 0, ftoi32(x))
        w32(i + 4, ftoi32(y))
        w32(i + 8, ftoi32(z))
        i = i + 12

        -- その後8byteは無視
        -- 直後2byteをいじるとy座標がずれる?
        -- メッシュIDなどの情報?
        i = i + 8

        -- その直後12byteは影の付け方を決めるデータ?
        -- w32(i + 0, rand(0, 0xffffffff))
        -- w32(i + 4, rand(0, 0xffffffff))
        -- w32(i + 8, rand(0, 0xffffffff))
        i = i + 12

        -- その直後12byteはテクスチャのスケーリング?
        -- 先頭1byteはopacity(80～ff)
        -- add32(i+4, 0x100000) -- x方向
        add32(i+8, 0xc0000) -- y方向
        i = i + 12
    end
end



local done = false
function loop()
    if done then return end
    if r32(0xB30770) ~= 0 then
        done = true
        test(0x00B10F10)
    end
end

lib.irume.start(function()
    local head = 0x0623B300
    local m = lib.at(head)
    local t = 0x34
    local delay = 0x3c
    local p1 = 0x78
    local p2 = 0x6f
    local as = {}
    local ds = {}
    local c =  Cnt(7, 2)
    for i = 0, 17 do
        as[i] = head + i*0xcc
        ds[i] = 0
    end
    local r = RC(10)
    return function()
        c()
        local _p = (c.i*2-1)*0x40
        for i, a in pairs(as) do
            if r() then ds[i] = rand(0,4) end
            w8(a+delay, ds[i])
            w8(a+p2, _p)
        end
    end
end)


lib.warr(0x06292FE0, htob( -- ……もう アゴは出すな
"81638163d3b30a1b4bb1bade1b48ca8f6fbdc5050505"
))
-- 少し遅れて実行
lib.warr(0x06292FED, htob( -- それより 覚悟は いいかね？
"bfdad6d80a8a6f8ce5ca0ab2b2b6c88148050505"
))
lib.warr(0x06293025, htob( -- 今時、 デブ以外 銃撃戦
"8da18e9e81410a1b4bc3deccde1b4888c88a4f0a8f658c8290ed050505"
))
```
