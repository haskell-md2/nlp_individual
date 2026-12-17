while true do
    local line = io.read("L")
    if not line then
        break
    end
    io.write(line:upper())
end