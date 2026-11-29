--
-- SelectLayer
--
function SelectLayer:init()
    log('Initial SelectLayer...')

    self.mode = _G.mode
    if self.mode == GameMode.Clone or self.mode == GameMode.OneVsOne then
        self.enableCustomSelect = false
        self.is3v3Mode = false
        self.is4v4Mode = false
    else
        self.is3v3Mode = self.mode == GameMode.Classic or self.mode ==
                             GameMode.RandomDeathmatch
        self.is4v4Mode = self.mode == GameMode.FourVsFour or self.mode ==
                             GameMode.HardCore_4Vs4
        self.enableCustomSelect = (self.is3v3Mode or self.is4v4Mode)
    end
    self.enableHardCore = false

    self.pageNum = 3

    self._comLabel1 = nil
    self._comLabel2 = nil
    self._comLabel3 = nil
    self._com1Select = nil
    self._com2Select = nil
    self._com3Select = nil

    self._heroName = nil
    self._heroHalfImage = nil

    self.pageLayers = {}
    self.pageButtons = {}

    self._playerSelect = nil
    self.selectHero = nil

    tools.addSprites('Record.plist', 'Record2.plist', 'Select.plist',
                     'UI.plist', 'Report.plist', 'Ougis.plist', 'Ougis2.plist',
                     'Map.plist', 'Gears.plist')

    -- if CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
    -- if not KTools:checkMD5() then
    -- 	SimpleAudioEngine:sharedEngine():stopBackgroundMusic()
    -- 	CCDirector:sharedDirector():end()
    -- 	return false
    -- end
    -- end

    local width, height = display.width, display.height

    local bg_src = self.enableCustomSelect and 'red_bg.png' or 'blue_bg.png'
    local bgSprite = display.newSprite(bg_src, 0, 0)
    bgSprite:setAnchorPoint(0, 0)
    bgSprite:fullScreen()
    self:addChild(bgSprite, -5)

    -- produce groud
    local gold_left = display.newSprite('#gold_left.png', 0, 20)
    gold_left:setAnchorPoint(0, 0)
    self:addChild(gold_left, 1)

    local gold_right = display.newSprite('#gold_right.png')
    gold_right:setAnchorPoint(0, 1)
    gold_right:setPosition(width - gold_right:getContentSize().width - 20,
                           height - 20)
    self:addChild(gold_right, 1)

    -- produce the cloud
    local cloud_left = display.newSprite('#cloud.png', 0, 15)
    cloud_left:setAnchorPoint(0, 0)
    cloud_left:setFlipX(true)
    cloud_left:setFlipY(true)
    self:addChild(cloud_left, 2)

    local cmv1 = CCMoveBy:create(1, CCPoint(-15, 0))
    local cseq1 = CCRepeatForever:create(
                      transition.sequence({cmv1, cmv1:reverse()}))
    cloud_left:runAction(cseq1)

    local cloud_right = display.newSprite('#cloud.png')
    cloud_right:setAnchorPoint(0, 0)
    cloud_right:setPosition(width - cloud_right:getContentSize().width, 15)
    cloud_right:setFlipY(true)
    self:addChild(cloud_right, 2)

    local cmv2 = CCMoveBy:create(1, CCPoint(15, 0))
    local cseq2 = CCRepeatForever:create(
                      transition.sequence({cmv2, cmv2:reverse()}))
    cloud_right:runAction(cseq2)

    local cloud_top = display.newSprite('#cloud_top.png')
    cloud_top:setAnchorPoint(0.5, 0)
    cloud_top:setPosition(width / 2,
                          height - (cloud_top:getContentSize().height + 12))
    self:addChild(cloud_top, 1)

    -- produce the menu_bar
    local menu_bar_b = display.newSprite('menu_bar2.png')
    menu_bar_b:setAnchorPoint(0, 0)
    menu_bar_b:fullScreen()
    self:addChild(menu_bar_b, 2)

    local menu_bar_t = display.newSprite('menu_bar3.png')
    menu_bar_t:setAnchorPoint(0, 0)
    menu_bar_t:setPosition(0, height - menu_bar_t:getContentSize().height)
    menu_bar_t:fullScreen()
    self:addChild(menu_bar_t, 2)

    local select_title = display.newSprite('#hcmode_title.png')
    select_title:setAnchorPoint(0, 0)
    select_title:setPosition(2,
                             height - select_title:getContentSize().height - 2)
    self:addChild(select_title, 3)

    local selectNameList = {}
    local selectButtons = {}

    for i = 1, self.pageNum do
        -- initial page list
        local index = i
        local pageLayer = TouchGroup:create() -- display.newLayer()
        local page_btn = ui.newImageMenuItem({
            image = '#page' .. tostring(i) .. '_off.png',
            imageSelected = '#page' .. tostring(i) .. '_on.png',
            listener = function()
                return self:onPageButtonClick(index)
            end
        })

        self:addChild(pageLayer, 5)
        if i == 1 then
            pageLayer:show()
            page_btn:selected()
        else
            pageLayer:hide()
            pageLayer:setPositionY(2000)
        end

        table.insert(self.pageLayers, pageLayer)
        table.insert(self.pageButtons, page_btn)
    end

    local charactersList = ns.CharactersLayout
    local pageNum = #self.pageLayers

    for i = 1, #charactersList do
        local charName = charactersList[i]

        selectNameList[#selectNameList + 1] = charName

        local idx = i - 1
        local Column = idx % 7
        local Row = toint(idx / 7)
        local Page = toint(idx / 21)
        -- log(
        --     ' -> load character %s\t[ Column: %d Row: %d Page: %d ] [ pos: %f, %f ]',
        --     charName, Column, Row, Page,
        --     width / 2 - 36 + (Column - 1) * 27 + Column / 4 * 10,
        --     height - 112 - (72 * (Row - 3 * Page)))

        local select_btn = SelectButton:create(charName .. '_select.png')
        select_btn._selectLayer = self
        select_btn._charName = charName
        --           -- LAYOUT --
        -- --- LEFT ---        --- RIGHT ---
        -- 1, 2, 3, 4, padding 5, 6, 7
        local groupPadding = toint(Column / 4) * 10
        select_btn:setPosition(CCPoint(width / 2 - 36 + (Column - 1) * 27 +
                                           groupPadding,
                                       height - 112 - (72 * (Row - 3 * Page))))

        if Page + 1 > pageNum then
            log('Select page index out of range')
            break
        end
        self.pageLayers[Page + 1]:addWidget(select_btn)

        selectButtons[#selectButtons + 1] = select_btn
    end

    local page_menu = ui.newMenu(self.pageButtons)
    page_menu:alignItemsHorizontallyWithPadding(20)
    page_menu:setPosition(width / 2 + 48, 42)
    self:addChild(page_menu, 10)

    self.selectButtons = selectButtons
    self.selectNameList = selectNameList
    self:setSelectList(table.toCCArray(selectNameList))

    local hero = selectNameList[1]
    if hero then
        local heroHalfImage = display.newSprite('#' .. hero .. '_half.png', 10,
                                                10)
        heroHalfImage:setAnchorPoint(0, 0)
        self:addChild(heroHalfImage, 1)

        local heroName = display.newSprite('#' .. hero .. '_font.png', 100, 20)
        heroName:setAnchorPoint(0.5, 0)
        self:addChild(heroName, 5)

        self._heroName = heroName
        self._heroHalfImage = heroHalfImage
    end

    local selectBtn = selectButtons[1]
    local selectImg = display.newSprite('#1p.png', selectBtn:getPositionX() - 2,
                                        selectBtn:getPositionY() - 2)
    selectImg:setAnchorPoint(0, 0)
    self:addChild(selectImg, 500)
    local blink = CCBlink:create(0.6, 1)
    selectImg:runAction(CCRepeatForever:create(blink))
    self._selectImg = selectImg
    self.selectHero = selectBtn._charName

    if self.enableCustomSelect then
        if self.is3v3Mode or self.is4v4Mode then
            self:initCustomSelectMode()
        end
    end
    self:initMultiplayerUI()

    local ranking_btn = ui.newImageMenuItem({
        image = '#ranking_btn.png',
        listener = handler(self, SelectLayer.onRankingButtonClick)
    })
    ranking_btn:setAnchorPoint(1, 0.5)
    local menu3 = ui.newMenu({ranking_btn})
    menu3:setPosition(width - 15, height - 34)
    self:addChild(menu3, 5)

    local start_btn = ui.newImageMenuItem({
        image = '#start_btn.png',
        -- call c++ layer function
        listener = function() self:onGameStart() end
    })
    self._startBtn = start_btn
    local menu = ui.newMenu({start_btn})
    menu:setAnchorPoint(0, 0)
    menu:setPosition(width - 40, 36)
    self:addChild(menu, 5)

    local skill_btn = ui.newImageMenuItem({
        image = '#skill_btn.png',
        listener = handler(self, SelectLayer.onSkillMenuButtonClick)
    })
    local menu2 = ui.newMenu({skill_btn})
    menu2:setAnchorPoint(0, 0)
    menu2:setPosition(width - 35, 96)
    self:addChild(menu2, 5)

    -- Desktop return button
    if _G.platform == 'desktop' then
        local skill_btn = ui.newImageMenuItem({
            image = '#return_btn.png',
            listener = backToStartMenu
        })
        local menu3 = ui.newMenu({skill_btn})
        menu3:setAnchorPoint(0, 0)
        menu3:setPosition(width - 35, 135)
        self:addChild(menu3, 5)
    end

    if save.isBGM() then audio.playMusic(ns.music.SELECT_MUSIC, true) end
end

function SelectLayer:initCustomSelectMode()
    log('Initial Custom Select Mode...')
    local teamSelector = display.newLayer()
    -- local uiLayer = TouchGroup:create()
    -- teamSelector:addChild(uiLayer, 5)

    -- local hardcore_switch_btn = CheckBox:create()
    -- hardcore_switch_btn:loadTextures( -- load textures
    -- "check_bg.png", "check_bg.png", "check.png", "", "", ns.UITexType.Local)
    -- -- "", -- backGround
    -- -- "", -- backGroundSelected
    -- -- "", -- cross
    -- -- "", -- backGroundDisabled
    -- -- "", -- frontCrossDisabled
    -- -- ns.UITexType.Plist)
    -- hardcore_switch_btn:setPosition(
    --     CCPoint(text:getContentSize().width + 5, 260))
    -- hardcore_switch_btn:setScale(0.4)
    -- hardcore_switch_btn:addEventListenerCheckBox(
    --     function(_, event)
    --         self.enableHardCore = event == ns.CheckBoxEventType.selected
    --         -- log('Is enable hardcore [ %s ]', tostring(self.enableHardCore))
    --     end)
    -- uiLayer:addWidget(hardcore_switch_btn)

    local teamBg = display.newSprite('#team_bg.png', 0, 185)
    teamBg:setAnchorPoint(0, 0)
    teamSelector:addChild(teamBg)

    -- init com selector 1
    local comSelector1 = display.newSprite('#unknow_select.png', 2, 194)
    comSelector1:setAnchorPoint(0, 0)
    teamSelector:addChild(comSelector1)
    self._comSelector1 = comSelector1

    self._comLabel1 = display.newSprite('#com_label.png')
    self._comLabel1:setPosition(comSelector1:getPositionX() +
                                    comSelector1:getContentSize().width + 2 + 18,
                                comSelector1:getPositionY() +
                                    comSelector1:getContentSize().height / 2)
    teamSelector:addChild(self._comLabel1)

    -- init com selector 2
    local comSelector2 = display.newSprite('#unknow_select.png')
    comSelector2:setAnchorPoint(0, 0)
    comSelector2:setPosition(comSelector1:getPositionX() +
                                 comSelector1:getContentSize().width + 40,
                             comSelector1:getPositionY())
    teamSelector:addChild(comSelector2)

    self._comLabel2 = display.newSprite('#com_label.png')
    self._comLabel2:setPosition(comSelector2:getPositionX() +
                                    comSelector2:getContentSize().width + 2 + 18,
                                comSelector2:getPositionY() +
                                    comSelector2:getContentSize().height / 2)
    teamSelector:addChild(self._comLabel2)
    self._comSelector2 = comSelector2

    -- init com selector 3
    if self.is4v4Mode then
        local comSelector3 = display.newSprite('#unknow_select.png')
        comSelector3:setAnchorPoint(0, 0)
        comSelector3:setPosition(comSelector2:getPositionX() +
                                     comSelector2:getContentSize().width + 40,
                                 comSelector2:getPositionY())
        teamSelector:addChild(comSelector3)

        self._comLabel3 = display.newSprite('#com_label.png')
        self._comLabel3:setPosition(comSelector3:getPositionX() +
                                        comSelector3:getContentSize().width + 3 +
                                        18, comSelector3:getPositionY() +
                                        comSelector3:getContentSize().height / 3)
        teamSelector:addChild(self._comLabel3)
        self._comSelector3 = comSelector3
    end
    self._teamSelector = teamSelector
    self:addChild(teamSelector, 50)

end

function SelectLayer:onQuestBtn()
    -- not support
    self:setTip('ComingSoon')
end

function SelectLayer:onRankingButtonClick()
    -- not support
    self:setTip('ComingSoon')
end

function SelectLayer:onSkillMenuButtonClick()
    local scene = CCScene:create()
    local skillLayer = SkillLayer:create(self)
    scene:addChild(skillLayer)

    director.pushScene(scene)
end

function SelectLayer:onPageButtonClick(index)
    audio.playSound(ns.menu.SELECT_SOUND)

    for i, pageBtn in pairs(self.pageButtons) do
        if i == index then
            pageBtn:selected()
        else
            pageBtn:unselected()
        end
    end
    for i, pageLayer in pairs(self.pageLayers) do
        if i == index then
            pageLayer:show()
            pageLayer:setPositionY(0)
        else
            pageLayer:hide()
            pageLayer:setPositionY(10000)
        end
    end
end

function SelectLayer:setSelected(btn)
    if self._selectImg then
        self._selectImg:setPosition(CCPoint(btn:getPositionX() - 2,
                                            btn:getPositionY() - 2))
    end

    local ud = CCUserDefault:sharedUserDefault()
    local myId = ud:getIntegerForKey('net_my_id')

    -- MODE MULTIPLAYER LAN: Klik 1x atau 2x langsung mengirim pilihan karakter ke slot!
    if myId and myId > 0 then
        self.selectHero = btn._charName
        self._playerSelect = btn._charName
        self:setSelectHero(btn._charName)
        ud:setStringForKey('net_cmd', 'HERO:' .. btn._charName)
        audio.playSound('Audio/Menu/select.ogg')

        if self._heroHalfImage then self._heroHalfImage:removeFromParent() end
        local charName = '#' .. btn._charName
        self._heroHalfImage = display.newSprite(charName .. '_half.png', 10, 10)
        self._heroHalfImage:setAnchorPoint(CCPoint(0, 0))
        self:addChild(self._heroHalfImage, 1)

        if self._heroName then self._heroName:removeFromParent() end
        self._heroName = display.newSprite(charName .. '_font.png', 100, 20)
        self._heroName:setAnchorPoint(CCPoint(0.5, 0))
        self:addChild(self._heroName, 5)
        return
    end

    if not self.enableCustomSelect and self._playerSelect then return end

    self.selectHero = btn._charName

    local fd = CCFadeOut:create(1.0)
    local seq = CCRepeatForever:create(transition.sequence({fd, fd:reverse()}))

    if not self._playerSelect then
        if btn._clickTime >= 2 then
            self:setSelectHero(btn._charName)
            self._playerSelect = self.selectHero
            ud:setStringForKey('net_cmd', 'HERO:' .. btn._charName)

            if not self.enableCustomSelect then
                self._selectImg:removeFromParent()
                self._selectImg = nil
            else
                if self._comLabel1 then
                    self._comLabel1:runAction(seq)
                end
            end
        end

        self._heroHalfImage:removeFromParent()
        local charName = '#' .. btn._charName

        self._heroHalfImage = display.newSprite(charName .. '_half.png', 10, 10)
        self._heroHalfImage:setAnchorPoint(CCPoint(0, 0))
        self:addChild(self._heroHalfImage, 1)

        self._heroName:removeFromParent()
        self._heroName = display.newSprite(charName .. '_font.png', 100, 20)
        self._heroName:setAnchorPoint(CCPoint(0.5, 0))
        self:addChild(self._heroName, 5)
    elseif not self._com1Select then
        self._comSelector1:setDisplayFrame(
            display.newSpriteFrame(self.selectHero .. '_small.png'))

        if btn._clickTime >= 2 then
            self._com1Select = self.selectHero
            self:setCom1Select(self._com1Select)
            
            self._comLabel1:stopAllActions()
            self._comLabel1:setOpacity(255)
            self._comLabel1:setDisplayFrame(
                display.newSpriteFrame('com_label2.png'))
        end
    elseif not self._com2Select then
        self._comSelector2:setDisplayFrame(
            display.newSpriteFrame(self.selectHero .. '_small.png'))

        if btn._clickTime >= 2 then
            self._com2Select = self.selectHero
            self:setCom2Select(self._com2Select)
            
            self._comLabel2:stopAllActions()
            self._comLabel2:setOpacity(255)
            self._comLabel2:setDisplayFrame(
                display.newSpriteFrame('com_label2.png'))
        end
    elseif not self._com3Select then
        self._comSelector3:setDisplayFrame(
            display.newSpriteFrame(self.selectHero .. '_small.png'))

        if btn._clickTime >= 2 then
            self._com3Select = self.selectHero
            self:setCom3Select(self._com3Select)

            self._comLabel3:stopAllActions()
            self._comLabel3:setOpacity(255)
            self._comLabel3:setDisplayFrame(
                display.newSpriteFrame('com_label2.png'))

            self._selectImg:removeFromParent()
            self._selectImg = nil
        end
    end
end

function SelectLayer:noComSelect()
    local ud = CCUserDefault:sharedUserDefault()
    local myId = ud:getIntegerForKey('net_my_id')
    if myId and myId > 0 then
        return false
    end

    if self.is4v4Mode then
        return self._com3Select
    elseif self.is3v3Mode then
        return self._com2Select
    else
        return self._playerSelect
    end
end

function SelectLayer:initMultiplayerUI()
    if not self.is3v3Mode then return end

    local width, height = display.width, display.height
    local ud = CCUserDefault:sharedUserDefault()

    self._netStatusLabel = CCLabelTTF:create('Status: Offline (3v3)', 'Arial', 10)
    self._netStatusLabel:setAnchorPoint(CCPoint(0, 0.5))
    self._netStatusLabel:setPosition(8, height - 38)
    self:addChild(self._netStatusLabel, 120)

    self._lobbyBtnLabel = CCLabelTTF:create('[ Lobby 1: 0/20 ]', 'Arial', 11)
    self._lobbyBtnLabel:setColor(ccc3(120, 255, 180))
    local lobbyBtn = CCMenuItemLabel:create(self._lobbyBtnLabel)
    lobbyBtn:registerScriptTapHandler(function()
        local curIdx = ud:getIntegerForKey('net_server_idx') or 0
        ud:setStringForKey('net_cmd', 'SERVER:' .. tostring(curIdx + 1))
        audio.playSound('Audio/Menu/select.ogg')
    end)

    local nameBg = CCScale9Sprite:createWithSpriteFrameName('team_bg.png')
    self._nameEditBox = CCEditBox:create(CCSizeMake(75, 20), nameBg)
    self._nameEditBox:setFontName('Arial')
    self._nameEditBox:setFontSize(10)
    self._nameEditBox:setFontColor(ccc3(255, 255, 120))
    self._nameEditBox:setPlaceHolder('Nama...')
    self._nameEditBox:setMaxLength(12)
    self._nameEditBox:setReturnType(kKeyboardReturnTypeDone)
    self._nameEditBox:setText(ud:getStringForKey('player_username') or 'Ninja')
    self._nameEditBox:setPosition(width - 315, height - 18)
    self._nameEditBox:registerScriptEditBoxHandler(function(eventType)
        if eventType == 'ended' or eventType == 'return' then
            local txt = self._nameEditBox:getText()
            if txt and txt ~= '' then
                ud:setStringForKey('net_cmd', 'NAME:' .. txt)
            end
        end
    end)
    self:addChild(self._nameEditBox, 120)

    self._hostBtnLabel = CCLabelTTF:create('[ HOST ]', 'Arial', 11)
    local hostBtn = CCMenuItemLabel:create(self._hostBtnLabel)
    hostBtn:registerScriptTapHandler(function()
        local myId = ud:getIntegerForKey('net_my_id')
        if myId and myId > 0 then
            -- Sedang di dalam room -> Keluar kembali ke Lobby Server
            ud:setStringForKey('net_cmd', 'DISCONNECT')
            audio.playSound('Audio/Menu/cancel.ogg')
        else
            -- Sedang di luar room -> Buat Room baru
            local txt = self._nameEditBox:getText()
            if txt and txt ~= '' then ud:setStringForKey('net_cmd', 'NAME:' .. txt) end
            ud:setStringForKey('net_cmd', 'HOST')
            audio.playSound('Audio/Menu/confirm.ogg')
        end
    end)

    local editBg = CCScale9Sprite:createWithSpriteFrameName('team_bg.png')
    self._ipEditBox = CCEditBox:create(CCSizeMake(85, 20), editBg)
    self._ipEditBox:setFontName('Arial')
    self._ipEditBox:setFontSize(10)
    self._ipEditBox:setFontColor(ccc3(255, 255, 255))
    self._ipEditBox:setPlaceHolder('Kode Room...')
    self._ipEditBox:setPlaceholderFontColor(ccc3(200, 200, 200))
    self._ipEditBox:setMaxLength(12)
    self._ipEditBox:setReturnType(kKeyboardReturnTypeDone)
    self._ipEditBox:setPosition(width - 170, height - 18)
    self:addChild(self._ipEditBox, 120)

    local joinLabel = CCLabelTTF:create('[ JOIN ]', 'Arial', 11)
    local joinBtn = CCMenuItemLabel:create(joinLabel)
    joinBtn:registerScriptTapHandler(function()
        local txt = self._nameEditBox:getText()
        if txt and txt ~= '' then ud:setStringForKey('net_cmd', 'NAME:' .. txt) end
        local code = self._ipEditBox:getText()
        if code and code ~= '' then
            ud:setStringForKey('net_cmd', 'JOIN:' .. code)
            audio.playSound('Audio/Menu/confirm.ogg')
        end
    end)

    local netMenu = ui.newMenu({lobbyBtn, hostBtn, joinBtn})
    netMenu:setPosition(0, 0)
    lobbyBtn:setPosition(width - 140, height - 38)
    hostBtn:setPosition(width - 245, height - 18)
    joinBtn:setPosition(width - 95, height - 18)
    self:addChild(netMenu, 120)

    self._mpSlotLayer = display.newLayer()
    self._mpSlotLayer:setVisible(false)
    self:addChild(self._mpSlotLayer, 110)

    local panelBg = CCLayerColor:create(ccc4(0, 0, 0, 180), 145, 115)
    panelBg:setPosition(6, 125)
    self._mpSlotLayer:addChild(panelBg, 1)

    self._slotIcons = {}
    self._slotTags = {}
    local slotMenuItems = {}

    for i = 0, 5 do
        local slotIndex = i
        local isEnemySide = (i >= 3)
        local col = i % 3
        local posX = 14 + col * 44
        local posY = isEnemySide and 142 or 194

        local icon = display.newSprite('#unknow_select.png', posX, posY)
        icon:setAnchorPoint(CCPoint(0, 0))
        self._mpSlotLayer:addChild(icon, 3)
        self._slotIcons[i] = icon

        local touchLabel = CCLabelTTF:create('     ', 'Arial', 26)
        local slotBtn = CCMenuItemLabel:create(touchLabel)
        slotBtn:setAnchorPoint(CCPoint(0, 0))
        slotBtn:setPosition(posX, posY)
        slotBtn:registerScriptTapHandler(function()
            local myId = ud:getIntegerForKey('net_my_id')
            if myId and myId > 0 then
                ud:setStringForKey('net_cmd', 'MOVE:' .. tostring(slotIndex))
                audio.playSound('Audio/Menu/select.ogg')
            end
        end)
        table.insert(slotMenuItems, slotBtn)

        local sideTag = isEnemySide and 'AKA ' or 'KON '
        local tagLabel = CCLabelTTF:create(sideTag .. 'COM', 'Arial', 8)
        tagLabel:setAnchorPoint(CCPoint(0.5, 1))
        tagLabel:setPosition(posX + 16, posY - 1)
        self._mpSlotLayer:addChild(tagLabel, 4)
        self._slotTags[i] = tagLabel
    end

    local slotMenu = ui.newMenu(slotMenuItems)
    slotMenu:setPosition(0, 0)
    self._mpSlotLayer:addChild(slotMenu, 5)
        -- Kotak Chat (Bisa digulir ke atas/bawah dengan jari menggunakan CCScrollView)
    local chatBg = CCLayerColor:create(ccc4(0, 0, 0, 185), 145, 66)
    chatBg:setPosition(6, 56)
    self:addChild(chatBg, 115)

    self._chatTitleLbl = CCLabelTTF:create('[ Chat Room ]', 'Arial', 8)
    self._chatTitleLbl:setAnchorPoint(CCPoint(0, 1))
    self._chatTitleLbl:setPosition(9, 120)
    self._chatTitleLbl:setColor(ccc3(255, 220, 100))
    self:addChild(self._chatTitleLbl, 116)

    self._chatLines = {}
    self._chatScrollView = CCScrollView:create(CCSizeMake(138, 34))
    self._chatScrollView:setDirection(kCCScrollViewDirectionVertical)
    self._chatScrollView:setBounceable(true)
    self._chatScrollView:setPosition(9, 76)
    self:addChild(self._chatScrollView, 116)

    self._chatDisplay = CCLabelTTF:create('Masuk/Buat Room untuk chat...', 'Arial', 8, CCSizeMake(136, 0), kCCTextAlignmentLeft)
    self._chatDisplay:setAnchorPoint(CCPoint(0, 0))
    self._chatDisplay:setColor(ccc3(235, 235, 235))
    self._chatScrollView:addChild(self._chatDisplay)
    self._chatScrollView:setContentSize(CCSizeMake(138, 34))

    local chatInputBg = CCScale9Sprite:createWithSpriteFrameName('team_bg.png')
    self._chatEditBox = CCEditBox:create(CCSizeMake(106, 18), chatInputBg)
    self._chatEditBox:setFontName('Arial')
    self._chatEditBox:setFontSize(9)
    self._chatEditBox:setFontColor(ccc3(255, 255, 255))
    self._chatEditBox:setPlaceHolder('Ketik chat...')
    self._chatEditBox:setMaxLength(50)
    self._chatEditBox:setReturnType(kKeyboardReturnTypeSend)
    self._chatEditBox:setPosition(60, 66)
    self:addChild(self._chatEditBox, 117)

    local sendChatLbl = CCLabelTTF:create('[Kirim]', 'Arial', 9)
    sendChatLbl:setColor(ccc3(120, 255, 120))
    local sendChatBtn = CCMenuItemLabel:create(sendChatLbl)
    sendChatBtn:setPosition(132, 66)
    sendChatBtn:registerScriptTapHandler(function()
        local msg = self._chatEditBox:getText()
        if msg and msg ~= '' then
            ud:setStringForKey('net_cmd', 'CHAT:' .. msg)
            self._chatEditBox:setText('')
        end
    end)
    local chatMenu = ui.newMenu({sendChatBtn})
    chatMenu:setPosition(0, 0)
    self:addChild(chatMenu, 117)

    -- PANEL DAFTAR ROOM PUBLIK DI KANAN (Di bawah tombol Hall of Fame)
    self._roomScrollOffset = 0
    local roomBoxBg = CCLayerColor:create(ccc4(0, 0, 0, 185), 112, 82)
    roomBoxBg:setPosition(width - 152, height - 138)
    self:addChild(roomBoxBg, 115)

    local roomHeader = CCLabelTTF:create('Room Publik:', 'Arial', 8)
    roomHeader:setAnchorPoint(CCPoint(0, 1))
    roomHeader:setPosition(width - 148, height - 59)
    roomHeader:setColor(ccc3(120, 220, 255))
    self:addChild(roomHeader, 116)

    self._roomRowLabels = {}
    self._roomRowNames = {}
    local roomMenuItems = {}

    -- Tombol Gulir Atas & Bawah untuk Daftar Room
    local upLbl = CCLabelTTF:create('[▲]', 'Arial', 9)
    local upBtn = CCMenuItemLabel:create(upLbl)
    upBtn:setPosition(width - 66, height - 63)
    upBtn:registerScriptTapHandler(function()
        if self._roomScrollOffset > 0 then
            self._roomScrollOffset = self._roomScrollOffset - 1
        end
    end)

    local downLbl = CCLabelTTF:create('[▼]', 'Arial', 9)
    local downBtn = CCMenuItemLabel:create(downLbl)
    downBtn:setPosition(width - 49, height - 63)
    downBtn:registerScriptTapHandler(function()
        local total = ud:getIntegerForKey('net_room_count') or 0
        if self._roomScrollOffset + 3 < total then
            self._roomScrollOffset = self._roomScrollOffset + 1
        end
    end)
    table.insert(roomMenuItems, upBtn)
    table.insert(roomMenuItems, downBtn)

    for r = 1, 3 do
        local rowIdx = r
        local rowLbl = CCLabelTTF:create('Kosong...', 'Arial', 8)
        rowLbl:setColor(ccc3(220, 220, 220))
        local rowBtn = CCMenuItemLabel:create(rowLbl)
        rowBtn:setAnchorPoint(CCPoint(0, 0.5))
        rowBtn:setPosition(width - 148, height - 66 - (r * 19))
        rowBtn:registerScriptTapHandler(function()
            local targetRoom = self._roomRowNames[rowIdx]
            if targetRoom and targetRoom ~= '' then
                local txt = self._nameEditBox:getText()
                if txt and txt ~= '' then ud:setStringForKey('net_cmd', 'NAME:' .. txt) end
                ud:setStringForKey('net_cmd', 'JOIN:' .. targetRoom)
                audio.playSound('Audio/Menu/confirm.ogg')
            end
        end)
        self._roomRowLabels[r] = rowLbl
        table.insert(roomMenuItems, rowBtn)
    end

    local roomMenu = ui.newMenu(roomMenuItems)
    roomMenu:setPosition(0, 0)
    self:addChild(roomMenu, 117)

    self:schedule(function()
        self:refreshMultiplayerSlots()
    end, 0.2)
end

function SelectLayer:refreshMultiplayerSlots()
    local ud = CCUserDefault:sharedUserDefault()
    local status = ud:getStringForKey('net_status')
    local myId = ud:getIntegerForKey('net_my_id')
    local srvIdx = ud:getIntegerForKey('net_server_idx') or 0
    local onlineCnt = ud:getIntegerForKey('net_online_count') or 0
    if self._startBtn then
        if myId and myId > 0 then
            local allReady = ud:getBoolForKey('net_all_ready')
            if myId == 1 and allReady then
                self._startBtn:setOpacity(255)
            else
                self._startBtn:setOpacity(110)
            end
        else
            self._startBtn:setOpacity(255)
        end
    end

    if self._lobbyBtnLabel then
        self._lobbyBtnLabel:setString(string.format('[ Lobby %d: %d/20 ]', srvIdx + 1, onlineCnt))
    end

    if self._netStatusLabel then
        if status and status ~= '' then
            self._netStatusLabel:setString(status)
        else
            self._netStatusLabel:setString('Status: Offline (3v3)')
        end
    end
    if self._hostBtnLabel then
        if myId and myId > 0 then
            self._hostBtnLabel:setString('[ KELUAR ]')
            self._hostBtnLabel:setColor(ccc3(255, 110, 110))
        else
            self._hostBtnLabel:setString('[ HOST ]')
            self._hostBtnLabel:setColor(ccc3(255, 255, 255))
        end
    end

    -- Perbarui Daftar Room Publik di Kanan
    local totalRooms = ud:getIntegerForKey('net_room_count') or 0
    if self._roomScrollOffset > math.max(0, totalRooms - 3) then
        self._roomScrollOffset = math.max(0, totalRooms - 3)
    end
    for r = 1, 3 do
        local idx = self._roomScrollOffset + r - 1
        if idx < totalRooms then
            local rName = ud:getStringForKey('net_room_name_' .. tostring(idx)) or ''
            local pCnt = ud:getIntegerForKey('net_room_players_' .. tostring(idx)) or 1
            local pMax = ud:getIntegerForKey('net_room_max_' .. tostring(idx)) or 6
            self._roomRowNames[r] = rName
            self._roomRowLabels[r]:setString(string.format('Room %s (%d/%d) >', rName, pCnt, pMax))
            self._roomRowLabels[r]:setColor(ccc3(120, 255, 140))
        else
            self._roomRowNames[r] = ''
            self._roomRowLabels[r]:setString(r == 1 and totalRooms == 0 and 'Belum ada room' or '-')
            self._roomRowLabels[r]:setColor(ccc3(160, 160, 160))
        end
    end

    -- Perbarui Riwayat Chat (Maksimal 30 baris & otomatis gulir ke paling bawah)
    local newChat = ud:getStringForKey('net_new_chat')
    if newChat and newChat ~= '' then
        ud:setStringForKey('net_new_chat', '')
        for line in string.gmatch(newChat, '[^\n]+') do
            table.insert(self._chatLines, line)
            if #self._chatLines > 30 then
                table.remove(self._chatLines, 1)
            end
        end
        if self._chatDisplay and self._chatScrollView then
            self._chatDisplay:setString(table.concat(self._chatLines, '\n'))
            local lblH = math.max(34, self._chatDisplay:getContentSize().height + 4)
            self._chatScrollView:setContentSize(CCSizeMake(138, lblH))
            self._chatScrollView:setContentOffset(CCPoint(0, 0), false)
        end
    end

    if not myId or myId == 0 then
        if self._mpSlotLayer then self._mpSlotLayer:setVisible(false) end
        if self._teamSelector then self._teamSelector:setVisible(true) end
        return
    end

    if self._mpSlotLayer then self._mpSlotLayer:setVisible(true) end
    if self._teamSelector then self._teamSelector:setVisible(false) end

    for i = 0, 5 do
        local owner = ud:getIntegerForKey('net_slot_owner_' .. tostring(i)) or 0
        local hero = ud:getStringForKey('net_slot_hero_' .. tostring(i)) or ''
        local pName = ud:getStringForKey('net_slot_name_' .. tostring(i)) or ''
        local sideTag = (i >= 3) and 'AKA ' or 'KON '

        if owner == 0 then
            self._slotTags[i]:setString(sideTag .. 'COM')
            self._slotTags[i]:setColor(ccc3(200, 200, 200))
        else
            local displayName = (pName ~= '') and pName or (tostring(owner) .. 'P')
            self._slotTags[i]:setString(displayName)
            self._slotTags[i]:setColor(owner == myId and ccc3(100, 255, 100) or ccc3(255, 220, 100))
        end

        if hero ~= '' then
            local frame = display.newSpriteFrame(hero .. '_small.png')
            if frame then
                self._slotIcons[i]:setDisplayFrame(frame)
            end
        else
            local frame = display.newSpriteFrame('unknow_select.png')
            if frame then
                self._slotIcons[i]:setDisplayFrame(frame)
            end
        end
    end
end

function backToStartMenu()
    log('back to main menu')

    _G.mode = nil
    audio.playSound('Audio/Menu/cancel.ogg')
    local menuScene = CCScene:create()
    local menuLayer = StartMenu:create()

    hook.registerInitHandlerOnly(menuLayer)
    menuScene:addChild(menuLayer)
    director.replaceSceneWithFade(menuScene, 1)
end

