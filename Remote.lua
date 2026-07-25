-- RemoteEvent Interceptor & Money Spoofer v2.0
-- ВСТАВЬТЕ В ВАШ ЭКЗЕКЬЮТОР И ЗАПУСТИТЕ В ИГРЕ

local player = game:GetService("Players").LocalPlayer
local replicatedStorage = game:GetService("ReplicatedStorage")
local remoteEvents = {}

-- Функция поиска всех RemoteEvent'ов
local function findAllRemoteEvents(parent)
    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("RemoteEvent") then
            table.insert(remoteEvents, child)
        end
        if child:GetChildren() then
            findAllRemoteEvents(child)
        end
    end
end

-- Сканируем все возможные места хранения RemoteEvent'ов
findAllRemoteEvents(replicatedStorage)
findAllRemoteEvents(game:GetService("ServerStorage"))
findAllRemoteEvents(game:GetService("ReplicatedFirst"))

print("[+] Найдено RemoteEvent'ов: " .. #remoteEvents)

-- Функция, которая перехватывает FireServer
for _, re in ipairs(remoteEvents) do
    local oldFire = re.FireServer
    re.FireServer = function(self, ...)
        local args = {...}
        local modified = false
        
        -- Пытаемся найти и подменить аргументы, похожие на деньги/валюту
        for i, arg in ipairs(args) do
            if type(arg) == "number" and arg > 0 then
                -- Если число подозрительно похоже на цену или количество денег
                -- Заменяем на 999999 или 0 (в зависимости от сценария)
                if arg > 10 and arg < 100000 then
                    args[i] = 0  -- цена становится 0
                    modified = true
                elseif arg > 1000 then
                    args[i] = 999999  -- количество становится максимальным
                    modified = true
                end
            end
            if type(arg) == "string" and string.match(arg, "buy") or string.match(arg, "purchase") then
                -- Если есть ключевое слово покупки, добавляем поддельный аргумент
                table.insert(args, 0)
                modified = true
            end
        end
        
        if modified then
            print("[!] Перехвачен RemoteEvent: " .. re.Name)
            print("[!] Изменённые аргументы: " .. table.concat(args, ", "))
        end
        
        -- Отправляем изменённые аргументы
        return oldFire(self, unpack(args))
    end
end

-- Автоматический спам для теста
print("[+] Запускаю автоматический перебор...")
task.spawn(function()
    while task.wait(5) do
        for _, re in ipairs(remoteEvents) do
            -- Пытаемся отправить пустые запросы или запросы с изменёнными данными
            if string.match(re.Name, "Buy") or string.match(re.Name, "Purchase") or 
               string.match(re.Name, "Shop") or string.match(re.Name, "Upgrade") then
                pcall(function()
                    re:FireServer(999999, "item_" .. math.random(1, 100))
                end)
            end
        end
    end
end)

print("[✅] Скрипт загружен. RemoteEvent'ы перехватываются.")
print("[⚠️] ВНИМАНИЕ: Это работает ТОЛЬКО в играх без серверной валидации.")
print("[⚠️] Если игра защищена — ничего не изменится.")
