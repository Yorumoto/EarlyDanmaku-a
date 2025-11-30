local module = {}
local FONT = assets.HUDFont
local SMALL_FONT = assets.FloatingNumberFont
-- print(FONT)

local score_interpolate, last_score, score_interpolate_inc

local BOMB_ICON = assets.power_star
local HEART_ICON = assets.heart
local DSP_SIZE = 45

local SETUP_SIZE_SCALE = {{BOMB_ICON, "Bomb"}, {HEART_ICON, "Heart"}}
local scales = {}

for _, data in ipairs(SETUP_SIZE_SCALE) do
	local image, name = unpack(data)
	scales[name] = {
		w = DSP_SIZE / image:getWidth();
		h = DSP_SIZE / image:getHeight()
	}
end

function module:Reset()
	score_interpolate = 0
	last_score = 0
	score_interpolate_inc = 0
end

function module:Warp()
	score_interpolate = game.Score
end

function module:Update(dt)
	if game.Score ~= last_score then
		local dif = game.Score - last_score
		local new_inc = dif / 48

		if new_inc > score_interpolate_inc then
			score_interpolate_inc = new_inc
		end
	end

	score_interpolate = score_interpolate + score_interpolate_inc

	if score_interpolate > game.Score then
		score_interpolate = game.Score
		score_interpolate_inc = 0
	end

	last_score = game.Score
end

function module:Draw()
	graphics.setColor(0.3, 0.3, 0.3, 1)
	graphics.rectangle('fill', 440, 35, 155, 14)

	graphics.setColor(1.0, 1.0, 1.0, 1.0)
	graphics.setFont(FONT)
	graphics.print(string.format("%.11i", score_interpolate), 10, 10)

	if game.Score > score_interpolate and game.Player then
		graphics.setColor(1, 1, 1, 0.8)
		graphics.setFont(SMALL_FONT)
		graphics.print(string.format("+%.10i", game.Score - score_interpolate), game.Player.X, game.Player.Y - 10)
	end

	graphics.setColor(1, 1, 1, 1)
	
	graphics.setFont(SMALL_FONT)
	graphics.draw(HEART_ICON, 300, 10, 0, scales.Heart.w, scales.Heart.h)
	graphics.draw(BOMB_ICON, 370, 10, 0, scales.Bomb.w, scales.Bomb.h)
	graphics.setColor(0.0, 0.0, 0.0, 1)
	graphics.print(math.max(game.Lives, 0), 315, 23)
	graphics.setColor(1.0, 1.0, 1.0, 1.0)
	graphics.print(game.Bombs, 385, 28)
	
	graphics.print(("Power: %.2f"):format(game.Player.Power), 440, 12)
	graphics.rectangle('fill', 440, 35, 155 * (game.Player.Power / 3), 14)
	
	graphics.setFont(FONT)

	graphics.print("Graze", 650, 10)
	graphics.print(string.format("%.3i", game.Graze), 800, 10)

	graphics.setFont(SMALL_FONT)
	graphics.print(("time: %.2fs"):format(game.Timer), 20, boundaries.h - 100)
	graphics.print(("event: %.2fs"):format(game.EventTimer), 20, boundaries.h - 80)
	graphics.print(("event #: %02d/%02d"):format(game.EventIndex, #game.Events), 20, boundaries.h - 60)
	graphics.print(("entity #: %02d"):format(#game.Entities), 20, boundaries.h - 40)
end

return module
