function BossGlide(boss, x, y, speed)
	boss.X = math.smooth(boss.X, x, speed)
	boss.Y = math.smooth(boss.Y, y, speed)
end

function BossCenterGlide(boss, cx, cy, speed)
	BossGlide(boss, cx - boss.Width * 0.5, cy - boss.Height * 0.5, speed)
end

function EnemyAngleRing(bulletIndex, bulletMax)
	return (bulletIndex / bulletMax) * (math.pi*2)
end

BossOrdinaryDeath = {
	StartHealth = 9999;
	StartTimer = 0.5;

	MainInit = function(controller, boss, states)
		game.AttachedHealth = nil

		controller.SaveMarginTime = 0
		boss.Harmful = false
		boss.CannotTarget = true

		game.GameSpeed = 0.25
		playsound("bigenemyhit")

		local cx, cy = boss:GetCenter()
		game.Spawn(CircleParticle.new, cx, cy, 0.5, 10, 100)
		game.Spawn(CircleParticle.new, cx, cy, 0.5, 10, 1000)
	end;

	MainUpdate = function(controller, boss, states, dt)
		if states.starTime <= 0 then
			for i = 1, 3 do
				local cx, cy = boss:GetCenter()
				game.Spawn(Particle.new, {
					X = cx;
					Y = cy;
					Color = {math.random(), math.random(), math.random()};
				})
			end

			states.starTime = 0.05
		else states.starTime = states.starTime - dt
		end
	end;

	MainEnd = function()
		playsound("bomb")
		game.GameSpeed = 1
		game.ShakeIntensity = 25
	end;

	starTime = 0;
}

BossOrdinarySeamlessDeath = {
	StartHealth = 9999;
	StartTimer = 0;

	MainInit = BossOrdinaryDeath.MainInit;
	MainUpdate = function () end;
	MainEnd = BossOrdinaryDeath.MainEnd
}
