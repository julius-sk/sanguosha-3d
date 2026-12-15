-- General: tj175__huangwudie (黄舞蝶)  Skill: 伏械
-- adapted from tenyear/pkg/tenyear_huicui/skills/fuxie.lua (FreeKill community package, GPL-3.0)

local tj175__fuxie = fk.CreateSkill {
  name = "tj175__fuxie",
}

Fk:loadTranslationTable{
  ["tj175__fuxie"] = "伏械",
  [":tj175__fuxie"] = "出牌阶段，你可以重铸一张武器牌或移除一个技能，令一名其他角色弃置两张牌。",

  ["tj175__fuxie_weapon"] = "重铸武器牌",
  ["#tj175__fuxie_weapon"] = "伏械：重铸一张武器牌，令一名其他角色弃置两张牌",
  ["#tj175__fuxie_skill"] = "伏械：移除一个技能，令一名其他角色弃置两张牌",

}

tj175__fuxie:addEffect("active", {
  anim_type = "control",
  target_num = 1,
  prompt = function (self, player)
    if self.interaction.data == "tj175__fuxie_weapon" then
      return "#tj175__fuxie_weapon"
    else
      return "#tj175__fuxie_skill"
    end
  end,
  interaction = function(self, player)
    local choices = {"tj175__fuxie_weapon"}
    local skills = player:getSkillNameList()
    skills = table.filter(skills, function(skill) return Fk.skills[skill] and Fk.skills[skill]:isPlayerSkill(player) end)
    -- 牌面是「移除一个技能」，没有「其他」，所以伏械自己也可以选
    if #skills > 0 then
      table.insertTable(choices, skills)
    end
    return UI.ComboBox { choices = choices }
  end,
  can_use = Util.TrueFunc,
  card_filter = function(self, player, to_select, selected)
    if self.interaction.data == "tj175__fuxie_weapon" then
      return #selected == 0 and Fk:getCardById(to_select).sub_type == Card.SubtypeWeapon
    else
      return false
    end
  end,
  target_filter = function(self, player, to_select, selected, cards)
    return #selected == 0 and to_select ~= player and (self.interaction.data ~= "tj175__fuxie_weapon" or #cards == 1)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    if #effect.cards > 0 then
      room:recastCard(effect.cards, player, tj175__fuxie.name)
    else
      room:handleAddLoseSkills(player, "-"..self.interaction.data)
    end
    if not target.dead and not target:isNude() then
      room:askToDiscard(target, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = tj175__fuxie.name,
        cancelable = false,
      })
    end
  end,
})

-- 只用“重铸手里的武器牌”（不移除技能），令牌最多的敌人弃两张
tj175__fuxie:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local weapon = table.find(ai.player:getCardIds("h"), function(id)
      return Fk:getCardById(id).sub_type == Card.SubtypeWeapon
    end)
    if not weapon then return nil end
    local best
    for _, p in ipairs(ai.room:getOtherPlayers(ai.player, false)) do
      if ai:isEnemy(p) and #p:getCardIds("he") >= 2 and (best == nil or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
    if not best then return nil end
    return { { weapon }, { best }, "tj175__fuxie_weapon" }, 80
  end,
})

return tj175__fuxie
