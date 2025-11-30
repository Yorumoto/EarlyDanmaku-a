local function waveLine(y, reversed)
	local function scopeBulletBehavior(bullet, dt)
		if bullet.YVel < 3 then
			bullet.YVel = bullet.YVel + dt * 2
		end
	end

	local function scopeBehavior(enemy, dt)
		enemy.X = enemy.X + (enemy.ReverseArg and -400 or 400) * dt

		if enemy.X > boundaries.w + enemy.Width and not enemy.ReverseArg then
			enemy.RemoveFlag = true
		elseif enemy.X < -enemy.Width and enemy.ReverseArg then
			enemy.RemoveFlag = true
		end

		if enemy.Time <= 0 then
			local cx, cy = enemy:GetCenter()

			for iter = 1, 2 do
				for i = 1, 5 do
					local bullet = game.Spawn(Bullet.new, cx, cy, 15, 150, (i * 0.8) * (iter == 2 and -1 or 1), nil, {0.2, 0, 1})
					bullet.YVel = -i * 0.9
					bullet.Behavior = scopeBulletBehavior
				end
			end

			enemy.Time = 0.8
		else
			enemy.Time = enemy.Time - dt
		end
	end

	for i = 1, 25 do
		local x = (not reversed) and (-75 - (i * 200)) or ((boundaries.w + 75) + (i * 200))

		local enemy = game.Spawn(Enemy.new, x, y, 75, 75, 2)
		enemy.ItemScale = 5
		enemy.Time = 0.4 + math.sin(i * 0.25)
		enemy.ReverseArg = reversed
		enemy.Behavior = scopeBehavior
	end
end

local function ringfollow(sx, sy, x, y)
	local function behavior(enemy, dt)
		enemy.X = math.smooth(enemy.X, x, dt * 3)
		enemy.Y = math.smooth(enemy.Y, y, dt * 3)

		if enemy.ShootTime <= 0 then
			local BULLETS = 50
			local cx, cy = enemy:GetCenter()

			for i = 1, BULLETS do
				local angle = (i/BULLETS) * (math.pi*2)

				local bullet = game.Spawn(Bullet.new, cx + math.cos(angle) * 130, cy + math.sin(angle) * 130, 12, 800, nil, nil, {0.8, 0.8, 0.8})
				bullet:SetDirection(math.towards(bullet.X, bullet.Y, game.Player:GetCenter()))

				if enemy.Times % 6 == 0 then
					game.Spawn(Bullet.new, cx, cy, 30, 300, nil, nil, {0.2, 0.5, 0.35}):SetDirection(angle)
				end
			end

			enemy.ShootTime = 0.3
			enemy.Times = enemy.Times + 1

			if enemy.Times >= 25 then
				enemy.Health = 0
			end
		else
			enemy.ShootTime = enemy.ShootTime - dt
		end
	end

	local enemy = game.Spawn(Enemy.new, sx, sy, 100, 100, 150)
	enemy.ShootTime = 2.6
	enemy.Times = 0
	enemy.Behavior = behavior
end

local function passthroughEnemy(y)
	local function subEnemyBulletBehavior(bullet, dt)
		bullet.XVel = math.smooth(bullet.XVel, 0, dt * 5)

		if bullet.UpwardsTimer <= 0 then
			bullet.YVel = bullet.YVel + -0.5 * dt
		else
			bullet.YVel = math.smooth(bullet.XVel, 0, dt * 5)
			bullet.UpwardsTimer = bullet.UpwardsTimer - dt
		end
	end

	local function subEnemyBehavior(enemy, dt)
		enemy.Velocity = enemy.Velocity + 400 * dt
		enemy.Y = enemy.Y + enemy.Velocity * dt

		if enemy.FlowTimer <= 0 then
			local cx, cy = enemy:GetCenter()

			for i = 1, 4 do
				local bullet = game.Spawn(Bullet.new, cx, cy, 10, 300, nil, nil, {0, 0.2, 1})
				bullet.Behavior = subEnemyBulletBehavior
				bullet:SetDirection(enemy.Angle + (i * math.pi*0.35))
				bullet.UpwardsTimer = 0.9 + math.sin(i + enemy.Angle) * 0.35
			end

			enemy.Angle = enemy.Angle + (1 + math.cos(game.Timer) * 0.65)
			enemy.FlowTimer = 0.1
		else
			enemy.FlowTimer = enemy.FlowTimer - dt
		end

		if enemy.Y > boundaries.h then
			local cx, cy = enemy:GetCenter()
			game.Spawn(CircleParticle.new, cx, cy, 0.75, 20, 300)
			enemy.RemoveFlag = true
		end
	end

	local function behavior(enemy, dt)
		enemy.X = enemy.X + dt * 400
		
		if enemy.X > boundaries.h + enemy.Width then
			enemy.RemoveFlag = true
			return
		end

		if enemy.EnemyShoot <= 0 then
			local cx, cy = enemy:GetCenter()

			local subenemy = game.Spawn(Enemy.new, cx, cy, nil, nil, 45)
			subenemy.Angle = 0
			subenemy.Velocity = -300
			subenemy.FlowTimer = 1
			subenemy.Behavior = subEnemyBehavior

			enemy.EnemyShoot = 0.35
		else
			enemy.EnemyShoot = enemy.EnemyShoot - dt
		end

		if enemy.SpamTime <= 0 then
			local cx, cy = enemy:GetCenter()

			for iter = 1, 2 do
				for i = 1, 2 do
					local distanceRadius = i == 1 and 70 or 20
					local sizeRadius = i == 1 and 10 or 20
					local ang = iter == 1 and enemy.Angle or -enemy.Angle

					local bullet = game.Spawn(Bullet.new, cx + math.cos(ang) * distanceRadius, cy + math.sin(ang) * distanceRadius, sizeRadius, 200, nil, nil, {0.5, 0, 0})
					bullet.SpawnTime = 0
					
					bullet:SetDirection(ang)
				end
			end
			
			enemy.Angle = enemy.Angle + 0.25
			enemy.SpamTime = 0.025
		else
			enemy.SpamTime = enemy.SpamTime - dt
		end
	end

	local enemy = game.Spawn(Enemy.new, -100, y, 150, 150, 999)
	enemy.SpamTime = 0
	enemy.Angle = 0
	enemy.EnemyShoot = 0.5
	enemy.Behavior = behavior
end

local function appearText(text)
	game.Spawn(AppearText.new, text, 4.5)
end

local function riseAndFollow(startX, fromTop)
	if startX == "player" then
		startX = game.Player:GetCenter()
	end

	local function riseBulletBehavior(bullet, dt)
		bullet.Timer = bullet.Timer + dt

		if bullet.Timer >= 1 then
			if bullet.Speed <= 350 then
				bullet.Speed = bullet.Speed + dt * 1000
			end
		else
			bullet.Speed = math.smooth(bullet.Speed, 20, dt * 3)
		end
	end

	local function riseScopeBehavior(enemy, dt)
		enemy.EnemyTimer = enemy.EnemyTimer + dt

		if enemy.EnemyTimer >= 2 then
			local cx, cy = enemy:GetCenter()

			if not enemy.Angle then
				enemy.Angle = math.towards(cx, cy, game.Player:GetCenter())
				enemy.XVel, enemy.YVel = math.cos(enemy.Angle), math.sin(enemy.Angle)
			end

			enemy.X = enemy.X + (enemy.XVel * enemy.Speed * dt)
			enemy.Y = enemy.Y + (enemy.YVel * enemy.Speed * dt)

			enemy.Speed = enemy.Speed + 100 * dt

			if enemy.TrailShoot <= 0 then
				for i = 1, 4 do
					local angle = EnemyAngleRing(i, 4)

					local bullet = game.Spawn(Bullet.new, cx, cy, 12, 500, nil, nil, {0, 0, 1})
					bullet.Timer = 0
					bullet.Behavior = riseBulletBehavior
					bullet:SetDirection(angle)
				end

				enemy.TrailShoot = 0.3
			else
				enemy.TrailShoot = enemy.TrailShoot - dt
			end

			enemy.RemoveFlag = not collides(enemy, {
				X = 0;
				Y = 0;
				Width = boundaries.w;
				Height = boundaries.h;
			})
		else
			if enemy.EnemyTimer >= 1 and not enemy.PelletShoot then
				local cx, cy = enemy:GetCenter()

				for i = 1, 3 do
					local bullet = game.Spawn(Bullet.new, cx, cy, 10 + (2 * i), 300 + (50 * i), nil, nil, {1, 1, 1})
					bullet.DrawType = 2
					bullet:SetDirection(math.towards(cx, cy, game.Player:GetCenter()))
				end

				enemy.PelletShoot = true
			end

			if enemy.EnemyTimer >= 0 then
				enemy.Y = math.smooth(enemy.Y, 100, dt * 3)
			end
		end
	end

	for i = 1, 5 do
		local enemy = game.Spawn(Enemy.new, startX, (fromTop) and -100 or (boundaries.h + 200), 100, 100, 50)
		enemy.Angle = false
		enemy.XVel = 0
		enemy.YVel = 0
		enemy.Speed = 30
		enemy.EnemyTimer = -(i * 0.25)
		enemy.TrailShoot = 0
		enemy.PelletShoot = false
		enemy.Behavior = riseScopeBehavior
	end
end

local function minibossAlert(x, y)
	playsound("chirprise")
	game.Spawn(CircleParticle.new, x, y, 1, 1200, 100).TransparencyControlType = 2
end

local function minibossSpawn(x, y)
	game.Spawn(CircleParticle.new, x, y, 2, 100, 2000)

	for i = 1, 30 do
		game.Spawn(Particle.new, {
			X = x;
			Y = y;
			Size = math.random(80, 200);
			Color = {1, math.cos(i*3), math.cos(i)}
		})
	end

	local minibossEnemy = game.Spawn(Enemy.new, x, y, 75, 75, 1e9)
	minibossEnemy.Origin = {x, y}

	minibossEnemy.BossControlState = BossStates.new(minibossEnemy, {
		{
			StartHealth = 800;
			StartTimer = 30;

			-- cross loops;
			
			MainUpdate = function(controller, boss, states, dt)
				local cx, cy = boss:GetCenter()

				if states.groupsStateTimer <= 0 then
					local bullets = {}

					for level = 1, 20 do
						for i = 1, 4 do
							local angle = EnemyAngleRing(i, 4)

							local bullet = game.Spawn(Bullet.new, cx, cy, 10, 0, nil, nil, {0.2, 0, 1})
							bullet.AngleLocation = angle + math.pi * 0.25
							bullet.Level = level * 0.25
							bullet.Fencing = false
							bullet.SpawnTime = 0

							table.insert(bullets, bullet)
						end
					end

					table.insert(states.groups, {
						angleOffset = 0;
						angleShift = 0;

						radius = 0;
						radiusDecrease = 0;

						bullets = bullets;

						timer = 0;
						angleShiftTimer = 0;

						RemoveFlag = false;
					})

					states.groupsStateTimer = 5
				else
					states.groupsStateTimer = states.groupsStateTimer - dt
				end

				local originX, originY = minibossEnemy.Origin[1], minibossEnemy.Origin[2]

				for _, group in ipairs(states.groups) do
					for _, bullet in ipairs(group.bullets) do
						local angle = bullet.AngleLocation + group.angleOffset

						bullet:SetCenterPosition(
							originX + (math.cos(angle) * bullet.Level * group.radius),
							originY + (math.sin(angle) * bullet.Level * group.radius)
						)
					end

					group.radius = math.smooth(group.radius, group.timer > 1 and (300 + math.sin(group.timer) * 30) or 20, dt * 4)
					group.timer = group.timer + dt

					if group.timer > 2 then
						group.angleShift = math.smooth(group.angleShift, ((group.angleShiftTimer % 5) > 1.25 and -1 or 1) * (math.pi*0.25), dt)
						group.angleShiftTimer = group.angleShiftTimer + dt
					end

					group.angleOffset = group.angleOffset + group.angleShift * dt

					group.RemoveFlag = group.timer > 20

					if group.RemoveFlag then
						for _, bullet in ipairs (group.bullets) do
							game.Spawn(Item.new, bullet.X, bullet.Y, 0.5, false)
							bullet.RemoveFlag = true
						end
					end
				end

				cleanuptable(states.groups)

				if states.fireTimer <= 0 then
					game.Spawn(Bullet.new, cx, cy, 30, 200, nil, nil, {0, 1, 1}):SetDirection(math.towards(cx, cy, game.Player:GetCenter()) + states.fireAngle)

					states.fireTimer = 0.2
					states.fireAngle = states.fireAngle + 0.2
				else
					states.fireTimer = states.fireTimer - dt
				end
			end;

			groupsStateTimer = 0;

			groups = {};
			fireTimer = 0;
			fireAngle = 0;
		}
	})

	minibossEnemy.BossControlState.SaveMarginTime = 1
	minibossEnemy.BossControlState.ExplosionStateConstructor = BossOrdinarySeamlessDeath

	minibossEnemy.ItemScale = 0.25

	function minibossEnemy:Behavior(dt)
		self.BossControlState:update(dt)

		if minibossEnemy.BossControlState:Dead() then
			game.BossTime = false
		end
	end

	game.AttachedHealth = minibossEnemy
	game.BossTime = true

	playsound("bomb")
	
end

local playball = require("funlevel.playball")

return {
	{0.5, appearText, "Stage ? - Upgraded Danmaku"};
	{2, waveLine, 200, true};
	{5, waveLine, 300, false};
	{5, waveLine, 400, true};
	{5, waveLine, 500, false};
	{4, waveLine, 500, true};
	{0, waveLine, 100, true};
	{4, waveLine, 250, false};
	{15, LevelSection.ITEM_BONUS};
	
	{0.25, ringfollow, -100, -100, 200, 200};
	{4, ringfollow, boundaries.w + 100, -100, boundaries.w - 200, 200};
	{8, ringfollow, boundaries.w * 0.5, -200, (boundaries.w * 0.5) - 50, 250};
	{12, passthroughEnemy, 200};
	{7, passthroughEnemy, 400};

	{7, LevelSection.ITEM_BONUS};
	{0.25, waveLine, boundaries.h - 250, true};

	{15, appearText, "Play Ball"};

	{3, playball.prepare};
	
	{2, LevelSection.ITEM_BONUS};
	{0.25, riseAndFollow, 100};
	{5, riseAndFollow, boundaries.w - 100};
	{5, riseAndFollow, boundaries.w * 0.5};
	{4, riseAndFollow, "player", true};
	{4, riseAndFollow, "player", true};
	{4, riseAndFollow, "player", true};
	{2, riseAndFollow, "player", true};
	{6, waveLine, 200, true};
	{0, waveLine, 300, false};
	{12, ringfollow, -100, -100, boundaries.w * 0.5, 200};
	{0, ringfollow, -100, -100, boundaries.w * 0.25, 200};

	{13, LevelSection.ITEM_BONUS};
	{0.25, minibossAlert, 200, 200};
	{1, minibossSpawn, 200, 200};
	{0.25, minibossAlert, boundaries.w - 200, 350};
	{1, minibossSpawn, boundaries.w - 200, 350};
	{0.25, minibossAlert, boundaries.w * 0.5};
	{1, minibossSpawn, boundaries.w * 0.5, 250};

	{2, LevelSection.ITEM_BONUS};
}
