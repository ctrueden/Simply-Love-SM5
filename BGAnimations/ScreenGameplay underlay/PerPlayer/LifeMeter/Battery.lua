local player = ...
local pn = ToEnumShortString(player)

-- Battery Lifemeter for Oni Mode
-- DDR-style behavior: Shows (total_lives - 1) cells
-- Example: With 4 lives, you see 3 cells. When all cells are empty, you're on your last life!

local cell_width = 28
local cell_height = 16
local cell_spacing = 2
local max_cells = 8

local _x = _screen.cx + (player==PLAYER_1 and -1 or 1) * SL_WideScale(238, 288)
local _y = 20

local total_lives = 4
local num_cells_to_show = 3  -- DDR-style: show total_lives - 1 cells

-- Create the battery cells
local af = Def.ActorFrame{
	InitCommand=function(self)
		self:xy(0, _y)
	end,
	
	LifeChangedMessageCommand=function(self, params)
		if params.Player == player and params.LifeMeter then
			local lifemeter = params.LifeMeter
			-- Try to get total lives (only works for Battery lifemeter in Oni mode)
			local success, result = pcall(function() return lifemeter:GetTotalLives() end)
			if success and result then
				total_lives = result
				num_cells_to_show = total_lives - 1
			end
		end
	end,
}

-- Frame background
af[#af+1] = Def.Quad{
	InitCommand=function(self)
		local total_width = (cell_width + cell_spacing) * num_cells_to_show - cell_spacing + 4
		self:x(_x)
		    :zoomto(total_width, cell_height + 4)
		    :diffuse(0, 0, 0, 0.8)
	end,
}

-- Create individual battery cells (DDR-style: total_lives - 1)
for i = 1, num_cells_to_show do
	local cell_x = _x - ((num_cells_to_show * (cell_width + cell_spacing) - cell_spacing) / 2) + 
	               (i - 1) * (cell_width + cell_spacing) + cell_width / 2
	
	-- Cell border
	af[#af+1] = Def.Quad{
		Name = "CellBorder" .. i,
		InitCommand=function(self)
			self:xy(cell_x, 0)
			    :zoomto(cell_width, cell_height)
			    :diffuse(0.3, 0.3, 0.3, 1)
		end,
	}
	
	-- Cell fill
	af[#af+1] = Def.Quad{
		Name = "CellFill" .. i,
		InitCommand=function(self)
			self:xy(cell_x, 0)
			    :zoomto(cell_width - 2, cell_height - 2)
			    :diffuse(PlayerColor(player, true))
		end,
		LifeChangedMessageCommand=function(self, params)
			if params.Player == player and params.LivesLeft ~= nil then
				local lives_left = params.LivesLeft
				
				-- Cell is filled if we have more than i lives (DDR-style)
				if i < lives_left then
					self:stoptweening():diffusealpha(1)
					
					if lives_left <= 1 then
						self:diffuse(1, 0, 0, 1)
					elseif lives_left <= 2 then
						self:diffuse(1, 1, 0, 1)
					else
						self:diffuse(PlayerColor(player, true))
					end
				else
					self:stoptweening()
					if params.LostLife then
						self:diffuse(1, 0, 0, 1):linear(0.2):diffusealpha(0.3):diffuse(0.2, 0.2, 0.2, 1)
					else
						self:diffuse(0.2, 0.2, 0.2, 1):diffusealpha(0.3)
					end
				end
			end
		end,
	}
end

return af
