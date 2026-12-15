local guli = fk.CreateSkill {
  name = "mini__guli",
}

Fk:loadTranslationTable{
  ["mini__guli"] = "孤厉",
  [":mini__guli"] = "出牌阶段限一次，你可以将所有手牌当一张无次数、距离限制且无视防具的【杀】使用。"..
  "此牌结算结束后，你可以将手牌摸至X张，然后若此【杀】未造成过伤害，你失去1点体力（X为你当前的体力值）。",

  ["#mini__guli"] = "孤厉：你可以将所有手牌当一张无次数、距离限制且无视防具的【杀】使用",
  ["#mini__guli-no_lose"] = "孤厉：你可以将手牌补至%arg张",
  ["#mini__guli-lose"] = "孤厉：你可以将手牌补至%arg张，失去1点体力",

  ["$mini__guli1"] = "骁厉善战，自性矜高！",
  ["$mini__guli2"] = "孤戾鸷悍，桀傲不羁！",
}

guli:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#mini__guli",
  filter_pattern = function (self, player, card_name, selected)
    local cards = player:getCardIds("h")
    local n = #cards
    if n > 0 then
      return {
        min_num = n,
        max_num = n,
        pattern = ".|.|.|hand",
        subcards = cards
      }
    end
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    local card = Fk:cloneCard("slash")
    card:addSubcards(player:getCardIds("h"))
    card.skillName = guli.name
    return card
  end,
  before_use = function (self, player, use)
    use.extra_data = use.extra_data or {}
    use.extra_data.mini__guli = player.id
  end,
  after_use = function (self, player, use)
    local room = player.room
    local lose_hp = not use.damageDealt
    if player:isAlive() and
      player:getHandcardNum() < player.hp and
      room:askToSkillInvoke(player, {
        skill_name = guli.name,
        prompt = lose_hp and "#mini__guli-lose:::" .. player.hp or "#mini__guli-no_lose:::" .. player.hp,
      }) then
      player:drawCards(player.hp - player:getHandcardNum(), guli.name)
      if lose_hp and player:isAlive() then
        room:loseHp(player, 1, guli.name)
      end
    end
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(guli.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
})

guli:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, guli.name)
  end,
  bypass_distances = function (self, player, skill, card, to)
    return card and table.contains(card.skillNames, guli.name)
  end
})

guli:addEffect(fk.TargetSpecified, {
  can_refresh = function (self, event, target, player, data)
    return not player.dead and (data.extra_data or {}).mini__guli == player.id and not data.to.dead
  end,
  on_refresh = function (self, event, target, player, data)
    data.to:addQinggangTag(data)
  end,
})

return guli
