  # ⌨️🎨 AseType (v0.2.0 Alpha)

> Pixeling like typing...  
> Dotting like typing...  
>Type Your "DOTTOE" with AseType!!  
>
> **レトロ職人のようにキーボードでドットを打とう！ / Type your pixels like a retro artisan!**  
> **Aseprite** のための、キーボード＆アーケードスティック操作特化型コントローラー＆ステータスHUD拡張機能です。  
> A keyboard-driven (and arcade-stick friendly!) pixel art controller & HUD extension for **Aseprite**.

[日本語](#-日本語) | [English](#-english)

---

## 🇯🇵 日本語

### ✨ AseType とは？

AseType は、80年代のレトロPC（PC-88/98、MSX、X68000など）でキーボードをパチパチ叩いてドット絵を打っていた頃の心地よさと、アーケードスティックのようなキビキビした操作感を現代の Aseprite に持ち込む拡張機能です。
マウス操作による手首の疲れを軽減したいとき、スマホやタブレットでの操作にわずらわしさを感じたとき、資料を持ちながら片手で操作したいとき、あるいはJoyToKeyやSteam入力を介してジョイスティックでドット絵を描きたいときに最適です！

### 🌟 主な機能 (v0.2.0)

• 多彩な描画・選択モード:  
• MOVE — キーボード操作でキャンバス上を自由にカーソル移動  
• AUTO_DRAW — カーソル移動と同時に連続描画（Shift 高速移動時もブレゼンハム補間で途切れず描画）  
• AUTO_ERASE — カーソル移動と同時に連続消去（高速移動時もライン補間対応）  
• STEP_DRAW — 1px移動時は1マス飛ばしの点線描画、Shiftキー併用による高速移動時は着地点ごとに等間隔で点打ち  
• SELECT — キーボード操作で矩形選択範囲を拡張し、Space で選択範囲の塗りつぶし、X で選択範囲の消去が可能  
• カスタマイズ＆コンパクトHUD: Tab キーでHUDを最小化してキャンバスの視界を広く保てるほか、設定画面（? またはHUD右クリック）から Space キーのトグル動作切替や移動歩幅を変更できます。  
• 複数移動プロファイルの同時有効化: カーソルキー、Emacs風（P/N/B/F）、Vi風（K/J/H/L）、などを同時に有効化可能。作業中に姿勢を変えて両手操作から片手操作に切り換えても、設定を切り替えることなくシームレスに操作できます。  
• 安心の [M] 安全復帰キー: どの描画・選択モードからでも [M]（または Esc）ひとつで、誤爆のないニュートラルな MOVE モードへ即座に復帰できます。コンピューターを操作している人が、画面上の何もないところにカーソルを置いてマウスをカチカチしたりしているのをよく見かけますよね。そういう、「作業してる感」が欲しいというフラストレーションを解消しつつ、きちんと誤動作は防ぐという、さりげなく重要な機能です(*^^*)。  
### 🚀 インストール方法

1. package.json と main.lua をダウンロードします（またはReleasesから .aseprite-extension を入手します）。
2. 手動でパッケージ化する場合は、package.json と main.lua の2つを選択して .zip 形式で圧縮し、拡張子を .aseprite-extension に変更します。
3. Aseprite を開き、メニューから以下を選択します：
Edit > Preferences > Extensions > Add Extension
4. 作成した .aseprite-extension ファイルを選択して OK を押します。
5. 上部メニューの以下からHUDを起動します：
File > Scripts > AseType: Open / Focus Controller HUD
(※ヒント：Edit > Keyboard Shortcuts から AseType: Open / Focus Controller HUD に好きなショートカットキー（例：Alt+A）を割り当てておくと、起動直後やキャンバス操作からいつでも一発でHUDを呼び出せて便利です！)

### 🎮 基本操作一覧（初期設定）


キー	操作内容
矢印キー / P N B F	-- カーソル移動（1px）  
Shift + 移動キー	-- 高速移動（初期設定：4px単位）コマンド名愛称 : ジョウント  
M / Esc	-- MOVE（通常移動モード）へ安全復帰  
Space / Enter	-- カーソル位置にドットを打つ（SELECT モード時は選択範囲全体を塗りつぶし／設定で AUTO_DRAW トグルに変更可）  
X / Backspace	-- カーソル位置のドットを消す（SELECT モード時は選択範囲全体を消去）  
I	-- スポイト（カーソル位置の色を前景色に取得）  
U / R	-- AseTypeコマンドの、Undo（元に戻す） / Redo（やり直す）  
D	-- AUTO_DRAW（連続描画モード）の切り替え  
E	-- AUTO_ERASE（連続消去モード）の切り替え  
S	-- STEP_DRAW（ステップ描画モード）の切り替え  
V	-- SELECT（範囲選択モード）の切り替え  
[ / ]	-- カーソルサイズの縮小 / 拡大（1x1 〜 16x16）  
Tab	-- HUDのコンパクト表示 / 標準表示の切り替え  
? / HUD上で右クリック	-- 設定ダイアログを開く  


## 🇬🇧 English


### ✨ What is AseType?

AseType brings the tactile joy of 80s retro computer pixel-pushing and arcade-style precision into modern Aseprite.
Whether you want to rest your mouse hand, draw pixel art on a handheld device, or hook up an arcade stick via JoyToKey / Steam Input, AseType turns your keyboard into a dedicated pixel-art controller!

### 🌟 Features (v0.2.0)

• Multi-Profile Simultaneous Movement: Enable Arrow Keys, Emacs-style (P/N/B/F), and Vi-style (K/J/H/L) at the same time—switch postures effortlessly without changing settings!
• [M] Safe-Move Reset Key: Press [M] (or Esc) from any mode to immediately return to the neutral MOVE state and prevent accidental strokes.
• Versatile Drawing & Selection Modes:
• MOVE — Navigate the canvas freely.
• AUTO_DRAW — Paint continuously as you move, with Bresenham line interpolation so fast Shift-moves never leave gaps.
• AUTO_ERASE — Erase continuously as you move, with line interpolation support.
• STEP_DRAW — Alternating 1px dotted lines on normal steps, or evenly spaced stamps at each landing spot on fast Shift-moves.
• SELECT — Expand rectangular selections with the keyboard, then fill the entire selection with Space or clear it with X.
• Customizable & Compact HUD: Press Tab to shrink the HUD for maximum canvas space, or open Settings (? / Right-Click) to customize fast-move step size and Space key toggle behavior.

### 🚀 Installation

1. Download package.json and main.lua (or the .aseprite-extension package from Releases).
2. If building manually, select both package.json and main.lua, compress them into a .zip file, and rename the extension to .aseprite-extension.
3. Open Aseprite and go to:
Edit > Preferences > Extensions > Add Extension
4. Select your .aseprite-extension file and click OK.
5. Launch the HUD from:
File > Scripts > AseType: Open / Focus Controller HUD
(Tip: Assign a keyboard shortcut such as Alt+A to AseType: Open / Focus Controller HUD in Edit > Keyboard Shortcuts so you can summon or refocus the HUD in a single keystroke!)

### 🎮 Default Controls


Key	Action  
Arrows / P N B F	-- Move cursor (1px)  
Shift + Move	-- Fast move (default: 4px step) Move Cursor just like Jaunting. (๑•̀ㅁ•́๑)  
M / Esc	-- Safe reset to MOVE mode  
Space / Enter	-- Draw pixel at cursor (fills entire selection in SELECT mode; optional AUTO_DRAW toggle in Settings)  
X / Backspace	-- Erase pixel at cursor (clears entire selection in SELECT mode)  
I	-- Eyedropper (Pick color at cursor)  
U / R	-- Undo / Redo AseType actions  
D	-- Toggle AUTO_DRAW mode  
E	-- Toggle AUTO_ERASE mode  
S	-- Toggle STEP_DRAW mode  
V	-- Toggle SELECT mode  
[ / ]	-- Decrease / Increase cursor size (1x1 – 16x16)  
Tab	-- Toggle Compact / Standard AseType Window HUD  
? / Right-Click	-- Open Settings dialog  


## 🗺️ Roadmap / 今後の開発予定

• v0.1.0: 基本移動、複数プロファイル同時対応、HUD・基本モード実装 / Core keyboard movement, multi-profile support, basic HUD & modes
• v0.2.0 (In Progress):
• [M] 安全復帰キー、高速移動時のライン補間、STEP_DRAW モード、専用 Undo/Redo、選択範囲塗りつぶし・消去 / [M] safe-move key, line interpolation, STEP_DRAW mode, dedicated Undo/Redo, selection fill & erase
• 残りの v0.2.0 予定タスクの実装・調整 / Remaining planned v0.2.0 enhancements & polish
• Future: カスタム .aseprite アニメーションスキン対応（待機・打鍵連動・コンボ・非アクティブ時のおやすみゴースト演出） / Custom .aseprite animated mascot skins (idle, typing, combo, and sleepy ghost mode when inactive!)

## 📜 License & Copyright / ライセンス・著作権

現在は初期アルファ開発段階のため、すべての権利を留保しています（オープンソースライセンスおよび配布条件については今後のリリースで公開予定です）。
All rights reserved (Proprietary during early alpha development). Licensing terms for open-source / distribution will be announced in future releases.
