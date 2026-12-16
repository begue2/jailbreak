-- Bargas Hub | Christmas Edition 2026
-- Stop the previous instance before creating a new one.
pcall(function()
    local env = getgenv()
    if type(env.KryptoEjectFn) == "function" then env.KryptoEjectFn() end
end)

-- Lifecycle: track long-lived connections for a complete local shutdown.
local _bargasClosed=false
local _bargasConnections={}
local function _bargasConnect(signal,callback)
    if _bargasClosed then
        local connection=signal:Connect(function() end)
        connection:Disconnect()
        return connection
    end
    local connection=signal:Connect(function(...)
        if not _bargasClosed then callback(...) end
    end)
    _bargasConnections[connection]=true
    return connection
end

-- Standard Gotham lettering with an animated rainbow gradient.
local function _bargasRGB(label)
    label.TextColor3=Color3.new(1,1,1)
    label.RichText=false
    local gradient=Instance.new("UIGradient")
    gradient.Name="BargasRainbow"
    gradient.Rotation=0
    local function update(phase)
        local points={}
        for i=0,6 do
            points[i+1]=ColorSequenceKeypoint.new(i/6,Color3.fromHSV((phase+i/6)%1,0.78,1))
        end
        gradient.Color=ColorSequence.new(points)
    end
    update(0)
    gradient.Parent=label
    task.spawn(function()
        local start=os.clock()
        while label:IsDescendantOf(game) and gradient.Parent==label do
            update(((os.clock()-start)/5)%1)
            task.wait(0.06)
        end
    end)
end

local _keyUnlocked   = false
local _keyOverlay    = nil

do
    local _HS   = game:GetService("HttpService")
    local _CG   = game:GetService("CoreGui")
    local _TS   = game:GetService("TweenService")
    local _UIS  = game:GetService("UserInputService")
    local _lp   = game:GetService("Players").LocalPlayer

    local ORDERED_KEYS = {
        "q2kLLBz04ErOEyrwKEY1","q2kLLBz04ErOEyrwKEY2","q2kLLBz04ErOEyrwKEY3","q2kLLBz04ErOEyrwKEY4",
        "q2kLLBz04ErOEyrwKEY5","q2kLLBz04ErOEyrwKEY6","q2kLLBz04ErOEyrwKEY7",
        "q2kLLBz04ErOEyrwTEST1","q2kLLBz04ErOEyrwTEST2","q2kLLBz04ErOEyrwTEST3","q2kLLBz04ErOEyrwTEST4",
        "q2kLLBz04ErOEyrwTEST5","q2kLLBz04ErOEyrwTEST6","q2kLLBz04ErOEyrwTEST7","q2kLLBz04ErOEyrwTEST8",
    }
    local UNRESETABLE_KEYS = { ["ADMIN1"]=true,["ADMIN2"]=true,["ADMIN3"]=true }
    local DISCORD   = "https://discord.gg/FfwBbq2NTE"
    local SAVE_FILE = "KryptoKey.json"

    local function _loadState()
        local ok,raw=pcall(readfile,SAVE_FILE);if not ok or not raw or raw=="" then return {} end
        local jok,data=pcall(function() return _HS:JSONDecode(raw) end)
        return (jok and type(data)=="table") and data or {}
    end
    local function _saveState(state) pcall(function() writefile(SAVE_FILE,_HS:JSONEncode(state)) end) end
    local function _getNextKey(st)
        local uk=st.usedKeys or {}
        for _,v in ipairs(ORDERED_KEYS) do if uk[v]==nil then return v end end
        return nil
    end
    local function _currentSessionValid(st)
        if type(st.key)~="string" or st.key=="" then return false end
        -- Admin keys: valid forever (ts saved as math.huge, never expires)
        if UNRESETABLE_KEYS[st.key] then
            local uk=st.usedKeys or {};return uk[st.key]~=nil
        end
        if type(st.ts)~="number" or st.ts<=0 then return false end
        local uk=st.usedKeys or {};local ts=uk[st.key]
        if ts==nil or ts<=0 then return false end
        return (os.time()-ts)<86400
    end
    local function _isKeyAvailable(key,st)
        if UNRESETABLE_KEYS[key] then return true,"ok" end
        local inList=false
        for _,v in ipairs(ORDERED_KEYS) do if v==key then inList=true;break end end
        if not inList then return false,"invalid" end
        local uk=st.usedKeys or {};local ts=uk[key]
        if ts~=nil then if ts==-1 then return false,"burned" end;return false,"used_permanent" end
        local nk=_getNextKey(st);if nk==nil then return false,"all_used" end
        if key~=nk then return false,"wrong_order" end
        if type(st.ts)=="number" and st.ts>0 then if (os.time()-st.ts)<86400 then return false,"wait_cooldown" end end
        return true,"ok"
    end

    local state=_loadState()

    local function _doResetAndShowKeyScreen()
        if _bargasClosed then return end
        pcall(function()
            -- Only burn non-admin keys on reset
            if type(state.key)=="string" and state.key~="" and not UNRESETABLE_KEYS[state.key] then
                if type(state.usedKeys)~="table" then state.usedKeys={} end
                state.usedKeys[state.key]=-1
            end
            state.ts=0;state.key="";_saveState(state)
        end)
        _keyUnlocked=false
        pcall(function() local ejFn=getgenv().KryptoDisableFn;if type(ejFn)=="function" then ejFn() end end)
        task.wait(0.25)
        if _bargasClosed then return end
        pcall(function() local sg2=_G._KryptoSG;if sg2 and sg2.Parent then sg2.Enabled=false end end)
        pcall(function() if _keyOverlay and _keyOverlay.Parent then _keyOverlay:Destroy();_keyOverlay=nil end end)

        local _CG2=game:GetService("CoreGui");local _TS2=game:GetService("TweenService")
        local _HS2=game:GetService("HttpService");local _lp2=game:GetService("Players").LocalPlayer
        local _sg2=Instance.new("ScreenGui");_sg2.Name="KryptoKeyOverlay";_sg2.ResetOnSpawn=false
        _sg2.DisplayOrder=9999;_sg2.IgnoreGuiInset=true;_sg2.Parent=_CG2;_keyOverlay=_sg2
        local _bg2=Instance.new("Frame");_bg2.Size=UDim2.new(1,0,1,0);_bg2.BackgroundColor3=Color3.fromRGB(0,0,0)
        _bg2.BackgroundTransparency=0.3;_bg2.BorderSizePixel=0;_bg2.ZIndex=1;_bg2.Parent=_sg2
        local _p2=Instance.new("Frame");_p2.Size=UDim2.new(0,320,0,190);_p2.AnchorPoint=Vector2.new(0.5,0.5)
        _p2.Position=UDim2.new(0.5,0,0.5,0);_p2.BackgroundColor3=Color3.fromRGB(10,10,10)
        _p2.BackgroundTransparency=0.05;_p2.BorderSizePixel=0;_p2.ZIndex=2;_p2.Parent=_sg2
        local _pc2=Instance.new("UICorner");_pc2.CornerRadius=UDim.new(0,14);_pc2.Parent=_p2
        local _st2=Instance.new("UIStroke");_st2.Thickness=1.5;_st2.Color=Color3.fromRGB(190,49,64);_st2.Parent=_p2
        task.spawn(function()
            local tt=0
            while _sg2 and _sg2.Parent do tt=tt+task.wait(0.03);pcall(function() _st2.Transparency=0.24+math.sin(tt*1.4)*0.12 end) end
        end)
        local function mkL(props)
            local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.BorderSizePixel=0
            for k,v in pairs(props) do l[k]=v end;return l
        end
        local _rgbResetTitle=mkL{Size=UDim2.new(1,-60,0,34),Position=UDim2.new(0,30,0,8),Text="BARGAS HUB",Font=Enum.Font.GothamBold,TextSize=22,TextColor3=Color3.new(1,1,1),ZIndex=3,Parent=_p2};_bargasRGB(_rgbResetTitle)
        mkL{Size=UDim2.new(1,-20,0,16),Position=UDim2.new(0,10,0,42),Text="Your key was reset by admin",Font=Enum.Font.Gotham,TextSize=11,TextColor3=Color3.fromRGB(220,80,80),ZIndex=3,Parent=_p2}
        local _iF2=Instance.new("Frame");_iF2.Size=UDim2.new(1,-32,0,30);_iF2.Position=UDim2.new(0,16,0,66)
        _iF2.BackgroundColor3=Color3.fromRGB(22,22,22);_iF2.BorderSizePixel=0;_iF2.ZIndex=3;_iF2.Parent=_p2
        local _iFC2=Instance.new("UICorner");_iFC2.CornerRadius=UDim.new(0,6);_iFC2.Parent=_iF2
        local _iFS2=Instance.new("UIStroke");_iFS2.Color=Color3.fromRGB(55,55,55);_iFS2.Thickness=1;_iFS2.Parent=_iF2
        local _inp2=Instance.new("TextBox");_inp2.Size=UDim2.new(1,-16,1,0);_inp2.Position=UDim2.new(0,8,0,0)
        _inp2.BackgroundTransparency=1;_inp2.PlaceholderText="Paste your key here...";_inp2.PlaceholderColor3=Color3.fromRGB(80,80,80)
        _inp2.Text="";_inp2.Font=Enum.Font.Gotham;_inp2.TextSize=12;_inp2.TextColor3=Color3.fromRGB(230,230,230)
        _inp2.ClearTextOnFocus=true;_inp2.ZIndex=4;_inp2.Parent=_iF2
        local _st2b=mkL{Size=UDim2.new(1,-32,0,14),Position=UDim2.new(0,16,0,100),Text="",Font=Enum.Font.Gotham,TextSize=11,TextColor3=Color3.fromRGB(220,80,80),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=3,Parent=_p2}
        local _closeBtn2=Instance.new("TextButton");_closeBtn2.Size=UDim2.new(0,26,0,26);_closeBtn2.Position=UDim2.new(1,-34,0,6)
        _closeBtn2.BackgroundColor3=Color3.fromRGB(28,30,36);_closeBtn2.AutoButtonColor=false;_closeBtn2.BorderSizePixel=0
        _closeBtn2.Text="✕";_closeBtn2.Font=Enum.Font.GothamBold;_closeBtn2.TextSize=12;_closeBtn2.TextColor3=Color3.fromRGB(160,165,180)
        _closeBtn2.ZIndex=5;_closeBtn2.Parent=_p2
        local _cbc2=Instance.new("UICorner");_cbc2.CornerRadius=UDim.new(0,6);_cbc2.Parent=_closeBtn2
        local _cbs2=Instance.new("UIStroke");_cbs2.Color=Color3.fromRGB(55,58,68);_cbs2.Thickness=1;_cbs2.Parent=_closeBtn2
        _closeBtn2.MouseEnter:Connect(function() _TS2:Create(_closeBtn2,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(42,44,54),TextColor3=Color3.fromRGB(220,225,235)}):Play() end)
        _closeBtn2.MouseLeave:Connect(function() _TS2:Create(_closeBtn2,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(28,30,36),TextColor3=Color3.fromRGB(160,165,180)}):Play() end)
        _closeBtn2.MouseButton1Click:Connect(function()
            _TS2:Create(_bg2,TweenInfo.new(0.28),{BackgroundTransparency=1}):Play()
            _TS2:Create(_p2,TweenInfo.new(0.28),{BackgroundTransparency=1,Position=UDim2.new(0.5,0,0.46,0)}):Play()
            task.wait(0.30);pcall(function() _sg2:Destroy() end);_keyOverlay=nil;_keyUnlocked=false
        end)
        local _kb2=Instance.new("TextButton");_kb2.Size=UDim2.new(1,-32,0,30);_kb2.Position=UDim2.new(0,16,0,118)
        _kb2.BackgroundColor3=Color3.fromRGB(190,49,64);_kb2.AutoButtonColor=false;_kb2.BorderSizePixel=0
        _kb2.Text="Key";_kb2.Font=Enum.Font.GothamBold;_kb2.TextSize=13;_kb2.TextColor3=Color3.fromRGB(255,255,255);_kb2.ZIndex=3;_kb2.Parent=_p2
        local _kbc2=Instance.new("UICorner");_kbc2.CornerRadius=UDim.new(0,6);_kbc2.Parent=_kb2
        _kb2.MouseEnter:Connect(function() _TS2:Create(_kb2,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(155,127,255)}):Play() end)
        _kb2.MouseLeave:Connect(function() _TS2:Create(_kb2,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(190,49,64)}):Play() end)
        local _gb2=Instance.new("TextButton");_gb2.Size=UDim2.new(1,-32,0,26);_gb2.Position=UDim2.new(0,16,0,154)
        _gb2.BackgroundColor3=Color3.fromRGB(18,18,18);_gb2.AutoButtonColor=false;_gb2.BorderSizePixel=0
        _gb2.Text="Get Key";_gb2.Font=Enum.Font.Gotham;_gb2.TextSize=12;_gb2.TextColor3=Color3.fromRGB(190,49,64);_gb2.ZIndex=3;_gb2.Parent=_p2
        local _gbc2=Instance.new("UICorner");_gbc2.CornerRadius=UDim.new(0,6);_gbc2.Parent=_gb2
        local _gbs2=Instance.new("UIStroke");_gbs2.Color=Color3.fromRGB(190,49,64);_gbs2.Thickness=1;_gbs2.Parent=_gb2
        _gb2.MouseButton1Click:Connect(function()
            pcall(function() setclipboard(DISCORD) end)
            _st2b.TextColor3=Color3.fromRGB(190,49,64);_st2b.Text="Discord link copied!"
            task.delay(2.5,function() if _st2b and _st2b.Parent then _st2b.Text="" end end)
        end)
        local freshState={}
        pcall(function()
            local ok3,raw3=pcall(readfile,SAVE_FILE)
            if ok3 and raw3 and raw3~="" then
                local jok3,d3=pcall(function() return _HS2:JSONDecode(raw3) end)
                if jok3 and type(d3)=="table" then freshState=d3 end
            end
        end)
        local function _tryKey2(val2)
            val2=(val2 or ""):match("^%s*(.-)%s*$")
            if val2=="" then _st2b.TextColor3=Color3.fromRGB(220,80,80);_st2b.Text="Please enter a key.";return end
            if UNRESETABLE_KEYS[val2] then
                _st2b.TextColor3=Color3.fromRGB(0,220,110);_st2b.Text="✓ Access granted!"
                _TS2:Create(_bg2,TweenInfo.new(0.35),{BackgroundTransparency=1}):Play()
                _TS2:Create(_p2,TweenInfo.new(0.35),{BackgroundTransparency=1,Position=UDim2.new(0.5,0,0.46,0)}):Play()
                task.wait(0.38);pcall(function() _sg2:Destroy() end);_keyOverlay=nil;_keyUnlocked=true
                pcall(function() local sg3=_G._KryptoSG;if sg3 then sg3.Enabled=true end end);return
            end
            local found2=false
            for _,vv in ipairs(ORDERED_KEYS) do if vv==val2 then found2=true;break end end
            if not found2 then _st2b.TextColor3=Color3.fromRGB(220,80,80);_st2b.Text="Invalid key.";return end
            local uks2=freshState.usedKeys or {};local tsV2=uks2[val2]
            if tsV2~=nil then
                _st2b.TextColor3=Color3.fromRGB(220,80,80)
                _st2b.Text=tsV2==-1 and "Key revoked. Use next key." or "Key already used. Use next key.";return
            end
            local next2=nil
            for _,vv in ipairs(ORDERED_KEYS) do if uks2[vv]==nil then next2=vv;break end end
            if val2~=next2 then
                _st2b.TextColor3=Color3.fromRGB(220,80,80)
                _st2b.Text=next2 and "Use next key in sequence." or "All keys used.";return
            end
            if type(freshState.ts)=="number" and freshState.ts>0 then
                local rem2=86400-(os.time()-freshState.ts)
                if rem2>0 then
                    local hh=math.floor(rem2/3600);local mm=math.floor((rem2%3600)/60)
                    _st2b.TextColor3=Color3.fromRGB(220,80,80);_st2b.Text="Wait "..hh.."h "..mm.."m for next key.";return
                end
            end
            _st2b.TextColor3=Color3.fromRGB(0,220,110);_st2b.Text="✓ Access granted!"
            if not freshState.usedKeys then freshState.usedKeys={} end
            freshState.usedKeys[val2]=os.time();freshState.key=val2;freshState.ts=os.time();freshState.user=_lp2.Name
            pcall(function() writefile(SAVE_FILE,_HS2:JSONEncode(freshState)) end)
            _TS2:Create(_bg2,TweenInfo.new(0.35),{BackgroundTransparency=1}):Play()
            _TS2:Create(_p2,TweenInfo.new(0.35),{BackgroundTransparency=1,Position=UDim2.new(0.5,0,0.46,0)}):Play()
            task.wait(0.38);pcall(function() _sg2:Destroy() end);_keyOverlay=nil;_keyUnlocked=true
            pcall(function() local sg3=_G._KryptoSG;if sg3 then sg3.Enabled=true end end)
        end
        _kb2.MouseButton1Click:Connect(function() _tryKey2(_inp2.Text) end)
        _inp2.FocusLost:Connect(function(en) if en then _tryKey2(_inp2.Text) end end)
    end

    task.spawn(function()
        if _bargasClosed then return end
        local eventName="KryptoReset_".._lp.Name
        _G["_KryptoResetFn_".._lp.Name]=_doResetAndShowKeyScreen
        _bargasConnect(workspace.ChildAdded,function(child)
            if child:IsA("BindableEvent") and child.Name==eventName then
                task.spawn(function()
                    local conn;conn=_bargasConnect(child.Event,function() conn:Disconnect();task.spawn(_doResetAndShowKeyScreen) end)
                    task.delay(5,function() pcall(function() conn:Disconnect() end) end)
                end)
            end
        end)
        local existingEvt=workspace:FindFirstChild(eventName)
        if existingEvt and existingEvt:IsA("BindableEvent") then
            task.spawn(_doResetAndShowKeyScreen);pcall(function() existingEvt:Destroy() end)
        end
    end)

    getgenv().KryptoAdminBridge={
        isUnlocked=function() return _keyUnlocked end,
        lockPanel=function() task.spawn(_doResetAndShowKeyScreen) end,
    }

    if _currentSessionValid(state) then
        _keyUnlocked=true
    else
        local _sg=Instance.new("ScreenGui");_sg.Name="KryptoKeyOverlay";_sg.ResetOnSpawn=false
        _sg.DisplayOrder=9999;_sg.IgnoreGuiInset=true;_sg.Parent=_CG;_keyOverlay=_sg
        local _savedAccent=Color3.fromRGB(190,49,64)
        pcall(function()
            local _tf="KryptoHub/kryp_themes.json";local _tok,_traw=pcall(readfile,_tf)
            if _tok and _traw and _traw~="" then
                local _tjok,_tdata=pcall(function() return _HS:JSONDecode(_traw) end)
                if _tjok and type(_tdata)=="table" then
                    local _tn=_tdata["default"] or "Default"
                    local _thMap={Default=Color3.fromRGB(190,49,64),Dark=Color3.fromRGB(120,120,130),["Tokyo Night"]=Color3.fromRGB(122,162,247),Purple=Color3.fromRGB(180,100,255),Red=Color3.fromRGB(220,55,55),Aqua=Color3.fromRGB(0,200,220),Devil=Color3.fromRGB(124,8,173)}
                    if _thMap[_tn] then _savedAccent=_thMap[_tn] end
                end
            end
        end)
        local _acR=math.floor(_savedAccent.R*255);local _acG=math.floor(_savedAccent.G*255);local _acB=math.floor(_savedAccent.B*255)
        local _bg=Instance.new("Frame");_bg.Size=UDim2.new(1,0,1,0);_bg.BackgroundColor3=Color3.fromRGB(0,0,0)
        _bg.BackgroundTransparency=0.08;_bg.BorderSizePixel=0;_bg.ZIndex=1;_bg.Parent=_sg
        local _pW,_pH=390,180
        local _panel=Instance.new("Frame");_panel.Size=UDim2.new(0,_pW,0,_pH);_panel.AnchorPoint=Vector2.new(0.5,0.5)
        _panel.Position=UDim2.new(0.5,0,0.5,0);_panel.BackgroundColor3=Color3.fromRGB(13,14,16)
        _panel.BackgroundTransparency=0;_panel.BorderSizePixel=0;_panel.ZIndex=2;_panel.Parent=_sg
        local _pc=Instance.new("UICorner");_pc.CornerRadius=UDim.new(0,14);_pc.Parent=_panel
        local _stroke=Instance.new("UIStroke");_stroke.Thickness=1.5;_stroke.Color=_savedAccent
        _stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;_stroke.Parent=_panel
        task.spawn(function()
            local _ph2=0
            while _sg and _sg.Parent do
                _ph2=_ph2+task.wait(0.04);local _bright=0.7+math.sin(_ph2*1.4)*0.3
                pcall(function() _stroke.Color=Color3.fromRGB(math.floor(math.clamp(_acR*_bright,0,255)),math.floor(math.clamp(_acG*_bright,0,255)),math.floor(math.clamp(_acB*_bright,0,255))) end)
            end
        end)
        local _iconBg=Instance.new("Frame");_iconBg.Size=UDim2.new(0,30,0,30);_iconBg.Position=UDim2.new(0,14,0,14)
        _iconBg.BackgroundColor3=Color3.fromRGB(28,30,36);_iconBg.BorderSizePixel=0;_iconBg.ZIndex=3;_iconBg.Parent=_panel
        local _icBC=Instance.new("UICorner");_icBC.CornerRadius=UDim.new(0,8);_icBC.Parent=_iconBg
        local _iconLbl=Instance.new("TextLabel");_iconLbl.Size=UDim2.new(1,0,1,0);_iconLbl.BackgroundTransparency=1;_iconLbl.Text="🎄";_iconLbl.Font=Enum.Font.GothamBold;_iconLbl.TextColor3=_savedAccent;_iconLbl.TextSize=14;_iconLbl.ZIndex=4;_iconLbl.Parent=_iconBg
        local _title=Instance.new("TextLabel");_title.Size=UDim2.new(1,-60,0,16);_title.Position=UDim2.new(0,52,0,16)
        _title.BackgroundTransparency=1;_title.Text="BARGAS HUB";_title.Font=Enum.Font.GothamBold;_title.TextSize=19
        _title.TextColor3=Color3.fromRGB(240,242,248);_title.TextXAlignment=Enum.TextXAlignment.Left;_title.ZIndex=3;_title.Parent=_panel;_bargasRGB(_title)
        local _sub=Instance.new("TextLabel");_sub.Size=UDim2.new(1,-60,0,13);_sub.Position=UDim2.new(0,52,0,33)
        _sub.BackgroundTransparency=1;_sub.Text="Access panel • Enter your key";_sub.Font=Enum.Font.Gotham;_sub.TextSize=11
        _sub.TextColor3=Color3.fromRGB(100,106,122);_sub.TextXAlignment=Enum.TextXAlignment.Left;_sub.ZIndex=3;_sub.Parent=_panel
        local _sep=Instance.new("Frame");_sep.Size=UDim2.new(1,-28,0,1);_sep.Position=UDim2.new(0,14,0,58)
        _sep.BackgroundColor3=Color3.fromRGB(38,40,50);_sep.BorderSizePixel=0;_sep.ZIndex=3;_sep.Parent=_panel
        local _iF=Instance.new("Frame");_iF.Size=UDim2.new(1,-28,0,34);_iF.Position=UDim2.new(0,14,0,68)
        _iF.BackgroundColor3=Color3.fromRGB(20,22,28);_iF.BorderSizePixel=0;_iF.ZIndex=3;_iF.Parent=_panel
        local _iFC=Instance.new("UICorner");_iFC.CornerRadius=UDim.new(0,8);_iFC.Parent=_iF
        local _iFS=Instance.new("UIStroke");_iFS.Color=Color3.fromRGB(42,46,58);_iFS.Thickness=1.2;_iFS.Parent=_iF
        local _inputIcon=Instance.new("TextLabel");_inputIcon.Size=UDim2.new(0,28,1,0);_inputIcon.Position=UDim2.new(0,0,0,0)
        _inputIcon.BackgroundTransparency=1;_inputIcon.Text="🔐";_inputIcon.TextSize=13;_inputIcon.ZIndex=4;_inputIcon.Parent=_iF
        local _input=Instance.new("TextBox");_input.Size=UDim2.new(1,-36,1,0);_input.Position=UDim2.new(0,28,0,0)
        _input.BackgroundTransparency=1;_input.PlaceholderText="Enter Key";_input.PlaceholderColor3=Color3.fromRGB(70,76,92);_input.Text=""
        _input.Font=Enum.Font.Gotham;_input.TextSize=11;_input.TextColor3=Color3.fromRGB(220,224,235);_input.ClearTextOnFocus=true;_input.ZIndex=4;_input.Parent=_iF
        _input.Focused:Connect(function() _TS:Create(_iFS,TweenInfo.new(0.15),{Color=_savedAccent}):Play() end)
        _input.FocusLost:Connect(function() _TS:Create(_iFS,TweenInfo.new(0.15),{Color=Color3.fromRGB(42,46,58)}):Play() end)
        local _status=Instance.new("TextLabel");_status.Size=UDim2.new(1,-28,0,11);_status.Position=UDim2.new(0,14,0,106)
        _status.BackgroundTransparency=1;_status.Text="";_status.Font=Enum.Font.Gotham;_status.TextSize=10
        _status.TextColor3=Color3.fromRGB(220,80,80);_status.TextXAlignment=Enum.TextXAlignment.Center;_status.ZIndex=3;_status.Parent=_panel
        local _sep2=Instance.new("Frame");_sep2.Size=UDim2.new(1,-28,0,1);_sep2.Position=UDim2.new(0,14,0,120)
        _sep2.BackgroundColor3=Color3.fromRGB(38,40,50);_sep2.BorderSizePixel=0;_sep2.ZIndex=3;_sep2.Parent=_panel
        local _btnY=128;local _btnH=34;local _totalW=_pW-28;local _btnGap=6;local _btnCount=3;local _btnW=math.floor((_totalW-_btnGap*(_btnCount-1))/_btnCount)
        local function _mkBottomBtn(idx,text,bgCol,txtCol)
            local xOff=14+(_btnW+_btnGap)*(idx-1)
            local btn=Instance.new("TextButton");btn.Size=UDim2.new(0,_btnW,0,_btnH);btn.Position=UDim2.new(0,xOff,0,_btnY)
            btn.BackgroundColor3=bgCol;btn.AutoButtonColor=false;btn.BorderSizePixel=0;btn.Text=text
            btn.Font=Enum.Font.GothamSemibold;btn.TextSize=12;btn.TextColor3=txtCol;btn.ZIndex=3;btn.Parent=_panel
            local _bc=Instance.new("UICorner");_bc.CornerRadius=UDim.new(0,8);_bc.Parent=btn
            btn.MouseEnter:Connect(function() _TS:Create(btn,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(math.min(bgCol.R*255+18,255),math.min(bgCol.G*255+18,255),math.min(bgCol.B*255+18,255))}):Play() end)
            btn.MouseLeave:Connect(function() _TS:Create(btn,TweenInfo.new(0.1),{BackgroundColor3=bgCol}):Play() end)
            return btn
        end
        local _exitBtn=_mkBottomBtn(1,"← Exit",Color3.fromRGB(30,32,40),Color3.fromRGB(180,186,200))
        local _getKBtn=_mkBottomBtn(2,"Get key",Color3.fromRGB(30,32,40),Color3.fromRGB(180,186,200))
        local _submitBtn=_mkBottomBtn(3,"Submit →",_savedAccent,Color3.fromRGB(255,255,255))
        local function _mkBtnIcon(btn,txt)
            local il=Instance.new("TextLabel");il.Size=UDim2.new(0,18,1,0);il.Position=UDim2.new(0,6,0,0)
            il.BackgroundTransparency=1;il.Text=txt;il.TextSize=12;il.ZIndex=4;il.Parent=btn
        end
        _mkBtnIcon(_exitBtn,"↩");_mkBtnIcon(_getKBtn,"🔗")
        local function _closeKeyPanel()
            _TS:Create(_bg,TweenInfo.new(0.28),{BackgroundTransparency=1}):Play()
            _TS:Create(_panel,TweenInfo.new(0.28),{BackgroundTransparency=1,Position=UDim2.new(0.5,0,0.46,0)}):Play()
            task.wait(0.30);pcall(function() _sg:Destroy() end);_keyOverlay=nil;_keyUnlocked=false
        end
        _exitBtn.MouseButton1Click:Connect(_closeKeyPanel)
        _getKBtn.MouseButton1Click:Connect(function()
            pcall(function() setclipboard(DISCORD) end)
            _status.TextColor3=Color3.fromRGB(190,49,64);_status.Text="Discord link copied!"
            task.delay(2.5,function() if _status and _status.Parent then _status.Text="" end end)
        end)
        local function _tryKey(val)
            val=(val or ""):match("^%s*(.-)%s*$")
            if val=="" then _status.TextColor3=Color3.fromRGB(220,80,80);_status.Text="Please enter a key.";return end
            local _avail,_reason=_isKeyAvailable(val,state)
            if not _avail then
                _status.TextColor3=Color3.fromRGB(220,80,80)
                if _reason=="invalid" then _status.Text="Invalid key."
                elseif _reason=="burned" then _status.Text="Key revoked. Use next key."
                elseif _reason=="used_permanent" then _status.Text="Key already used. Use next key."
                elseif _reason=="wrong_order" then local _nk=_getNextKey(state);_status.Text=_nk and "Use the next key in sequence." or "All keys used."
                elseif _reason=="all_used" then _status.Text="All keys have been used."
                elseif _reason=="wait_cooldown" then
                    local _rem=math.max(0,86400-(os.time()-(state.ts or 0)))
                    local _h=math.floor(_rem/3600);local _m=math.floor((_rem%3600)/60)
                    _status.Text="Wait ".._h.."h ".._m.."m for next key."
                else _status.Text="Key unavailable." end
                local origPos=_iF.Position
                for i=1,3 do
                    _TS:Create(_iF,TweenInfo.new(0.05),{Position=UDim2.new(0,8,0,68)}):Play();task.wait(0.05)
                    _TS:Create(_iF,TweenInfo.new(0.05),{Position=UDim2.new(0,20,0,68)}):Play();task.wait(0.05)
                end
                _TS:Create(_iF,TweenInfo.new(0.05),{Position=origPos}):Play();return
            end
            _status.TextColor3=Color3.fromRGB(0,220,110);_status.Text="✓ Access granted!"
            if UNRESETABLE_KEYS[val] then
                -- Admin keys: save permanently so they survive rejoins; they NEVER expire
                state.key=val;state.ts=math.huge;state.user=_lp.Name
                if not state.usedKeys then state.usedKeys={} end
                state.usedKeys[val]=math.huge;_saveState(state)
                _keyUnlocked=true
                _TS:Create(_bg,TweenInfo.new(0.35),{BackgroundTransparency=1}):Play()
                _TS:Create(_panel,TweenInfo.new(0.35),{BackgroundTransparency=1,Position=UDim2.new(0.5,0,0.46,0)}):Play()
                task.wait(0.38);pcall(function() _sg:Destroy() end);_keyOverlay=nil;return
            end
            if not state.usedKeys then state.usedKeys={} end
            state.usedKeys[val]=os.time();state.key=val;state.ts=os.time();state.user=_lp.Name;_saveState(state)
            _TS:Create(_bg,TweenInfo.new(0.35),{BackgroundTransparency=1}):Play()
            _TS:Create(_panel,TweenInfo.new(0.35),{BackgroundTransparency=1,Position=UDim2.new(0.5,0,0.46,0)}):Play()
            task.wait(0.38);pcall(function() _sg:Destroy() end);_keyOverlay=nil;_keyUnlocked=true
        end
        _submitBtn.MouseButton1Click:Connect(function() _tryKey(_input.Text) end)
        _input.FocusLost:Connect(function(enter) if enter then _tryKey(_input.Text) end end)
        local deadline=tick()+600
        repeat task.wait(0.1) until _keyUnlocked or tick()>deadline
    end
end

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")
local HttpService      = game:GetService("HttpService")
local TeleportService  = game:GetService("TeleportService")
local Lighting         = game:GetService("Lighting")
local camera           = workspace.CurrentCamera
local lp               = Players.LocalPlayer

local ACCENT=Color3.fromRGB(190,49,64);local ACCENTF=Color3.fromRGB(221,83,96);local ACCENTD=Color3.fromRGB(145,31,45)
local BG=Color3.fromRGB(12,23,20);local BG2=Color3.fromRGB(18,34,28);local BG3=Color3.fromRGB(25,46,37)
local BDARK=Color3.fromRGB(52,76,62);local TBDR=Color3.fromRGB(60,83,68);local TDIM=Color3.fromRGB(174,194,181)
local TWHT=Color3.fromRGB(249,247,237);local TGOLD=Color3.fromRGB(240,201,119);local CBDR=Color3.fromRGB(90,90,90)
local CBKG=Color3.fromRGB(28,48,39);local DBKG=Color3.fromRGB(28,48,39);local SLBG=Color3.fromRGB(40,62,49)
local BBKG=Color3.fromRGB(32,53,43);local BBDR=Color3.fromRGB(69,90,70)

local _accentObjs={};local _accentCBs={};local _bgObjs={};local _bg2Objs={};local _bg3Objs={}
local _cbkgObjs={};local _slbgObjs={};local _bbkgObjs={};local _bbdrObjs={}

local function watchBG(obj,prop)   table.insert(_bgObjs,  {obj=obj,prop=prop}) end
local function watchBG2(obj,prop)  table.insert(_bg2Objs, {obj=obj,prop=prop}) end
local function watchBG3(obj,prop)  table.insert(_bg3Objs, {obj=obj,prop=prop}) end
local function watchCBKG(obj,prop) table.insert(_cbkgObjs,{obj=obj,prop=prop}) end
local function watchSLBG(obj,prop) table.insert(_slbgObjs,{obj=obj,prop=prop}) end
local function watchBBKG(obj,prop) table.insert(_bbkgObjs,{obj=obj,prop=prop}) end
local function watchBBDR(obj,prop) table.insert(_bbdrObjs,{obj=obj,prop=prop}) end
local function watchAccent(obj,prop) table.insert(_accentObjs,{obj=obj,prop=prop}) end
local function onAccentChange(fn)  table.insert(_accentCBs,fn) end

local titleLbl;local THEME_TWEEN_TIME=0.45
local function setAccent(col)
    ACCENT=col;ACCENTF=Color3.new(math.min(col.R+0.1,1),math.min(col.G+0.08,1),math.min(col.B+0.08,1));ACCENTD=Color3.new(col.R*0.8,col.G*0.8,col.B*0.8)
    local ti=TweenInfo.new(THEME_TWEEN_TIME,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
    for _,w in ipairs(_accentObjs) do pcall(function() if w.obj and w.obj.Parent then TweenService:Create(w.obj,ti,{[w.prop]=ACCENT}):Play() end end) end
    for _,fn in ipairs(_accentCBs) do pcall(fn,ACCENT) end
end

local THEMES={
    ["Default"]    ={accent=Color3.fromRGB(190,49,64),  bg=Color3.fromRGB(12,23,20), bg2=Color3.fromRGB(18,34,28), bg3=Color3.fromRGB(25,46,37)},
    ["Dark"]       ={accent=Color3.fromRGB(120,120,130),bg=Color3.fromRGB(14,14,14), bg2=Color3.fromRGB(18,18,18), bg3=Color3.fromRGB(22,22,22)},
    ["Tokyo Night"]={accent=Color3.fromRGB(122,162,247),bg=Color3.fromRGB(26,27,38), bg2=Color3.fromRGB(30,31,44), bg3=Color3.fromRGB(36,40,59)},
    ["Purple"]     ={accent=Color3.fromRGB(180,100,255),bg=Color3.fromRGB(16,10,26), bg2=Color3.fromRGB(22,14,36), bg3=Color3.fromRGB(28,18,44)},
    ["Red"]        ={accent=Color3.fromRGB(220,55,55),  bg=Color3.fromRGB(20,12,12), bg2=Color3.fromRGB(26,16,16), bg3=Color3.fromRGB(32,20,20)},
    ["Aqua"]       ={accent=Color3.fromRGB(0,200,220),  bg=Color3.fromRGB(10,18,22), bg2=Color3.fromRGB(14,24,28), bg3=Color3.fromRGB(18,30,36)},
    ["Devil"]      ={accent=Color3.fromRGB(124,8,173),  bg=Color3.fromRGB(0,0,0),    bg2=Color3.fromRGB(8,0,14),   bg3=Color3.fromRGB(14,0,22)},
}
local _activTheme="Default";local Panel,Wrap

local function applyThemeGlobal(name)
    local t=THEMES[name];if not t then return end
    _activTheme=name;BG=t.bg;BG2=t.bg2;BG3=t.bg3
    CBKG=Color3.fromRGB(math.min(math.floor(BG.R*255)+7,30),math.min(math.floor(BG.G*255)+7,30),math.min(math.floor(BG.B*255)+7,30));DBKG=CBKG
    SLBG=Color3.fromRGB(math.min(math.floor(BG.R*255)+14,45),math.min(math.floor(BG.G*255)+14,45),math.min(math.floor(BG.B*255)+14,45))
    BBKG=Color3.fromRGB(math.min(math.floor(BG.R*255)+10,38),math.min(math.floor(BG.G*255)+10,38),math.min(math.floor(BG.B*255)+10,38))
    BBDR=Color3.fromRGB(math.min(math.floor(BG.R*255)+35,70),math.min(math.floor(BG.G*255)+35,70),math.min(math.floor(BG.B*255)+35,70))
    setAccent(t.accent)
    local ti=TweenInfo.new(THEME_TWEEN_TIME,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
    if Panel then TweenService:Create(Panel,ti,{BackgroundColor3=BG}):Play() end
    for _,w in ipairs(_bgObjs)   do pcall(function() if w.obj and w.obj.Parent then TweenService:Create(w.obj,ti,{[w.prop]=BG  }):Play() end end) end
    for _,w in ipairs(_bg2Objs)  do pcall(function() if w.obj and w.obj.Parent then TweenService:Create(w.obj,ti,{[w.prop]=BG2 }):Play() end end) end
    for _,w in ipairs(_bg3Objs)  do pcall(function() if w.obj and w.obj.Parent then TweenService:Create(w.obj,ti,{[w.prop]=BG3 }):Play() end end) end
    for _,w in ipairs(_cbkgObjs) do pcall(function() if w.obj and w.obj.Parent then TweenService:Create(w.obj,ti,{[w.prop]=CBKG}):Play() end end) end
    for _,w in ipairs(_slbgObjs) do pcall(function() if w.obj and w.obj.Parent then TweenService:Create(w.obj,ti,{[w.prop]=SLBG}):Play() end end) end
    for _,w in ipairs(_bbkgObjs) do pcall(function() if w.obj and w.obj.Parent then TweenService:Create(w.obj,ti,{[w.prop]=BBKG}):Play() end end) end
    for _,w in ipairs(_bbdrObjs) do pcall(function() if w.obj and w.obj.Parent then TweenService:Create(w.obj,ti,{[w.prop]=BBDR}):Play() end end) end
end

local _shimLabels={};local _shimEnabled=false;local _shimSpeed=0.77;local _shimPos=0;local _shimBand=0.18;local _shimConn=nil
local COL_DIM=Color3.fromRGB(174,194,181);local COL_MID=Color3.fromRGB(204,209,225);local COL_BRIGHT=Color3.fromRGB(245,245,255)
local function shimColor(nx)
    local d=math.abs(nx-_shimPos);d=math.min(d,1-d+0.001);local t_=math.clamp(1-d/_shimBand,0,1);t_=t_*t_*(3-2*t_)
    if t_<0.5 then return COL_DIM:Lerp(COL_MID,t_*2) else return COL_MID:Lerp(COL_BRIGHT,(t_-0.5)*2) end
end
local function registerShimLabel(lbl) _shimLabels[lbl]=true end
local function startShimmer()
    if _shimConn then return end;local lastT=tick()
    _shimConn=_bargasConnect(RunService.RenderStepped,function()
        if not _shimEnabled then return end
        local now=tick();local dt=now-lastT;lastT=now;_shimPos=_shimPos+dt*_shimSpeed;if _shimPos>1.08 then _shimPos=-0.08 end
        local vw=camera.ViewportSize.X;local inv=1/math.max(vw,1)
        for lbl in pairs(_shimLabels) do
            if not lbl or not lbl.Parent then _shimLabels[lbl]=nil;continue end
            local ap=lbl.AbsolutePosition;local as_=lbl.AbsoluteSize;local nx=math.clamp((ap.X+as_.X*0.5)*inv,0,1)
            pcall(function() lbl.TextColor3=shimColor(nx) end)
        end
    end)
end

local _fontObjs={};local _currentFont="Default"
local FONT_MAP={
    Default={body=Enum.Font.Gotham,bold=Enum.Font.GothamBold,semi=Enum.Font.GothamSemibold,black=Enum.Font.GothamBlack,code=Enum.Font.Code},
    Gotham={body=Enum.Font.Gotham,bold=Enum.Font.Gotham,semi=Enum.Font.Gotham,black=Enum.Font.Gotham,code=Enum.Font.Gotham},
    GothamBold={body=Enum.Font.GothamBold,bold=Enum.Font.GothamBold,semi=Enum.Font.GothamBold,black=Enum.Font.GothamBold,code=Enum.Font.GothamBold},
    GothamBlack={body=Enum.Font.GothamBlack,bold=Enum.Font.GothamBlack,semi=Enum.Font.GothamBlack,black=Enum.Font.GothamBlack,code=Enum.Font.GothamBlack},
    SourceSans={body=Enum.Font.SourceSans,bold=Enum.Font.SourceSansBold,semi=Enum.Font.SourceSans,black=Enum.Font.SourceSans,code=Enum.Font.SourceSans},
    SourceSansBold={body=Enum.Font.SourceSansBold,bold=Enum.Font.SourceSansBold,semi=Enum.Font.SourceSansBold,black=Enum.Font.SourceSansBold,code=Enum.Font.SourceSansBold},
    SourceSansLight={body=Enum.Font.SourceSansLight,bold=Enum.Font.SourceSansBold,semi=Enum.Font.SourceSans,black=Enum.Font.SourceSans,code=Enum.Font.SourceSansLight},
    Code={body=Enum.Font.Code,bold=Enum.Font.Code,semi=Enum.Font.Code,black=Enum.Font.Code,code=Enum.Font.Code},
}
local function registerFontObj(obj,role) table.insert(_fontObjs,{obj=obj,role=role or "body"}) end
local function applyFont(name)
    _currentFont=name;local map=FONT_MAP[name] or FONT_MAP["Default"]
    for _,entry in ipairs(_fontObjs) do pcall(function() if entry.obj and entry.obj.Parent then entry.obj.Font=map[entry.role] or map.body end end) end
end

local CFG={
    menuKey=Enum.KeyCode.Y,notifications=true,snowflakes=true,blurBG=true,darkBG=true,stEffect=false,stSpeed=50,
    fpsCounter=false,smoothWorld=false,theme="Default",
    aimbotEnabled=false,aimbotTeam=false,aimbotTeamCheck=false,aimbotWall=false,aimbotPart="Head",aimbotDist=500,
    fovEnabled=false,fovFilled=false,fovType="FOV 1",fovKey="RMB",fovSize=150,fovLocked=false,
    smKey=false,smEnabled=false,smX=5,smY=5,smSens=5,smBoundKey=nil,
    prKey=false,prEnabled=false,prX=5,prY=5,prBoundKey=nil,
    espEnabled=false,espTeam=false,espOnlyTarget=false,espOnlyFriend=false,espTeamColor=false,espGradient=false,espSelf=false,espDist=2500,
    boxEnabled=false,boxFill=false,boxType="2D Box",nameEnabled=false,nameType="DisplayName",distEnabled=false,
    tracerEnabled=false,tracerOrigin="Bottom",skelEnabled=false,headDot=false,hpEnabled=false,hpBased=false,
    fovRotateSpeed=20,
    hitboxEnabled=false,hitboxTeam=false,hitboxSize=10,hitboxTransp=70,
}

local CFf = "bargas_compact_profiles.json"
local TF = "kryp_themes.json"
local SF = "bargas_compact_session.json"

local function dbRead(file)
    local ok, raw = pcall(readfile, file)
    if ok and raw and raw ~= "" then 
        local jok, dec = pcall(function() return HttpService:JSONDecode(raw) end)
        if jok and type(dec) == "table" then 
            return dec 
        end 
    end
    return {}
end

local function dbWrite(file, db)
    local ok, enc = pcall(function() return HttpService:JSONEncode(db) end)
    if not ok then return false end
    return pcall(writefile, file, enc)
end
local _configUiSetters={}
local function registerConfigControl(key,setter)
    if not key or not setter then return end
    _configUiSetters[key]=_configUiSetters[key] or {};table.insert(_configUiSetters[key],setter)
end
local function syncConfigUI(data)
    for key,setters in pairs(_configUiSetters) do
        if data[key]~=nil then for _,setter in ipairs(setters) do pcall(setter,data[key]) end end
    end
end
local function collectState()
    local d={}
    for k,v in pairs(CFG) do
        if type(v)~="function" then d[k]=(typeof(v)=="EnumItem") and v.Name or v end
    end
    return d
end
local function applyState(data)
    if type(data)~="table" then return end
    for k,v in pairs(data) do
        if CFG[k]~=nil then
            if k=="menuKey" and type(v)=="string" then CFG[k]=Enum.KeyCode[v] or CFG[k] else CFG[k]=v end
        end
    end
    if data.theme then applyThemeGlobal(data.theme) end
    syncConfigUI(data)
end
local function rememberConfig(name) return dbWrite(SF,{lastConfig=name}) end
local function getRememberedConfig()
    local session=dbRead(SF);return type(session.lastConfig)=="string" and session.lastConfig or ""
end

local function crn(r,p) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,math.max(r,5));c.Parent=p;return c end
local function stk(t,col,p) local s=Instance.new("UIStroke");s.Thickness=t;s.Color=col;s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;s.Parent=p;return s end
local function vl(gap,p) local l=Instance.new("UIListLayout");l.FillDirection=Enum.FillDirection.Vertical;l.Padding=UDim.new(0,gap);l.SortOrder=Enum.SortOrder.LayoutOrder;l.Parent=p;return l end
local function pd(t,b,l,r,p) local x=Instance.new("UIPadding");x.PaddingTop=UDim.new(0,t);x.PaddingBottom=UDim.new(0,b);x.PaddingLeft=UDim.new(0,l);x.PaddingRight=UDim.new(0,r);x.Parent=p end
local function Fr(pr) local f=Instance.new("Frame");f.BorderSizePixel=0;for k,v in pairs(pr) do f[k]=v end;return f end
local function _fontRole(f) return (f==Enum.Font.GothamBold or f==Enum.Font.GothamBlack) and "bold" or f==Enum.Font.GothamSemibold and "semi" or f==Enum.Font.Code and "code" or "body" end
local function Lb(pr) local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.BorderSizePixel=0;for k,v in pairs(pr) do l[k]=v end;registerFontObj(l,_fontRole(pr.Font));return l end
local function Bt(pr) local b=Instance.new("TextButton");b.AutoButtonColor=false;b.BorderSizePixel=0;for k,v in pairs(pr) do b[k]=v end;registerFontObj(b,_fontRole(pr.Font));return b end
local function Sc(par,sz,pos)
    local s=Instance.new("ScrollingFrame");s.Size=sz;s.Position=pos or UDim2.new(0,0,0,0)
    s.BackgroundTransparency=1;s.BorderSizePixel=0;s.ScrollBarThickness=4;s.ScrollBarImageColor3=ACCENT
    s.AutomaticCanvasSize=Enum.AutomaticSize.Y;s.CanvasSize=UDim2.new(0,0,0,0);s.Parent=par
    watchAccent(s,"ScrollBarImageColor3");return s
end

local _notifGui=nil;local _notifStack={};local NOTIF_W=272;local NOTIF_H=42;local NOTIF_GAP=8;local NOTIF_TOP=92;local NOTIF_LEFT=12
local _notifBlacklist={"^Key set:","^Key System","^Key:","^Menu key:","^Default:","^Theme:"}
local function _isNotifBlocked(msg) for _,pat in ipairs(_notifBlacklist) do if msg:match(pat) then return true end end;return false end
local function _getNotifGui()
    if _notifGui and _notifGui.Parent then return _notifGui end
    _notifGui=Instance.new("ScreenGui");_notifGui.Name="KryptoNotif";_notifGui.ResetOnSpawn=false
    _notifGui.DisplayOrder=9999;_notifGui.IgnoreGuiInset=true;_notifGui.Parent=CoreGui;return _notifGui
end
local function _notifRestack()
    for i,fr in ipairs(_notifStack) do
        local ny=NOTIF_TOP+(i-1)*(NOTIF_H+NOTIF_GAP)
        TweenService:Create(fr,TweenInfo.new(0.15,Enum.EasingStyle.Quad),{Position=UDim2.new(0,NOTIF_LEFT,0,ny)}):Play()
    end
end
local function notify(msg)
    if not CFG.notifications then return end;if _isNotifBlocked(msg) then return end
    task.spawn(function()
        local sg=_getNotifGui();local slot=#_notifStack+1;local yOff=NOTIF_TOP+(slot-1)*(NOTIF_H+NOTIF_GAP)
        local fr=Fr({Size=UDim2.new(0,NOTIF_W,0,NOTIF_H),Position=UDim2.new(0,-(NOTIF_W+10),0,yOff),BackgroundColor3=Color3.fromRGB(16,17,20),ClipsDescendants=true,Parent=sg})
        crn(9,fr);stk(1,ACCENT,fr)
        local bar=Fr({Size=UDim2.new(0,3,1,0),BackgroundColor3=ACCENT,Parent=fr})
        onAccentChange(function(c) pcall(function() if bar and bar.Parent then bar.BackgroundColor3=c end end) end)
        Lb({Size=UDim2.new(0,22,1,0),Position=UDim2.new(0,6,0,0),Text="B",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=ACCENT,Parent=fr})
        Lb({Size=UDim2.new(1,-32,1,0),Position=UDim2.new(0,28,0,0),Text=msg,Font=Enum.Font.GothamSemibold,TextSize=11,TextColor3=Color3.fromRGB(218,218,218),TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,Parent=fr})
        table.insert(_notifStack,fr)
        TweenService:Create(fr,TweenInfo.new(0.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.new(0,NOTIF_LEFT,0,yOff)}):Play()
        task.wait(2.8)
        local curY=NOTIF_TOP+((table.find(_notifStack,fr) or slot)-1)*(NOTIF_H+NOTIF_GAP)
        TweenService:Create(fr,TweenInfo.new(0.18,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.new(0,-(NOTIF_W+10),0,curY)}):Play()
        task.wait(0.2);local idx=table.find(_notifStack,fr);if idx then table.remove(_notifStack,idx) end
        pcall(function() fr:Destroy() end);_notifRestack()
    end)
end

local snowGui
local function spawnSnow()
    if snowGui then pcall(function() snowGui:Destroy() end) end
    snowGui=Instance.new("ScreenGui");snowGui.Name="KryptoSnow";snowGui.ResetOnSpawn=false
    snowGui.DisplayOrder=1;snowGui.IgnoreGuiInset=true;snowGui.Enabled=false;snowGui.Parent=CoreGui
    for _=1,36 do
        local sz=math.random(2,6);local x=math.random(0,100)/100;local dur=6+math.random()*8
        local del=math.random()*6;local drift=(math.random()-0.5)*180;local alpha=0.12+math.random()*0.34
        local dot=Fr({Size=UDim2.new(0,sz,0,sz),Position=UDim2.new(x,0,-0.02,0),BackgroundColor3=Color3.fromRGB(245,250,255),BackgroundTransparency=1,Parent=snowGui})
        crn(sz,dot)
        task.spawn(function()
            task.wait(del)
            while CFG.snowflakes and dot and dot.Parent do
                dot.BackgroundColor3=Color3.fromRGB(245,250,255);dot.Position=UDim2.new(x,0,-0.02,0);dot.BackgroundTransparency=1
                TweenService:Create(dot,TweenInfo.new(dur,Enum.EasingStyle.Linear),{Position=UDim2.new(x,drift,1.02,0),BackgroundTransparency=alpha}):Play()
                task.wait(dur+0.3)
            end
        end)
    end
end

local _blurInst,_darkOverlay,_darkFrame
local function applyBlur()
    if _blurInst and _blurInst.Parent then return end
    local bl=Instance.new("BlurEffect");bl.Size=0;bl.Parent=Lighting;_blurInst=bl
    TweenService:Create(bl,TweenInfo.new(0.28,Enum.EasingStyle.Quad),{Size=16}):Play()
end
local function removeBlur() if not _blurInst then return end;local bl=_blurInst;_blurInst=nil;pcall(function() bl:Destroy() end) end
local function applyDark()
    if _darkOverlay and _darkOverlay.Parent then if _darkFrame then TweenService:Create(_darkFrame,TweenInfo.new(0.28,Enum.EasingStyle.Quad),{BackgroundTransparency=0.35}):Play() end;return end
    local sg=Instance.new("ScreenGui");sg.Name="KryptoDarkBG";sg.ResetOnSpawn=false;sg.IgnoreGuiInset=true;sg.DisplayOrder=-999;sg.Parent=CoreGui
    local fr=Fr({Size=UDim2.new(1,0,1,0),BackgroundColor3=Color3.fromRGB(0,0,0),BackgroundTransparency=1,Parent=sg})
    _darkOverlay=sg;_darkFrame=fr;TweenService:Create(fr,TweenInfo.new(0.28,Enum.EasingStyle.Quad),{BackgroundTransparency=0.35}):Play()
end
local function removeDark() if not _darkOverlay then return end;local sg2=_darkOverlay;_darkOverlay=nil;_darkFrame=nil;pcall(function() sg2:Destroy() end) end

for _,v in ipairs(CoreGui:GetChildren()) do if v.Name:match("^Krypto") then v:Destroy() end end
_G._KryptoSG=nil
local SG=Instance.new("ScreenGui");SG.Name="KryptoHub";SG.ResetOnSpawn=false;SG.DisplayOrder=500;SG.IgnoreGuiInset=true;SG.Parent=CoreGui;_G._KryptoSG=SG

local W,H=680,560
Wrap=Fr({Size=UDim2.new(0,W,0,H),BackgroundColor3=Color3.fromRGB(0,0,0),BackgroundTransparency=1,Parent=SG})
crn(14,Wrap);local _wrapScale=Instance.new("UIScale");_wrapScale.Scale=0.01;_wrapScale.Parent=Wrap
Wrap.AnchorPoint=Vector2.new(0.5,0.5);Wrap.Position=UDim2.new(0.5,0,0.5,0);Wrap.Visible=false;local _menuVisible=false

local function showPanel()
    if _bargasClosed or not _keyUnlocked then return end;if _menuVisible then return end;_menuVisible=true;Wrap.Visible=true;_wrapScale.Scale=0.01
    TweenService:Create(_wrapScale,TweenInfo.new(0.28,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=math.min(1,(workspace.CurrentCamera.ViewportSize.X-32)/W,(workspace.CurrentCamera.ViewportSize.Y-32)/H)}):Play()
    if CFG.blurBG then pcall(applyBlur) end;if CFG.darkBG then pcall(applyDark) end;if CFG.snowflakes and snowGui then snowGui.Enabled=true end
end
local function hidePanel()
    if not _menuVisible then return end;_menuVisible=false
    TweenService:Create(_wrapScale,TweenInfo.new(0.18,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Scale=0.01}):Play()
    pcall(removeBlur);pcall(removeDark);if snowGui then snowGui.Enabled=false end
    task.delay(0.19,function() if not _menuVisible then Wrap.Visible=false end end)
end
local function togglePanel() if _menuVisible then hidePanel() else showPanel() end end

Panel=Fr({Size=UDim2.new(1,0,1,0),Position=UDim2.new(0,0,0,0),BackgroundColor3=BG,Parent=Wrap})
crn(14,Panel);watchBG(Panel,"BackgroundColor3")
local _panelStroke=Instance.new("UIStroke");_panelStroke.Thickness=1;_panelStroke.Transparency=0.35;_panelStroke.Color=ACCENT;_panelStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;_panelStroke.Parent=Panel
onAccentChange(function(c) pcall(function() _panelStroke.Color=c end) end)

do
    local _glowSG=Instance.new("ScreenGui");_glowSG.Name="KryptoGlow";_glowSG.ResetOnSpawn=false;_glowSG.IgnoreGuiInset=true;_glowSG.DisplayOrder=499;_glowSG.Parent=CoreGui
    local _glowWrap=Instance.new("Frame");_glowWrap.Size=UDim2.new(0,W,0,H);_glowWrap.AnchorPoint=Vector2.new(0.5,0.5);_glowWrap.Position=UDim2.new(0.5,0,0.5,0)
    _glowWrap.BackgroundTransparency=1;_glowWrap.BorderSizePixel=0;_glowWrap.ClipsDescendants=true;_glowWrap.Visible=false;_glowWrap.Parent=_glowSG
    local fH=Instance.new("Frame");fH.Size=UDim2.new(1,0,0,260);fH.AnchorPoint=Vector2.new(1,1);fH.Position=UDim2.new(1,0,1,0);fH.BackgroundColor3=ACCENT;fH.BackgroundTransparency=0;fH.BorderSizePixel=0;fH.Parent=_glowWrap
    local gH=Instance.new("UIGradient");gH.Rotation=0;gH.Transparency=NumberSequence.new{NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.50,0.94),NumberSequenceKeypoint.new(0.80,0.76),NumberSequenceKeypoint.new(1,0.58)};gH.Parent=fH
    local fV=Instance.new("Frame");fV.Size=UDim2.new(0,300,1,0);fV.AnchorPoint=Vector2.new(1,1);fV.Position=UDim2.new(1,0,1,0);fV.BackgroundColor3=ACCENT;fV.BackgroundTransparency=0;fV.BorderSizePixel=0;fV.Parent=_glowWrap
    local gV=Instance.new("UIGradient");gV.Rotation=270;gV.Transparency=NumberSequence.new{NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.50,0.94),NumberSequenceKeypoint.new(0.80,0.78),NumberSequenceKeypoint.new(1,0.60)};gV.Parent=fV
    onAccentChange(function(c) pcall(function() fH.BackgroundColor3=c end);pcall(function() fV.BackgroundColor3=c end) end)
    _bargasConnect(RunService.RenderStepped,function()
        pcall(function()
            _glowWrap.Visible=Wrap.Visible;_glowWrap.Position=Wrap.Position;_glowWrap.Size=Wrap.Size;_glowWrap.AnchorPoint=Wrap.AnchorPoint
            local sc=_wrapScale.Scale;local glowScale=_glowWrap:FindFirstChildOfClass("UIScale")
            if not glowScale then glowScale=Instance.new("UIScale");glowScale.Parent=_glowWrap end;glowScale.Scale=sc
        end)
    end)
    local _baseH=0.58;local _baseV=0.60
    task.spawn(function()
        local t=0
        while _glowSG and _glowSG.Parent do
            t=t+task.wait(0.06);local pulse=math.sin(t*0.7)*0.05
            pcall(function()
                gH.Transparency=NumberSequence.new{NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.50,0.94),NumberSequenceKeypoint.new(0.80,0.76),NumberSequenceKeypoint.new(1,math.clamp(_baseH+pulse,0.48,0.72))}
                gV.Transparency=NumberSequence.new{NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.50,0.94),NumberSequenceKeypoint.new(0.80,0.78),NumberSequenceKeypoint.new(1,math.clamp(_baseV+pulse,0.50,0.74))}
            end)
        end
    end)
end

local TH=52
local TBar=Fr({Size=UDim2.new(1,0,0,TH),BackgroundColor3=BG3,Parent=Panel});watchBG3(TBar,"BackgroundColor3");crn(14,TBar)
local tBarFill=Fr({Size=UDim2.new(1,0,0,10),Position=UDim2.new(0,0,1,-10),BackgroundColor3=BG3,Parent=TBar});watchBG3(tBarFill,"BackgroundColor3")
Fr({Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,1,-1),BackgroundColor3=BDARK,Parent=TBar})

titleLbl=Lb({Size=UDim2.new(0,275,0,30),Position=UDim2.new(0,20,0,2),Text="BARGAS HUB",RichText=false,Font=Enum.Font.GothamBold,TextSize=27,TextColor3=Color3.new(1,1,1),TextXAlignment=Enum.TextXAlignment.Left,Parent=TBar})
_bargasRGB(titleLbl)

Lb({Size=UDim2.new(0,230,0,13),Position=UDim2.new(0,20,0,31),Text="CHRISTMAS EDITION".." / 2026",Font=Enum.Font.GothamSemibold,TextSize=9,TextColor3=TDIM,TextXAlignment=Enum.TextXAlignment.Left,Parent=TBar})
local _brandChip=Fr({Size=UDim2.new(0,84,0,24),Position=UDim2.new(1,-164,0.5,-12),BackgroundColor3=BG2,Parent=TBar});crn(8,_brandChip);watchBG2(_brandChip,"BackgroundColor3");stk(1,BDARK,_brandChip)
local _brandDot=Fr({Size=UDim2.new(0,6,0,6),Position=UDim2.new(0,10,0.5,-3),BackgroundColor3=ACCENT,Parent=_brandChip});crn(3,_brandDot);watchAccent(_brandDot,"BackgroundColor3")
Lb({Size=UDim2.new(1,-24,1,0),Position=UDim2.new(0,20,0,0),Text="XMAS 26",Font=Enum.Font.GothamSemibold,TextSize=9,TextColor3=TWHT,TextXAlignment=Enum.TextXAlignment.Left,Parent=_brandChip})
local _minBtn=Bt({Size=UDim2.new(0,28,0,26),Position=UDim2.new(1,-68,0.5,-13),BackgroundColor3=BG2,Text="–",Font=Enum.Font.GothamBold,TextSize=18,TextColor3=TWHT,Parent=TBar});crn(7,_minBtn);watchBG2(_minBtn,"BackgroundColor3");stk(1,BDARK,_minBtn)
_minBtn.MouseButton1Click:Connect(hidePanel)
local _exitHubBtn=Bt({Size=UDim2.new(0,28,0,26),Position=UDim2.new(1,-36,0.5,-13),BackgroundColor3=Color3.fromRGB(150,39,49),Text="×",Font=Enum.Font.GothamBold,TextSize=21,TextColor3=TWHT,Parent=TBar});crn(7,_exitHubBtn)
_exitHubBtn.MouseButton1Click:Connect(function()
    local close=getgenv().KryptoEjectFn
    if type(close)=="function" then close() end
end)

-- Seasonal ornament: a subtle string of red, gold and green lights.
do
    local garland=Fr({Name="ChristmasGarland",Size=UDim2.new(0,205,0,40),Position=UDim2.new(0,283,0,5),BackgroundTransparency=1,Parent=TBar})
    local colors={Color3.fromRGB(231,83,91),Color3.fromRGB(250,211,120),Color3.fromRGB(86,197,137),Color3.fromRGB(247,245,222)}
    for i=0,8 do
        local y=8+math.floor(math.sin(i/8*math.pi)*9)
        local c=colors[i%#colors+1]
        local cap=Fr({Size=UDim2.new(0,4,0,4),Position=UDim2.new(0,i*23+8,0,y),BackgroundColor3=Color3.fromRGB(105,133,111),Parent=garland});crn(1,cap)
        local bulb=Fr({Size=UDim2.new(0,8,0,11),Position=UDim2.new(0,i*23+6,0,y+4),BackgroundColor3=c,Parent=garland});crn(4,bulb)
        task.spawn(function()
            task.wait(i*0.18)
            while bulb.Parent and garland.Parent do
                TweenService:Create(bulb,TweenInfo.new(1.3,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{BackgroundTransparency=0.38}):Play()
                task.wait(1.3)
                if not bulb.Parent then break end
                TweenService:Create(bulb,TweenInfo.new(1.3,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{BackgroundTransparency=0.02}):Play()
                task.wait(1.3)
            end
        end)
    end
    local ribbon=Fr({Size=UDim2.new(1,-24,0,2),Position=UDim2.new(0,12,1,-2),BackgroundColor3=Color3.fromRGB(255,255,255),Parent=TBar});crn(1,ribbon)
    local grad=Instance.new("UIGradient");grad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,colors[1]),ColorSequenceKeypoint.new(0.5,colors[2]),ColorSequenceKeypoint.new(1,colors[3])});grad.Parent=ribbon
end


do
    local drag=false;local ds,sp
    TBar.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true;ds=i.Position;sp=Vector2.new(Wrap.Position.X.Offset,Wrap.Position.Y.Offset) end end)
    _bargasConnect(UserInputService.InputChanged,function(i) if drag and i.UserInputType==Enum.UserInputType.MouseMovement then local d=i.Position-ds;Wrap.Position=UDim2.new(0.5,sp.X+d.X,0.5,sp.Y+d.Y) end end)
    _bargasConnect(UserInputService.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)
end

local CY=TH+48
local Content=Fr({Size=UDim2.new(1,-24,1,-CY-12),Position=UDim2.new(0,12,0,CY),BackgroundTransparency=1,ClipsDescendants=true,Parent=Panel})
local Settings=Fr({Size=Content.Size,Position=Content.Position,BackgroundTransparency=1,ClipsDescendants=true,Visible=false,Parent=Panel})
local tabMain=Bt({Size=UDim2.new(0.5,-18,0,32),Position=UDim2.new(0,12,0,TH+8),BackgroundColor3=ACCENT,Text="AIMBOT / ESP / HITBOX",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=TWHT,Parent=Panel});crn(8,tabMain)
local tabSettings=Bt({Size=UDim2.new(0.5,-18,0,32),Position=UDim2.new(0.5,6,0,TH+8),BackgroundColor3=BG2,Text="CONFIGURAÇÕES",Font=Enum.Font.GothamBold,TextSize=12,TextColor3=TDIM,Parent=Panel});crn(8,tabSettings)
local function switchPage(settings)
    Content.Visible=not settings;Settings.Visible=settings
    tabMain.BackgroundColor3=settings and BG2 or ACCENT;tabMain.TextColor3=settings and TDIM or TWHT
    tabSettings.BackgroundColor3=settings and ACCENT or BG2;tabSettings.TextColor3=settings and TWHT or TDIM
end
tabMain.MouseButton1Click:Connect(function() switchPage(false) end)
tabSettings.MouseButton1Click:Connect(function() switchPage(true) end)
onAccentChange(function() switchPage(Settings.Visible) end)

local function makeBox(parent,leftTab,rightTab)
    local box=Fr({Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=BG2,Parent=parent})
    watchBG2(box,"BackgroundColor3");crn(10,box);stk(1,BDARK,box)
    local HDR_H=30;local hdr=Fr({Size=UDim2.new(1,0,0,HDR_H),BackgroundColor3=BG3,Parent=box});watchBG3(hdr,"BackgroundColor3");crn(10,hdr)
    local hdrFill=Fr({Size=UDim2.new(1,0,0,10),Position=UDim2.new(0,0,1,-10),BackgroundColor3=BG3,Parent=hdr});watchBG3(hdrFill,"BackgroundColor3")
    Fr({Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,1,-1),BackgroundColor3=Color3.fromRGB(48,48,48),Parent=hdr})
    local bodyL,bodyR
    if rightTab then
        Fr({Size=UDim2.new(0,1,1,0),Position=UDim2.new(0.5,-0.5,0,0),BackgroundColor3=BDARK,Parent=hdr})
        local function mkH(txt,xOff,wS)
            local b=Bt({Size=UDim2.new(wS,-1,1,0),Position=UDim2.new(xOff,0,0,0),BackgroundColor3=BG3,Text=txt,Font=Enum.Font.GothamSemibold,TextSize=11,TextColor3=TDIM,Parent=hdr});watchBG3(b,"BackgroundColor3")
            local ul=Fr({Name="SubUL",Size=UDim2.new(0,0,0,2),Position=UDim2.new(0.5,0,1,-2),BackgroundColor3=ACCENT,BackgroundTransparency=1,Parent=b});watchAccent(ul,"BackgroundColor3");return b
        end
        local bL=mkH(leftTab,0,0.5);local bR=mkH(rightTab,0.5,0.5)
        local holder=Fr({Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Position=UDim2.new(0,0,0,HDR_H),BackgroundTransparency=1,Parent=box})
        bodyL=Fr({Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Visible=true,Parent=holder});pd(10,10,10,10,bodyL);vl(8,bodyL)
        bodyR=Fr({Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Visible=false,Parent=holder});pd(10,10,10,10,bodyR);vl(8,bodyR)
        local function animUL(btn,active)
            local ul=btn:FindFirstChild("SubUL");if not ul then return end
            if active then ul.Size=UDim2.new(0,0,0,2);ul.Position=UDim2.new(0.5,0,1,-2);ul.BackgroundTransparency=1;TweenService:Create(ul,TweenInfo.new(0.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.new(1,0,0,2),Position=UDim2.new(0,0,1,-2),BackgroundTransparency=0}):Play()
            else TweenService:Create(ul,TweenInfo.new(0.15,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Size=UDim2.new(0,0,0,2),Position=UDim2.new(0.5,0,1,-2),BackgroundTransparency=1}):Play() end
        end
        local function sw(which)
            if which=="L" then bL.TextColor3=TWHT;bR.TextColor3=TDIM;bodyL.Visible=true;bodyR.Visible=false;animUL(bL,true);animUL(bR,false)
            else bR.TextColor3=TWHT;bL.TextColor3=TDIM;bodyR.Visible=true;bodyL.Visible=false;animUL(bR,true);animUL(bL,false) end
        end
        sw("L");bL.MouseButton1Click:Connect(function() sw("L") end);bR.MouseButton1Click:Connect(function() sw("R") end)
    else
        local _isRgbHeading=leftTab=="Aimbot" or leftTab=="ESP" or leftTab=="FOV" or leftTab=="Hitbox"
        local _sectionTitle=Lb({Size=UDim2.new(1,-20,1,0),Text=leftTab,Font=Enum.Font.GothamSemibold,TextSize=_isRgbHeading and 16 or 13,TextColor3=TWHT,TextXAlignment=Enum.TextXAlignment.Left,Position=UDim2.new(0,10,0,0),Parent=hdr})
        if _isRgbHeading then _bargasRGB(_sectionTitle) end
        bodyL=Fr({Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Position=UDim2.new(0,0,0,HDR_H),BackgroundTransparency=1,Parent=box})
        pd(10,10,10,10,bodyL);vl(8,bodyL);bodyR=nil
    end
    return box,bodyL,bodyR
end

local _keyBindings={}
local function registerKeybind(keyName,fn,isEnabled) if keyName then _keyBindings[keyName]={fn=fn,isEnabled=isEnabled} end end
local function unregisterKeybind(keyName) if keyName then _keyBindings[keyName]=nil end end
local _capturingKey=false
local function captureKey(callback)
    if _capturingKey then return end;_capturingKey=true
    local overlay=Fr({Size=UDim2.new(1,0,1,0),BackgroundColor3=Color3.fromRGB(0,0,0),BackgroundTransparency=0.45,ZIndex=200,Parent=Wrap});crn(3,overlay)
    Lb({Size=UDim2.new(1,0,1,0),Text="PRESSIONE UMA TECLA\n\n<font size=\"10\" color=\"#888888\">ESC para cancelar</font>",RichText=true,Font=Enum.Font.GothamBold,TextSize=16,TextColor3=TWHT,Parent=overlay,ZIndex=201})
    local conn;conn=_bargasConnect(UserInputService.InputBegan,function(inp,gp)
        if inp.UserInputType~=Enum.UserInputType.Keyboard then return end
        conn:Disconnect();_capturingKey=false;overlay:Destroy()
        if inp.KeyCode==Enum.KeyCode.Escape then callback(nil) else callback(inp.KeyCode) end
    end)
end

local function mkToggle(parent,lbl,def,badgeKey,cb,cfgKeyProp)
    local row=Fr({Size=UDim2.new(1,0,0,22),BackgroundTransparency=1,Parent=parent})
    local chk=Fr({Size=UDim2.new(0,30,0,16),Position=UDim2.new(1,-(badgeKey and 66 or 30),0.5,-8),BackgroundColor3=def and ACCENT or CBKG,Parent=row});crn(8,chk);local csk=stk(1,def and ACCENT or CBDR,chk);local _chkActive=def or false
    onAccentChange(function(c) pcall(function() if _chkActive and chk and chk.Parent then chk.BackgroundColor3=c;csk.Color=c else chk.BackgroundColor3=CBKG end end) end)
    local mark=Fr({Size=UDim2.new(0,10,0,10),Position=UDim2.new(0,def and 17 or 3,0.5,-5),BackgroundColor3=TWHT,Parent=chk});crn(5,mark)
    local lblObj=Lb({Size=UDim2.new(1,-40-(badgeKey and 36 or 0),1,0),Position=UDim2.new(0,0,0,0),Text=lbl,Font=Enum.Font.Gotham,TextSize=12,TextColor3=Color3.fromRGB(215,215,215),TextXAlignment=Enum.TextXAlignment.Left,Parent=row});registerShimLabel(lblObj)
    local badgeBg,badgeLbl
    if badgeKey then
        badgeBg=Fr({Size=UDim2.new(0,28,0,17),Position=UDim2.new(1,-30,0.5,-8),BackgroundColor3=BBKG,Parent=row});watchBBKG(badgeBg,"BackgroundColor3");crn(5,badgeBg);stk(1,BBDR,badgeBg)
        badgeLbl=Lb({Size=UDim2.new(1,0,1,0),Text=badgeKey,Font=Enum.Font.GothamBold,TextSize=10,TextColor3=ACCENT,Parent=badgeBg});watchAccent(badgeLbl,"TextColor3")
        local badgeBtn=Bt({Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="",ZIndex=badgeBg.ZIndex+1,Parent=badgeBg})
        badgeBtn.MouseEnter:Connect(function() TweenService:Create(badgeBg,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(45,45,45)}):Play() end)
        badgeBtn.MouseLeave:Connect(function() TweenService:Create(badgeBg,TweenInfo.new(0.1),{BackgroundColor3=BBKG}):Play() end)
        badgeBtn.MouseButton1Click:Connect(function()
            captureKey(function(keyCode)
                if keyCode then local keyName=keyCode.Name;if cfgKeyProp and CFG[cfgKeyProp] then unregisterKeybind(CFG[cfgKeyProp]) end;if cfgKeyProp then CFG[cfgKeyProp]=keyName end;badgeLbl.Text=keyName end
            end)
        end)
    end
    local state=def or false
    local function setState(v,fireCallback)
        v=not not v;state=v;_chkActive=v
        TweenService:Create(chk,TweenInfo.new(0.12),{BackgroundColor3=v and ACCENT or CBKG}):Play()
        csk.Color=v and ACCENT or CBDR;TweenService:Create(mark,TweenInfo.new(0.12),{Position=UDim2.new(0,v and 17 or 3,0.5,-5)}):Play();if fireCallback and cb then cb(v) end
    end
    local clk=Bt({Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="",Parent=row});if badgeKey then clk.Size=UDim2.new(1,-32,1,0) end
    clk.MouseButton1Click:Connect(function() setState(not state,true) end)
    registerConfigControl(cfgKeyProp,function(v) setState(v,true) end)
    return row,function() return state end,function(v) setState(v,false) end
end

local function mkSlider(parent,lbl,mn,mx,def,stp,cb,cfgKeyProp)
    stp=stp or 1;local TRACK_H=8;local THUMB_SZ=13
    local cont=Fr({Size=UDim2.new(1,0,0,48),BackgroundTransparency=1,Parent=parent})
    local hrow=Fr({Size=UDim2.new(1,0,0,18),BackgroundTransparency=1,Parent=cont})
    local lblObj=Lb({Size=UDim2.new(1,-68,1,0),Text=lbl,Font=Enum.Font.Gotham,TextSize=12,TextColor3=Color3.fromRGB(215,215,215),TextXAlignment=Enum.TextXAlignment.Left,Parent=hrow});registerShimLabel(lblObj)
    local badgeBtn=Bt({Size=UDim2.new(0,60,0,17),Position=UDim2.new(1,-60,0.5,-8),BackgroundColor3=BBKG,Text=tostring(def).."/"..tostring(mx),Font=Enum.Font.Gotham,TextSize=10,TextColor3=TWHT,Parent=hrow})
    watchBBKG(badgeBtn,"BackgroundColor3");crn(5,badgeBtn);stk(1,BBDR,badgeBtn)
    local track=Fr({Size=UDim2.new(1,0,0,TRACK_H),Position=UDim2.new(0,0,0,26),BackgroundColor3=SLBG,Parent=cont});watchSLBG(track,"BackgroundColor3");crn(4,track);stk(1,Color3.fromRGB(48,48,48),track)
    local pct0=math.clamp((def-mn)/(mx-mn),0,1)
    local fill=Fr({Size=UDim2.new(pct0,0,1,0),BackgroundColor3=ACCENT,Parent=track});crn(4,fill);watchAccent(fill,"BackgroundColor3")
    local trkLbl=Lb({Size=UDim2.new(1,0,1,0),Text=tostring(def).."/"..tostring(mx),Font=Enum.Font.GothamBold,TextSize=7,TextColor3=TWHT,Parent=track})
    local thumb=Fr({Size=UDim2.new(0,THUMB_SZ,0,THUMB_SZ),Position=UDim2.new(pct0,-THUMB_SZ/2,0.5,-THUMB_SZ/2),BackgroundColor3=Color3.fromRGB(232,232,232),Parent=track});crn(7,thumb);stk(1,Color3.fromRGB(85,85,85),thumb)
    local val=def
    local function applyVal(p)
        p=math.clamp(p,0,1);local raw=mn+p*(mx-mn)
        if stp>=1 then val=math.floor(raw/stp+0.5)*stp else local pl=math.ceil(-math.log(stp)/math.log(10));val=tonumber(string.format("%."..pl.."f",math.floor(raw/stp+0.5)*stp)) end
        val=math.clamp(val,mn,mx);local fp=(val-mn)/(mx-mn);fill.Size=UDim2.new(fp,0,1,0);thumb.Position=UDim2.new(fp,-THUMB_SZ/2,0.5,-THUMB_SZ/2)
        local txt=tostring(val).."/"..tostring(mx);badgeBtn.Text=txt;trkLbl.Text=txt;if cb then cb(val) end
    end
    badgeBtn.MouseButton1Click:Connect(function()
        local tb=Instance.new("TextBox");tb.Size=UDim2.new(1,0,1,0);tb.BackgroundColor3=Color3.fromRGB(40,40,40);tb.Text=tostring(val)
        tb.Font=Enum.Font.GothamBold;tb.TextSize=10;tb.TextColor3=TWHT;tb.BorderSizePixel=0;tb.ClearTextOnFocus=true;tb.Parent=badgeBtn;crn(3,tb);stk(1,ACCENT,tb);tb:CaptureFocus()
        tb.FocusLost:Connect(function() local n=tonumber(tb.Text);if n then applyVal((math.clamp(n,mn,mx)-mn)/(mx-mn)) end;tb:Destroy() end)
    end)
    badgeBtn.MouseEnter:Connect(function() TweenService:Create(badgeBtn,TweenInfo.new(0.1),{BackgroundColor3=Color3.fromRGB(45,45,45)}):Play() end)
    badgeBtn.MouseLeave:Connect(function() TweenService:Create(badgeBtn,TweenInfo.new(0.1),{BackgroundColor3=BBKG}):Play() end)
    local drag=false
    track.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true;applyVal((i.Position.X-track.AbsolutePosition.X)/track.AbsoluteSize.X) end end)
    _bargasConnect(UserInputService.InputChanged,function(i) if drag and i.UserInputType==Enum.UserInputType.MouseMovement then applyVal((i.Position.X-track.AbsolutePosition.X)/track.AbsoluteSize.X) end end)
    _bargasConnect(UserInputService.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)
    registerConfigControl(cfgKeyProp,function(v) if type(v)=="number" then applyVal((math.clamp(v,mn,mx)-mn)/(mx-mn)) end end)
    return cont,function() return val end,applyVal
end

local _openDrop=nil
local function mkDrop(parent,lbl,opts,def,cb,cfgKeyProp)
    local cont=Fr({Size=UDim2.new(1,0,0,lbl~="" and 44 or 26),BackgroundTransparency=1,Parent=parent})
    if lbl~="" then local lblObj=Lb({Size=UDim2.new(1,0,0,15),Text=lbl,Font=Enum.Font.Gotham,TextSize=10,TextColor3=TDIM,TextXAlignment=Enum.TextXAlignment.Left,Parent=cont});registerShimLabel(lblObj) end
    local btnY=lbl~="" and 17 or 0
    local btn=Bt({Size=UDim2.new(1,0,0,22),Position=UDim2.new(0,0,0,btnY),BackgroundColor3=DBKG,Text=def or opts[1],Font=Enum.Font.Gotham,TextSize=12,TextColor3=Color3.fromRGB(222,222,222),TextXAlignment=Enum.TextXAlignment.Left,Parent=cont})
    watchCBKG(btn,"BackgroundColor3");crn(6,btn);stk(1,Color3.fromRGB(62,62,62),btn);pd(0,0,9,0,btn)
    Lb({Size=UDim2.new(0,20,1,0),Position=UDim2.new(1,-22,0,0),Text="▼",Font=Enum.Font.GothamBold,TextSize=8,TextColor3=TDIM,Parent=btn})
    local sel=def or opts[1];local listFrame=nil;local isOpen=false
    local function setSelection(v,fireCallback)
        if cfgKeyProp=="fovType" and type(v)=="string" then v=v:gsub("%s+","") end
        if not table.find(opts,v) then return end;sel=v;btn.Text=v;if fireCallback and cb then cb(v) end
    end
    local function closeList() if listFrame then pcall(function() listFrame:Destroy() end);listFrame=nil end;if _openDrop==closeList then _openDrop=nil end;isOpen=false end
    btn.MouseButton1Click:Connect(function()
        if _openDrop and _openDrop~=closeList then pcall(_openDrop) end
        if isOpen then closeList();return end;isOpen=true;_openDrop=closeList
        local abPos=btn.AbsolutePosition;local abSz=btn.AbsoluteSize;local sgPos=Vector2.zero
        local itemH=22;local listH=math.min(#opts,7)*itemH+2
        listFrame=Fr({Size=UDim2.new(0,abSz.X,0,listH),Position=UDim2.new(0,abPos.X-sgPos.X,0,abPos.Y-sgPos.Y+abSz.Y+2),BackgroundColor3=Color3.fromRGB(26,26,26),ZIndex=100,Parent=SG})
        crn(2,listFrame);stk(1,Color3.fromRGB(65,65,65),listFrame)
        local sc=Instance.new("ScrollingFrame");sc.Size=UDim2.new(1,0,1,0);sc.BackgroundTransparency=1;sc.BorderSizePixel=0;sc.ScrollBarThickness=3;sc.ScrollBarImageColor3=ACCENT;sc.AutomaticCanvasSize=Enum.AutomaticSize.Y;sc.CanvasSize=UDim2.new(0,0,0,0);sc.ZIndex=100;sc.Parent=listFrame
        Instance.new("UIListLayout").Parent=sc
        for _,opt in ipairs(opts) do
            local isSelected=(opt==sel)
            local ob=Bt({Size=UDim2.new(1,0,0,itemH),BackgroundColor3=isSelected and Color3.fromRGB(38,38,42) or Color3.fromRGB(26,26,26),Text=opt,Font=Enum.Font.Gotham,TextSize=12,TextColor3=isSelected and ACCENT or Color3.fromRGB(210,210,210),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=101,Parent=sc})
            pd(0,0,9,0,ob);ob.MouseEnter:Connect(function() if opt~=sel then ob.BackgroundColor3=Color3.fromRGB(36,36,40) end end);ob.MouseLeave:Connect(function() ob.BackgroundColor3=isSelected and Color3.fromRGB(38,38,42) or Color3.fromRGB(26,26,26) end)
            ob.MouseButton1Click:Connect(function() setSelection(opt,true);closeList() end)
        end
        task.spawn(function()
            task.wait(0.1);local conn2;conn2=_bargasConnect(UserInputService.InputBegan,function(i,gp)
                if gp then return end
                if i.UserInputType==Enum.UserInputType.MouseButton1 then
                    if listFrame and listFrame.Parent then
                        local mp=UserInputService:GetMouseLocation();local lp2=listFrame.AbsolutePosition;local ls2=listFrame.AbsoluteSize
                        local inside=mp.X>=lp2.X and mp.X<=lp2.X+ls2.X and mp.Y>=lp2.Y and mp.Y<=lp2.Y+ls2.Y
                        if not inside then closeList();conn2:Disconnect() end
                    else conn2:Disconnect() end
                end
            end)
        end)
    end);registerConfigControl(cfgKeyProp,function(v) setSelection(v,true) end);return cont
end

local function mkBtn(parent,txt,onClick)
    local b=Bt({Size=UDim2.new(1,0,0,23),BackgroundColor3=BBKG,Text=txt,Font=Enum.Font.GothamSemibold,TextSize=12,TextColor3=Color3.fromRGB(222,222,222),Parent=parent})
    watchBBKG(b,"BackgroundColor3");crn(7,b);local sk=stk(1,BBDR,b);watchBBDR(sk,"Color")
    b.MouseEnter:Connect(function() TweenService:Create(b,TweenInfo.new(0.1),{BackgroundColor3=BG3,TextColor3=TWHT}):Play();sk.Color=ACCENT end)
    b.MouseLeave:Connect(function() TweenService:Create(b,TweenInfo.new(0.1),{BackgroundColor3=BBKG,TextColor3=Color3.fromRGB(222,222,222)}):Play();sk.Color=BBDR end)
    b.MouseButton1Click:Connect(onClick);return b
end
local function mkDiv(p) return Fr({Size=UDim2.new(1,0,0,1),BackgroundColor3=Color3.fromRGB(46,46,46),Parent=p}) end
local _fovClearAll;local _fovRebuild;local _fovSetVisible;local _fovUpdateSize
local espObjs={};local removeESP
local _playerStatus={}
-- Restore original part properties when disabled, removed or unloaded.
local hitboxOriginal={}
local function restoreHitbox(part)
    local original=hitboxOriginal[part]
    if not original then return end
    hitboxOriginal[part]=nil
    if part.Parent then
        pcall(function()
            part.Size=original.Size
            part.Transparency=original.Transparency
            part.CanCollide=original.CanCollide
        end)
    end
end
local function restoreAllHitboxes()
    for part in pairs(hitboxOriginal) do restoreHitbox(part) end
end
-- MAIN: two columns
 do
    local function column(i)
        local col=Sc(Content,UDim2.new(0.5,-8,1,0),UDim2.new(i*0.5,4,0,0));vl(10,col);pd(2,8,1,5,col);return col
    end
    local A,E=column(0),column(1)
    local _,bAim=makeBox(A,"Aimbot")
    mkToggle(bAim,"Enable",false,nil,function(v) CFG.aimbotEnabled=v end,"aimbotEnabled")
    mkToggle(bAim,"Team Check",false,nil,function(v) CFG.aimbotTeam=v;CFG.aimbotTeamCheck=v end,"aimbotTeam")
    mkToggle(bAim,"Wall Check",false,nil,function(v) CFG.aimbotWall=v end,"aimbotWall")
    mkDrop(bAim,"Aim Part",{"Head","HumanoidRootPart","Torso"},"Head",function(v) CFG.aimbotPart=v end,"aimbotPart")
    mkSlider(bAim,"Distance",0,5000,CFG.aimbotDist,1,function(v) CFG.aimbotDist=v end,"aimbotDist")
    local _,bFOV=makeBox(A,"FOV")
    mkToggle(bFOV,"Enable",false,nil,function(v) CFG.fovEnabled=v;_fovSetVisible(v) end,"fovEnabled")
    mkToggle(bFOV,"Lock (center screen)",false,nil,function(v) CFG.fovLocked=v;if CFG.fovEnabled then _fovRebuild() end end,"fovLocked")
    mkDrop(bFOV,"FOV Type",{"FOV1","FOV2","FOV3"},"FOV1",function(v) local map={["FOV1"]="FOV 1",["FOV2"]="FOV 2",["FOV3"]="FOV 3"};CFG.fovType=map[v] or "FOV 1";if CFG.fovEnabled then _fovRebuild() end end,"fovType")
    mkDrop(bFOV,"Hold Key",{"RMB","LMB","MMB"},"RMB",function(v) CFG.fovKey=v end,"fovKey")
    mkSlider(bFOV,"Speed",0,100,CFG.fovRotateSpeed,1,function(v) CFG.fovRotateSpeed=v;ROTATE_SPEED=v end,"fovRotateSpeed")
    mkSlider(bFOV,"Size",20,600,150,1,function(v) CFG.fovSize=v;_fovUpdateSize(v) end,"fovSize")
    local _,bESP=makeBox(E,"ESP")
    mkToggle(bESP,"Enable",false,nil,function(v) CFG.espEnabled=v end,"espEnabled")
    mkToggle(bESP,"Team Check",false,nil,function(v) CFG.espTeam=v end,"espTeam")
    mkSlider(bESP,"Render Distance",0,10000,CFG.espDist,1,function(v) CFG.espDist=v end,"espDist")
    mkToggle(bESP,"Outline",false,nil,function(v) CFG.boxEnabled=v;if not v then CFG.boxFill=false end end,"boxEnabled")
    mkToggle(bESP,"Fill",false,nil,function(v) CFG.boxFill=v end,"boxFill")
    mkToggle(bESP,"Name",false,nil,function(v) CFG.nameEnabled=v end,"nameEnabled")
    mkDrop(bESP,"Name type",{"DisplayName","UserName"},"DisplayName",function(v) CFG.nameType=v end,"nameType")
    mkToggle(bESP,"Health",false,nil,function(v) CFG.hpEnabled=v end,"hpEnabled")
    mkToggle(bESP,"Distance",false,nil,function(v) CFG.distEnabled=v end,"distEnabled")
    local _,bHitbox=makeBox(E,"Hitbox")
    mkToggle(bHitbox,"Enable",false,nil,function(v) CFG.hitboxEnabled=v;if not v then restoreAllHitboxes() end end,"hitboxEnabled")
    mkToggle(bHitbox,"Team Check",false,nil,function(v) CFG.hitboxTeam=v end,"hitboxTeam")
    mkSlider(bHitbox,"Size",2,100,CFG.hitboxSize,1,function(v) CFG.hitboxSize=v end,"hitboxSize")
    mkSlider(bHitbox,"Transparency",0,100,CFG.hitboxTransp,1,function(v) CFG.hitboxTransp=v end,"hitboxTransp")
end

task.spawn(function()
    while SG.Parent do
        if CFG.hitboxEnabled and _keyUnlocked then
            local active={}
            for _,plr in ipairs(Players:GetPlayers()) do
                local sameTeam=CFG.hitboxTeam and lp.Team and plr.Team==lp.Team
                local char=plr.Character
                local part=char and char:FindFirstChild("HumanoidRootPart")
                local hum=char and char:FindFirstChildOfClass("Humanoid")
                if plr~=lp and not sameTeam and part and hum and hum.Health>0 then
                    active[part]=true
                    pcall(function()
                        if not hitboxOriginal[part] then
                            hitboxOriginal[part]={Size=part.Size,Transparency=part.Transparency,CanCollide=part.CanCollide}
                        end
                        local size=math.clamp(CFG.hitboxSize,2,100)
                        part.Size=Vector3.new(size,size,size)
                        part.Transparency=math.clamp(CFG.hitboxTransp/100,0,1)
                        part.CanCollide=false
                    end)
                end
            end
            for part in pairs(hitboxOriginal) do if not active[part] then restoreHitbox(part) end end
        else
            restoreAllHitboxes()
        end
        task.wait(0.15)
    end
    restoreAllHitboxes()
end)

local DISTORT_ENABLED=false;local DISTORT_SPEED=2.2;local DISTORT_AMP=14;ROTATE_SPEED=20
local _fovObjs={};local _fovPolySegs={};local _fovTime=0;local _fovOctRot=0;local _fovNonRot=0;local _fovConn=nil

local function _fovCenter()
    if CFG.fovLocked then return camera.ViewportSize.X/2,camera.ViewportSize.Y/2 end
    local m=UserInputService:GetMouseLocation();return m.X,m.Y
end
local function _fovCol() return Color3.fromRGB(math.floor(ACCENT.R*255),math.floor(ACCENT.G*255),math.floor(ACCENT.B*255)) end
local function _vertexNoise(vertexIndex,t)
    local phase=vertexIndex*2.399;local v=math.sin(t*DISTORT_SPEED*0.7+phase)*1.0;v=v+math.sin(t*DISTORT_SPEED*1.3-phase*0.7)*0.5;v=v+math.sin(t*DISTORT_SPEED*2.1+phase*1.4)*0.25;return v/1.75
end
local function _buildPolyLines(count)
    local segs={}
    for i=1,count do
        local ok,ln=pcall(function() return Drawing.new("Line") end)
        if ok and ln then ln.Visible=true;ln.Color=_fovCol();ln.Thickness=1.5;ln.Transparency=1;ln.ZIndex=5;segs[i]=ln end
    end;return segs
end
local function _applyDistortedPolygon(segs,sides,R,rotOff,t,cx,cy)
    local col=_fovCol();local verts={}
    for i=0,sides do
        local idx=(i%sides)+1;local baseDeg=rotOff+(idx-1)*(360/sides);local baseRad=math.rad(baseDeg)
        local amplitude=0;if DISTORT_ENABLED then amplitude=_vertexNoise(idx,t)*DISTORT_AMP end
        local r=R+amplitude;verts[i]=Vector2.new(cx+r*math.sin(baseRad),cy-r*math.cos(baseRad))
    end
    for i=1,sides do local seg=segs[i];if seg then pcall(function() seg.From=verts[i-1];seg.To=verts[i];seg.Color=col end) end end
end

_fovClearAll=function()
    for _,d in ipairs(_fovObjs) do pcall(function() d:Remove() end) end;_fovObjs={}
    for _,d in ipairs(_fovPolySegs) do pcall(function() d:Remove() end) end;_fovPolySegs={}
    if _fovConn then _fovConn:Disconnect();_fovConn=nil end
end
_fovRebuild=function()
    _fovClearAll();if not CFG.fovEnabled then return end;local typ=CFG.fovType or "FOV 1"
    if typ=="FOV 1" then _fovPolySegs=_buildPolyLines(8)
    elseif typ=="FOV 2" then _fovPolySegs=_buildPolyLines(9)
    else
        local ok,c=pcall(function() return Drawing.new("Circle") end)
        if ok and c then c.Visible=true;c.Color=_fovCol();c.Thickness=1.5;c.NumSides=64;c.Radius=CFG.fovSize or 150;c.Filled=false;c.Transparency=1;c.ZIndex=5;table.insert(_fovObjs,c) end
    end
    _fovConn=_bargasConnect(RunService.RenderStepped,function(dt)
        if not CFG.fovEnabled then return end;_fovTime=_fovTime+dt;local sz=CFG.fovSize or 150;local cx,cy=_fovCenter();local curTyp=CFG.fovType or "FOV 1"
        if curTyp=="FOV 1" then _fovOctRot=(_fovOctRot+dt*ROTATE_SPEED)%360;_applyDistortedPolygon(_fovPolySegs,8,sz,_fovOctRot,_fovTime,cx,cy)
        elseif curTyp=="FOV 2" then _fovNonRot=(_fovNonRot+dt*ROTATE_SPEED)%360;_applyDistortedPolygon(_fovPolySegs,9,sz,_fovNonRot,_fovTime,cx,cy)
        else
            local circ=_fovObjs[1];if circ then local pulse=0;if DISTORT_ENABLED then pulse=math.sin(_fovTime*DISTORT_SPEED*0.8)*(DISTORT_AMP*0.3) end;pcall(function() circ.Position=Vector2.new(cx,cy);circ.Radius=sz+pulse;circ.Color=_fovCol() end) end
        end
    end)
end
_fovSetVisible=function(v) if v then _fovRebuild() else _fovClearAll() end end
_fovUpdateSize=function(sz) CFG.fovSize=sz;if CFG.fovEnabled then _fovRebuild() end end
onAccentChange(function()
    if not CFG.fovEnabled then return end;local col=_fovCol()
    for _,d in ipairs(_fovObjs) do pcall(function() d.Color=col end) end
    for _,d in ipairs(_fovPolySegs) do pcall(function() d.Color=col end) end
end)

-- ESP
removeESP=function(plr)
    local d=espObjs[plr];if not d then return end
    pcall(function() if d.hl and d.hl.Parent then d.hl:Destroy() end end)
    pcall(function() if d.bb and d.bb.Parent then d.bb:Destroy() end end)
    pcall(function() if d.conn then d.conn:Disconnect() end end)
    pcall(function() if d.charConn then d.charConn:Disconnect() end end)
    espObjs[plr]=nil
end
local function createESP(plr)
    if not plr then return end;if plr==lp and not CFG.espSelf then return end;if espObjs[plr] then removeESP(plr) end
    local hl=Instance.new("Highlight");hl.FillColor=ACCENT;hl.OutlineColor=ACCENT;hl.FillTransparency=1;hl.OutlineTransparency=1;hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop;hl.Parent=CoreGui
    local bb=Instance.new("BillboardGui");bb.AlwaysOnTop=true;bb.Size=UDim2.new(0,160,0,76);bb.StudsOffset=Vector3.new(0,3.2,0);bb.Parent=CoreGui
    local nameLbl=Lb({Size=UDim2.new(1,0,0,22),Text=plr.DisplayName,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=TWHT,TextStrokeTransparency=0.35,Visible=false,Parent=bb})
    local hpLbl=Lb({Size=UDim2.new(1,0,0,18),Position=UDim2.new(0,0,0,22),Text="HP: --",Font=Enum.Font.GothamSemibold,TextSize=11,TextColor3=Color3.fromRGB(80,220,100),TextStrokeTransparency=0.4,Visible=false,Parent=bb})
    local distLbl=Lb({Size=UDim2.new(1,0,0,18),Position=UDim2.new(0,0,0,42),Text="0m",Font=Enum.Font.Gotham,TextSize=11,TextColor3=ACCENT,TextStrokeTransparency=0.4,Visible=false,Parent=bb})
    local _lastHRP=nil
    local function _attachToChar(char) if not char then return end;local hrp=char:FindFirstChild("HumanoidRootPart");if hrp then _lastHRP=hrp;pcall(function() hl.Adornee=char end);pcall(function() bb.Adornee=hrp end) end end
    if plr.Character then _attachToChar(plr.Character) end
    local _charConn=_bargasConnect(plr.CharacterAdded,function(char) task.wait(0.1);if not _bargasClosed then _attachToChar(char) end end)
    local conn=_bargasConnect(RunService.RenderStepped,function()
        if not plr then return end;local currentChar=plr.Character
        if currentChar then local hrp=currentChar:FindFirstChild("HumanoidRootPart");if hrp and hrp~=_lastHRP then _lastHRP=hrp;pcall(function() hl.Adornee=currentChar end);pcall(function() bb.Adornee=hrp end) end end
        local refHRP=(_lastHRP and _lastHRP.Parent) and _lastHRP or (currentChar and currentChar:FindFirstChild("HumanoidRootPart"))
        local camPos=camera.CFrame.Position;local dist=refHRP and (refHRP.Position-camPos).Magnitude or math.huge
        local maxDist=CFG.espDist;local inRange=CFG.espEnabled and (maxDist>=10000 or dist<=maxDist)
        local _st=_playerStatus and _playerStatus[plr] or "None"
        local _espCol=Color3.fromHSV((os.clock()/5)%1,0.85,1)
        if hl and hl.Parent then hl.OutlineColor=_espCol;hl.FillColor=_espCol;hl.OutlineTransparency=(inRange and CFG.boxEnabled) and 0 or 1;hl.FillTransparency=(inRange and CFG.boxEnabled and CFG.boxFill) and 0.5 or 1 end
        if nameLbl and nameLbl.Parent then nameLbl.Visible=inRange and CFG.nameEnabled;nameLbl.TextColor3=_espCol;if CFG.nameEnabled then nameLbl.Text=CFG.nameType=="UserName" and ("@"..plr.Name) or plr.DisplayName end end
        if hpLbl and hpLbl.Parent then
            hpLbl.Visible=inRange and CFG.hpEnabled
            if CFG.hpEnabled then
                local hum3=currentChar and currentChar:FindFirstChildOfClass("Humanoid")
                if hum3 then local hp=math.floor(hum3.Health);local mhp=math.max(math.floor(hum3.MaxHealth),1);local pct=math.floor((hp/mhp)*100);hpLbl.Text=pct.."%";if hp<=0 then hpLbl.TextColor3=Color3.fromRGB(40,40,40) elseif pct>=50 then hpLbl.TextColor3=Color3.fromRGB(80,220,100) elseif pct>=30 then hpLbl.TextColor3=Color3.fromRGB(220,200,60) else hpLbl.TextColor3=Color3.fromRGB(220,70,70) end
                else hpLbl.Text="☠";hpLbl.TextColor3=Color3.fromRGB(160,50,50) end
            end
        end
        if distLbl and distLbl.Parent then distLbl.Visible=inRange and CFG.distEnabled;distLbl.TextColor3=_espCol;if CFG.distEnabled and refHRP then distLbl.Text=math.floor(dist).."m" end end
    end)
    espObjs[plr]={hl=hl,bb=bb,conn=conn,charConn=_charConn}
end

task.spawn(function()
    while not _bargasClosed and task.wait(1) do
        if _bargasClosed or not SG.Parent then for plr in pairs(espObjs) do pcall(function() removeESP(plr) end) end;espObjs={};break end
        if CFG.espEnabled then
            for _,plr in ipairs(Players:GetPlayers()) do
                local isSelf=plr==lp
                if isSelf then if CFG.espSelf then if not espObjs[plr] then createESP(plr) end else if espObjs[plr] then removeESP(plr) end end
                else local same=CFG.espTeam and plr.Team and lp.Team and plr.Team==lp.Team;if not same then if not espObjs[plr] then createESP(plr) end else removeESP(plr) end end
            end
        else for plr in pairs(espObjs) do removeESP(plr) end end
    end
end)
_bargasConnect(Players.PlayerRemoving,removeESP)

-- AIMBOT
local _aimHolding=false;local _aimLocked=nil;local _aimHeadOff=Vector3.new(0,0.2,0)
local function _aimValid(part) if not part or not part.Parent then return false end;local hum=part.Parent:FindFirstChildOfClass("Humanoid");return hum and hum.Health>0 end
local function _aimHasLOS(targetPart)
    if not CFG.aimbotWall then return true end
    local origin=camera.CFrame.Position;local targetPos=targetPart.Position+_aimHeadOff;local dir=targetPos-origin;local dist=dir.Magnitude
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
    local exclude={};if lp.Character then table.insert(exclude,lp.Character) end;if targetPart.Parent then table.insert(exclude,targetPart.Parent) end
    params.FilterDescendantsInstances=exclude;local result=workspace:Raycast(origin,dir.Unit*dist,params);return result==nil
end
local function _aimIsRival(plr) if CFG.aimbotTeamCheck then if lp.Team and plr.Team and lp.Team==plr.Team then return false end end;return true end
local function _aimPredictPos(part)
    local basePos=part.Position+_aimHeadOff;if not CFG.prEnabled then return basePos end
    local vel=Vector3.zero;local hrp=part.Parent and part.Parent:FindFirstChild("HumanoidRootPart");if hrp then local ok,v=pcall(function() return hrp.AssemblyLinearVelocity end);if ok and v then vel=v end end
    local tX=(CFG.prX/10)*0.18;local tY=(CFG.prY/10)*0.18;return basePos+Vector3.new(vel.X*tX,vel.Y*tY,vel.Z*tX)
end
local function _aimFind()
    local best,bestDist=nil,math.huge;local cx,cy
    if CFG.fovEnabled and CFG.fovLocked then cx=camera.ViewportSize.X/2;cy=camera.ViewportSize.Y/2
    else local ms=UserInputService:GetMouseLocation();cx=ms.X;cy=ms.Y end
    local sc=Vector2.new(cx,cy)
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr~=lp and plr.Character and _aimIsRival(plr) then
            local partName=CFG.aimbotPart or "Head";local part=plr.Character:FindFirstChild(partName) or plr.Character:FindFirstChild("HumanoidRootPart");local hum=plr.Character:FindFirstChildOfClass("Humanoid")
            if part and hum and hum.Health>0 then
                local dist3D=(part.Position-camera.CFrame.Position).Magnitude
                if dist3D<=CFG.aimbotDist then
                    local sp,onScreen=camera:WorldToViewportPoint(part.Position+_aimHeadOff)
                    if onScreen and sp.Z>0 then
                        local d2=(Vector2.new(sp.X,sp.Y)-sc).Magnitude;local fovR=CFG.fovEnabled and (CFG.fovSize or 150) or math.huge
                        if d2<=fovR and d2<bestDist and _aimHasLOS(part) then bestDist=d2;best=part end
                    end
                end
            end
        end
    end;return best
end
local function _aimApplySmooth(targetPos)
    local camPos=camera.CFrame.Position;if not CFG.smEnabled then camera.CFrame=CFrame.new(camPos,camPos+(targetPos-camPos).Unit);return end
    local sens=math.clamp((CFG.smSens or 5)/10,0.1,1.0);local rawX=math.clamp((CFG.smX or 5)/10,0,1);local rawY=math.clamp((CFG.smY or 5)/10,0,1)
    local alphaX=(0.95-rawX*0.91)*sens;local alphaY=(0.95-rawY*0.91)*sens;local curLook=camera.CFrame.LookVector;local wantLook=(targetPos-camPos).Unit
    local smoothLook=Vector3.new(curLook.X+(wantLook.X-curLook.X)*alphaX,curLook.Y+(wantLook.Y-curLook.Y)*alphaY,curLook.Z+(wantLook.Z-curLook.Z)*alphaX)
    if smoothLook.Magnitude>0.001 then camera.CFrame=CFrame.new(camPos,camPos+smoothLook.Unit) end
end
_bargasConnect(UserInputService.InputBegan,function(inp,gp)
    if gp then return end;if not CFG.aimbotEnabled then return end
    local hk=CFG.fovKey or "RMB";local fired=(hk=="RMB" and inp.UserInputType==Enum.UserInputType.MouseButton2) or (hk=="LMB" and inp.UserInputType==Enum.UserInputType.MouseButton1) or (hk=="MMB" and inp.UserInputType==Enum.UserInputType.MouseButton3)
    if not fired then return end;_aimHolding=true;_aimLocked=_aimFind()
end)
_bargasConnect(UserInputService.InputEnded,function(inp)
    if not CFG.aimbotEnabled then _aimHolding=false;_aimLocked=nil;return end
    local hk=CFG.fovKey or "RMB";local released=(hk=="RMB" and inp.UserInputType==Enum.UserInputType.MouseButton2) or (hk=="LMB" and inp.UserInputType==Enum.UserInputType.MouseButton1) or (hk=="MMB" and inp.UserInputType==Enum.UserInputType.MouseButton3)
    if not released then return end;_aimHolding=false;_aimLocked=nil
end)
_bargasConnect(RunService.RenderStepped,function()
    if not CFG.aimbotEnabled or not _aimHolding then return end
    if _aimLocked then if not _aimValid(_aimLocked) or not _aimHasLOS(_aimLocked) then _aimLocked=_aimFind() end
    else _aimLocked=_aimFind() end
    if not(_aimLocked and _aimValid(_aimLocked)) then return end;_aimApplySmooth(_aimPredictPos(_aimLocked))
end)

local function _bargasDisable()
    CFG.hitboxEnabled=false;restoreAllHitboxes()
    CFG.aimbotEnabled=false;CFG.espEnabled=false;CFG.fovEnabled=false
    _aimHolding=false;_aimLocked=nil
    _fovClearAll()
    for plr in pairs(espObjs) do removeESP(plr) end
    syncConfigUI({aimbotEnabled=false,espEnabled=false,fovEnabled=false,hitboxEnabled=false})
    hidePanel()
end

-- The reset screen can disable features without unloading the interface.
getgenv().KryptoDisableFn=_bargasDisable
local function _bargasShutdown()
    if _bargasClosed then return end
    _bargasClosed=true
    _keyUnlocked=false
    CFG.snowflakes=false
    pcall(_bargasDisable)
    for connection in pairs(_bargasConnections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(_bargasConnections)
    pcall(removeBlur);pcall(removeDark)
    if _openDrop then pcall(_openDrop) end
    if _keyOverlay then pcall(function() _keyOverlay:Destroy() end);_keyOverlay=nil end
    for _,gui in ipairs(CoreGui:GetChildren()) do
        if gui:IsA("ScreenGui") and (gui.Name=="KryptoHub" or gui.Name=="KryptoGlow" or gui.Name=="KryptoSnow" or gui.Name=="KryptoNotif" or gui.Name=="KryptoDarkBG" or gui.Name=="KryptoKeyOverlay") then
            pcall(function() gui:Destroy() end)
        end
    end
    if _G._KryptoSG==SG then _G._KryptoSG=nil end
    _G["_KryptoResetFn_"..lp.Name]=nil
    local env=getgenv()
    if env.KryptoEjectFn==_bargasShutdown then
        env.KryptoEjectFn=nil;env.KryptoDisableFn=nil;env.KryptoAdminBridge=nil
    end
    print("[Bargas Hub] Closed. Execute again to reopen.")
end
getgenv().KryptoEjectFn=_bargasShutdown

-- CONFIGURAÇÕES: perfis locais, sem envio pela rede.
do
    local defaults=collectState()
    local keys={"aimbotEnabled","aimbotTeam","aimbotWall","aimbotPart","aimbotDist","fovEnabled","fovLocked","fovType","fovKey","fovSize","fovRotateSpeed","espEnabled","espTeam","espDist","boxEnabled","boxFill","nameEnabled","nameType","hpEnabled","distEnabled","hitboxEnabled","hitboxTeam","hitboxSize","hitboxTransp"}
    local allowed={aimbotPart={"Head","HumanoidRootPart","Torso"},fovType={"FOV 1","FOV 2","FOV 3"},fovKey={"RMB","LMB","MMB"},nameType={"DisplayName","UserName"}}
    local function snapshot()
        local out={};for _,k in ipairs(keys) do out[k]=CFG[k] end;return out
    end
    local function restore(profile)
        if type(profile)~="table" then return false end
        local clean={}
        for _,k in ipairs(keys) do
            local v=profile[k];local d=defaults[k]
            if type(v)~=type(d) or (allowed[k] and not table.find(allowed[k],v)) then v=d end
            clean[k]=v
        end
        _aimHolding=false;_aimLocked=nil
        CFG.hitboxEnabled=false;restoreAllHitboxes()
        -- Apply the master switches last, after the visual options are restored.
        CFG.aimbotEnabled=false;CFG.espEnabled=false;CFG.fovEnabled=false
        for _,k in ipairs(keys) do
            if k~="aimbotEnabled" and k~="espEnabled" and k~="fovEnabled" and k~="hitboxEnabled" then syncConfigUI({[k]=clean[k]}) end
        end
        syncConfigUI({fovEnabled=clean.fovEnabled,espEnabled=clean.espEnabled,aimbotEnabled=clean.aimbotEnabled,hitboxEnabled=clean.hitboxEnabled})
        return true
    end
    local pane=Sc(Settings,UDim2.new(1,-8,1,0));vl(10,pane);pd(4,12,4,8,pane)
    local _,body=makeBox(pane,"Perfis de configuração")
    local function label(parent,txt,height)
        return Lb({Size=UDim2.new(1,0,0,height or 20),Text=txt,Font=Enum.Font.Gotham,TextSize=12,TextColor3=TDIM,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,Parent=parent})
    end
    label(body,"Salve suas preferências de Aimbot, FOV, ESP e Hitbox em perfis locais.",30)
    local name=Instance.new("TextBox");name.Size=UDim2.new(1,0,0,36);name.BackgroundColor3=BG3;name.TextColor3=TWHT;name.PlaceholderColor3=TDIM;name.Font=Enum.Font.Gotham;name.TextSize=13;name.ClearTextOnFocus=false;name.PlaceholderText="Nome do perfil (ex.: Principal)";name.Text=getRememberedConfig();name.Parent=body;crn(8,name);pd(0,0,10,10,name)
    local status=label(body,"Selecione ou digite um perfil.",28)
    local function message(txt,ok) status.Text=txt;status.TextColor3=ok and Color3.fromRGB(100,220,160) or Color3.fromRGB(242,155,155) end
    local function profileName()
        local n=name.Text:match("^%s*(.-)%s*$")
        if #n<1 or #n>40 or not n:match("^[%w _%-]+$") then message("Use 1–40 caracteres: letras, números, espaço, _ ou -.",false);return nil end
        return n
    end
    local _,list=makeBox(pane,"Perfis salvos")
    local function refresh()
        for _,child in ipairs(list:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
        local names={};for n,v in pairs(dbRead(CFf)) do if type(n)=="string" and type(v)=="table" then table.insert(names,n) end end;table.sort(names)
        if #names==0 then label(list,"Nenhum perfil salvo.") end
        for _,n in ipairs(names) do mkBtn(list,n,function() name.Text=n;message("Perfil selecionado: "..n,true) end) end
    end
    mkBtn(body,"Salvar / atualizar perfil",function()
        local n=profileName();if not n then return end
        local db=dbRead(CFf);db[n]=snapshot()
        if dbWrite(CFf,db) then rememberConfig(n);refresh();message("Perfil salvo: "..n,true) else message("Não foi possível gravar o perfil.",false) end
    end)
    mkBtn(body,"Carregar perfil",function()
        local n=profileName();if not n then return end
        if restore(dbRead(CFf)[n]) then rememberConfig(n);message("Perfil carregado: "..n,true) else message("Perfil não encontrado.",false) end
    end)
    local pendingDelete=nil
    mkBtn(body,"Excluir perfil (clique duas vezes)",function()
        local n=profileName();if not n then return end
        local db=dbRead(CFf);if not db[n] then message("Perfil não encontrado.",false);return end
        if pendingDelete~=n then pendingDelete=n;message("Clique novamente para excluir "..n,false);task.delay(4,function() if pendingDelete==n then pendingDelete=nil end end);return end
        pendingDelete=nil;db[n]=nil
        if dbWrite(CFf,db) then if getRememberedConfig()==n then rememberConfig("") end;name.Text="";refresh();message("Perfil excluído.",true) else message("Não foi possível excluir.",false) end
    end)
    mkBtn(body,"Restaurar padrões",function() restore(defaults);message("Padrões restaurados (sem alterar os perfis salvos).",true) end)
    refresh()
    local _,exitBody=makeBox(pane,"Encerrar Hub")
    label(exitBody,"Fecha o script sem excluir seus perfis salvos.",28)
    mkBtn(exitBody,"Fechar script (Unload)",_bargasShutdown)
end

-- KEYBINDS
_bargasConnect(UserInputService.InputBegan,function(inp,gp)
    if gp or not SG.Parent or UserInputService:GetFocusedTextBox() then return end;if inp.UserInputType~=Enum.UserInputType.Keyboard then return end;if _capturingKey then return end
    if inp.KeyCode==CFG.menuKey or inp.KeyCode==Enum.KeyCode.RightShift then togglePanel();return end
    local keyName=inp.KeyCode.Name;local bind=_keyBindings[keyName];if bind and bind.isEnabled and bind.isEnabled() then pcall(bind.fn) end
end)

-- STARTUP: fresh feature state, no automatic restoration of older profiles.
task.defer(function()
    if _bargasClosed then return end
    applyThemeGlobal("Default")
    if CFG.snowflakes then spawnSnow() end
    showPanel()
end)
print("[Bargas Hub - Christmas Edition] Loaded")
