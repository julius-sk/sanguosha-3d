local shuaijian = fk.CreateSkill {
  name = "shuaijian",
}

Fk:loadTranslationTable{
  ["shuaijian"] = "率俭",
  [":shuaijian"] = "你的回合开始时和结束时，你可以选择一项执行："..
  "1.令手牌数最多的一名角色将手牌弃置至不为全场最多，然后你令一名角色摸弃牌数张牌；"..
  "2.令装备区牌数最多的一名角色将装备区牌弃置至不为全场最多，然后你令一名角色回复弃牌数点体力。",

  ["#shuaijian-invoke"] = "率俭：你可以选择一项执行",
  ["shuaijian_hand"] = "令手牌数最多的角色弃手牌",
  ["shuaijian_equip"] = "令装备数最多的角色弃装备",
  ["#shuaijian-hand-choose"] = "率俭：令手牌数最多的一名角色将手牌弃置至不为全场最多",
  ["#shuaijian-equip-choose"] = "率俭：令装备区牌数最多的一名角色将装备区牌弃置至不为全场最多",
  ["#shuaijian-hand"] = "率俭：请弃置至少%arg张手牌",
  ["#shuaijian-equip"] = "率俭：请弃置至少%arg张装备",
  ["#shuaijian-draw"] = "率俭：令一名角色摸%arg张牌",
  ["#shuaijian-recover"] = "率俭：令一名角色回复%arg点体力",

  ["$shuaijian1"] = "尔等食权而肥，忍乎？",
  ["$shuaijian2"] = "佳丽竞饰容止，何如勤习蚕织？",
}

---@type TrigSkelSpec<TurnFunc>
local spec = {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shuaijian.name) and
      table.find(player.room.alive_players, function(p)
        return not p:isNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = { "Cancel" }
    if table.find(room.alive_players, function(p)
      return p:getHandcardNum() > 0
    end) then
      table.insert(choices, "shuaijian_hand")
    end
    if table.find(room.alive_players, function(p)
      return #p:getCardIds("e") > 0
    end) then
      table.insert(choices, "shuaijian_equip")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = { "shuaijian_hand", "shuaijian_equip", "Cancel" },
      skill_name = shuaijian.name,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skillName = shuaijian.name
    local choice = event:getCostData(self).choice
    if choice == "shuaijian_hand" then
      local tos = {}
      local min_n, max_n = math.huge, 0
      for _, p in ipairs(room.alive_players) do
        local n = p:getHandcardNum()
        if n > max_n then
          max_n = n
          tos = { p }
        elseif n == max_n then
          table.insert(tos, p)
        end
        min_n = math.min(min_n, n)
      end
      if max_n == 0 or #tos == 0 then return end
      if #tos > 1 then
        tos = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = tos,
          skill_name = skillName,
          prompt = "#shuaijian-hand-choose",
          cancelable = false,
        })
      else
        room:doIndicate(player, tos)
      end
      local x = max_n - min_n + 1
      local cards = room:askToDiscard(tos[1], {
        min_num = x,
        max_num = math.huge,
        include_equip = false,
        skill_name = skillName,
        prompt = "#shuaijian-hand:::"..x,
        cancelable = false,
      })
      x = #cards
      if x > 0 and not player.dead then
        local to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = room.alive_players,
          skill_name = skillName,
          prompt = "#shuaijian-draw:::"..x,
          cancelable = false,
        })[1]
        to:drawCards(x, skillName)
      end
    elseif choice == "shuaijian_equip" then
      local tos = {}
      local min_n, max_n = math.huge, 0
      for _, p in ipairs(room.alive_players) do
        local n = #p:getCardIds("e")
        if n > max_n then
          max_n = n
          tos = { p }
        elseif n == max_n then
          table.insert(tos, p)
        end
        min_n = math.min(min_n, n)
      end
      if max_n == 0 or #tos == 0 then return end
      if #tos > 1 then
        tos = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = tos,
          skill_name = skillName,
          prompt = "#shuaijian-equip-choose",
          cancelable = false,
        })
      else
        room:doIndicate(player, tos)
      end
      local x = max_n - min_n + 1
      local cards = room:askToDiscard(tos[1], {
        min_num = x,
        max_num = math.huge,
        include_equip = true,
        pattern = ".|.|.|equip",
        skill_name = skillName,
        prompt = "#shuaijian-equip:::"..x,
        cancelable = false,
      })
      x = #cards
      if x > 0 and not player.dead then
        local to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = room.alive_players,
          skill_name = skillName,
          prompt = "#shuaijian-recover:::"..x,
          cancelable = false,
        })[1]
        room:recover {
          who = to,
          num = x,
          recoverBy = player,
          skillName = skillName
        }
      end
    end
  end,
}

shuaijian:addEffect(fk.TurnStart, spec)
shuaijian:addEffect(fk.TurnEnd, spec)

return shuaijian
