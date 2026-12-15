-- generals of part10 (generated from the worklist; skills live in ./skills)
-- 张鲁的「米」放进判定区时用的包装牌（wrapper card）tj311__mi 也在这里登记，见文件末尾。
return function(extension)
  local g
  g = General:new(extension, "tj373__huanshujun", "wei", 3, 3, General.Female)
  g:addSkills{ "tj373__lianyou", "tj373__cili" }
  g = General:new(extension, "tj374__baosanniang", "shu", 4, 4, General.Female)
  g:addSkills{ "tj374__wushuo", "tj374__heming" }
  g = General:new(extension, "tj375__chenzhi", "shu", 4, 4)
  g:addSkills{ "tj375__quanshi", "tj375__chouxi" }
  g = General:new(extension, "tj376__lusu", "wu", 3, 3)
  g:addSkills{ "tj376__hezong", "tj376__wanli", "tj376__mengshi" }
  g = General:new(extension, "tj377__zhangwen", "wu", 4, 4)
  g:addSkills{ "tj377__songshu", "tj377__sibian" }
  g = General:new(extension, "tj378__yuanji", "wu", 3, 3, General.Female)
  g:addSkills{ "tj378__fangdu", "tj378__jinghua", "tj378__shuiyue" }
  g = General:new(extension, "tj379__sunyuan", "wu", 4, 4, General.Female)
  g:addSkills{ "tj379__saying", "tj379__dongxin" }
  g = General:new(extension, "tj380__sunyu", "wu", 4, 4)
  g:addSkills{ "tj380__shexue", "tj380__quanshou" }
  g = General:new(extension, "tj381__menghuo", "qun", 5, 5)
  g:addSkills{ "tj381__zhangze", "tj381__manwang" }
  g = General:new(extension, "tj382__yangfeng", "qun", 3, 3)
  g:addSkills{ "tj382__zhubo", "tj382__xieshi", "tj382__qijue" }
  g = General:new(extension, "tj203__moutaishici", "wu", 4, 4)
  g:addSkills{ "tj203__tianyi", "tj203__dulie" }
  g = General:new(extension, "tj311__zhanglu", "qun", 4, 4)
  g:addSkills{ "tj311__midao", "tj311__bushi" }
  g = General:new(extension, "tj364__shenzhaoyun", "god", 1, 1)
  g:addSkills{ "tj364__juejing", "tj364__longhun", "tj364__zhanjiang" }
  Fk:loadTranslationTable{
    ["tj373__huanshujun"] = "环淑君", ["#tj373__huanshujun"] = "游园戏蝶", ["designer:tj373__huanshujun"] = "图鉴",
    ["tj374__baosanniang"] = "鲍三娘", ["#tj374__baosanniang"] = "飒沓绯霜", ["designer:tj374__baosanniang"] = "图鉴",
    ["tj375__chenzhi"] = "陈祗", ["#tj375__chenzhi"] = "朝野弄权", ["designer:tj375__chenzhi"] = "图鉴",
    ["tj376__lusu"] = "界鲁肃", ["#tj376__lusu"] = "榻上分湘", ["designer:tj376__lusu"] = "图鉴",
    ["tj377__zhangwen"] = "张温", ["#tj377__zhangwen"] = "呈章议和", ["designer:tj377__zhangwen"] = "图鉴",
    ["tj378__yuanji"] = "袁姬", ["#tj378__yuanji"] = "日星隐曜", ["designer:tj378__yuanji"] = "图鉴",
    ["tj379__sunyuan"] = "孙鸢", ["#tj379__sunyuan"] = "仗钺临戎", ["designer:tj379__sunyuan"] = "图鉴",
    ["tj380__sunyu"] = "孙瑜", ["#tj380__sunyu"] = "镇据边陲", ["designer:tj380__sunyu"] = "图鉴",
    ["tj381__menghuo"] = "孟获", ["#tj381__menghuo"] = "勒格诗惹", ["designer:tj381__menghuo"] = "图鉴",
    ["tj382__yangfeng"] = "杨奉", ["#tj382__yangfeng"] = "护帝东归", ["designer:tj382__yangfeng"] = "图鉴",
    ["tj203__moutaishici"] = "谋太史慈", ["#tj203__moutaishici"] = "矢志全忠孝", ["designer:tj203__moutaishici"] = "图鉴",
    ["tj311__zhanglu"] = "张鲁", ["#tj311__zhanglu"] = "登坛布道", ["designer:tj311__zhanglu"] = "图鉴",
    ["tj364__shenzhaoyun"] = "神赵云", ["#tj364__shenzhaoyun"] = "龙腾虎跃", ["designer:tj364__shenzhaoyun"] = "图鉴",
  }
  -- 张鲁的「米」放进判定区时的包装牌：一张没有效果的虚拟延时锦囊（衍生牌，不进牌堆），
  -- 做法同 utility 包的 premeditate（蓄谋）。判定阶段引擎会跳过没有牌效果的判定区牌。
  extension:loadCardSkels{
    fk.CreateCard{
      name = "&tj311__mi",
      type = Card.TypeTrick,
      sub_type = Card.SubtypeDelayedTrick,
      stackable_delayed = true,
    },
  }
end
