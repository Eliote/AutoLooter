local ADDON_NAME, PRIVATE_TABLE = ...

local L = LibStub("AceLocale-3.0"):GetLocale("AutoLooter")
local Color = PRIVATE_TABLE.Color
local Util = PRIVATE_TABLE.Util

local AutoLooter = LibStub("AceAddon-3.0"):GetAddon("AutoLooter")
local module = AutoLooter:NewModule("PartialStack", PRIVATE_TABLE.ToggleableModulePrototype, "AceEvent-3.0")
module.priority = 1300

local reason = Color.GREEN .. L["Partial Stack"]

local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount

-- the bags are not updated while we are looting, so we need to track what was already picked from the current loot
local pendingItems = {}

function module:CanEnable()
	return self.db.profile.fillPartialStacks
end

function module:InitializeDb()
	local defaults = { profile = { fillPartialStacks = false } }
	self.db = AutoLooter.db:RegisterNamespace("PartialStackModule", defaults)
end

function module.CanLoot(link, icon, sTitle, nQuantity, currencyID, nRarity, locked, isQuestItem, questId, isActive)
	local id = Util.getId(link)
	if (module.db.profile.fillPartialStacks and id and module:FitsInPartialStack(id, nQuantity)) then
		pendingItems[id] = (pendingItems[id] or 0) + nQuantity
		return true, reason, AutoLooter.FormatLoot(icon, link, nQuantity), nil
	end
end

function module.Finish()
	pendingItems = {}
end

function module:FitsInPartialStack(id, nQuantity)
	local _, _, _, _, _, _, _, iStackCount = GetItemInfo(id)
	if not iStackCount then return false end

	-- full stacks don't matter, only what is left after them
	local iPartial = (GetItemCount(id) + (pendingItems[id] or 0)) % iStackCount
	return iPartial > 0 and (iPartial + nQuantity) <= iStackCount
end

function module:GetOptions()
	return {
		general = {
			args = {
				fillPartialStacks = {
					type = "toggle",
					name = L["Fill partial stacks"],
					desc = L["Loot items that fit into a partial stack of an item already in your bags. Other loot filters still apply."],
					dialogControl = "AutoLooter_WrapTextCheckBox",
					set = function(info, value) self:SetProfileVar("fillPartialStacks", Util.GetBoolean(value)) end,
					get = function(info) return self.db.profile.fillPartialStacks end
				}
			}
		}
	}
end
