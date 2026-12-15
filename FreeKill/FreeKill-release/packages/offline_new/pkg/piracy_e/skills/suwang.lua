
local suwang = fk.CreateSkill {
  name = "ofl__suwang",
}

Fk:loadTranslationTable{
  ["ofl__suwang"] = "宿望",
  [":ofl__suwang"] = "当你翻面后，你可以将手牌调整为四张，若此时你的武将牌正面朝上，你将所有手牌交给等量名角色各一张。",

  ["#ofl__suwang-invoke"] = "宿望：你可以将手牌调整为四张",
  ["#ofl__suwang-give"] = "宿望：请分配给%arg名其他角色各一张手牌",
}

suwang:addEffect(fk.TurnedOver, {
  anim_type = "support",
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = suwang.name,
      prompt = "#ofl__suwang-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player:getHandcardNum() - 4
    if n > 0 then
      room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = false,
        skill_name = suwang.name,
        cancelable = false,
      })
    else
      player:drawCards(-n, suwang.name)
    end
    if player.dead or not player.faceup then return end
    n = math.min(4, player:getHandcardNum(), #room:getOtherPlayers(player, false))
    if n == 0 then return end
    room:askToYiji(player, {
      targets = room:getOtherPlayers(player, false),
      skill_name = suwang.name,
      min_num = n,
      max_num = n,
      prompt = "#ofl__suwang-give:::"..n,
      cards = player:getCardIds("h"),
      single_max = 1,
    })
  end,
})

return suwang
