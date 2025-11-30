local module = {}
module.__index = module

local function _u(self, by)
	if self.Locked then
		return
	end

	self.Index = self.Index + by
	
	if self.Index <= 0 then
		self.Index = #self.Items
	end

	if self.Index > #self.Items then
		self.Index = 1
	end

	if self.ItemShake[self.Index] then
		self.ItemShake[self.Index] = 1
	end

	playsound("collect")
end

function module:Draw()
	if self.SelfDraw then
		self.SelfDraw(self)
	end

	if self.DrawIterate then
		for index, value in ipairs(self.Items) do
			self:DrawIterate(index, value, index == self.Index, (math.sin(timer * 10)) * (self.ItemShake[index] or 0))
		end
	end

	if self.SelfFinishDraw then
		self.SelfFinishDraw(self)
	end
end

function module:Update(dt)
	if self.SelfUpdate then
		self.SelfUpdate(self, dt)
	end

	for i, cur_value in ipairs(self.ItemShake) do
		self.ItemShake[i] = self.ItemShake[i] + ((- cur_value) * (dt * 10))
	end
end

function module:Select()
	if self.Selectable and self.Items[self.Index] then
		self.Items[self.Index][2]()
	end
end

function module.new(setup)
	setup = setup or {}

	local self = setmetatable({}, module)
	self.Locked = false
	self.Index = 1
	self.Items = setup.Items or {}
	self.Selectable = true

	self.ItemShake = {} do
		for _ in pairs(self.Items) do
			table.insert(self.ItemShake, 0)
		end
	end
	
	local function selectself()
		self:Select()
	end
	
	self.Keys = setup.Keys or {
		up = function()
			_u(self, -1)
		end;

		down = function()
			_u(self, 1)
		end;

		z = selectself;
		["return"] = selectself;
	};

	return self
end

return module
