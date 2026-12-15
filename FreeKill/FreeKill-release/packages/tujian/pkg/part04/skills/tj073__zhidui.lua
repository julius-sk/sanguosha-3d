-- General: tj073__zuzhongyu (族钟毓)  Skill: 智对
-- 移植自十周年 钟毓〖智对〗(packages/tenyear/pkg/tenyear_huicui/skills/zhidui.lua, GPL-3.0)，与牌面一致

local zhidui = fk.CreateSkill {
  name = "tj073__zhidui",
}

Fk:loadTranslationTable{
  ["tj073__zhidui"] = "智对",
  [":tj073__zhidui"] = "当你使用牌时，若此牌与上一张被使用的牌的类型与牌名字数皆相同，你可以选择一项：1.摸两张牌；2.令此牌不计入次数。"..
  "若类型与牌名字数皆不同，本回合此技能失效。",

  ["tj073__zhidui_times"] = "此牌不计入次数",
}

zhidui:addEffect(fk.CardUsing, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(zhidui.name) then
      local use_events = player.room.logic:getEventsByRule(GameEvent.UseCard, 1, function(e)
        return e.id < player.room.logic:getCurrentEvent().id
      end, 0)
      if #use_events > 0 then
        local use = use_events[1].data
        local yes1 = use.card.type == data.card.type
        local yes2 = use.card:getNameLength() == data.card:getNameLength()
        if yes1 and yes2 then
          event:setCostData(self, { choice = 1 })
          return true
        elseif not yes1 and not yes2 then
          event:setCostData(self, { choice = "negative" })
          return true
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "negative" then
      return true
    else
      choice = room:askToChoice(player, {
        choices = { "draw2", "tj073__zhidui_times", "Cancel" },
        skill_name = zhidui.name,
      })
      if choice ~= "Cancel" then
        event:setCostData(self, { choice = choice })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(zhidui.name)
    local choice = event:getCostData(self).choice
    if choice == "negative" then
      room:notifySkillInvoked(player, zhidui.name, "negative")
      room:invalidateSkill(player, zhidui.name, "-turn")
    elseif choice == "draw2" then
      room:notifySkillInvoked(player, zhidui.name, "drawcard")
      player:drawCards(2, zhidui.name)
    elseif choice == "tj073__zhidui_times" then
      room:notifySkillInvoked(player, zhidui.name, "offensive")
      if not data.extraUse then
        player:addCardUseHistory(data.card.trueName, -1)
        data.extraUse = true
      end
    end
  end,
})

-- AI：用【杀】且手里还有【杀】时选不计次数，否则摸两张
zhidui:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if e and e.data.card.trueName == "slash" and table.find(ai.player:getCardIds("h"), function(id)
      return Fk:getCardById(id).trueName == "slash"
    end) then
      return { "tj073__zhidui_times" }, 1
    end
    return { "draw2" }, 1
  end,
})

return zhidui
