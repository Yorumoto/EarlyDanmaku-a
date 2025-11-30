local BossStates = {}
BossStates.__index = BossStates

function BossStates:update(dt)
	if self.SaveMarginTime <= 0 then
		if self.__StateIndex == 0 then
			self:seekState(1)
		end

		self.Timer = self.Timer - dt

		if self.Timer <= 0 then
			self.__Boss.Health = 0
			return
		end

		if not self.SaveMarginSetHealth then
			self.__Boss.MaxHealth = self.SaveMarginSetHealthAmount
			self.__Boss.Health = self.__Boss.MaxHealth
			self.SaveMarginSetHealth = true
		end

		if self.__MainUpdate then
			self:__MainUpdate(self.__Boss, self.States, dt)
		end
	else
		self.SaveMarginTime = self.SaveMarginTime - dt

		if self.DefaultMainUpdate then
			self:DefaultMainUpdate(self.__Boss, self.States, dt)
		end
	end
end

function BossStates:Dead()
	return self.__StateIndex < 0
end

function BossStates:seekState(stateIndex)
	-- -1 is explosion
	if self.__MainEnd then
		self:__MainEnd(self.__Boss, self.States)
	end

	game:Nerf(true)

	if self.__StateIndex == -1 then
		self.__StateIndex = -2
		self.__Boss.Health = 0
		self.__Boss.HealthDepleted = function() return true end
		return
	end
	
	local finalHealth = 400
	local finalTimer = 30

	local mainUpdate = nil
	local initFunction = nil

	table.cleardict(self.States)

	for key, value in pairs(stateIndex == -1 and self.ExplosionStateConstructor or self.__BehaviorData[stateIndex]) do
		if key == "StartHealth" then
			finalHealth = value
		elseif key == "StartTimer" then
			finalTimer = value
		elseif key == "MainUpdate" then
			mainUpdate = value
		elseif key == "MainInit" then
			initFunction = value
		elseif key == "MainEnd" then
			self.__MainEnd = value
		else
			self.States[key] = value
		end
	end

	assert(mainUpdate ~= nil, "StateIndex of " .. stateIndex .. " has no MainUpdate")

	self.__Boss.MaxHealth = 1e9
	self.__Boss.Health = self.__Boss.MaxHealth

	self.Timer = finalTimer
	self.SaveMarginTime = self.SetSaveMarginTime or 0

	self.SaveMarginSetHealthAmount = finalHealth
	self.SaveMarginSetHealth = false

	self.__MainUpdate = mainUpdate

	self.__StateIndex = stateIndex

	if initFunction then
		initFunction(self, self.__Boss, self.States)
	end
end

--[[

[
	{
		StartHealth: 1000
		StartTimer: 60
		MainUpdate: (controller, boss, states, dt) => nil
		...states: any
	}
]

]]--

function BossStates:proceed()
	self:seekState(self.__StateIndex >= #self.__BehaviorData and -1 or (self.__StateIndex + 1))
	return self.__StateIndex == -2
end

function BossStates:neutral()
	self.__Boss.MaxHealth = 9999
	self.__Boss.Health = 9999
end

function BossStates.new(bossEnemy, behaviorData, saveMarginTime)
	assert(behaviorData ~= nil and #behaviorData > 0, "behaviorData is nil or no behaviorData")

	local self = setmetatable({
		__Boss = bossEnemy;
		__BehaviorData = behaviorData;

		__MainUpdate = nil;
		__MainEnd = nil;

		Timer = 0;
		States = {};

		__StateIndex = 0;

		SetSaveMarginTime = saveMarginTime or 0.15;
		SaveMarginTime = saveMarginTime or 0.15;
		SaveMarginSetHealth = false;
		SaveMarginSetHealthAmount = 0;

		DefaultMainUpdate = nil;
		ExplosionStateConstructor = {
			MainInit = function(boss)
				game.AttachedHealth = nil
				boss.Health = 9999
				boss.Harmful = false
				print("ExplosionStateConstructor not set!")
			end;

			MainUpdate = function()end
		};
	}, BossStates)

	self:neutral()

	function bossEnemy.HealthDepleted()
		return self:proceed()
	end

	return self
end

return BossStates
