
# レイトン教授 vs 逆転裁判 

## テキスト

文字コードは**Shift-JIS**。

`0x7*******`あたりにある？

ただし、会話データ再生など、特殊記法がASCIIで記載されている。

特殊記法:

- `<T>`: 謎
- `<F>`: 一瞬画面がフラッシュ
- `<I>`: 会話自動送り
- `<W(数字)>`: 文字送りを待機(大体60分の1?)
    - 文字を表示するタイミングをボイスに合わせるために結構細かく設定している
- `<V(数字)>`: 指定されたIDのボイスを再生
    - 現在ボイス再生中の場合は、そのボイスの再生が終わるまで文字送りも待機する
- `<MS"(モーション名)">`: 指定された名前のモーションを実行
- `</R>`: ページ送り
- `[漢字/ふりがな]`: ふりがな付き漢字
- 他にもまだまだあるっぽい...

<details>
<summary>例</summary>
<div>

```
冒頭のチェルミー => 0x7577668

                        83 60 83 46 83 8B 83 7E
                          チ    ェ    ル    ミ
81 5B 00 3C 56 30 30 30 31 30 3E 3C 52 30 2E 32
  ー  (S) <  V  0  0  0  1  0  >  <  R  0  .  2
3E 3C 57 33 30 3E 5B 8F E7 92 6B 2F 82 B6 82 E5
 >  <  W  3  0  >  [   冗    談   /   じ    ょ
82 A4 82 BE 82 F1 5D 82 B6 82 E1 82 C8 82 A2 81
  う    だ    ん   ]   じ    ゃ    な    い   。
42 3C 57 36 30 3E 82 C7 82 A4 82 B5 82 BD 82 E7
    <  W  6  0  >   ど    う    し    た    ら
81 41 3C 57 36 30 3E 0A 5B 8E D4 2F 82 AD 82 E9
   、  <  W  6  0  > \n  [   車   /    く   る
82 DC 5D 82 AA 82 A0 82 F1 82 C8 82 C9 5B 94 F2
  ま   ]   が    あ    ん    な    に   [   飛
2F 82 C6 5D 82 D1 5B 8F E3 2F 82 A0 5D 82 AA 82
 /   と   ]   び   [   上   /   あ   ]   が  る
E9 82 C1 82 C4 82 A2 82 A4 82 F1 82 BE 81 49 81
     っ    て    い    う    ん    だ    ！  ？
48 3C 2F 52 3E 00 83 60 83 46 83 8B 83 7E 81 5B
    <  /  R  > (S)  チ    ェ    ル    ミ    ー
00 3C 54 3E 3C 56 30 30 30 32 30 3E 3C 52 30 2E
(S) <  T  >  <  V  0  0  0  2  0  >  <  R  0  .
32 3E 3C 57 32 30 3E 3C 4D 53 22 82 B1 82 DC 82
 2  >  <  W  2  0  >  <  M  S  "   こ    ま  り
E8 22 3E 82 E2 82 EA 82 E2 82 EA 81 64 81 64 81
    "  >   や    れ    や    れ    ‥    ‥  。
42 3C 57 37 35 3E 5B 8E E8 2F 82 C4 5D 82 AA 82
    <  W  7  5  >  [   手   /   て   ]   が  か
A9 82 E8 82 F0 5B 8C A9 2F 82 DD 5D 82 C2 82 AF
     り    を   [   見   /   み   ]   つ    け
82 E9 82 C9 82 E0 81 41 3C 57 34 30 3E 0A 5B 8D
  る    に    も    、   <  W  4  0  > \n  [ 骨
9C 2F 82 D9 82 CB 5D 82 AA 5B 90 DC 2F 82 A8 5D
    /   ほ    ね   ]   が   [   折   /   お   ]
82 EA 82 BB 82 A4 82 C8 5B 8C BB 8F EA 2F 82 B0
  れ    そ    う    な   [   現    場   /   げ
82 F1 82 CE 5D 82 BE 82 C8 81 42 3C 2F 52 3E 00
  ん    ば   ]   だ    な    。   <  /  R  > (S)
83 60 83 46 83 8B 83 7E 81 5B 00 3C 54 3E 3C 56
  チ    ェ    ル    ミ    ー  (S) <  T  >  <  V
30 30 30 33 30 3E 3C 52 30 2E 32 3E 3C 57 32 30
 0  0  0  3  0  >  <  R  0  .  2  >  <  W  2  0
3E 81 67 82 A0 82 CC 5B 92 6A 2F 82 A8 82 C6 82
 >   “     あ    の   [   男   /   お    と  こ
B1 5D 81 68 82 C8 82 E7 81 41 3C 57 36 30 3E 82
    ]   ”     な    ら    、   <  W  6  0  > こ
B1 82 A4 82 A2 82 C1 82 BD 5B 89 F6 8E 96 8C 8F
     う    い    っ    た   [   怪    事    件
2F 82 A9 82 A2 82 B6 82 AF 82 F1 5D 82 E0 0A 3C
 /   か    い    じ    け    ん   ]   も  \n  <
57 33 35 3E 5B 89 F0 2F 82 C6 5D 82 AB 5B 96 BE
 W  3  5  >  [   解   /   と   ]   き   [   明
2F 82 A0 5D 82 A9 82 B7 82 CC 82 A9 82 E0 82 B5
 /   あ   ]   か    す    の    か    も    し
82 EA 82 F1 82 AA 81 64 81 64 81 42 3C 2F 52 3E
  れ    ん    が    ‥    ‥    。   <  /  R  >
00 00 00 00 D8 C9 36 00 E0 75 A7 08 74 78 A7 08
(ここで終わり)
```

</div>
</details>

## サウンド

`0x00******`領域を`6CC43400`で検索するとよい(それで得られたアドレスに`0x34`を足したのが再生速度)

## video32

### 冒頭チェルミー部分

```lua
local update_pitch = (function()
local addrs = {
    0x00340F70,
    0x003432EC,
    0x00345668,
    0x003479E4,
}

return function ()
    local pos = DS.key.get_mouse_pos()
    local x = clamp(pos.x, 0, 400)
    local y = clamp(pos.x, 0, 240)
    local p = 1.0 + (x-200)/400
    p = ftoi32(p)
    for _, a in pairs(addrs) do
        w32(a+0x34, p)
    end
end
end)()

local update_textbox_scale = (function()
    local h1 = 0x24c9a2c
    local v = ValueUpdater(35, 95, 130, VUO.addrand(-5, 5, 5))
    return function()
        v()
        local _v = v.v/100
        _v = _v * _v * _v * _v
        _v = ftoi32(_v)
        w32(h1, _v)
        w32(h1+4, _v)
    end
end)()

local h = 0x07B1A704
local v = 0
function loop()
    update_pitch()
    update_textbox_scale()
    w32(h, ftoi32(rand(5,30)/10))
    v = (v + 0.1) % 3
    w32(0x024c9a34, ftoi32(v))
end
```

### ムービーの字幕改変

```lua
---@type [int, int, string][]
local texts = {
{0, 0x07577BF3, -- ヘンなのは、アタマですか？ [...
"8377839382C882CC82CD81418341835E837D82C582B782A981480A5B88AB96822F82B982F182B982A25D"
},
{172, 0x07577C26, -- そう　[欲/まじょ]なくとも[...
"82BB82A481405B977E2F82DC82B682E55D82C882AD82C682E05B83528380834D95B22F82DC82B682E55D82CC5B906C81582F82DC82B682E55D82CD0A82BB82CC5B93C590AB2F82DC82B682E55D82F05B904D2F82DC82B682E582F15D82B682C482A282BD82E682A482BE"
},
{111, 0x07577C98, -- だから『[メガネ裁判/まじょさ...
"82BE82A982E781775B8381834B836C8DD994BB2F82DC82B682E582B382A282CE82F15D817882AA0A5B8D732F82DC82B65D82ED82EA82C482A282BD82F182BE82E68140838B815B8355815B8372815B8380"
},
{285, 0x07577CE9, -- [間女裁判/おじさいばん]‥‥
"5B8AD48F978DD994BB2F82A882B682B382A282CE82F15D81648164"
},
{259, 0x07577D08, -- 　
"8140"
},
{114, 0x07577D12, -- [魔女/まじょ]なんて‥‥ オ...
"5B96828F972F82DC82B682E55D82C882F182C4816481640A83498367835282CC838D837D839382C582B782E682CB8149"
},
{440, 0x07577D4F, -- このヤローは、とんだ[食/く]...
"82B182CC8384838D815B82CD814182C682F182BE5B90482F82AD5D82ED82B95B8ED22F82E082CC5D82C582B782ED8149"
},
{228, 0x07577D53, -- [反逆/はんぎゃく]の[罪/つ...
"5B94BD8B742F82CD82F182AC82E182AD5D82CC5B8DDF2F82C282DD5D82C55B938A8D962F82C682A482B282AD5D82B982E68142"
},
{912, 0x07577D5F, -- [確/たし]かに　[麻酔薬/ま...
"5B8A6D2F82BD82B55D82A982C981405B9683908C96F22F82DC82B682E582B382A282CE82F15D82CD5B91B68DDD2F82BB82F182B482A25D82B582BD82AF82EA82C70A5B8EC08DDB2F82B682C182B382A25D82C95B93538370834383762F82DC82D982A45D82F05B8E672F82C282A95D82C182BD82E082CC82CD82A282C882A2"
},
{294, 0x07577DE6, -- [パン屋さん/せいやくがいしゃ...
"5B8370839389AE82B382F12F82B982A282E282AD82AA82A282B582E15D5B936090E02F82C582F182B982C25D82CD0A5B97C72F82A25D82A25B97E12F82C282BD5D82A682C95B88D98B632F82B782AC5D82C882A982C182BD82F182BE82E6"
},
{394, 0x07577E33, -- 　
"8140"
},
{257, 0x07577E3D, -- うわー！ [イギリス/あたしの...
"82A482ED815B81490A5B8343834D838A83582F82A082BD82B582CC5D82BE82E6814981405B838D8393836883932F82A082BD82B582CC5D82BE82E68149"
},
{912, 0x07577E6C, -- [寝/ね]るほどくん [見/ぱ...
"5B90512F82CB5D82E982D982C782AD82F10A5B8CA92F82CF82F182E25D82C45B8CA92F82CF82F182E25D82C48149"
},
{203, 0x07577E97, -- うーりがとうございましたな‥‥
"82A4815B82E882AA82C682A482B282B482A282DC82B582BD82C881648164"
},
{191, 0x07577EA3, -- はじめまして。 エルシャール・...
"82CD82B682DF82DC82B582C481420A8347838B83568383815B838B8145838C83438367839382C65B905C2F82E082A45D82B582DC82B78142"
},
{102, 0x07577EAF, -- ‥‥あのさ　[真宵/まよい]ち...
"8164816482A082CC82B381405B905E8FAA2F82DC82E682A25D82BF82E182F10A5B8FAD2F82B782B15D82B5838F835082AA82ED82A982E782C882A282E68142"
},
{74, 0x07577EFB, -- もう　あいかわらず、 アブラ[...
"82E082A4814082A082A282A982ED82E782B881410A8341837583895B8ABE2F82A082B95D82C982DC82DD82EA82C45B8FC12F82AB5D82A682C482AD82EA83628149"
},
{292, 0x07577F1E, -- そんなコトじゃ イギリスの[法...
"82BB82F182C88352836782B682E18343834D838A835882CC5B964092EC2F82D982A482C482A25D82C55B88EA94D392862F82D082C682CE82F182B682E382A45D0A83698343837482F082C282AB82BE82B582C45B8B832F82C85D82A282C482BD0A82B682ED82E982D982C782AD82F18149"
},
{131, 0x07577F63, -- [今回/こんかい]は[弁、うお...
"5B8DA189F12F82B182F182A982A25D82CD5B95D9814182A482A882A882A882A882A882A882A882A8836281492F82D782F182B282B582AB82E582A482A982A282CC5D0A5B8F6F92A32F82B582E382C182BF82E582A45D82A482A482A482A482A482A482A481648164836281490A5B89F396C593492F82A982A282DF82C282C482AB5D82C85B8DD096EF2F82B382A282E282AD5D82F082E082BD82E782B582BD82E682A482C582B78142"
},
{221, 0x07577FC5, -- [法廷/ほうてい]に[立/た]...
"5B964092EC2F82D982A482C482A25D82C95B97A72F82BD5D82C282B182C682CD0A82C882AD82C882C182BF82E182C182BD836683468346815B835881490A5B91BC2F82D982A95D82CC8352836782CD81648164836E8362834C838A814182ED82A982E882DC82B982F18142"
},
{213, 0x07577FF3, -- おのれ‥‥ワシをダマしたなああ...
"82A882CC82EA81648164838F835682F0835F837D82B582BD82C882A082A082A082A0836281490A82B382B782AA814182C882E982D982C782AD82F10A82B782DD82E282A982C982BB82CC5B90672F82DD5D82F05B8BC689CE2F82B282A482A95D82C95B938A2F82C682A45D82B682E982D782B5"
},
{152, 0x07578008, -- はじめまして。 オジシャール・...
"82CD82B682DF82DC82B582C481420A8349835783568383815B838B8145838C83438367839382C65B905C2F82E082A45D82B582DC82B78142"
},
{143, 0x07578012, -- ま　なるほどくんに [流/なが...
"82DC814082C882E982D982C782AD82F182C90A5B97AC2F82C882AA5D82EA82C482A282E982CC82CD8164816481675B8C8C2F82BF5D816882C582B582E582A482A981480A5B96D82F82B15D82C15B925B2F82CF5D837E8357839382C95B92402F82BD82BD5D82AB5B89F32F82B182ED5D82B582C482DD82E682A482E68142"
},
{499, 0x07578057, -- これもすべて‥‥ あの“[大魔...
"82B182EA82E082B782D782C4816481640A82A082CC81675B91E596828F972F82A882A882DC82B682E55D816882CC5B8E648BC62F82B582ED82B45D82BE82A982E70A82A082BD82B582E0814182C882C982A95B94522F82E05D82E282B582C482DD82BD82A982C182BD82C88142"
},
{191, 0x07578012, -- な。なんでぼくなんだよ‥‥ （...
"82C8814282C882F182C582DA82AD82C882F182BE82E6816481640A816982AD8164816482AD82BB8362814982B182CC82DC82DC82BE82C60A82A082CC5B8BB02F82A882BB5D82EB82B582A25B964092EC2F82D982A482C482A25D82C95B88F82F82D05D82AB5B8F6F2F82BE5D82B382EA82C482B582DC82A481648164"
},
{139, 0x07578057, -- はじめまして。 [存在自体/そ...
"82CD82B682DF82DC82B582C481420A5B91B68DDD8EA991CC2F82BB82F182B482A282B682BD82A25D82AA81675B8DDF2F82C282DD5D816882C682C882E881415B8C592F82AF82A25D82C95B8F882F82B582E55D82B382EA82E90A82E682AD835683838378815B838B8145838C83438367839382C65B905C2F82E082A45D82B582DC82B78142"
},
}

local cooltime = 0
local idx = 0
local n = #texts
local id = "text"
local function start()
SET_LOOP(id, function()
    if cooltime > 0 then cooltime = cooltime - 1 end
    if cooltime == 0 then
        idx = idx + 1
        if idx == 1 then
            w32(0x07577BC8, r32(0x07577BB8))
            w32(0x07577BD0, r32(0x07577BC0))
        end
        local t = assert(texts[idx])
        printf("UPDATE %d", idx)
        lib.warr(t[2], htob(t[3].."00"))
        if idx == n then DELETE_LOOP(id)
        else
            cooltime = texts[idx+1][1]
        end
    end
end)
end

local update_pitch = (function()
local addrs = {
    0x00340F70,
    0x003432EC,
    0x00345668,
    0x003479E4,
}

return function ()
    local pos = DS.key.get_mouse_pos()
    local x = clamp(pos.x, 0, 400)
    local y = clamp(pos.x, 0, 240)
    local p = 1.0 + (x-200)/400
    p = ftoi32(p)
    for _, a in pairs(addrs) do
        w32(a+0x34, p)
    end
end
end)()

local watcher = lib.at(0x07577BA0)
local done = false
function loop()
    update_pitch()
    if done then return end
    if watcher:r32() ~= 0 then
        done = true
        lib.timer.setTimeout(20, function()
            print("START")
            start()
        end)
    end
end
```

## 3Dモデルの動き高速化? (video32では不使用)

```lua
local _, addrs = lib.find_all(0x02000000, 0x026fffff, htob("00000000000000005000000000000000"))
for i, _a in pairs(addrs) do
    local a = _a - 0x10
    local v = r32(a)
    if _3DS.lib.is_maybe_float(v) then
        w32(a, ftoi32(32))
    end
end
```

## vodeo32 裁判中のワキワキ

```lua
local update_pitch = (function()
local addrs = {
    0x00340F70,
    0x003432EC,
    0x00345668,
    0x003479E4,
}

return function ()
    local pos = DS.key.get_mouse_pos()
    local x = clamp(pos.x, 0, 400)
    local y = clamp(pos.x, 0, 240)
    local p = 1.0 + (x-200)/400
    p = ftoi32(p)
    for _, a in pairs(addrs) do
        w32(a+0x34, p)
    end
end
end)()

local h = 0x07B1A704
local v = ValueUpdater(45, -80, 50, "isin")
function loop()
    update_pitch()
    w32(h, ftoi32(v:next()/10))
end
```
