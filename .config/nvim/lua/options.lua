require "nvchad.options"

local o = vim.o

o.relativenumber = true -- números relativos (útil para 5j, 12k...)
o.scrolloff = 8         -- margen de líneas al hacer scroll
o.sidescrolloff = 8
o.cursorlineopt = "both" -- resalta la línea y el número actual
o.wrap = false
o.ignorecase = true     -- búsquedas sin distinguir mayúsculas...
o.smartcase = true      -- ...salvo que escribas alguna mayúscula
o.confirm = true        -- pregunta si guardar en vez de dar error al salir
