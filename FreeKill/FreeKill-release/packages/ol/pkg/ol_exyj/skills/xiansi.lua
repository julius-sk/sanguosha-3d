
local xiansi = fk.CreateSkill {
  name = "ol_ex__xiansi",
  derived_piles = "ol_ex__liufeng_ni",
  attached_skill_name = "ol_ex__xiansi&",
}

Fk:loadTranslationTable{
  ["ol_ex__xiansi"] = "陷嗣",
  [":ol_ex__xiansi"] = "准备阶段，你可以依次将至多两名角色的共计至多两张牌置于你的武将牌上，称为“逆”。"..
  "其他角色可以移去两张“逆”，视为对你使用一张【杀】。",

  ["#ol_ex__xiansi-choose"] = "陷嗣：选择一名角色，将其一张牌置为“逆”",
  ["ol_ex__liufeng_ni"] = "逆",

  ["$ol_ex__xiansi1"] = "势成骑虎，唯有勉力。",
  ["$ol_ex__xiansi2"] = "既临嫌疑之地，大丈夫当有所作为！",
}

xiansi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiansi.name) and player.phase == Player.Start and
      table.find(player.room.alive_players, function (p)
        return not p:isNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getAlivePlayers(false), function (p)
      return not p:isNude()
    end)
    local to = room:askToChoosePlayers(player, {
      skill_name = xiansi.name,
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#ol_ex__xiansi-choose",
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
    local card = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = xiansi.name,
    })
    player:addToPile("ol_ex__liufeng_ni", card, true, xiansi.name)
    if not player:hasSkill(xiansi.name, true) then return end
    local targets = table.filter(room:getAlivePlayers(false), function (p)
      return not p:isNude()
    end)
    if #targets > 0 then
      to = room:askToChoosePlayers(player, {
        skill_name = xiansi.name,
        min_num = 1,
        max_num = 1,
        targets = targets,
        prompt = "#ol_ex__xiansi-choose",
        cancelable = true,
      })
      if #to > 0 then
        to = to[1]
        card = room:askToChooseCard(player, {
          target = to,
          flag = "he",
          skill_name = xiansi.name,
        })
        player:addToPile("ol_ex__liufeng_ni", card, true, xiansi.name)
      end
    end
  end,
})

return xiansi
