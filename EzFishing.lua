local Players = game:GetService("Players")
local lp = Players.LocalPlayer
local pgui = lp:WaitForChild("PlayerGui")

-- 1. UI Control Panel
local screenGui = Instance.new("ScreenGui", pgui)
screenGui.Name = "DeepInventoryTester"

local main = Instance.new("Frame", screenGui)
main.Size = UDim2.new(0, 250, 0, 150)
main.Position = UDim2.new(0.4, 0, 0.1, 0)
main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
main.Active = true
main.Draggable = true

local status = Instance.new("TextLabel", main)
status.Size = UDim2.new(1, 0, 0, 40)
status.Text = "STEP 1: KLIK EQUIP PADA IKAN ASLI"
status.TextColor3 = Color3.new(1, 1, 0)
status.BackgroundTransparency = 1

local btnDupe = Instance.new("TextButton", main)
btnDupe.Size = UDim2.new(0, 230, 0, 40)
btnDupe.Position = UDim2.new(0, 10, 0, 50)
btnDupe.Text = "STEP 2: DUPLICATE LOGIC"
btnDupe.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
btnDupe.TextColor3 = Color3.new(1, 1, 1)

local lastArgs = nil
local lastRemote = nil
local lastSlot = nil

-- 2. Fungsi Mencari Root Slot
local function getRoot(obj)
    local curr = obj
    while curr and curr.Parent do
        if curr.Parent:IsA("ScrollingFrame") or curr.Parent:FindFirstChildOfClass("UIGridLayout") then return curr end
        curr = curr.Parent
    end
    return nil
end

-- 3. Logic Capture (Menangkap sinyal asli saat kamu klik Equip)
-- Ini diperlukan agar kloningan tahu data apa yang harus dikirim ke server
local mt = getrawmetatable(game)
local old = mt.__namecall
setreadonly(mt, false)

mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    
    if method == "FireServer" and self.Name:lower():match("equip") then
        lastRemote = self
        lastArgs = args
        status.Text = "LOGIC CAPTURED: " .. self.Name
        status.TextColor3 = Color3.new(0, 1, 0)
        btnDupe.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    end
    return old(self, ...)
end)
setreadonly(mt, true)

-- 4. Deteksi Slot Terakhir yang diklik secara visual
for _, v in pairs(pgui:GetDescendants()) do
    if v:IsA("GuiButton") then
        v.MouseButton1Click:Connect(function()
            local r = getRoot(v)
            if r then lastSlot = r end
        end)
    end
end

-- 5. Eksekusi Deep Duplication
btnDupe.MouseButton1Click:Connect(function()
    if lastSlot and lastRemote and lastArgs then
        status.Text = "Deep Cloning 10 Slots..."
        for i = 1, 10 do
            local clone = lastSlot:Clone()
            clone.Parent = lastSlot.Parent
            
            -- Menempelkan fungsi Equip palsu ke tombol di dalam kloningan
            for _, b in pairs(clone:GetDescendants()) do
                if b:IsA("GuiButton") and b.Text:lower():match("equip") then
                    b.MouseButton1Click:Connect(function()
                        print("Testing Anti-Cheat: Mengirim sinyal Equip palsu...")
                        lastRemote:FireServer(unpack(lastArgs))
                    end)
                end
            end
        end
        status.Text = "SUCCESS: CLONES ARE ACTIVE"
    else
        status.Text = "ERROR: CAPTURE DATA DULU!"
    end
end)