local ADDON_NAME, PRIVATE_TABLE = ...

local L = LibStub("AceLocale-3.0"):GetLocale("AutoLooter")
local Color = PRIVATE_TABLE.Color
local Util = PRIVATE_TABLE.Util

local AutoLooter = LibStub("AceAddon-3.0"):GetAddon("AutoLooter")
local module = AutoLooter:NewModule("Price", PRIVATE_TABLE.ToggleableModulePrototype, "AceEvent-3.0")
module.priority = 1000

local reason = Color.GREEN .. L["Price"]

local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo

function module:CanEnable()
	return AutoLooter.db.profile.price > 0
end

function module:InitializeDb()
	self.db = AutoLooter.db
end

function module.CanLoot(link, icon, sTitle, nQuantity, currencyID, nRarity, locked, isQuestItem, questId, isActive)
	local _, _, _, _, _, itemType, itemSubType, iStackCount, _, _, iPrice = GetItemInfo(link)
	if iPrice and AutoLooter.db.profile.pricePerSlot then
		iPrice = iPrice * (iStackCount or 1)
	end
	if iPrice and (AutoLooter.db.profile.price > 0) and (iPrice >= AutoLooter.db.profile.price) then
		return true, reason, AutoLooter.FormatLoot(icon, link, nQuantity), nil
	end
end

function module:GetOptions()
	return {
		general = {
			args = {
				priceGroup = {
					name = L["Price (in coppers)"],
					type = "group",
					inline = true,
					order = 1000,
					args = {
						price = {
							type = "range",
							order = 1,
							name = function()
								local formatedPrice = "[" .. Color.RED .. L["Off"] .. "|r]"
								if AutoLooter.db.profile.price > 0 then
									formatedPrice = GetMoneyString(AutoLooter.db.profile.price)
								end
								return formatedPrice
							end,
							desc = function()
								if AutoLooter.db.profile.price > 0 then
									return L["Loot everything with a price greater or equal to this value"]
								end
							end,
							min = 0,
							max = 10000000,
							softMax = 1000000,
							step = 1,
							width = "full",
							set = function(info, value) module:SetProfileVar("price", value) end,
							get = function(info) return AutoLooter.db.profile.price end
						},
						pricePerSlot = {
							type = "toggle",
							order = 2,
							name = L["Use the price of a full stack"],
							desc = L["Compare the value of a full stack (one inventory slot) instead of a single item. Items that don't stack are unaffected."],
							width = "full",
							set = function(info, value) module:SetProfileVar("pricePerSlot", Util.GetBoolean(value)) end,
							get = function(info) return AutoLooter.db.profile.pricePerSlot end
						}
					}
				}

			}
		}
	}
end