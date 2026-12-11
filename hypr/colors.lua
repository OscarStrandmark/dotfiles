local c = {
    bg       = "282c34",
    surface  = "23272f",
    surface2 = "44474d",
    fg       = "b9c0cb",
    muted    = "8f9aae",
    blue     = "3476ff",
    cyan     = "10b1fe",
    yellow   = "ffcc00",
    red      = "fc2f52",
    green    = "25a45c",
    orange   = "ff936a",
    violet   = "7a82da",
    pink     = "ff78f8",
}

function c.rgba(name, alpha)
    return "rgba(" .. c[name] .. (alpha or "ff") .. ")"
end

return c
