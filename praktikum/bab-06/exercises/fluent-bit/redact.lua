function redact(tag, timestamp, record)
    local function scrub(value)
        if type(value) == "string" then
            return (value:gsub("CANARY_SECRET_ABC123", "[REDACTED]"))
        end
        return value
    end
    for key, value in pairs(record) do
        record[key] = scrub(value)
    end
    return 1, timestamp, record
end
