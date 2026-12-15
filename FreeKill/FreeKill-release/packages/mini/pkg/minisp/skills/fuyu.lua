
local fuyu = fk.CreateSkill {
  name = "mini__fuyu",
  max_branches_use_time = {
    ["green"] = {
      [Player.HistoryTurn] = 1,
    },
    ["yellow"] = {
      [Player.HistoryTurn] = 1,
    },
    ["red"] = {
      [Player.HistoryTurn] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["mini__fuyu"] = "弗御",
  [":mini__fuyu"] = "当你使用非转化和非虚拟的牌指定自己为唯一目标时，你可以取消之，然后选择〖三醉〗中本回合未执行过的一项执行。"..
  "若你当前体力值的颜色与所选项中的颜色相同，你获得两张非伤害牌。",

  ["#mini__fuyu-invoke"] = "弗御：你可以取消此%arg，然后执行“三醉”中本回合未执行过的一项",
  ["#mini__fuyu-choice"] = "弗御：执行一项，若体力值颜色与选项相同则获得两张非伤害牌",
  ["mini__fuyu_green"] = "绿色：摸四张牌",
  ["mini__fuyu_yellow"] = "黄色：视为使用一张手牌中有的基本牌或普通锦囊牌",
  ["mini__fuyu_red"] = "红色：令当前手牌中的【杀】能当【杀】或【闪】使用或打出，且不计入手牌上限",

  ["$mini__fuyu1"] = "脂粉由人，颜色由己，明镜不为他人妆。",
  ["$mini__fuyu2"] = "清姿天成，何劳人间一笔。",
}

---@param p ServerPlayer
---@return "green" | "yellow" | "red"
local function getHpColor(p)
  local r = p.hp * 3
  return r > 2 * p.maxHp and "green" or r > p.maxHp and "yellow" or "red"
end

fuyu:addEffect(fk.TargetSpecifying, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuyu.name) and not data.cancelled and
      data.to == player and data:isOnlyTarget(player) and not data.card:isVirtual()
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = fuyu.name,
      prompt = "#mini__fuyu-invoke:::"..data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:cancelAllTarget()
    local choices = table.filter({ "green", "yellow", "red" }, function (n)
      return fuyu:withinBranchTimesLimit(player, n, Player.HistoryTurn)
    end)
    if #choices == 0 then return end
    choices = table.map(choices, function (choice)
      return "mini__fuyu_"..choice
    end)
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = { "mini__fuyu_green", "mini__fuyu_yellow", "mini__fuyu_red" },
      skill_name = fuyu.name,
      prompt = "#mini__fuyu-choice",
    })
    local branch = string.sub(choice, 12)
    player:addSkillBranchUseHistory(fuyu.name, branch, 1)
    local yes = getHpColor(player) == branch
    if branch == "green" then
      player:drawCards(4, fuyu.name)
    elseif branch == "yellow" then
      local names = {}
      for _, id in ipairs(player:getCardIds("h")) do
        local card = Fk:getCardById(id)
        if card.type == Card.TypeBasic or card:isCommonTrick() then
          table.insertIfNeed(names, card.name)
        end
      end
      room:askToUseVirtualCard(player, {
        name = names,
        skill_name = fuyu.name,
        prompt = "#mini__sanzui-yellow",
        cancelable = true,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
    elseif branch == "red" then
      for _, id in ipairs(player:getCardIds("h")) do
        if Fk:getCardById(id).trueName == "slash" then
          room:setCardMark(Fk:getCardById(id), "@@mini__sanzui-inhand", 1)
        end
      end
    end
    if yes and not player.dead then
      local cards = table.filter(room.draw_pile, function (id)
        return Fk:getCardById(id).damage_type == nil
      end)
      cards = room:tableRandomPick(cards, 2)
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, fuyu.name, nil, false, player)
    end
  end,
})

return fuyu
