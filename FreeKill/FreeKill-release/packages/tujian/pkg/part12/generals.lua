-- generals of part12 (skills live in ./skills)
-- 沙摩柯的「蒺藜」(tj119__jili) 是前任写在 part03/skills/ 里的，part03 已启用，这里直接引用，不重复定义。
return function(extension)
  local g
  g = General:new(extension, "tj009__mouxiahouyuan", "wei", 5, 5)
  g:addSkills{ "tj009__shensu", "tj009__miaocai" }
  g = General:new(extension, "tj031__manchong", "wei", 3, 3)
  g:addSkills{ "tj031__junxing", "tj031__yuce" }
  g = General:new(extension, "tj032__mouchenqun", "wei", 3, 3)
  g:addSkills{ "tj032__chuanglv", "tj032__pindi", "tj032__faen" }
  g = General:new(extension, "tj038__chengyu", "wei", 3, 3)
  g:addSkills{ "tj038__shefu", "tj038__benyu" }
  g = General:new(extension, "tj043__guanlu", "wei", 3, 3)
  g:addSkills{ "tj043__bosuan", "tj043__tuiyan", "tj043__mingjie" }
  g = General:new(extension, "tj118__jiemadai", "shu", 4, 4)
  g:addSkills{ "tj118__qianxi", "tj118__yuma", "tj118__zhanpan" }
  g = General:new(extension, "tj119__shamoke", "shu", 4, 4)
  g:addSkills{ "tj119__jili", "tj119__manwu", "tj119__manwei" }
  g = General:new(extension, "tj120__jiemasu", "shu", 3, 3)
  g:addSkills{ "tj120__xinzhan", "tj120__zhiman", "tj120__sanyao" }
  g = General:new(extension, "tj140__xiahouba", "shu", 4, 4)
  g:addSkills{ "tj140__baobian" }
  g:addRelatedSkills{ "tj140__tiaoxin", "tj140__paoxiao", "tj140__shensu", "tj140__jingce" }
  Fk:loadTranslationTable{
    ["tj009__mouxiahouyuan"] = "谋夏侯渊", ["#tj009__mouxiahouyuan"] = "奔轶绝尘", ["designer:tj009__mouxiahouyuan"] = "图鉴",
    ["tj031__manchong"] = "满宠", ["#tj031__manchong"] = "摧锋立旌", ["designer:tj031__manchong"] = "图鉴",
    ["tj032__mouchenqun"] = "谋陈群", ["#tj032__mouchenqun"] = "贵雅清丽", ["designer:tj032__mouchenqun"] = "图鉴",
    ["tj038__chengyu"] = "程昱", ["#tj038__chengyu"] = "腹蕴千军", ["designer:tj038__chengyu"] = "图鉴",
    ["tj043__guanlu"] = "管辂", ["#tj043__guanlu"] = "通晓万法", ["designer:tj043__guanlu"] = "图鉴",
    ["tj118__jiemadai"] = "界马岱", ["#tj118__jiemadai"] = "一合而斩", ["designer:tj118__jiemadai"] = "图鉴",
    ["tj119__shamoke"] = "沙摩柯", ["#tj119__shamoke"] = "骁勇金衔", ["designer:tj119__shamoke"] = "图鉴",
    ["tj120__jiemasu"] = "界马谡", ["#tj120__jiemasu"] = "攻心定南", ["designer:tj120__jiemasu"] = "图鉴",
    ["tj140__xiahouba"] = "夏侯霸", ["#tj140__xiahouba"] = "玄弓上阵", ["designer:tj140__xiahouba"] = "图鉴",
  }
end
