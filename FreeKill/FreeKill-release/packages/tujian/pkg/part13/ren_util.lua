-- 谋卢植「明任」「贞良」共用：“任”的扣置 / 明置状态。
-- “任”放在私有牌堆 tj321__ren，扣置 = 只有卢植看得到；明置的“任”记在标记 @$tj321__ren_open（所有人可见）。
local R = {}

R.PILE = "tj321__ren"
R.OPEN = "@$tj321__ren_open"

--- 扣置的“任”
---@param player Player
---@return integer[]
function R.hidden(player)
  local open = player:getTableMark(R.OPEN)
  return table.filter(player:getPile(R.PILE), function(id) return not table.contains(open, id) end)
end

--- 扣置一张牌作为“任”
---@param player ServerPlayer
---@param id integer
---@param skillName string
function R.cover(player, id, skillName)
  player:addToPile(R.PILE, id, false, skillName, player, { player })
end

--- 明置一张“任”；之后若有〖明任〗，必须用一张手牌或牌堆顶的牌扣置替换之（用户 2026-12-13：强制替换；被替换的“任”收回手牌）
---@param player ServerPlayer
---@param id integer
function R.reveal(player, id)
  local room = player.room
  room:addTableMarkIfNeed(player, R.OPEN, id)
  room:sendLog{ type = "#tj321__ren_reveal", from = player.id, card = { id } }
  room:showCards({ id }, player)
  if player.dead or not player:hasSkill("tj321__mingren") or not table.contains(player:getPile(R.PILE), id) then return end
  local choices = {}
  if not player:isKongcheng() then table.insert(choices, "tj321__mingren_hand") end
  if #room.draw_pile > 0 then table.insert(choices, "tj321__mingren_top") end
  if #choices == 0 then return end
  local choice = room:askToChoice(player, {
    choices = choices,
    all_choices = { "tj321__mingren_hand", "tj321__mingren_top" },
    skill_name = "tj321__mingren",
    prompt = "#tj321__mingren-replace:::" .. Fk:getCardById(id):toLogString(),
  })
  local new
  if choice == "tj321__mingren_hand" then
    new = room:askToCards(player, {
      min_num = 1, max_num = 1, include_equip = false,
      skill_name = "tj321__mingren", prompt = "#tj321__mingren-hand", cancelable = false,
    })[1]
  end
  if not new and #room.draw_pile > 0 then
    new = room:getNCards(1)[1]
  end
  if not new then return end
  room:notifySkillInvoked(player, "tj321__mingren", "special")
  room:obtainCard(player, id, true, fk.ReasonJustMove, player, "tj321__mingren")
  if not player.dead then
    R.cover(player, new, "tj321__mingren")
  end
end

Fk:loadTranslationTable{
  ["#tj321__ren_reveal"] = "%from 明置了“任” %card",
}

return R
