local AppearText = {}
AppearText.__index = AppearText

function AppearText:Update(dt)
	self.__TimeSpawn = self.__TimeSpawn + dt

	if self.__TimeSpawn > self.Lifetime then
		self.RemoveFlag = true
	end
end

function AppearText:Draw()
	graphics.setColor(1, 1, 1, 0.5 + math.sin(game.Timer * 4) * 0.3)
	graphics.setFont(assets.HUDFont)
	graphics.printf(self.Text, (1 - (math.min(self.__TimeSpawn, 0.5) / 0.5)) * boundaries.w, boundaries.h * 0.5, boundaries.w, "center")
end

function AppearText.new(text, lifetime)
	local self = setmetatable({
		Text = text or "Hello world!";
		Lifetime = lifetime or 1;
		RenderPriority = 101;
		RemoveFlag = false;
		__TimeSpawn = 0;
	}, AppearText)

	return self
end

return AppearText
