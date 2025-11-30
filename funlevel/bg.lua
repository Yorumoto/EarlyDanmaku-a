local angles = {
	{-1, 0.75},
	{0, 0.5},
	{1, 4.6},
	{-2, 1.5}
}

return function()
	local timer = game.Timer

	graphics.rotate(math.sin(timer * 0.5) * 0.15)
	graphics.translate(-boundaries.w * 0.5, -boundaries.h * 0.5)
	graphics.translate(boundaries.w * 0.5, boundaries.h * 0.5)

	graphics.setColor(1, 1, 1, 0.45)
	graphics.setLineWidth(2)

	for y = 1, 8 do
		for i = 1, 9 do
			local gameTimerY = math.floor((timer * 100) % 350)
			graphics.rectangle("line", (150 * ((game.Timer % 2) / 2) * (y % 2 == 0 and -1 or 1)) + ((i - 2) * 150), -175 + ((y - 2) * 175) + gameTimerY, 150, 150)
		end
	end

	for rooti = 0, 6 do
		local _x = 200 + ((rooti * 100) % (boundaries.w - 200))
		local _y = -400 + ((timer * 250) % (250*15.75)) - (rooti * 400)

		if _y > -400 and _y < boundaries.h + 400 then
			for sin = 1, 4 do
				graphics.setColor(1, 1, 1, 0.2)
				graphics.circle("fill", _x, _y, 70 + math.sin((40 * math.cos(rooti)) + (sin * 0.65) + (game.Timer * 5)) * (30 + (sin * .1)))
			end

			graphics.setColor(1, 1, 1, 0.8)
			graphics.setLineWidth(7)

			for i, angle in ipairs(angles) do
				local t = ((i * 0.5) * (game.Timer * (i % 2 == 0 and -1 or 1)))
				graphics.arc("line", "open", _x, _y, 100 + ((i / #angles) * 60) + math.cos((game.Timer * 2) + i + rooti) * 20, angle[1] + t + rooti, angle[2] + t + rooti, 20)
			end
		end
	end

	-- apply rotation
	
end
