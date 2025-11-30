function collides(s1, s2)
	return s1.X + s1.Width > s2.X and s1.X < s2.X + s2.Width and s1.Y + s1.Height > s2.Y and s1.Y < s2.Y + s2.Height
end

function cleanuptable(tbl)
	--[[for i = table.getn(tbl) do
		local item = tbl[i]

		if item and item.RemoveFlag then
			table.remove(tbl, i)
		end
	end]]--

	local safe = {}

	for i, item in ipairs(tbl) do
		if item and not item.RemoveFlag then
			table.insert(safe, item)
		end
	end

	table.clear(tbl)

	for i, item in ipairs(safe) do
		tbl[i] = item
	end


	--[[local i =1

	while #tbl >= i do
		local item = tbl[i]

		if item and item.RemoveFlag then
			table.remove(tbl, i)
		else
			i = i + 1
		end
	end]]--
end

function playsound(sound_name)
	local sound = assets[sound_name]

	if sound == nil then
		return
	end

	sound:seek(0)
	sound:play()
end

function string.split(full, sep)
	local t = {}
	
	for otpt in string.gmatch(full,"([^"..sep.."]+)") do
		table.insert(t, otpt)
	end

	return t
end

function math.smooth(a, b, c)
	return a + (b - a) * c
end

function math.towards(x, y, x2, y2)
	return math.atan2((y2 - y), (x2 - x))
end

function math.clamp(x, min, max)
	return math.max(min, math.min(max, x))
end

function table.clear(t)
	for _ = 1, #t do
		table.remove(t, 1)
	end
end

-- maybe do table.cleardict(t)

function table.cleardict(t)
	for k, v in pairs(t) do
		t[k] = nil
	end
end

function typeof(value)
	return value.__type or type(value)
end

return function()
	print("Testing new user math functions in Lua")

	print("math.clamp(0, 5, 100), math.clamp(-100, 50, 100):", 
		math.clamp(0, 5, 100), math.clamp(-100, 50, 100)
	)

	print("Direction towards from 0, 0 to 45, 0", math.towards(0, 0, 45, 0))
end
