local leiji = fk.CreateSkill({
  name = "huamao__leiji",
  dynamic_desc = function (self, player, lang)
    if player:getTableMark("huamao_suit")[self.name] then
      return self.name.."_inner:"..player:getTableMark("huamao_suit")[self.name]
    end
  end,
})

Fk:loadTranslationTable{
  ["huamao__leiji"] = "雷击",
  [":huamao__leiji"] = "当你使用或打出【闪】时，你可以令一名角色进行判定，若结果为♠，你对其造成2点雷电伤害。",

  [":huamao__leiji_inner"] = "当你使用或打出【闪】时，你可以令一名角色进行判定，若结果为{1}，你对其造成2点雷电伤害。",

  ["#huamao__leiji-choose"] = "雷击：你可以令一名角色进行判定，若为%arg，你对其造成2点雷电伤害。",
}

local U = require "packages.utility.utility"

local spec = {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(leiji.name) and data.card.name == "jink"
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      skill_name = leiji.name,
      prompt = "#huamao__leiji-choose:::"..(player:getTableMark("huamao_suit")[leiji.name] or "log_spade"),
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local judge = {
      who = to,
      reason = leiji.name,
      pattern = ".|.|"..U.ConvertSuit(player:getTableMark("huamao_suit")[leiji.name] or "log_spade", "sym", "str"),
    }
    room:judge(judge)
    if judge:matchPattern() and not to.dead then
      room:damage{
        from = player,
        to = to,
        damage = 2,
        damageType = fk.ThunderDamage,
        skillName = leiji.name,
      }
    end
  end,
}
leiji:addEffect(fk.CardUsing, spec)
leiji:addEffect(fk.CardResponding, spec)

return leiji
