local scene = {}
-- local demo_shoot_timer = 0
local render_priorities = {}

local every_entity = game.every_entity

local function fill_render_priority(entity, group_number)
	if not render_priorities[group_number] then
		render_priorities[group_number] = {}
	end

	render_priorities[group_number][#render_priorities[group_number]+1] = entity
end

local function get_render_priority(_, entity, type)
	if not entity.Draw then
		return
	end
		
	fill_render_priority(entity, entity.RenderPriority and entity.RenderPriority or 0)
end

local function enemy_health()	
	if not game.AttachedHealth then
		return
	end

	local ref = game.AttachedHealth
	local div = (ref.Health or 0) / (ref.MaxHealth or 1)
	
	local cx, cy = ref:GetCenter()

	graphics.setLineWidth(10)
	graphics.setColor(1, 1, 1, 0.3)

	local size = math.max(ref.Width, ref.Height)

	graphics.circle("line", cx, cy, size)
	
	graphics.setColor(1, 1, 1, 1)

	local origin = -math.pi*0.5
	graphics.arc("line", "open", cx, cy, size, origin, origin+(math.pi*2*div))

	graphics.setFont(assets.HUDFont)

	local attackTimer = ref.AttackTimer or (ref.BossControlState and ref.BossControlState.Timer or nil)

	if attackTimer then
		local cos = 0.5 + (math.sin(game.Timer * 10) * 0.5)

		graphics.setColor(attackTimer <= 10 and {0.8, cos, cos} or {1, 1, 1, 1})
		local attack_timer_text = (attackTimer < 10 and "0" or "") .. string.format("%.2f", attackTimer)
		graphics.print(attack_timer_text, boundaries.w * 0.5, 55, 0, 1, 1, assets.HUDFont:getWidth(attack_timer_text) * 0.5)
	end
end

local function last_item()
	local lastTime = game.Timer - game.LastItemTime

	if lastTime > 0.5 then
		return
	end

	local lastItemText = ("ITEM %d"):format(game.CollectedItems)
	graphics.setFont(assets.HUDFont)
	graphics.setColor(1, 1, 1, 1 - (lastTime / 0.5))
	graphics.print(lastItemText, game.LastItemX - assets.HUDFont:getWidth(lastItemText) * 0.5, game.LastItemY + 10)
end

local game_canvas = love.graphics.newCanvas(boundaries.w, boundaries.h)

local function draw_objects()
	
	graphics.push()

	graphics.clear()
	

	graphics.translate(game.TranslateX, game.TranslateY)

	if game.BGLevel then
		graphics.push()
		game.BGLevel()
		graphics.pop()
	end

	graphics.setCanvas(game_canvas)
	graphics.clear()

	table.cleardict(render_priorities)	
	every_entity(get_render_priority)


	for _, group in pairs(render_priorities) do
		for _, item in ipairs(group) do
			if item then
				item:Draw()
			end
		end
	end

	graphics.setCanvas()

	graphics.setColor(1, 1, 1, 1)
	graphics.draw(game_canvas, 0, 0)

	for i = 1, 6 do
		graphics.setColor(1-(i*0.1), 1, 1 - (i*0.125), 0.1)
		graphics.draw(game_canvas, i*1.5, i*1.5)
	end
	
	-- hud shit
	
	enemy_health()

	last_item()
	

	graphics.pop()

	hud:Draw()
	-- graphics.print(tostring(game.BossTime), 10, 400)
end

local function draw()
	draw_objects()    
    -- draw_text()    
end

local function update_entity(_, entity, type, dt)
	if entity.Update and (game.Player == entity or not game.Freezing) then
		entity:Update(dt)
	end
end

local function handle_level(dt)
	-- print(game.EventIndex, game.Events)
	
	game.Timer = game.Timer + dt

	if not game.BossTime then
		if game.LevelBonusTimer <= 0 then
			game.EventTimer = game.EventTimer + dt
		end

		game.LevelBonusTimer = game.LevelBonusTimer - dt
	end

	if game.EventIndex > #game.Events then
		return
	end

	local next_event = game.Events[game.EventIndex]
	
	if next_event.Time >= game.EventTimer then
		return
	end

	if next_event.Function then
		next_event.Function(unpack(next_event.Args))	
	end

	game.EventIndex = game.EventIndex + 1
end

function scene.update(dt)
	hud:Update(dt)
	
	if (game.Paused or game.PauseTimer > 0) then
		if not game.Paused and game.PauseTimer > 0 then
			game.PauseTimer = game.PauseTimer - dt
			
			if game.PauseTimer <= 0 then
				current_selection = nil
			end
		end

		
		return
	end

	local freezing = keyboard.isDown("r")

	if game.Freezing and not freezing then
		game.Timer = game.Timer + game.FreezeDelta

		--[[every_entity(function(_, entity, type, dt)
			if entity.Update and entity ~= game.Player then
				entity:Update(dt)
			end
		end, game.FreezeDelta)]]--
	elseif freezing then
		game.FreezeDelta = game.FreezeDelta + dt
	else
		game.FreezeDelta = 0
	end

	game.Freezing = freezing

	dt = dt * game.GameSpeed * ((#game.Entities >= 550) and 0.3 or 1)
	handle_level(dt)
	every_entity(update_entity, dt)
	cleanuptable(game.Entities)

	game.ShakeIntensity = game.ShakeIntensity + (-game.ShakeIntensity) * (dt * 3)
	game.TranslateX = math.random(-5, 5) * game.ShakeIntensity
	game.TranslateY = math.random(-5, 5) * game.ShakeIntensity
end

function scene.setup(level, bgDraw)
	
    game:Setup()
	game:ParseLevel(level)
	game.BGLevel = bgDraw
	
	connections.keypressed = {
		escape = function()
			game:Pause(not game.Paused)
		end;
	}
end

scene.draw = draw

return scene
