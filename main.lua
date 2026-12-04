  -- AseType v0.2.0
  -- Keyboard-driven pixel art controller & HUD for Aseprite

  local plugin_ref = nil

  -- デフォルト設定（plugin.preferences に自動保存）
  local default_prefs = {
     prof_arrows  = true,   -- カーソルキー
     prof_emacs   = true,   -- Emacs風 (P/N/B/F)
     prof_vi      = false,  -- Vi風 (K/J/H/L)
     fast_step    = 4,      -- Shift押し移動時の歩幅
     space_toggle = false,  -- Spaceキーを MOVE <-> AUTO_DRAW のトグルにするか
     hud_compact  = false   -- コンパクト表示モード
  }

  -- 内部状態
  local state = {
     x = 0,
     y = 0,
     cursor_size = 1,
     mode = "MOVE",        -- "MOVE", "AUTO_DRAW", "AUTO_ERASE", "STEP_DRAW", "SELECT"
     focus = "ACTIVE",     -- "ACTIVE", "INACTIVE"
     action = "IDLE",      -- "IDLE", "TYPING", "ERASING"
     sel_start_x = nil,
     sel_start_y = nil,
     step_toggle = true    -- STEP_DRAW用の交互フラグ
  }

  local hud_dlg = nil

  -- 設定の初期化・取得
  local function get_prefs()
     if not plugin_ref then return default_prefs end
     for k, v in pairs(default_prefs) do
        if plugin_ref.preferences[k] == nil then
           plugin_ref.preferences[k] = v
        end
     end
     return plugin_ref.preferences
  end

  -- 座標をキャンバス内に収める
  local function clamp_cursor(sprite)
     if not sprite then return end
     local max_x = math.max(0, sprite.width - state.cursor_size)
     local max_y = math.max(0, sprite.height - state.cursor_size)
     state.x = math.max(0, math.min(state.x, max_x))
     state.y = math.max(0, math.min(state.y, max_y))
  end

  -- キャンバス上の選択範囲（仮想カーソル）を更新
  local function update_canvas_cursor()
     local sprite = app.sprite
     if not sprite then return end
     clamp_cursor(sprite)

     if state.mode == "SELECT" and state.sel_start_x and state.sel_start_y then
        local x1 = math.min(state.sel_start_x, state.x)
        local y1 = math.min(state.sel_start_y, state.y)
        local x2 = math.max(state.sel_start_x, state.x) + state.cursor_size
        local y2 = math.max(state.sel_start_y, state.y) + state.cursor_size
        sprite.selection = Selection(Rectangle(x1, y1, x2 - x1, y2 - y1))
     else
        sprite.selection = Selection(Rectangle(state.x, state.y, state.cursor_size, state.cursor_size))
     end
     app.refresh()
  end

  -- AseType専用ピクセル履歴スタック（Selection履歴と完全分離）
  local history = { undo = {}, redo = {} }

  local function push_undo_snapshot()
   local cel = app.cel
   if not cel then return end
   table.insert(history.undo, {
		     cel = cel,
		     image = cel.image:clone(),
		     pos = Point(cel.position.x, cel.position.y)
   })
   if #history.undo > 50 then table.remove(history.undo, 1) end
   history.redo = {}
  end

  local function step_pixel_history(is_redo)
   local src = is_redo and history.redo or history.undo
   local dst = is_redo and history.undo or history.redo
   local snap = table.remove(src)
   if not snap or not snap.cel then return end

   table.insert(dst, {
		     cel = snap.cel,
		     image = snap.cel.image:clone(),
		     pos = Point(snap.cel.position.x, snap.cel.position.y)
   })

   snap.cel.image = snap.image
   snap.cel.position = snap.pos
   update_canvas_cursor()
  end

-- ドットを打つ・消す処理（SELECTモード時は選択範囲全体を塗りつぶし・消去）
local function ensure_cel(sprite)
   if app.cel then return app.cel end
   if sprite and app.layer and app.frame then
	return sprite:newCel(app.layer, app.frame)
   end
   return nil
end

local function get_draw_color(sprite, is_erase)
   if is_erase then
	if sprite.colorMode == ColorMode.INDEXED then
	   return sprite.transparentColor
	else
	   return app.pixelColor.rgba(0, 0, 0, 0)
	end
   else
	if sprite.colorMode == ColorMode.INDEXED then
	   return app.fgColor.index
	elseif sprite.colorMode == ColorMode.GRAY then
	   return app.fgColor.grayPixel
	else
	   return app.fgColor.rgbaPixel
	end
   end
end

local function draw_box_raw(image, cel, x1, y1, x2, y2, color)
   for py = y1, y2 do
	for px = x1, x2 do
	   local lx = px - cel.position.x
	   local ly = py - cel.position.y
	   if lx >= 0 and lx < image.width and ly >= 0 and ly < image.height then
	      image:drawPixel(lx, ly, color)
	   end
	end
   end
end

local function paint_at_pos(px, py, is_erase)
   local sprite = app.sprite
   local cel = ensure_cel(sprite)
   if not sprite or not cel then return end

   local color = get_draw_color(sprite, is_erase)
   local image = cel.image
   push_undo_snapshot()

   app.transaction(function()
	   draw_box_raw(image, cel, px, py, px + state.cursor_size - 1, py + state.cursor_size - 1, color)
   end)

   state.action = is_erase and "ERASING" or "TYPING"
   update_canvas_cursor()
end

local function paint_at_cursor(is_erase)
   if state.mode == "SELECT" and state.sel_start_x and state.sel_start_y then
	local sprite = app.sprite
	local cel = ensure_cel(sprite)
	if not sprite or not cel then return end

	local color = get_draw_color(sprite, is_erase)
	local image = cel.image
	local x1 = math.min(state.sel_start_x, state.x)
	local y1 = math.min(state.sel_start_y, state.y)
	local x2 = math.max(state.sel_start_x, state.x) + state.cursor_size - 1
	local y2 = math.max(state.sel_start_y, state.y) + state.cursor_size - 1

	push_undo_snapshot()

	app.transaction(function()
	      draw_box_raw(image, cel, x1, y1, x2, y2, color)
	end)

	state.action = is_erase and "ERASING" or "TYPING"
	update_canvas_cursor()
   else
	paint_at_pos(state.x, state.y, is_erase)
   end
end

-- 2点間をブレゼンハムのアルゴリズムで隙間なくライン補間描画・消去
local function paint_line(x0, y0, x1, y1, is_erase)
   local sprite = app.sprite
   local cel = ensure_cel(sprite)
   if not sprite or not cel then return end

   local color = get_draw_color(sprite, is_erase)
   local image = cel.image
   push_undo_snapshot()

   app.transaction(function()
	   local dx = math.abs(x1 - x0)
	   local dy = math.abs(y1 - y0)
	   local sx = (x0 < x1) and 1 or -1
	   local sy = (y0 < y1) and 1 or -1
	   local err = dx - dy

	   local cur_x, cur_y = x0, y0
	   while true do
	      draw_box_raw(image, cel, cur_x, cur_y, cur_x + state.cursor_size - 1, cur_y + state.cursor_size - 1, color)
	      if cur_x == x1 and cur_y == y1 then break end
	      local e2 = 2 * err
	      if e2 > -dy then
		 err = err - dy
		 cur_x = cur_x + sx
	      end
	      if e2 < dx then
		 err = err + dx
		 cur_y = cur_y + sy
	      end
	   end
   end)

   state.action = is_erase and "ERASING" or "TYPING"
   update_canvas_cursor()
end


  -- スポイト機能（カーソル位置の色を前景色に取得）
  local function pick_color()
     local cel = app.cel
     if not cel then return end
     local lx = state.x - cel.position.x
     local ly = state.y - cel.position.y
     local img = cel.image
     if lx >= 0 and lx < img.width and ly >= 0 and ly < img.height then
        local px = img:getPixel(lx, ly)
        app.fgColor = Color(px)
     end
  end

  -- 安全復帰（MOVEモードへリセット）
  local function reset_to_move()
     state.mode = "MOVE"
     state.sel_start_x = nil
     state.sel_start_y = nil
     state.action = "IDLE"
     update_canvas_cursor()
  end

  -- モード切替ヘルパー（突入時に現在位置へ即時適用）
  local function toggle_mode(target_mode)
     if state.mode == target_mode then
        reset_to_move()
     else
        state.mode = target_mode
        state.sel_start_x = nil
        state.sel_start_y = nil

        if target_mode == "SELECT" then
           state.sel_start_x = state.x
           state.sel_start_y = state.y
           update_canvas_cursor()
        elseif target_mode == "AUTO_DRAW" or target_mode == "STEP_DRAW" then
           paint_at_cursor(false)
        elseif target_mode == "AUTO_ERASE" then
           paint_at_cursor(true)
        else
           update_canvas_cursor()
        end
     end
  end

  -- カーソル移動処理
  local function move_cursor(dx, dy, is_fast)
     local sprite = app.sprite
     if not sprite then return end
     local prefs = get_prefs()
     local step = is_fast and prefs.fast_step or 1

     local prev_x, prev_y = state.x, state.y
     state.x = state.x + (dx * step)
     state.y = state.y + (dy * step)
     clamp_cursor(sprite)

     if state.mode == "AUTO_DRAW" then
        paint_line(prev_x, prev_y, state.x, state.y, false)
     elseif state.mode == "AUTO_ERASE" then
        paint_line(prev_x, prev_y, state.x, state.y, true)
     elseif state.mode == "STEP_DRAW" then
	if is_fast then
	   state.step_toggle = true
	   paint_at_cursor(false)
	else
	   state.step_toggle = not state.step_toggle
	   if state.step_toggle then
	      paint_at_cursor(false)
	   else
	      update_canvas_cursor()
	   end
	end
     else
	state.action = "IDLE"
	update_canvas_cursor()
     end
  end

  -- 前方宣言
  local show_ase_type_hud

  -- 設定ダイアログ（画面中央に開くモーダル）
  local function open_settings_dialog()
     local prefs = get_prefs()
     local sdlg = Dialog{ title = "AseType Settings (v0.2.0)" }

     sdlg:separator{ text = "Active Movement Profiles (Multiple Allowed)" }
     sdlg:check{ id = "prof_arrows", text = "Arrow Keys (Up/Down/Left/Right)", selected = prefs.prof_arrows }
     sdlg:check{ id = "prof_emacs",  text = "Emacs Style (P/N/B/F)", selected = prefs.prof_emacs }
     sdlg:check{ id = "prof_vi",     text = "Vi Style (K/J/H/L)", selected = prefs.prof_vi }

     sdlg:separator{ text = "Behavior & View" }
     sdlg:number{ id = "fast_step", label = "Shift+Move Step (px):", text = tostring(prefs.fast_step), decimals = 0 }
     sdlg:check{ id = "space_toggle", text = "Space Key Toggles MOVE <-> AUTO_DRAW", selected = prefs.space_toggle }
     sdlg:check{ id = "hud_compact", text = "Compact HUD Mode", selected = prefs.hud_compact }

     sdlg:separator()
     sdlg:button{
	text = "Save & Close",
	onclick = function()
	   prefs.prof_arrows  = sdlg.data.prof_arrows
	   prefs.prof_emacs   = sdlg.data.prof_emacs
	   prefs.prof_vi      = sdlg.data.prof_vi
	   prefs.fast_step    = math.max(1, tonumber(sdlg.data.fast_step) or 4)
	   prefs.space_toggle = sdlg.data.space_toggle
	   prefs.hud_compact  = sdlg.data.hud_compact
	   sdlg:close()
	   if hud_dlg then
	      local b = hud_dlg.bounds
	      show_ase_type_hud(b.x, b.y)
	   end
	end
     }
     sdlg:show()
  end

  -- HUDの描画処理
  local function draw_hud(gc)
     local prefs = get_prefs()
     local w, h = gc.width, gc.height

     -- モード別のテーマカラー
     local mode_colors = {
	MOVE       = Color{ r = 70,  g = 140, b = 220 },
	AUTO_DRAW  = Color{ r = 60,  g = 180, b = 90  },
	AUTO_ERASE = Color{ r = 210, g = 70,  b = 70  },

	STEP_DRAW  = Color{ r = 170, g = 90,  b = 210 },
	SELECT     = Color{ r = 220, g = 180, b = 50  }
     }
     local accent = mode_colors[state.mode] or Color{ r = 100, g = 100, b = 100 }
     -- 背景全体をしっかりクリア（サイズ変更時の残骸防止）
     gc.color = (state.focus == "ACTIVE") and Color{ r = 34, g = 36, b = 40 } or Color{ r = 22, g = 22, b = 25 }
     gc:fillRect(Rectangle(0, 0, w, h))
     gc.color = (state.focus == "ACTIVE") and accent or Color{ r = 80, g = 80, b = 85 }
     gc.strokeWidth = 2
     gc:strokeRect(Rectangle(1, 1, w - 2, h - 2))
     -- ヘッダー（モードバッジ・座標・選択色スウォッチ）
     gc.color = accent
     gc:fillRect(Rectangle(8, 8, 96, 20))
     gc.color = Color{ r = 255, g = 255, b = 255 }
     gc:fillText(state.mode, 14, 12)
     -- 座標＆サイズ表示
     local info_txt = string.format("X:%d Y:%d [%dx%d]", state.x, state.y, state.cursor_size, state.cursor_size)
     gc:fillText(info_txt, 112, 12)
     -- 現在の前景色スウォッチ
     gc.color = app.fgColor
     gc:fillRect(Rectangle(w - 32, 8, 22, 20))
     gc.color = Color{ r = 255, g = 255, b = 255 }
     gc.strokeWidth = 1
     gc:strokeRect(Rectangle(w - 32, 8, 22, 20))
     if prefs.hud_compact then
	gc.color = Color{ r = 180, g = 180, b = 190 }
	gc:fillText("[M] Move  [Tab] Expand  [?] Cfg", 10, 34)
	return
     end
     -- スタンダード表示時の操作ガイド（半角スペース整形済み）
     gc.color = Color{ r = 210, g = 215, b = 225 }
     local active_profs = {}
     if prefs.prof_arrows then table.insert(active_profs, "Arrows") end
     if prefs.prof_emacs  then table.insert(active_profs, "P/N/B/F") end
     if prefs.prof_vi     then table.insert(active_profs, "K/J/H/L") end
     gc:fillText("Move: " .. table.concat(active_profs, "+") .. " (+Shift:Fast)", 10, 38)
     local space_desc = prefs.space_toggle and "[Space] ToggleDraw" or "[Space] Draw"
     gc:fillText(space_desc .. "  [X] Erase  [I] Pick  [U/R] Undo/Redo", 10, 58)
     gc:fillText("[M] SafeMove  [D] AutoDraw  [E] AutoErase", 10, 78)
     gc:fillText("[S] StepDraw  [V] Select    [[ / ]] Size", 10, 98)
     gc:fillText("[Tab] Compact  [R-Click / ?] Settings", 10, 118)
  end
  -- HUDウィンドウの生成・起動
  show_ase_type_hud = function(keep_x, keep_y)
     local prefs = get_prefs()
     if hud_dlg then
	hud_dlg:close()
     end
     if app.sprite then
	local sel = app.sprite.selection
	if not sel.isEmpty then
	   state.x = sel.bounds.x
	   state.y = sel.bounds.y
	end
	update_canvas_cursor()
     end
     local w = prefs.hud_compact and 230 or 350
     local h = prefs.hud_compact and 54 or 142
     hud_dlg = Dialog{
	title = "AseType v0.2.0",
	notitlebar = false,
	onclose = function()
	   hud_dlg = nil
	end
     }
     hud_dlg:canvas{
	id = "hud_canvas",
	width = w,
	height = h,
	focus = true,
	onpaint = function(ev)
	   draw_hud(ev.context)
	end,
	onmousedown = function(ev)
	   state.focus = "ACTIVE"
	   if ev.button == MouseButton.RIGHT then
	      open_settings_dialog()
	   else
	      hud_dlg:repaint()
	   end
	end,
	onkeydown = function(ev)
	   state.focus = "ACTIVE"
	   local p = get_prefs()
	   local k = ev.key
	   local c = ev.code
	   local fast = ev.shiftKey
	   -- 1. 移動判定（有効なプロファイルをすべてチェック）
	   local moved = false
	   if p.prof_arrows then
	      if c == "ArrowUp"        then move_cursor(0, -1, fast); moved = true
	      elseif c == "ArrowDown"  then move_cursor(0,  1, fast); moved = true
	      elseif c == "ArrowLeft"  then move_cursor(-1, 0, fast); moved = true
	      elseif c == "ArrowRight" then move_cursor( 1, 0, fast); moved = true
	      end
	   end
	   if not moved and p.prof_emacs then
	      if k == "p" or k == "P"     then move_cursor(0, -1, fast); moved = true
	      elseif k == "n" or k == "N" then move_cursor(0,  1, fast); moved = true
	      elseif k == "b" or k == "B" then move_cursor(-1, 0, fast); moved = true
	      elseif k == "f" or k == "F" then move_cursor( 1, 0, fast); moved = true
	      end
	   end
	   if not moved and p.prof_vi then
	      if k == "k" or k == "K"     then move_cursor(0, -1, fast); moved = true
	      elseif k == "j" or k == "J" then move_cursor(0,  1, fast); moved = true
	      elseif k == "h" or k == "H" then move_cursor(-1, 0, fast); moved = true
	      elseif k == "l" or k == "L" then move_cursor( 1, 0, fast); moved = true
	      end
	   end
	   -- 2. アクション＆モード操作
	   if not moved then
	      if k == "m" or k == "M" or c == "Escape" then
		 reset_to_move()
	      elseif c == "Space" or k == " " or c == "Enter" then
		 if p.space_toggle then
		    toggle_mode("AUTO_DRAW")
		 else
		    paint_at_cursor(false)
		 end
	      elseif k == "x" or k == "X" or c == "Backspace" then
		 paint_at_cursor(true)
	      elseif k == "i" or k == "I" then
		 pick_color()
	      elseif k == "u" or k == "U" then
		 step_pixel_history(false)
	      elseif k == "r" or k == "R" then
		 step_pixel_history(true)
	      elseif k == "d" or k == "D" then
		 toggle_mode("AUTO_DRAW")
	      elseif k == "e" or k == "E" then
		 toggle_mode("AUTO_ERASE")
	      elseif k == "s" or k == "S" then
		 toggle_mode("STEP_DRAW")
	      elseif k == "v" or k == "V" then
		 toggle_mode("SELECT")
	      elseif k == "[" then
		 state.cursor_size = math.max(1, state.cursor_size - 1)
		 update_canvas_cursor()
	      elseif k == "]" then
		 state.cursor_size = math.min(16, state.cursor_size + 1)
		 update_canvas_cursor()
	      elseif c == "Tab" then
		 p.hud_compact = not p.hud_compact
		 local b = hud_dlg.bounds
		 ev:stopPropagation()
		 show_ase_type_hud(b.x, b.y)
		 return
	      elseif k == "?" or k == "/" then
		 open_settings_dialog()
	      end
	   end
	   hud_dlg:repaint()
	   ev:stopPropagation()
	end
     }
     hud_dlg:show{ wait = false }
     if keep_x and keep_y then
	local b = hud_dlg.bounds
	hud_dlg.bounds = Rectangle(keep_x, keep_y, b.width, b.height)
     end
  end
  -- プラグイン初期化（Aseprite起動時に自動実行）
  function init(plugin)
     plugin_ref = plugin
     plugin:newCommand{
	id = "asetype_open_hud",
	title = "AseType: Open / Focus Controller HUD",
	group = "file_scripts",
	onclick = function()
	   show_ase_type_hud()
	end
     }
     plugin:newCommand{
	id = "asetype_open_settings",
	title = "AseType: Settings",
	group = "file_scripts",
	onclick = function()
	   open_settings_dialog()
	end
     }
  end
  function exit(plugin)
     if hud_dlg then
	hud_dlg:close()
     end
  end
