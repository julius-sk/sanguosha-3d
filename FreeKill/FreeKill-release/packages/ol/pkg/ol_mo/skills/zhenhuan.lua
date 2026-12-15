
local zhenhuan = fk.CreateSkill {
  name = "zhenhuan",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["zhenhuan"] = "震寰",
  [":zhenhuan"] = "限定技，出牌阶段，你可以对牌的花色或类型进行排序，然后将弃牌堆的牌根据你的排序按组洗入牌堆顶，"..
  "然后<a href=':jiyuz_update'>修改〖济宇〗</a>。",

  ["#zhenhuan"] = "震寰：将弃牌堆的牌按照你排列的花色或类型组合洗入牌堆顶，修改“济宇”",
  ["zhenhuan_type"] = "类型",
  ["#zhenhuan-choice"] = "震寰：选择洗入牌堆的%arg顺序",

  ["$zhenhuan1"] = "代天牧民？可谁见八方沉郁，真义难明！",
  ["$zhenhuan2"] = "承天治世？唯长叹此间幽暗，善路多阻！",
}

zhenhuan:addEffect("active", {
  anim_type = "control",
  prompt = "#zhenhuan",
  card_num = 0,
  target_num = 0,
  can_use = function (self, player)
    return player:usedSkillTimes(zhenhuan.name, Player.HistoryGame) == 0
  end,
  interaction = UI.OptionBox { options = { "suit", "zhenhuan_type" }, direct_send = true },
  on_use = function(self, room, effect)
    local player = effect.from
    local choices
    if self.interaction.data == "suit" then
      choices = room:askToChoices(player, {
        choices = { "log_spade", "log_heart", "log_club", "log_diamond" },
        min_num = 4,
        max_num = 4,
        skill_name = zhenhuan.name,
        prompt = "#zhenhuan-choice:::suit",
        cancelable = false,
      })
    else
      choices = room:askToChoices(player, {
        choices = { "basic", "trick", "equip" },
        min_num = 3,
        max_num = 3,
        skill_name = zhenhuan.name,
        prompt = "#zhenhuan-choice:::zhenhuan_type",
        cancelable = false,
      })
    end
    for _, t in ipairs(choices) do
      local cards
      if t:startsWith("log_") then
        cards = table.filter(room.discard_pile, function (id)
          return t == Fk:getCardById(id):getSuitString(true)
        end)
      else
        cards = table.filter(room.discard_pile, function (id)
          return t == Fk:getCardById(id):getTypeString()
        end)
      end
      if #cards > 0 then
        table.shuffle(cards)
        room:moveCards({
          ids = cards,
          from = nil,
          fromArea = Card.DiscardPile,
          toArea = Card.DrawPile,
          moveReason = fk.ReasonPut,
          skillName = zhenhuan.name,
        })
      end
    end
    if player:hasSkill("jiyuz", true) then
      room:setPlayerMark(player, zhenhuan.name, 1)
    end
  end,
})

return zhenhuan
