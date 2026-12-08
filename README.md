# 參數化可拆式線軸 Parametric Detachable Spool

參數化的線軸模型。改幾個數字就能產生不同尺寸的線軸，上蓋用螺紋鎖在軸心上，轉開就能裝線材。可以用網頁版即時調整、直接下載 STL，也可以用 OpenSCAD 開 `spool.scad`。

| 組合 | 剖面 | 列印擺放（`part = both`） |
|---|---|---|
| ![組合](docs/assembled.png) | ![剖面：上蓋插栓鎖進軸心內螺紋](docs/cutaway.png) | ![兩件側板朝下並排](docs/both.png) |

預設參數下，下座和上蓋的 STL 可以在 [Actions](../../actions) 最新一次執行的 artifact 裡下載。

## 網頁版：即時建模與匯出

![網頁版介面：左邊調參數，右邊即時顯示剖面](docs/gui.png)

用瀏覽器打開 `web/index.html` 就能用（雙擊即可），不用安裝任何東西。

- **即時更新**：拖動滑桿或輸入數字，3D 模型馬上重算。計算在背景執行緒進行，拖動時先顯示較粗的草稿，放開後補上完整精度
- **五種檢視**：組合、剖面、下座、上蓋、列印擺放。滑鼠拖曳旋轉、滾輪縮放
- **直接匯出 STL**：下座、上蓋各一個檔，或兩件放在同一個檔。檔名會帶上主要尺寸
- **參數檢查**：尺寸放不下時直接提示原因和上限
- **其他**：預設組合（焊錫線、漆包線小軸、耗材分裝），參數會記在瀏覽器裡，下次打開還在
- **對應指令**：顯示對應的 OpenSCAD 指令，可以用 `spool.scad` 產生同一個模型

網頁需要網路連線，因為 3D 引擎（three.js 和 manifold-3d）是從 jsDelivr 載入的。

網頁版和 `spool.scad` 用同一套尺寸公式，幾何引擎也是 OpenSCAD 新版用的 Manifold。自動測試會比對兩邊算出的體積，差距在 0.05 cm³ 以內，也會確認匯出的網格是封閉的實體、上蓋和下座組合後不會干涉。網址後面加上 `#selftest` 可以在瀏覽器裡跑同一套測試；加上 `#cutaway`、`#print` 等可以直接開在指定檢視。

## 特色

- **主要尺寸都能調**：高度、內徑（繞線的軸心）、外徑（側板）、線徑（固定孔）
- **兩件式、可拆**：下座是下側板加上中空軸心，上蓋是上側板加上一段螺紋插栓。逆時針轉開上蓋就能放線材
- **不用支撐**：兩件都是側板朝下列印，螺紋是 45° 牙型
- **三種固定孔**：孔徑依線徑自動決定
  - 軸心側面孔：線頭穿進中空的軸心裡
  - 下側板內圈孔：貼著軸心，線頭從側板背面穿出
  - 側板外緣孔：繞完後用來固定線尾
- **自動檢查參數**：尺寸放不下時會直接告訴你上限，例如中心軸孔最多能開多大。另外會估算大約能繞多少公尺的線

## 參數

| 參數 | 說明 | 預設 |
|---|---|---|
| `height` | 總高度，包含上下兩片側板。繞線寬度 = `height − 2 × flange_thickness` | 40 |
| `inner_diameter` | **內徑**：繞線處（軸心）的直徑 | 30 |
| `outer_diameter` | **外徑**：側板直徑，要比繞滿後的線圈大 | 80 |
| `wire_diameter` | **線徑**：固定孔直徑 = 線徑 + `hole_clearance` | 1.0 |
| `flange_thickness` | 側板厚度 | 2.4 |
| `bore_diameter` | 中心軸孔，用來穿軸或掛在架上。設 0 就不開孔 | 8 |
| `hub_wall` | 軸心壁厚，指內螺紋外側最薄的地方 | 2 |
| `plug_wall` | 上蓋插栓的壁厚 | 2 |
| `edge_chamfer` | 側板外緣倒角 | 0.6 |
| `hole_clearance` | 固定孔比線徑大多少 | 0.4 |
| `hub_hole` / `flange_hole` | 開不開軸心側面孔、下側板內圈孔 | 開 |
| `rim_holes` | 每片側板外緣的固定孔數量 | 2 |
| `thread_pitch` | 螺距 | 3 |
| `thread_length` | 螺紋長度，會自動限制在軸心高度內 | 10 |
| `thread_clearance` | 螺紋的徑向間隙。鎖不進去就加大，太鬆就減小 | 0.35 |
| `part` | 輸出哪個零件：`both`、`base`、`cap`、`assembled`、`cutaway` | both |
| `resolution` | 圓周細分數，越大越平滑，但算得越久 | 96 |

單位都是 mm。

螺紋的大小會跟著內徑自動算。中心軸孔的上限是：

```
最大 bore_diameter = inner_diameter − 2 × (hub_wall + plug_wall + 0.32 × thread_pitch + thread_clearance)
```

用預設值算出來是 19.4 mm。如果要掛在一般的耗材架上（軸孔大約 52 mm），內徑至少要 63 mm 左右。

## 使用方式

### 網頁版

打開 `web/index.html`，說明見[上面](#網頁版即時建模與匯出)。

### OpenSCAD

1. 安裝 [OpenSCAD](https://openscad.org/downloads.html)。建議用 **2024 年以後的 nightly 版**，選單 Edit → Preferences → Advanced 裡把 3D 引擎設成 **Manifold**，螺紋幾秒就算完。2021.01 正式版也能用，只是要算好幾分鐘
2. 開啟 `spool.scad`，從 Window → Customizer 打開參數面板
3. 調整參數，按 F5 預覽、F6 算圖，再按 F7 匯出 STL
4. `part` 選 `both` 會把兩件並排、直接可以列印；也可以分別選 `base`、`cap` 各自匯出

### 命令列

```bash
./scripts/export.sh -D height=50 -D inner_diameter=40 -D outer_diameter=100 -D wire_diameter=0.8
# 輸出到 out/spool_base.stl 和 out/spool_cap.stl
```

`./scripts/check.sh` 會用好幾組參數檢查模型，只求值不算圖，幾秒內就會跑完。
`python3 scripts/stlcheck.py out/*.stl` 會檢查匯出的 STL 是不是封閉的實體。

每次 push 時，GitHub Actions 會跑上面這些檢查，並用小、中、大三種尺寸確認上蓋鎖上後不會和下座互相干涉。網頁版則用 `node scripts/web-selftest.mjs` 在 Chromium 和 Firefox 裡跑自我測試，需要先安裝 Playwright。

### 線上

MakerWorld 的 Parametric Model Maker 可以直接讀 `spool.scad` 的 Customizer 參數，不用安裝任何東西。

## 列印建議

- 兩件都**側板朝下**列印，`part = both` 已經擺好這個方向，不需要支撐
- 層高 0.2 mm，牆 3 圈以上。PLA 或 PETG 都可以
- 螺紋鬆緊跟印表機有關：
  - 鎖不進去：`thread_clearance` 每次加 0.05
  - 太鬆會晃：每次減 0.05
- 線材很細時（例如 0.2 mm 漆包線），孔很小可能印不出來。可以把 `hole_clearance` 加大到 0.6 左右

## 安裝線材

1. 逆時針轉開上蓋
2. 線頭穿過軸心側面孔或下側板內圈孔固定
3. 開始繞線，或把已經繞好的線圈直接套上軸心
4. 順時針鎖回上蓋
5. 線尾穿過側板外緣孔固定

## 授權

[MIT](LICENSE)
