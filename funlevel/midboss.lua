local function followupBulletBehavior(bullet, dt)
	bullet.StateTime = bullet.StateTime + dt

	if bullet.StateTime >= 1.5 then
		if not bullet.AngleTowards then
			local bcx, bcy = bullet:GetCenter()
			bullet.AngleTowards = math.towards(bcx, bcy, game.Player:GetCenter())
		end

		bullet.XVel = bullet.XVel + (dt * 0.25 * math.cos(bullet.AngleTowards))
		bullet.YVel = bullet.YVel + (dt * 0.25 * math.sin(bullet.AngleTowards))
	else
		bullet.XVel = math.smooth(bullet.XVel, 0, dt)
		bullet.YVel = math.smooth(bullet.YVel, 0, dt)

		if bullet.X >= boundaries.w - bullet.Size or bullet.X <= 0 then
			bullet.XVel = -bullet.XVel
		end
	end
end

return {
	-- Rings of Followup
	{
		StartHealth = 600;
		StartTimer = 45;
		MainUpdate = function(controller, boss, states, dt)
			if states.followupShoot <= 0 then
				local cx, cy = boss:GetCenter()

				local bullets = 10

				for i = 1, bullets do
					local angle = EnemyAngleRing(i, bullets)

					local bullet = game.Spawn(Bullet.new, cx + math.cos(angle)*75, cy+ math.sin(angle)*100, 20, 500, 0, 0, {0.2, math.cos(i), 0.5 + math.cos(i * 2)})
					bullet:SetDirection(math.towards(bullet.X, bullet.Y, game.Player:GetCenter()))

					bullet.SpawnTime = 0.2
				end

				if states.times % 2 == 0 then
					for _ = 1, (states.times % 4 == 0 and 2 or 1) do
						local angle = math.random(0, math.pi*1000)/1000

						for i = 1, 8 do
							local bullet = game.Spawn(Bullet.new, cx, cy, 10, 400, {0.1, 1, 0})
							bullet:SetDirection(angle)

							bullet.StateTime = 0
							bullet.Behavior = followupBulletBehavior
							bullet.XVel = bullet.XVel * (1 + (i * 0.14))
							bullet.YVel = bullet.YVel * (1 + (i * 0.14))
							bullet.AngleTowards = false
						end
					end
				end

				states.times = states.times + 1
				states.followupShoot = 0.6
			else
				states.followupShoot = states.followupShoot - dt
			end
		end;

		followupShoot = 0;
		times = 0;
	},
	-- idk
	{
		StartHealth = 500;
		StartTimer = 30;

		MainUpdate = function(controller, boss, states, dt)
			if states.time <= 0 then
				local cx, cy = boss:GetCenter()
				
				local bullet = game.Spawn(Bullet.new, cx, cy, 15, 700, {0.3, 0.6, 0.4})
				bullet:SetDirection(states.angle)

				local bullet2 = game.Spawn(Bullet.new, cx, cy, 12, 500, {0.9, 0.3, 0.1})
				bullet2:SetDirection(-states.angle)

				states.shoot = states.shoot - 1

				if states.shoot <= 0 then
					states.time = 0.75
					states.shoot = 150
				else
					states.time = 0.01
				end
			else
				states.time = states.time - dt
			end

			states.angle = states.angle + math.pi * 3 * dt
		end;
		
		angle = 0;
		time = 4;
		shoot = 100;
	};

	{
		StartHealth = 800;
		StartTimer = 50;

		MainUpdate = function(controller, boss, states, dt)
			if states.startupTimer > 0 then
				states.startupTimer = states.startupTimer - dt
				return
			end

			local cx, cy = boss:GetCenter()

			if not states.startup then
				states.startup = true

				for i = 1, 20 do
					local angle = EnemyAngleRing(i, 20)

					local bullet = game.Spawn(Bullet.new, cx, cy, 30, 700, nil, nil, {1, 0.3, 0.3})
					bullet:SetDirection(angle)
					bullet.StateTime = -1
					bullet.SpawnTime = 0.4
					bullet.Behavior = followupBulletBehavior
				end

				for x = 1, 3 do
					for i = 1, 20 do
						local angle = EnemyAngleRing(i, 20)

						local bullet = game.Spawn(Bullet.new, cx, cy, 15, 300, nil, nil, {1, 0.5, 1})
						bullet:SetDirection(angle)
						bullet.StateTime = -2

						bullet.XVel = bullet.XVel * (1 + (x * 0.5))
						bullet.YVel = bullet.YVel * (1 + (x * 0.5))

						bullet.Behavior = followupBulletBehavior
					end
				end

				return
			end

			if states.downTimer <= 0 then
				local x = math.random(0, boundaries.w)
				for i = 1, 3 do
					local bullet = game.Spawn(Bullet.new, x, 5, 10, 250, 0, 1 + (i * 0.25), {0, 1, 0})
					bullet.StateTime = 0
					bullet.Behavior  = followupBulletBehavior
				end

				states.downTimer = 0.25
			else
				states.downTimer = states.downTimer - dt
			end
		end;

		startup = false;
		startupTimer = 4;
		downTimer = 0;
	};

}
