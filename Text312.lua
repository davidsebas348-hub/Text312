-- ======================
-- TOGGLE TOP TRACER OPTIMIZADO
-- ======================

if _G.TOP_TRACER_OPT then
	_G.TOP_TRACER_OPT = false
	print("Optimized Top Tracer: OFF")

	if _G._TOP_TRACERS_OPT_LINES then
		for _, line in pairs(_G._TOP_TRACERS_OPT_LINES) do
			pcall(function()
				line:Remove()
			end)
		end
	end

	_G._TOP_TRACERS_OPT_LINES = {}
	return
end

_G.TOP_TRACER_OPT = true
print("Optimized Top Tracer: ON")

-- ======================
-- TRACER DESDE ARRIBA (OPTIMIZADO)
-- ======================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

_G._TOP_TRACERS_OPT_LINES = _G._TOP_TRACERS_OPT_LINES or {}
local tracers = _G._TOP_TRACERS_OPT_LINES
local gunDrops = {}

-- ======================
-- TRACK GUNDROP UNA SOLA VEZ
-- ======================

local function trackGun(obj)
	if obj.Name == "GunDrop" and obj:IsA("BasePart") then
		gunDrops[obj] = true
	end
end

Workspace.ChildAdded:Connect(trackGun)
Workspace.ChildRemoved:Connect(function(obj)
	if gunDrops[obj] then
		gunDrops[obj] = nil
	end
end)

for _, obj in ipairs(Workspace:GetChildren()) do
	trackGun(obj)
end

-- ======================
-- FUNCIONES ROLE
-- ======================

local function hasGun(player)
	local function check(container)
		if not container then return false end
		for _, t in ipairs(container:GetChildren()) do
			if t:IsA("Tool") and (t.Name == "Gun" or t.Name == "Pistol") then
				return true
			end
		end
	end
	return check(player.Character) or check(player:FindFirstChild("Backpack"))
end

local function hasKnife(player)
	local function check(container)
		if not container then return false end
		for _, t in ipairs(container:GetChildren()) do
			if t:IsA("Tool") and t.Name == "Knife" then
				return true
			end
		end
	end
	return check(player.Character) or check(player:FindFirstChild("Backpack"))
end

local function clearAll()
	for _, line in pairs(tracers) do
		pcall(function()
			line:Remove()
		end)
	end
	_G._TOP_TRACERS_OPT_LINES = {}
	tracers = _G._TOP_TRACERS_OPT_LINES
end

-- ======================
-- LOOP PRINCIPAL
-- ======================

RunService.RenderStepped:Connect(function()

	if not _G.TOP_TRACER_OPT then
		return
	end

	if not _G.InnocentESP and not _G.SheriffESP and not _G.MurderESP and not _G.GunESP then
		clearAll()
		return
	end

	local screenSize = Camera.ViewportSize
	local startPos = Vector2.new(screenSize.X / 2, 0)

	-- Ocultar todas primero
	for _, line in pairs(tracers) do
		line.Visible = false
	end

	-- ======================
	-- JUGADORES
	-- ======================
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then

			local root = plr.Character.HumanoidRootPart
			local pos, visible = Camera:WorldToViewportPoint(root.Position)

			local color

			if _G.MurderESP and hasKnife(plr) then
				color = Color3.fromRGB(255,0,0)
			elseif _G.SheriffESP and hasGun(plr) then
				color = Color3.fromRGB(0,0,255)
			elseif _G.InnocentESP and not hasGun(plr) and not hasKnife(plr) then
				color = Color3.fromRGB(0,255,0)
			end

			if visible and color then
				if not tracers[plr] then
					local line = Drawing.new("Line")
					line.Thickness = 2
					line.Transparency = 1
					tracers[plr] = line
				end

				local line = tracers[plr]
				line.Color = color
				line.From = startPos
				line.To = Vector2.new(pos.X, pos.Y)
				line.Visible = true
			end
		end
	end

	-- ======================
	-- GUNDROP
	-- ======================
	if _G.GunESP then
		for obj in pairs(gunDrops) do
			if obj and obj.Parent then
				local pos, visible = Camera:WorldToViewportPoint(obj.Position)

				if visible then
					if not tracers[obj] then
						local line = Drawing.new("Line")
						line.Thickness = 2
						line.Transparency = 1
						tracers[obj] = line
					end

					local line = tracers[obj]
					line.Color = Color3.fromRGB(255,255,0)
					line.From = startPos
					line.To = Vector2.new(pos.X, pos.Y)
					line.Visible = true
				end
			end
		end
	end
end)
