local L = LibStub("AceLocale-3.0"):NewLocale("ExtVendor", "ruRU", false)

if L then

L["LOADED_MESSAGE"] = "Version %s loaded. Type |cffffff00/evui|r to configure.";
L["ADDON_TITLE"] = "Extended Vendor UI";
L["VERSION_TEXT"] = "Extended Vendor UI %s";

L["QUICKVENDOR_BUTTON_TOOLTIP"] = "Продать все серые вещи";

L["CONFIRM_SELL_JUNK"] = "Вы хотите продать следующие товары:";
L["TOTAL_SALE_PRICE"] = "Общая цена продажи";
L["ITEMS_BLACKLISTED"] = "%s предмет(ы) в черном списке";

L["SOLD"] = "Продано:";
L["JUNK_MONEY_EARNED"] = "Деньги, заработанные на серых предметах: %s";

L["HIDE_UNUSABLE"] = "Полезные Предметы";
L["HIDE_FILTERED"] = "Скрыть Отфильтрованные";
L["HIDE_KNOWN_RECIPES"] = "Только Неизученные Рецепты";
L["FILTER_SUBOPTIMAL"] = "Фильтр Неоптимальной Брони";
L["FILTER_RECIPES"] = "Фильтрация рецептов";
L["FILTER_ALREADY_KNOWN"] = "Скрыть Уже Известное";
L["FILTER_PURCHASED"] = "Скрыть Уже Купленный";
L["FILTER_SLOT"] = "Слот";
L["QUALITY_FILTER_MINIMUM"] = "Качество (Минимальное)";
L["QUALITY_FILTER_SPECIFIC"] = "Качество (Специфическое)";
L["STOCK_FILTER"] = "Фильтр запаса";
L["FILTER_DEFAULT_ALL"] = "Значение по умолчанию для всех";
L["SINGLE_ITEM_HIDDEN"] = "%d предмет скрыт";
L["MULTI_ITEMS_HIDDEN"] = "%d предметы скрыты";
L["CONFIGURE_QUICKVENDOR"] = "Конфигурация Quick-Vendor";


L["SLOT_CAT_ARMOR"] = "Броня";
L["SLOT_HEAD"] = "Голова";
L["SLOT_SHOULDER"] = "Плечо";
L["SLOT_BACK"] = "Спина";
L["SLOT_CHEST"] = "Грудь";
L["SLOT_WRIST"] = "Запястье";
L["SLOT_HANDS"] = "Руки";
L["SLOT_WAIST"] = "Пояс";
L["SLOT_LEGS"] = "Ноги";
L["SLOT_FEET"] = "Ступни";

L["SLOT_CAT_ACCESSORIES"] = "Аксессуары";
L["SLOT_NECK"] = "Шея";
L["SLOT_SHIRT"] = "Рубашка";
L["SLOT_TABARD"] = "Плащ";
L["SLOT_FINGER"] = "Палец";
L["SLOT_TRINKET"] = "Тринкет";

L["SLOT_CAT_WEAPONS"] = "Оружия";
L["SLOT_WEAPON2H"] = "Двуручные";
L["SLOT_WEAPON1H"] = "Одноручные / правая рука";
L["SLOT_WEAPONOH"] = "Левая рука";
L["SLOT_RANGED"] = "=Оружие дальнего боя";

L["SLOT_CAT_OFFHAND"] = "Левая рука";
L["SLOT_OFFHAND"] = "Held in Off-hand";
L["SLOT_SHIELD"] = "Щиты";

-- The following strings are used to match against text found on item tooltips or itemType/itemSubType returns of GetItemInfo(); if they don't match, things will break.
L["ARMOR"] = "Броня";
L["ARMOR_CLOTH"] = "Ткань";
L["ARMOR_LEATHER"] = "Кожа";
L["ARMOR_MAIL"] = "Кольчуга";
L["ARMOR_PLATE"] = "Латы";
L["ARMOR_SHIELD"] = "Щиты";

L["WEAPON"] = "Оружие";
L["WEAPON_1H_AXE"] = "Одноручные Топоры";
L["WEAPON_1H_MACE"] = "Одноручные булавы";
L["WEAPON_1H_SWORD"] = "Одноручные мечи";
L["WEAPON_2H_AXE"] = "Двуручные Топоры";
L["WEAPON_2H_MACE"] = "Двуручные булавы";
L["WEAPON_2H_SWORD"] = "Двуручные мечи";
L["WEAPON_STAFF"] = "Посохи";
L["WEAPON_POLEARM"] = "Древковое оружие";
L["WEAPON_WAND"] = "Жезлы";
L["WEAPON_BOW"] = "Луки";
L["WEAPON_GUN"] = "Огнестрельное";
L["WEAPON_CROSSBOW"] = "Арбалеты";
L["WEAPON_DAGGER"] = "Кинжалы";
L["WEAPON_FIST"] = "Кулачное оружие";

L["CLASSES"] = "Классы:";

L["ITEMTYPE_RECIPE"] = "Рецепты";

-- used for checking darkmoon faire replica items
L["REPLICA"] = "Копия";

L["CONFIG_HEADING_GENERAL"] = "Общие настройки";
L["OPTION_STARTUP_MESSAGE"] = "Показать сообщение о загрузке";
L["OPTION_STARTUP_MESSAGE_TOOLTIP"] = "Если включено, появится сообщение, указывающее, когда Extended Vendor UI\nзагруженный будет отображаться во фрейме чата при входе в систему.";
L["OPTION_MOUSEWHEEL_PAGING"] = "прокрутка страниц колесом мышки";
L["OPTION_MOUSEWHEEL_PAGING_TOOLTIP"] = "Если включено, колесико мыши можно использовать для\n прокрутки страниц вендоров.";
L["OPTION_SCALE"] = "Маштаб: %s";
L["OPTION_SCALE_TOOLTIP"] = "Задать масштаб основного интерфейса окна вендора.";

L["OPTION_ITEMS_PER_PAGE"] = "Предметов на странице";
L["OPTION_ITEMS_PER_PAGE_DEFAULT"] = "Стандарт Blizzard (10)";
L["OPTION_ITEMS_PER_PAGE_COUNT"] = "%d предметов";
L["CONFIG_HEADING_FILTER"] = "Настройки фильтра";
L["OPTION_FILTER_SUBARMOR_SHOW"] = "Никогда не прятать неподходящую броню";
L["OPTION_FILTER_SUBARMOR_SHOW_TOOLTIP"] = "If enabled, items that are not the optimal armor\ntype for your class will always only be shaded out\nwhen filtered instead of removed from the list.";
L["OPTION_STOCKFILTER_DEFAULTALL"] = "Default stock filter to All";
L["OPTION_STOCKFILTER_DEFAULTALL_TOOLTIP"] = "If enabled, the stock filter will always default\nto All instead of the character's class.";
L["CONFIG_HEADING_QUICKVENDOR"] = "Quick-Vendor Settings";
L["OPTION_QUICKVENDOR_ENABLEBUTTON"] = "Show the Quick-Vendor button";
L["OPTION_QUICKVENDOR_ENABLEBUTTON_TOOLTIP"] = "Shows or hides the Quick-Vendor button on the merchant frame.";
L["OPTION_QUICKVENDOR_SUBARMOR"] = "Sub-optimal armor (BoP only)";
L["OPTION_QUICKVENDOR_SUBARMOR_TOOLTIP"] = "If enabled, items of sub-optimal armor types\nwill be included in the quick-vendor feature.\n\nIncludes:\n|cffa0a0a0- Warriors/Paladins/Death Knights: Cloth, Leather, Mail (if level 40+)\n- Shaman/Hunters: Cloth, Leather (if level 40+)\n- Rogues/Druids/Monks: Cloth";
L["OPTION_QUICKVENDOR_ALREADYKNOWN"] = "Уже известные предметы (BoP only)";
L["OPTION_QUICKVENDOR_ALREADYKNOWN_TOOLTIP"] = "If enabled, items that are |cffff0000Already Known|r (such as profession\nrecipes) will be included in the quick-vendor feature.";
L["OPTION_QUICKVENDOR_UNUSABLE"] = "Unusable equipment (BoP only)";
L["OPTION_QUICKVENDOR_UNUSABLE_TOOLTIP"] = "If enabled, items that your class will never be able to\nuse (due to armor, weapon type or class restrictions)\nwill be included in the quick-vendor feature.\n\nExamples:|cffa0a0a0\n- Leather for Mages\n- Plate for Shaman\n- Two-handed Swords for Priests\n- Tier armor for a class other than your own";
L["OPTION_QUICKVENDOR_WHITEGEAR"] = "Common quality (|cffffffffWhite|r) weapons and armor";
L["OPTION_QUICKVENDOR_WHITEGEAR_TOOLTIP"] = "If enabled, all white weapons and armor (not equipped)\nwill be included in the quick-vendor feature.";
L["NOTE"] = "NOTE";
L["QUICKVENDOR_SOULBOUND"] = "This option only affects Bind on Pickup (BoP) items.";

L["QUICKVENDOR_REASON_POORQUALITY"] = "Низкое качество";
L["QUICKVENDOR_REASON_WHITEGEAR"] = "Вещь белого качества";
L["QUICKVENDOR_REASON_SUBOPTIMAL"] = "Неподходящая броня";
L["QUICKVENDOR_REASON_ALREADYKNOWN"] = "Уже известно";
L["QUICKVENDOR_REASON_UNUSABLEARMOR"] = "Непригодный для использования тип брони";
L["QUICKVENDOR_REASON_UNUSABLEWEAPON"] = "Непригодный для использования тип оружия";
L["QUICKVENDOR_REASON_CLASSRESTRICTED"] = "Ограничение по классу";
L["QUICKVENDOR_REASON_WHITELISTED"] = "Внесен в Белый список";

L["QUICKVENDOR_CONFIG_HEADER"] = "Quick-Vendor Конфигурация";
L["CUSTOMIZE_BLACKLIST"] = "Настройка черного списка";
L["CUSTOMIZE_BLACKLIST_TEXT"] = "Элементы в этом списке НИКОГДА не будут продаваться с помощью функции быстрого поиска поставщика.";
L["CUSTOMIZE_WHITELIST"] = "Настройка белых списков";
L["CUSTOMIZE_WHITELIST_TEXT"] = "Товары в этих списках ВСЕГДА будут продаваться с помощью функции быстрого поиска поставщика.";
L["ITEMLIST_GLOBAL_TEXT"] = "Этот список применяется ко всем персонажам в этой учетной записи.";
L["ITEMLIST_LOCAL_TEXT"] = "Этот список относится только к персонажу на котором вы сейчас играете.";
L["DROP_ITEM_BLACKLIST"] = "Поместите предмет из ваших сумок на эту кнопку, чтобы добавить его в черный список.";
L["DROP_ITEM_WHITELIST"] = "Поместите предмет из ваших сумок на эту кнопку, чтобы добавить его в белый список.";
L["CANNOT_BLACKLIST"] = "Не удается добавить {$item} в черный список: {$reason}";
L["CANNOT_WHITELIST"] = "Не удается добавить {$item} в белый список: {$reason}";
L["REASON_NO_SELL_PRICE"] = "No vendor price";
L["REASON_ALREADY_BLACKLISTED"] = "Товар уже занесен в черный список";
L["REASON_ALREADY_WHITELISTED"] = "Элемент уже внесен в белый список";
L["ITEM_ADDED_TO_BLACKLIST"] = "%s был добавлен в черный список Quick-Vendorа.";
L["ITEM_ADDED_TO_GLOBAL_WHITELIST"] = "%s был добавлен в белый список Quick-Vendor для всех персонажей.";
L["ITEM_ADDED_TO_LOCAL_WHITELIST"] = "%s был добавлен в белый список Quick-Vendor только для текущего персонажа.";
L["DELETE_SELECTED"] = "Удалить выбранное";
L["RESET_TO_DEFAULT"] = "Сброс к значению по умолчанию";
L["CLEAR_ALL"] = "Очистить все";
L["CONFIRM_RESET_BLACKLIST"] = "Вы хотите сбросить черный список быстрого доступа к значениям по умолчанию?";
L["CONFIRM_CLEAR_GLOBAL_WHITELIST"] = "Вы хотите очистить белый список быстрого поставщика для всей учетной записи?";
L["CONFIRM_CLEAR_LOCAL_WHITELIST"] = "Вы хотите очистить белый список быстрого поставщика для этого персонажа?";
L["UNKNOWN_ITEM"] = "Неизвестный Предмет";
L["BASIC_SETTINGS"] = "Основные настройки";

-- ***** About page strings *****
L["ABOUT"] = "Об аддоне";
L["LABEL_AUTHOR"] = "Автор";
L["LABEL_SUBAUTHOR"] = "Адаптировал по сирус";
L["LABEL_EMAIL"] = "Email";
L["LABEL_HOSTS"] = "Скачать";

L["COPYRIGHT"] = "�2012, All rights reserved.";


-- Отдельное окно настроек
L["STANDALONE_CONFIG_TITLE"] = "Отдельное окно настроек";
L["STANDALONE_CATEGORIES"] = "РАЗДЕЛЫ";
L["STANDALONE_MERCHANT_LAYOUT"] = "Вид торговца";
L["STANDALONE_PAGE_SIZE_DESC"] = "Выберите количество предметов на одной странице торговца.";
L["STANDALONE_PAGE_10"] = "Blizzard 10";
L["STANDALONE_INTERFACE"] = "Интерфейс";
L["STANDALONE_SCALE"] = "Масштаб окна торговца";
L["STANDALONE_FILTERING"] = "Фильтрация торговца";
L["STANDALONE_FILTER_DESC"] = "Здесь используются те же фильтры, что и в меню Filter окна ExtVendor.";
L["STANDALONE_HIDE_UNUSABLE"] = "Скрывать непригодные предметы";
L["STANDALONE_HIDE_UNUSABLE_TT"] = "Фильтрует предметы, которые персонаж не может использовать.";
L["STANDALONE_HIDE_FILTERED_TT"] = "Полностью скрывает отфильтрованные предметы вместо затемнения.";
L["STANDALONE_HIDE_KNOWN_TT"] = "Фильтрует уже известные рецепты и похожие предметы.";
L["STANDALONE_FILTER_PURCHASED_TT"] = "Фильтрует рецепты, которые уже находятся в сумках.";
L["STANDALONE_FILTER_SUBOPTIMAL_TT"] = "Фильтрует типы брони ниже оптимального типа для вашего класса.";
L["STANDALONE_FILTER_MENU"] = "Меню фильтра торговца";
L["STANDALONE_FILTER_MENU_DESC"] = "Фильтры качества и слота экипировки по-прежнему доступны через кнопку Filter в окне торговца.";
L["STANDALONE_QUICKVENDOR_RULES"] = "Правила Quick Vendor";
L["STANDALONE_QUICKVENDOR_DESC"] = "Выберите дополнительные категории для Quick Vendor. Защищённые предметы высокого качества остаются защищёнными.";
L["STANDALONE_LISTS_DESC"] = "Управляйте постоянным чёрным списком и глобальным/персонажным белыми списками в существующем редакторе.";
L["STANDALONE_LISTS_SAFETY"] = "Предметы из чёрного списка никогда не продаются. Белые списки действуют только после проверок безопасности ExtVendor.";
L["STANDALONE_BUILD"] = "Версия форка";
L["STANDALONE_ORIGINAL"] = "Оригинальный аддон";
L["STANDALONE_MAINTAINER"] = "Сопровождение";
L["STANDALONE_ACCESS"] = "Списки быстрого торговца";
L["STANDALONE_ACCESS_DESC"] = "Управляйте списками разрешённых и запрещённых предметов Quick-Vendor. Команды /evui, /evconfig и /evcfg открывают настройки; /evui stop — аварийный выход из режима перемещения панели.";
L["STANDALONE_SLASH"] = "Команды: /evui, /evconfig, /evcfg; /evui stop отменяет перемещение панели";
L["STANDALONE_DRAG_HINT"] = "Перетащите окно для перемещения.\nEsc — закрыть.";
L["STANDALONE_RESET_DEFAULTS"] = "Сбросить настройки";
L["STANDALONE_RESET_CONFIRM"] = "Сбросить все настройки ExtVendor к значениям по умолчанию?\n\nЧёрный и белые списки изменены не будут.";


L["STANDALONE_SELECTORS"] = "Селекторы торговца";
L["STANDALONE_SELECTORS_DESC"] = "Показывает компактный переключатель 10 / 20 / 30 / 40 над окном торговца. Панель работает и в стандартном режиме на 10 предметов.";
L["STANDALONE_SELECTOR_ENABLE"] = "Включить панель селекторов";
L["STANDALONE_SELECTOR_ENABLE_TT"] = "Показывает компактный переключатель размера страницы над окном торговца.";
L["STANDALONE_SELECTOR_MOVE"] = "Переместить";
L["STANDALONE_SELECTOR_STOP_MOVE"] = "Остановить перемещение";
L["STANDALONE_SELECTOR_RESET_POS"] = "Сбросить позицию";
L["STANDALONE_SELECTOR_SIZE"] = "Размер";
L["STANDALONE_SELECTOR_SIZE_COMPACT"] = "Компактный";
L["STANDALONE_SELECTOR_SIZE_NORMAL"] = "Обычный";
L["STANDALONE_SELECTOR_SIZE_LARGE"] = "Крупный";
L["STANDALONE_SELECTOR_BG"] = "Фон";
L["STANDALONE_SELECTOR_BG_COLOR"] = "Цвет фона";
L["STANDALONE_SELECTOR_BG_ALPHA"] = "Прозрачность фона";
L["STANDALONE_SELECTOR_BG_CONTRAST"] = "Контраст фона";
L["STANDALONE_SELECTOR_TEXT"] = "Стиль чисел";
L["STANDALONE_SELECTOR_TEXT_NORMAL"] = "Цвет обычных чисел";
L["STANDALONE_SELECTOR_TEXT_ACTIVE"] = "Цвет активного числа";
L["STANDALONE_SELECTOR_TEXT_HOVER"] = "Цвет числа при наведении";
L["STANDALONE_SELECTOR_TEXT_ALPHA"] = "Прозрачность чисел";
L["STANDALONE_SELECTOR_TEXT_CONTRAST"] = "Контраст чисел";
L["STANDALONE_SELECTOR_RESET_STYLE"] = "Сбросить стиль панели";
L["STANDALONE_SELECTOR_PREVIEW_NOTE"] = "Активная кнопка размера страницы всегда выделяется сильнее для читаемости.";
L["SELECTOR_BUTTON_TT"] = "%d предметов на страницу";
L["SELECTOR_MOVE_OPEN_VENDOR"] = "Откройте торговца перед перемещением панели селекторов.";
L["SELECTOR_MOVE_START"] = "Режим перемещения включён. Перетащите панель и отпустите кнопку мыши, чтобы сохранить позицию. Нажмите «Остановить перемещение» в этом окне, чтобы выйти из режима.";
L["SELECTOR_MOVE_DONE"] = "Режим перемещения выключен. Позиция панели сохранена.";
L["SELECTOR_MOVE_HINT"] = "Перетащите";

L["STANDALONE_SELECTOR_REMEMBER_POSITION"] = "Запоминать позицию для каждого количества предметов";
L["STANDALONE_SELECTOR_REMEMBER_POSITION_TT"] = "Если включено, для 10, 20, 30 и 40 предметов на страницу сохраняется отдельная позиция панели на экране. При переключении количества панель возвращается в последнюю позицию для этого количества, вместо использования одной общей позиции. Для каждого количества позиция запоминается при первом использовании. Выключите параметр, чтобы использовать одну позицию для всех вариантов. По умолчанию выключено.";
L["STANDALONE_SELECTOR_MOVE_DESC"] = "Нажмите «Переместить», перетащите панель и отпустите кнопку мыши. Нажмите «Остановить перемещение», чтобы выйти из режима; закрытие окна настроек тоже выключает этот режим.";

L["SELECTOR_MOVE_ENABLE_FIRST"] = "Перед перемещением включите панель селекторов.";
L["SELECTOR_MOVE_ALREADY_OFF"] = "Режим перемещения панели уже выключен.";

end
