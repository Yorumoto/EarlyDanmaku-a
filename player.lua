local module = {}
module.__index = module
module.__type = "Player"

--[[
  PLAYER STATES:
  1: Alive
  2: Dead
]]--

local PLAYER_COLOR = {1.0, 1.0, 1.0, 1.0}
local PLAYER_SPEED = 600
local SLOWDOWN_KEY = "lshift"
local SHOOT_KEY = "z"
local BOMB_KEY = "x"
local BULLET_COLOR = {0.1, 0.3, 0.85, 1.0}
local SHOOT_DELAY = 0.025

local vectors = {
	left = {-1, 0};
	right = {1, 0};
	up = {0, -1};
	down = {0, 1};
}

local states = {}

local function hit_tag(hitted, bullet)
	local bulletCenterX, bulletCenterY = bullet:GetCenter()

	if typeof(hitted) == "Bullet" then
		game.Spawn(Item.new, bulletCenterX, bulletCenterY, 0.1, false)
		hitted.RemoveFlag = true
		return
	end

	if not bullet.Bomb then
		game.Spawn(CircleParticle.new, bulletCenterX, bulletCenterY, math.random(100, 300) / 1500, bullet.Size, bullet.Size * 1.5)
	end

	hitted.Health = hitted.Health - (bullet.DamageRadius or 1.25)
	playsound(hitted.Health / hitted.MaxHealth >= 0.25 and 'hit' or 'hit2')
	game.Score = game.Score + (25 * (bullet.DamageRadius or 1.5))
	return hitted.Health > 0 and not bullet.Bomb
end

local function get_enemies()
	local t = {}

	for _, v in ipairs(game.Entities) do
		if typeof(v) == "Enemy" and not v.CannotTarget then
			table.insert(t, v)	
		end
	end

	return t
end

local function get_enemies_and_bullets()
	local t = {}

	for _, v in ipairs(game.Entities) do
		if (typeof(v) == "Enemy" and not v.CannotTarget) or (typeof(v) == "Bullet" and not v.Bomb and v.Collisions[1][1] ~= get_enemies) then
			table.insert(t, v)	
		end
	end

	return t
end

local function third_bullet_behavior(bullet, dt)
	bullet.XVel = bullet.XVel + (0 - bullet.XVel) * (dt * 10)
	bullet.YVel = bullet.YVel - 2.5 * dt
	
	if bullet.Lifetime <= 0 then
		bullet.Fencing = true
	end

	bullet.Lifetime = bullet.Lifetime - dt
end

states[1] = function(self, dt)
	if self.ForcefieldTimer > 0 then
		self.ForcefieldTimer = self.ForcefieldTimer - dt
	
		-- print("visisble timer", self.VisibleTimer)
		if self.VisibleTimer <= 0 then
			self.VisibleByForcefield = not self.VisibleByForcefield
			-- print(self.VisibleByForcefield)
			self.VisibleTimer = self.Starting.VisibleTimer
		else self.VisibleTimer = self.VisibleTimer - dt	
		end
	end

	local frame_speed  = keyboard.isDown(SLOWDOWN_KEY) and 0.35 or 1

	-- self.X, self.Y = love.mouse.getX() + 100, love.mouse.getY() + 150

	for key_name, vector in pairs(vectors) do
		if keyboard.isDown(key_name) then
			self.X = self.X + ((vector[1] * PLAYER_SPEED) * dt) * frame_speed
			self.Y = self.Y + ((vector[2] * PLAYER_SPEED) * dt) * frame_speed
			
			-- print(self.X, boundaries.w)
			self.X = math.clamp(self.X, 0, boundaries.w - self.Width)
			self.Y = math.clamp(self.Y, 0, boundaries.h - self.Height)
		end
	end

	if keyboard.isDown(SHOOT_KEY) then
		local sx, sy = self.X + self.Width * 0.5, self.Y + self.Height * 0.5
		local enemy_targets = {{get_enemies, hit_tag}}

		if self.ShootTimer <= 0 then
			-- shoot bullets bitch
			
			local player_bullet = game.Spawn(Bullet.new, sx, sy, 15, 1250, nil, -1, BULLET_COLOR, enemy_targets)
			player_bullet.RenderPriority = 1
			player_bullet.DrawType = 2
			player_bullet.HitTagNumber = 2
			player_bullet.SpawnTime = 0
			player_bullet.PlayerBullets = true

			self.ShootTimer = SHOOT_DELAY * (self.Power > 1.5 and 0.5 or (self.Power > 1 and 1 or 2.5))
		else
			self.ShootTimer = self.ShootTimer - dt
		end

		if self.Power >= 1 and self.SecondaryShootTimer <= 0 then
			for direction = -1, 1 do
				local big_bullet = game.Spawn(Bullet.new, sx, sy, 30, 750, nil, nil, {0,4, 1, 0.4}, enemy_targets)
				big_bullet.XVel = math.sin(game.Timer * 2) * 1.15 * direction
				big_bullet.YVel = -1

				big_bullet.SpawnTime = 0
				big_bullet.DamageRadius = 3

				big_bullet.RenderPriority = 1
				big_bullet.DrawType = 2
				big_bullet.HitTagNumber = 2
				big_bullet.PlayerBullets = true

			end

			self.SecondaryShootTimer = 0.125
		else
			self.SecondaryShootTimer = self.SecondaryShootTimer - dt
		end

		if self.Power >= 2 and self.ThirdShootTimer <= 0 then
			for direction = -1, 1 do
				if direction then
					local red_bullet = game.Spawn(Bullet.new, sx, sy, 15, 500, direction == 0 and (math.random(-1000, 1000) / 1000) or (direction * 2), 1, {1, 0.3, 0.3}, enemy_targets)
					red_bullet.DamageRadius = 1.55
					red_bullet.Behavior = third_bullet_behavior
					red_bullet.RenderPriority = 1
					red_bullet.SpawnTime = 0
					red_bullet.DrawType = 2
					red_bullet.Lifetime = 0.5
					red_bullet.HitTagNumber = 2
					red_bullet.Fencing = false
					red_bullet.PlayerBullets = true
					
				end
			end

			self.ThirdShootTimer = 0.05
		else
			self.ThirdShootTimer = self.ThirdShootTimer - dt
		end
	end
end

states[2] = function(self, dt)
	if self.DeathbombTimer > 0 then
		self.DeathbombTimer = self.DeathbombTimer - dt
		return	
	end

	self.RespawnTimer = self.RespawnTimer - dt
	
	if self.RespawnTimer <= 0 then
		game.Lives = game.Lives - 1
		
		if game.Lives < 0 then
			game:GameOver()
			return
		end

		self.Power = self.Power * 0.4

		if game.Bombs < 3 then
			game.Bombs = 3
		end

		self.State = 1
		-- self.X = self.Starting.X
		-- self.Y = self.Starting.Y
		
		for key, value in pairs(self.Starting) do
			self[key] = value
		end

		-- clear bullets
	end
end

local function bomb_part(bullet, dt)
	local cx, cy = bullet.CenterX, bullet.CenterY

	bullet.AngleOffset = math.smooth(bullet.AngleOffset, math.pi*6, dt*1)
	local ang_offset = bullet.AngleOffset

	bullet.X = (cx + math.cos(bullet.Circle + ang_offset) * bullet.Offset) - (bullet.Size * 0.5)
	bullet.Y = (cy + math.sin(bullet.Circle + ang_offset) * bullet.Offset) - (bullet.Size * 0.5)

	if bullet.Lifetime <= 0 then
		bullet.Size = math.max(bullet.Size - bullet.SizeDecrease * dt, 0)
		bullet.SizeDecrease = bullet.SizeDecrease + dt * 100

		bullet.RemoveFlag = bullet.Size <= 0
	else
		bullet.Size = math.smooth(bullet.Size, 200, dt*1.5)
		bullet.Lifetime = bullet.Lifetime - dt
	end

	bullet.Offset = math.smooth(bullet.Offset, 300, dt * 1.5)

	if bullet.StarTimer <= 0 then
		game.Spawn(Particle.new, {
			X = bullet.X + bullet.Size * 0.5;
			Y = bullet.Y + bullet.Size * 0.5;
			Size = 20 * (bullet.Size / 200);
			Radius = 400;
			Speed = 2;
			Rotation = math.random(0, math.pi*2*100)/100;
			Color = {math.random(), math.random(), math.random()};
		}, {
			Size = 100;
		})

		bullet.StarTimer = 0.05
	else
		bullet.StarTimer = bullet.StarTimer - dt
	end

end

states.global = function(self, dt)
	if keyboard.isDown(BOMB_KEY) and (self:IsAlive() or self.DeathbombTimer > 0) and game.Bombs > 0 and self.BombDelay <= 0 then
		local enemy_targets = {{get_enemies_and_bullets, hit_tag}}
		local cx, cy = self:GetCenter()
	
		game.ShakeIntensity = 15


		game.Bombs = game.Bombs - 1
		self.State = 1
		
		for i = 0, 3 do
			local bomb = game.Spawn(Bullet.new, cx, cy, 30, 0, 0, 0, {0.5, 0.5, 0.9, 0.85}, enemy_targets)
			bomb.SizeDecrease = 0
			bomb.SpawnTime = 0
			bomb.Offset = 0
			bomb.Circle = math.rad(i * (360 / 3))
			bomb.CenterX = cx
			bomb.CenterY = cy
			bomb.RenderPriority = 1
			bomb.DamageRadius = 0.2
			bomb.DrawType = 2
			bomb.Behavior = bomb_part
			bomb.Lifetime = 2
			bomb.Fencing = false
			bomb.StarTimer = 0
			bomb.Bomb = true
			bomb.AngleOffset = 0
			bomb.HitboxFactor = 2
		end

		local div = math.rad(360 / 70)
		local this_color = {math.random(), math.random(), math.random()}

		for i = 1, 70 do
			game.Spawn(Particle.new, {
				X = cx;
				Y = cy;
				Size = 20;
				Radius = 400;
				Speed = 2;
				Rotation = div * (i - 1);
				Color = this_color;
			}, {
				Size = 100;
			})
		end
		
		self.BombDelay = 3
		self.ForcefieldTimer = 1
		playsound("bomb")
	elseif self.BombDelay > 0 then
		self.BombDelay = self.BombDelay - dt
	end
end

function module:GetCenter()
	return self.X + self.Width * 0.5, self.Y + self.Height * 0.5
end

function module:UpdateHitbox()
	self.Hitbox:Update(self:GetCenter())
end

local DEATHBOMB_INDICATOR_COLOR = {1.0, 0, 0, 1.0}

function module:Draw()
	if not self:IsAlive() and self.DeathbombTimer <= 0 then
		return
	end

	if not self:IsAlive() and self.DeathbombTimer > 0 then
		local cx, cy = self:GetCenter()
		graphics.setColor(DEATHBOMB_INDICATOR_COLOR)
		graphics.setLineWidth(1)
		graphics.circle("line", cx, cy, self.DeathbombTimer * 700)
	end

	-- print(self.ForcefieldTimer > 0, not self.VisibleByForcefield)
	if self.ForcefieldTimer > 0 and not self.VisibleByForcefield then
		return
	end
	graphics.setColor(PLAYER_COLOR)
	graphics.rectangle("fill", self.X, self.Y, self.Width, self.Height)
	
	-- self.Hitbox:Draw()
end

function module:IsAlive()
	return self.State == 1
end

function module:Death()
	if self.ForcefieldTimer > 0 or self.State == 2 then
		return
	end

	local cx, cy = self:GetCenter()
	game.Spawn(CircleParticle.new, cx, cy, 0.8, 20, 300)
	playsound("dead")
	playsound("dead2")
	
	local div = math.rad(360 / 30)
	
	for i = 1, 30 do
		game.Spawn(Particle.new, {
			X = cx;
			Y = cy;
			Size = 90;
			Radius = 400;
			Speed = 2;
			Rotation = div * (i - 1);
			Color = {1.0, 0, 0, 1};
		})
	end

	self.DeathbombTimer = 0.3
	self.State = 2
end

function module:Update(dt)
	-- print(dt)
	self:UpdateHitbox()
	states.global(self, dt)
	states[self.State](self, dt)		
end

local STARTING_GET_PROPERTIES = {"X", "Y", "RespawnTimer", "VisibleByForcefield", "VisibleTimer", "ForcefieldTimer"}

function module:IncreasePower(by)
	local last_power = self.Power
	self.Power = math.clamp(self.Power + by, 0, 3)

	if last_power ~= self.Power and self.Power >= 3 then
		game.Spawn(AppearText.new, "Full Power!", 2)
	end
end

function module.new(x, y, width, height)
	local self = setmetatable({
		X = x or 0;
		Y = y or 0;
		Width = width or 55;
		Height = height or 55;
		State = 1;
		RenderPriority = 900;
		HitTagNumber = 1;
		ShootTimer = 0;
		SecondaryShootTimer = 0;
		ThirdShootTimer = 0;
		Power = 1.25;
		RespawnTimer = 1;
		ForcefieldTimer = 2;
		BombDelay = 0;
		DeathbombTimer = 0;
		VisibleTimer = 0.0125;
		VisibleByForcefield = true;
		Starting = {};
	}, module)

	self.Hitbox = Hitbox.new(nil, nil, self.Width * 0.15, self.Height * 0.15)
	self.X = self.X - self.Width * 0.5
	self.Y = self.Y - self.Height * 0.5
	self:UpdateHitbox()
	
	for _, key in ipairs(STARTING_GET_PROPERTIES) do
		self.Starting[key] = self[key]
	end

	return self
end

return module
