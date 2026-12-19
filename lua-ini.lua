--[[
Copyright 2026 rock3tsprocket

Redistribution and use in source and binary forms, with or without modification,
are permitted provided that the following conditions are met:

1. Redistributions of source code must retain the above copyright notice, this
list of conditions and the following disclaimer.

2. Redistributions in binary form must reproduce the above copyright notice,
this list of conditions and the following disclaimer in the documentation
and/or other materials provided with the distribution.

3. Neither the name of the copyright holder nor the names of its contributors
may be used to endorse or promote products derived from this software without
specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR
ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON
ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
]]

if lua_ini then return end

lua_ini = {}
function lua_ini.read_ini(filename)
    if not filename then
        return fail, "Filename not specified", 1
    end

    local fobj = assert(io.open(filename, "r"))
    local ini = { assert(fobj:read("L")) }
    local length = #ini-1
    while ini[length+1] do
        ini[#ini+1] = fobj:read("L")
        length = length+1
    end
    fobj:close()
    fobj = nil

    -- Little internal function to strip spaces and tabs from a string
    local function strip(str)
        -- Strip the beginning of the string
        while str:sub(1, 1) == " " or str:sub(1, 1) == "\t" do
            str = str:sub(2)
        end
        -- Strip the end of the string
        while str:sub(#str) == " " or str:sub(#str) == "\t" do
            str = str:sub(1, #str-1)
        end

        return str
    end

    local result = {}
    local section_name = ""
    local key = ""
    local value = ""
    local is_value = false
    for line=1,length do
        for char=1,#ini[line] do
            -- Strip tabs and spaces out of the current line 
            ini[line] = strip(ini[line])

            -- Convenience
            character = ini[line]:sub(char, char)

            -- Ignore empty lines and comments at the beginning of a line
            if ini[line]:sub(1, 1) == ';' or ini[line] == "\n" then
                goto continue_line
            end

            -- Get section name
            if is_section_name then
                if character ~= ']' then
                    section_name = section_name..character
                    goto continue_char
                end
                if character == ']' then
                    is_section_name = false
                    result[section_name] = {}
                    goto continue_line
                end
                if character == '\n' then
                    return fail, "Section identifier at line "..line.." not terminated with ']'", 2
                end
            end

            if character == '[' then
                section_name = ""
                is_section_name = true
                goto continue_char
            end

            -- Got key (hopefully), now get value
            if character == '=' then
                if key == "" then
                    return fail, "No name specified for the key at line "..line, 3
                end
                is_value = true
                key = key:sub(1, #key-1)
            end


            if not is_value then
                -- Get key name
                key = key..character
            else
                -- Get value
                value = value..character
            end

            -- Got key *and* value (hopefully)
            if character == '\n' or character == ';' then
                value = strip(value:sub(3, #value-1))
                if value:sub(1, 1) == '"' and value:sub(#value) == '"' then
                    value = value:sub(2, #value-1)
                elseif (value:sub(1, 1) == '"' and value:sub(#value) ~= '"') or
                       (value:sub(1, 1) ~= '"' and value:sub(#value) == '"') then
                    return fail, "Value of key '"..key.."' has unbalanced quotation marks", 4
                end

                if not is_value then
                    return fail, "Key '"..key.."' at line '"..line.."' not defined", 5
                elseif section_name == "" then
                    result[key] = value
                else
                    result[section_name][key] = value
                end
                key, value = "", ""
                is_value = false
                goto continue_line
            end

            ::continue_char::
        end
        ::continue_line::
    end

    return result
end

return lua_ini
