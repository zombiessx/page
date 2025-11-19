--@!strict
-- Carrega a Fluent (interface gráfica)
local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

-- Serviços
repeat task.wait() until game:IsLoaded()
repeat task.wait() until game.Players.LocalPlayer.Character
local ReplicatedStorage = cloneref(game:GetService('ReplicatedStorage'))
local RunService = cloneref(game:GetService('RunService'))
local Players = cloneref(game:GetService('Players'))
local UserInputService = cloneref(game:GetService('UserInputService'))
local LocalPlayer = Players.LocalPlayer

-- Variáveis do script
local enabled = false
local maxDistance = 50  -- Distância máxima para ativar parry (em studs)

-- Função para pegar a bola real
local __TypeOf = {}
function __TypeOf.get_ball()
    for _, ball in workspace.Balls:GetChildren() do
        if ball:GetAttribute('realBall') then
            return ball
        end
    end
end

-- Toggle manual com tecla F (backup)
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F then
        enabled = not enabled
        -- Notificação simples (sem Fluent aqui para ser rápido)
        game.StarterGui:SetCore("SendNotification", {
            Title = "Auto-Parry";
            Text = enabled and "Ligado!" or "Desligado!";
            Duration = 2;
        })
    end
end)

-- Loop principal (só roda se enabled)
RunService.Heartbeat:Connect(function()
    if not enabled then return end
    
    local character = LocalPlayer.Character
    if not character or character.Parent == workspace.Dead then return end
    
    local ball = __TypeOf.get_ball()
    if not ball then return end
    
    if ball:GetAttribute("target") == LocalPlayer.Name then return end
    
    -- Check de distância
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return end
    
    local distance = (ball.Position - humanoidRootPart.Position).Magnitude
    if distance > maxDistance then return end
    
    -- Dispara o remote (só uma vez por frame, mas só se necessário)
    ReplicatedStorage.Remotes.UseContinuityPortal:FireServer()
end)

-- Interface Fluent
local Window = Fluent:CreateWindow({
    Title = "Auto-Parry v2.0 (2025 Edition)",
    TabWidth = 160,
    Size = UDim2.fromOffset(300, 200),
    Acrylic = true,  -- Fundo acrílico (moderno)
    Theme = "Dark",  -- Tema escuro
    MinimizeKey = Enum.KeyCode.Insert  -- Abre/fecha com Insert
})

-- Aba principal
local MainTab = Window:AddTab({ Title = "Parry Settings" })

-- Toggle para enabled
MainTab:AddToggle("EnableAutoParry", {
    Title = "Auto-Parry",
    Default = false,
    Callback = function(value)
        enabled = value
        Fluent:Notify({
            Title = "Auto-Parry";
            Content = value and "Ativado!" or "Desativado!";
            Duration = 3;
        })
    end
})

-- Slider para distância
MainTab:AddSlider("DistanceSlider", {
    Title = "Max Distance (studs)",
    Description = "Só ativa se a bola estiver a <= X studs",
    Default = 50,
    Min = 10,
    Max = 200,
    Rounding = 1,
    Callback = function(value)
        maxDistance = value
    end
})

-- Botão para info
MainTab:AddButton({
    Title = "Toggle com F (Backup)",
    Description = "Pressione F para ligar/desligar rápido",
    Callback = function()
        enabled = not enabled
        Fluent:Notify({
            Title = "Backup Toggle";
            Content = enabled and "Ligado!" or "Desligado!";
            Duration = 2;
        })
    end
})

-- Aba extra (exemplo: créditos)
local CreditsTab = Window:AddTab({ Title = "Credits" })
CreditsTab:AddParagraph({
    Title = "Feito por:",
    Content = "Baseado em scripts comuns de Blade Ball. Interface via Fluent (dawid-scripts). Use com VPN para evitar bans!"
})

-- Inicializa a window
Window:SelectTab(1)  -- Abre na aba 1
Fluent:Notify({
    Title = "GUI Carregada!";
    Content = "Pressione Insert para abrir o menu.";
    Duration = 4;
})