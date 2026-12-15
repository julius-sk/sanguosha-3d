
local quanji = fk.CreateSkill {
  name = "ol_ex__quanji",
  derived_piles = "zhonghui_quan",
}

Fk:loadTranslationTable{
  ["ol_ex__quanji"] = "权计",
  [":ol_ex__quanji"] = "当你造成或受到伤害后，你可以摸一张牌，当前回合角色将一张手牌置于你的武将牌上，称为“权”。"..
  "然后若你手牌数最多，你将一张手牌置为“权”。每有一张“权”，你的手牌上限便+1。",

  ["#ol_ex__quanji-ask"] = "权计：请将一张手牌置为 %src 的“权”",

  ["$ol_ex__quanji1"] = "矛戟参列于心，才理精秀于权。",
  ["$ol_ex__quanji2"] = "身兼通达之资，能施卓谲之策。",
}

local spec = {
  anim_type = "masochism",
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, quanji.name)
    local current = room:getCurrent()
    if current and not current:isKongcheng() and player:hasSkill(quanji.name, true) then
      room:doIndicate(player, { current })
      local card = room:askToCards(current, {
        skill_name = quanji.name,
        include_equip = false,
        min_num = 1,
        max_num = 1,
        prompt = "#ol_ex__quanji-ask:"..player.id,
        cancelable = false,
      })
      player:addToPile("zhonghui_quan", card, true, quanji.name)
    end
    if not player:isKongcheng() and player:hasSkill(quanji.name, true) and
      table.every(room:getAlivePlayers(false), function (p)
        return player:getHandcardNum() >= p:getHandcardNum()
      end) then
      local card = room:askToCards(player, {
        skill_name = quanji.name,
        include_equip = false,
        min_num = 1,
        max_num = 1,
        prompt = "#ol_ex__quanji-ask:"..player.id,
        cancelable = false,
      })
      player:addToPile("zhonghui_quan", card, true, quanji.name)
    end
  end,
}
quanji:addEffect(fk.Damage, spec)
quanji:addEffect(fk.Damaged, spec)

quanji:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(quanji.name) then
      return #player:getPile("zhonghui_quan")
    end
  end,
})

quanji:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return quanji
