local c = {
    bg       = "282c34",
    surface  = "23272f",
    surface2 = "44474d",
    fg       = "b9c0cb",
    muted    = "8f9aae",
    teal     = "1fa8b8",
    sage     = "8fc2b0",
    yellow   = "e8d239",
    red      = "fc2f52",
    green    = "25a45c",
    orange   = "e0873a",
    salmon   = "e0918a",
    pink     = "ff78f8",
    black    = "41444d",
    white    = "e6eaf0",
}

function c.rgba(name, alpha)
    return "rgba(" .. c[name] .. (alpha or "ff") .. ")"
end

return c
