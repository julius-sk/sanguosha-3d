local zhixie = fk.CreateSkill {
  name = "mrss__zhixie",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mrss__zhixie"] = "智械",
  [":mrss__zhixie"] = "锁定技，你视为拥有场上所有装备牌的效果；当你变身后，你获得一张<a href=':connect_everything'>【万物智联】</a>。",
}

local ofl = require "packages.offline_new.ofl_util"

zhixie:addEffect(ofl.AfterHenshin, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = table.filter(room:prepareDeriveCards({{ "connect_everything", Card.Club, 1 }}, zhixie.name), function (id)
      return room:getCardArea(id) == Card.Void
    end)
    if #card > 0 then
      room:obtainCard(player, card, true, fk.ReasonJustMove, player, zhixie.name, MarkEnum.DestructIntoDiscard)
    end
  end,
})

zhixie:addEffect("atkrange", {
  virtual_weapon_func = function(self, player)
    if player:hasSkill(zhixie.name) then
      local n = 0
      for _, p in ipairs(Fk:currentRoom().alive_players) do
        for _, weapon in ipairs(p:getEquipCards(Card.SubtypeWeapon)) do
          n = math.max(n, weapon.attack_range)
        end
      end
      return n
    end
  end,
})

zhixie:addEffect("filter", {
  skill_filter = function (self, player)
    if table.contains(player:getSkillNameList(), zhixie.name) and
      Fk.skills[zhixie.name]:isEffectable(player) then
      local skills = {}
      for _, p in ipairs(Fk:currentRoom().alive_players) do
        if p ~= player then
          for _, card in ipairs(p:getEquipCards()) do
            if card:getEquipSkills(p) then
              table.insertTableIfNeed(skills, table.map(card:getEquipSkills(p), function (s)
                return s.name
              end))
            end
          end
        end
      end
      return skills
    end
  end,
})

return zhixie
