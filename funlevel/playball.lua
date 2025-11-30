local playball = {
	midboss = nil;
}

--midboss

local midbossConstructorBehaviorState = require("funlevel.midboss")

function playball.newMidboss()
	local midboss = game.Spawn(Enemy.new, -50, -50, 150, 150, 1e9)
	midboss.Harmful = true

	midboss.BossControlState = BossStates.new(midboss, midbossConstructorBehaviorState, 1.5)

	midboss.SpawnBallTime = 2
	midboss.SpawnBallIsAnticipate = false

	function midboss.Behavior(boss, dt)
		if midboss.Ball == nil and boss.BossControlState.__StateIndex ~= -1 then
			if midboss.SpawnBallTime <= 0 then
				playball.newBall()
				midboss.SpawnBallTime = 3
				midboss.SpawnBallIsAnticipate = false

				game.Spawn(AppearText.new, "Catch and defeat!", 2.5)
			else
				if not midboss.SpawnBallIsAnticipate then
					game.Spawn(CircleParticle.new, boundaries.w * 0.5, boundaries.h * 0.5, 1, 300, 0)

					midboss.SpawnBallIsAnticipate = true
				end

				midboss.SpawnBallTime = midboss.SpawnBallTime - dt
			end
		else
			if boss.BossControlState.__StateIndex == -1 then
				if midboss.Ball then
					midboss.Ball.RemoveFlag = true
				end
				midboss.Ball = nil
			end
		end

		boss.BossControlState:update(dt)

		if boss.BossControlState.__StateIndex >= 1 then
			local ballX = math.clamp(boss.Ball and boss.Ball.X or boss.X, boss.Width, boundaries.w)
			BossCenterGlide(boss, ballX, 200 + math.sin(midboss.BossControlState.Timer * 3) * 30, dt)

			boss.Color = {math.cos(game.Timer * 0.125), 0.5 + math.sin(game.Timer * 0.125), (math.sin(game.Timer * 0.125) * 2) % 1}
		end
	end

	function midboss.BossControlState:DefaultMainUpdate(boss, _, dt)
		BossCenterGlide(boss, boundaries.w * 0.5, 200, dt * 2)
	end

	midboss.BossControlState.SaveMarginTime = 3
	midboss.BossControlState.ExplosionStateConstructor = BossOrdinaryDeath
	
	playball.midboss = midboss
	game.AttachedHealth = midboss
	game.BossTime = true
end

-- ball

local function alertBehavior(enemy, dt)
	enemy.X = math.smooth(enemy.X, 0, dt * 10)
	enemy.RemoveFlag = enemy.Midboss.BossControlState.__StateIndex == -1
	if enemy.RemoveFlag then
		game.BossTime = false
	end
end

local function alertDrawBehavior(enemy)
	local gradientMax = 20

	for i = 1, gradientMax do
		local current = i/gradientMax
		graphics.setColor(1, 0.2, 0.2, math.clamp(current + math.cos(game.Timer * 3) * 0.25, 0, 1))
		graphics.rectangle("fill", enemy.X, enemy.Y + (current * enemy.Height), enemy.Width, enemy.Height / gradientMax)
	end

	graphics.setFont(assets.HUDFont)
	graphics.setColor(1, 1, 1, 0.25)

	graphics.printf("Don't drop your ball here!", 0, enemy.Y - (((enemy.X + boundaries.w) / boundaries.w) * 40), boundaries.w, "center")
	graphics.printf("Launch your ball to here!", 0, (((enemy.X + boundaries.w) / boundaries.w) * 100), boundaries.w, "center")
end

local function playballCollidePlayer(player, ball)
	if not player:IsAlive() then
		return
	end

	local cx, cy = ball:GetCenter()
	local _, py = player:GetCenter()
	
	if player.Y < cy then
		ball.Y = game.Player.Y - ball.Size
		ball.XVel = -8 + ((cx - player.X) / player.Width) * 16
		ball.YVel = -math.abs(ball.YVel) * 1.2
		playsound("chirprise")
	end

	
	return false
end

local function playballCollideMidboss(hitted, ball)
	local cx, cy = ball:GetCenter()
	local _, py = hitted:GetCenter()
	
	if hitted.Y + hitted.Height > cy then
		ball.XVel = -4 + ((cx - hitted.X) / hitted.Width) * 8
		ball.YVel = 5
		playsound("chirprise")
	end

	
	return false
end

local function playballBoom(ball)

	local cx, cy = ball:GetCenter()
	game.Spawn(CircleParticle.new, cx, cy, 0.75, 60, 1000)

	for i = 1, 100 do
		game.Spawn(Particle.new, {
			X = cx;
			Y = cy;
			Size = 100 + math.sin(i*15) * 30;
			Speed = 3.5;
			Color = {0.2, 0.2, 1};
		})
	end

	if playball.midboss then
		playball.midboss.Ball = nil
	end

	playsound("bomb")
	ball.RemoveFlag = true
	game.ShakeIntensity = game.ShakeIntensity + 10
end

local function playballUpdate(ball, dt)
	ball.YVel = ball.YVel + 4 * dt
	ball.Y = ball.Y + ball.YVel * dt

	if ball.X <= 0 then
		ball.X = 0
		ball.XVel = math.abs(ball.XVel * 0.9)
	elseif ball.X >= boundaries.w - ball.Size then
		ball.X = boundaries.w - ball.Size
		ball.XVel = -math.abs(ball.XVel * 0.9)
	end

	if ball.Y >= boundaries.h then
		game.Player.ForcefieldTimer = 0
		game.Player:Death()
		game.Player.DeathbombTimer = 0

		playballBoom(ball)
	elseif ball.Y <= -ball.Size and playball.midboss then
		if playball.midboss.Health <= playball.midboss.MaxHealth * 0.5 then
			playball.midboss.Health = 0
		else
			playball.midboss.Health = playball.midboss.Health * 0.25
		end

		playballBoom(ball)
	end
end

local function grazeThatBullet(hit, _)
	local cx, cy = hit:GetCenter()
	game.Spawn(CircleParticle.new, cx, cy, 0.5, 15, 50)
	hit.RemoveFlag = true
	return false
end

local function getBullets(ball)
	local t = {}

	for _, v in ipairs(game.Entities) do
		if typeof(v) == "Bullet" and v ~= ball then
			table.insert(t, v)
		end
	end

	return t
end

function playball.newBall()
	local ball = game.Spawn(Bullet.new, boundaries.w * 0.5, boundaries.h * 0.5, 125, 30, 0, -3, {1, 1, 1}, {{{game.Player}, nil, playballCollidePlayer}, {{playball.midboss}, nil, playballCollideMidboss}, {getBullets, grazeThatBullet, nil}})
	ball.Bomb = true
	ball.Fencing = false
	ball.SpawnTime = 0
	ball.DrawType = function(_, __, ___, cx, cy)
		for i = 0, 15 do
			local time = ((game.Timer + i * 0.15) % 1.25) / 1.25
			graphics.setColor(1, 1, 1, 1 - time)
			graphics.circle("fill", cx, cy, 15 + (ball.Size * 0.5 * time))
		end

		local time = (game.Timer % 2) / 2

		graphics.setLineWidth(4 - (time * 3))
		graphics.setColor(1, 1, 1, 1 - time)
		graphics.circle("line", cx, cy, (0.5 * ball.Size) + ((1 - time) * 30))
	end

	ball.Behavior = playballUpdate

	if playball.midboss then
		playball.midboss.Ball = ball
	end
end

function playball.prepare()
	playball.newMidboss()

	local alertHiddenEnemy = game.Spawn(Enemy.new, -boundaries.w, 0, boundaries.w, 30, 1e9)
	alertHiddenEnemy.GameTime = game.Timer
	alertHiddenEnemy.Y = boundaries.h - 30
	
	alertHiddenEnemy.Harmful = false
	alertHiddenEnemy.CannotTarget = true
	alertHiddenEnemy.Behavior = alertBehavior
	alertHiddenEnemy.DrawBehavior = alertDrawBehavior
	alertHiddenEnemy.Midboss = playball.midboss
end

return playball
