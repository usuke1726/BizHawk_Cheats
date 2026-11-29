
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

