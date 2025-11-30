local _1colors = {
	{0.5, 0.5, 0.75, 1.0};
	{0, 0, 1.0, 1};
}

local function jumping_bullet_bev(bullet, dt)
	bullet:SetDirection(bullet.Direction)
	bullet.Direction = bullet.Direction + bullet.By * (dt * 2)

	if bullet.StopTimer <= 0 then
		bullet.By = bullet.By + (-(bullet.By) * (dt * 2))
	else bullet.StopTimer = bullet.StopTimer -dt
	end
end

local function jumping_enemy_bev(enemy, dt)
	enemy.X = enemy.X + enemy.XVelocity * dt
	enemy.Y = enemy.Y + enemy.Velocity * dt
	enemy.Velocity = enemy.Velocity - 1100 * dt

	if not enemy.Reached and enemy.Y > 0 and enemy.Velocity > 0 then
		enemy.Reached = true
	elseif enemy.Reached and enemy.Y < -enemy.Height then
		enemy.RemoveFlag = true
	end

	if enemy.__shoot_timer <= 0 then
		local cx, cy = enemy:GetCenter()
		local div = 360 / 35

		for i = 1, 35 do
			local bullet = game.Spawn(Bullet.new, cx, cy, 10, 400, nil, nil, _1colors[2])

			bullet.Direction = math.rad((i - 1) * div)
			bullet.StopTimer = 3
			bullet.By = math.rad(60) * (enemy.ByInfluence and -1 or 1)
			bullet.Behavior = jumping_bullet_bev
		end

		enemy.ByInfluence = not enemy.ByInfluence
		enemy.__shoot_timer = 0.25
	else enemy.__shoot_timer = enemy.__shoot_timer -dt
	end
end

local function jumping_enemy(x, x_vel)
	local enemy = game.Spawn(Enemy.new, boundaries.w * (x or 0), 0, nil, nil, 17)
	enemy.__shoot_timer = 0

	enemy.ByInfluence = false
	enemy.XVelocity = x_vel or 100
	enemy.Velocity = 1000
	enemy.Reached = false
	enemy.Behavior = jumping_enemy_bev
end

local function wall_bev(enemy, dt)
	enemy.Width = enemy.Width + ((enemy.ToWidth - enemy.Width) * (dt * 5))

	if enemy.ShootTimer <= 0 then
		for _ = 1, 3 do
			game.Spawn(Bullet.new, math.random(enemy.X, enemy.Width), enemy.Y + enemy.Height * 0.5, 12, 400, nil, nil, _1colors[2]):
			SetDirection(math.rad(math.random(-26, 26) + 90))
		end

		enemy.ShootTimer = .05
	else enemy.ShootTimer = enemy.ShootTimer -dt
	end

	if enemy.PopTimer <= 0 then
		enemy.Health = 0
		return
	end

	enemy.PopTimer = enemy.PopTimer - dt
end

local function wall_enemy(x, y, width, height)
	local enemy = game.Spawn(Enemy.new, x, y, 0, height, 200)
	enemy.PopTimer = 10
	enemy.ShootTimer = 3
	enemy.ToWidth = width
	enemy.Behavior = wall_bev
end

return {
	-- {0, jumping_enemy, 0.25, 300},
	-- {2, jumping_enemy, 0.65, -300},
	{0, wall_enemy, 20, 50, boundaries.w - 40, 30}
}
