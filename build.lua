local app_name = "basic_saber"
local package_folder = "build\\" .. app_name
local package_folder_name = app_name
local exe_name = app_name .. ".exe"
local lovr_dir = "D:\\dev\\lovr\\"

local function is_excluded( folder_name, list )
	for i = 1, #list do
		if list[ i ]:lower() == folder_name:lower() then
			return true
		end
	end
	return false
end

local lovr_files = {
	"enet.dll",
	"glfw3.dll",
	"http.dll",
	"joltc.dll",
	"luajit.dll",
	"msdfgen.dll",
	"openxr_loader.dll",
	"phonon.dll"
}

local excl_files = {
	".gitattributes",
	".gitignore",
	"build.lua",
	"README.md",
}

local excl_folders = {
	"build",
	"devres",
	".git",
	"extras",
	"levels"
}

-- create build and package folders
os.execute( "cls" )
os.execute( "if exist build rmdir /S /Q build" )
os.execute( "mkdir build" )
os.execute( "mkdir " .. package_folder )

-- create zip to be fused with lovr
local includes = ""
local p = io.popen( 'dir /b /a-d' )
local excl_lookup = {}
for _, f in ipairs( excl_files ) do excl_lookup[ f ] = true end
for file in p:lines() do
	if not excl_lookup[ file ] then includes = includes .. '"' .. file .. '" ' end
end
p:close()

os.execute( string.format( 'tar -a -cf "build\\out.zip" %s', includes ) )

-- create fused exe
os.execute( "copy /b /Y " .. lovr_dir .. "\\lovr.exe+build\\out.zip " .. package_folder .. "\\" .. exe_name )
os.execute( "del build\\out.zip" )

-- get lovr dlls
for i = 1, #lovr_files do
	os.execute( string.format( 'xcopy /Y "%s%s" "%s"', lovr_dir, lovr_files[ i ], package_folder ) )
end

-- do the actual copy
local p = io.popen( 'dir /ad /b' )

for folder in p:lines() do
	if not is_excluded( folder, excl_folders ) then
		local folder_dest = package_folder .. "\\" .. folder
		os.execute( string.format( 'robocopy "%s" "%s" /E /njh /njs', folder, folder_dest ) )
	end
end
p:close()

-- create release archive
-- local date = os.date( "%b_%d_%Y" )
local date = os.date( "%b_%d_%Y-%H_%M_%S" )
local zip_filename = "release_" .. date .. ".zip"
local output_zip_path = "build\\" .. zip_filename

local zip_cmd = string.format( 'tar -a -cf "%s" -C "%s" "%s"', output_zip_path, "build", package_folder_name )
os.execute( zip_cmd )

print( "done..." )
