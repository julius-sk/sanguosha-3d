
local chizhang = fk.CreateSkill {
  name = "ofl_shi__chizhang",
}

Fk:loadTranslationTable{
  ["ofl_shi__chizhang"] = "鸱张",
  [":ofl_shi__chizhang"] = "你使用伤害牌无距离限制，且指定其他角色为目标后，你可以弃置不少于此牌名字数张手牌，令此牌不能被响应。",

  ["#ofl_shi__chizhang-invoke"] = "鸱张：你可以弃置至少%arg张手牌，令此%arg2不能被响应",

  ["$ofl_shi__chizhang1"] = "竖子，安敢口出狂言！",
  ["$ofl_shi__chizhang2"] = "孙权屡屡犯我，必将其生擒泄愤。",
}

chizhang:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card, to)
    return player:hasSkill(chizhang.name) and card and card.is_damage_card
  end,
})

chizhang:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chizhang.name) and
      data.card.is_damage_card and data.firstTarget and
      table.find(data.use.tos, function (p)
        return p ~= player
      end) and
      player:getHandcardNum() >= data.card:getNameLength()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = data.card:getNameLength()
    local cards = room:askToDiscard(player, {
      min_num = n,
      max_num = player:getHandcardNum(),
      skill_name = chizhang.name,
      include_equip = false,
      prompt = "#ofl_shi__chizhang-invoke:::"..n..":"..data.card:toLogString(),
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, chizhang.name, player, player)
    data:setDisresponsive()
  end,
})

return chizhang
