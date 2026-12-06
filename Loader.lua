-- The source repository must be publicly readable, or requests will fail.
-- Do not embed private repository credentials in this client script.
local SOURCE_URL = "https://raw.githubusercontent.com/jyu645/fisch/main/WRATH_FISCH.lua"
if type(request) ~= "function" or type(loadstring) ~= "function" then error("WRATH FISCH requires request and loadstring") end
local ok, response = pcall(request, {Url = SOURCE_URL, Method = "GET"})
if not ok or type(response) ~= "table" or response.Success ~= true or response.StatusCode ~= 200 or type(response.Body) ~= "string" then
    error("WRATH FISCH source download failed")
end
local chunk, err = loadstring(response.Body, "WRATH_FISCH")
if not chunk then error("WRATH FISCH compilation failed: " .. tostring(err)) end
return chunk()
