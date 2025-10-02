vim.cmd('set nu rnu')

vim.cmd('colorscheme desert')

vim.cmd('syntax enable')

vim.cmd('command! E Explore')

vim.cmd('set cursorline')

vim.o.wrap = false

vim.filetype.add({
	extension = {
		glsl = "gdshader", 
	},
})

vim.api.nvim_create_autocmd("BufNewFile", {
	pattern = "*.glsl",
	callback = function()
		local template = "C:/Users/adnane/AppData/Local/nvim/templates/template.glsl"
		if vim.fn.filereadable(template) == 1 then
			 vim.cmd("0r " .. template)
		end
	end
})

function setbufferexplorerkeymap()

	vim.keymap.set('n', '<enter>', chose, {noremap=true, silent=true})
	vim.keymap.set('n', '<down>', down, {noremap=true, silent=true})
	vim.keymap.set('n', '<up>', up, {noremap=true, silent=true})
	vim.keymap.set('n', '<right>', right, {noremap=true, silent=true})
	vim.keymap.set('n', 'r', renameTag, {noremap=true, silent=true})
end

function delbufferexplorerkeymap()
		vim.keymap.del('n', '<enter>')
		vim.keymap.del('n', '<down>')
		vim.keymap.del('n', '<up>')
		vim.keymap.del('n', '<right>')
		vim.keymap.del('n', 'r')
end


function resizeeq()
	vim.cmd('wincmd = ') 
end

function resizebg()
	vim.cmd('wincmd = ') 
	vim.cmd('vertical resize 180')
end

local session_data = {}

function loadsession()
	local path = " C:\\Users\\adnane\\AppData\\Local\\nvim\\tst.vim "

	if #vim.fn.argv()==0 then
		vim.cmd('source' .. path)
	end
end

function savesession()
	if vim.v.this_session ~= "" then
		vim.cmd('mksession!' .. vim.v.this_session)
		savedatasession()
	end
end

function explore()
	if (vim.bo.filetype == 'netrw') then
		vim.cmd('b#')
	else
		vim.cmd('ls')
		--vim.cmd('Explore')
	end
end

local floating_win = nil
local rename_win = nil
local floating_buffer = -1
local rename_buffer = -1
local main_buffer = vim.api.nvim_get_current_buf()
local namespace_id = vim.api.nvim_create_namespace("MyNameSpace")
local current_line = 0
local bufferSize = 1

local buffuersGroup = {}

vim.api.nvim_set_hl(0, "MyBold", {fg ="#FFFFFF", bg = "#005F5F",bold = true})

function removeextra(_l)
	_l = _l:gsub("^%s*-", "")
	_l = _l:gsub("^-", "")
	--_l = _l:gsub("[%d%s]", "")
	return _l
end

function confirmtag()
	--print(floating_buffer)
	local newline = vim.api.nvim_get_current_line()
	local oldlines = vim.api.nvim_buf_get_lines(floating_buffer, 0, -1, false)

	local newlines = {}

	for i in ipairs(oldlines) do
		--print(oldlines[1])
		if oldlines[i] == oldlines[current_line+1] then
			--print(oldlines[i])
			table.insert(newlines, "     --" .. newline)
		else
			table.insert(newlines, oldlines[i])
		end
	end

	session_data[newline] = session_data[removeextra(oldlines[current_line+1])]
	session_data[removeextra(oldlines[current_line+1])] = nil

	vim.api.nvim_buf_set_lines(floating_buffer, 0, -1, false, newlines)
	vim.api.nvim_win_close(rename_win, true)
	rename_buffer = -1
	rename_win = nil

	vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "i", false)
	vim.keymap.del('i', '<enter>')
end

function setrenametagkeymap()
	--delbufferexplorerkeymap()

	vim.keymap.set('i', '<enter>', confirmtag, {noremap=true, silent=true})

end

function delrenametagkeymap()
end

function window_renameTag(_ln)
	vim.api.nvim_feedkeys("i", "n", true)
	setrenametagkeymap()
	
	local opts = {
	relative = "editor",
	width = 40,
	height = 1,
	row = math.floor(vim.o.lines * 0.3),
	col = math.floor(vim.o.columns * 0.32),
	style = "minimal",
	border = "single",
	}

	rename_buffer = vim.api.nvim_create_buf(false, true) --thats mean not listed for 1 st arg, scrach 2 sd which mean not saved
	--print(" here 1")
	rename_win = vim.api.nvim_open_win(rename_buffer, true, opts)
	--print(" here 2")
	vim.api.nvim_buf_set_lines(rename_buffer, 0, -1, false, {_ln})
end
function renameTag()
	local ln = removeextra(vim.api.nvim_get_current_line())
	if session_data[ln] ~= nil then
		window_renameTag(ln)
	end
end

function open(_ln)
	local buffers = vim.api.nvim_list_bufs()
	local res = ""
	for _, b in ipairs(buffers) do
		local nm = vim.api.nvim_buf_get_name(b)
		if nm ~= ""  and convert(nm) == _ln then
			res = nm
		end
	end
	return res
end

function chose()
	local ln = vim.api.nvim_get_current_line()
	ln = removeextra(ln)
	if session_data[ln] ~= nil then
		return 
	end
	--print(tostring(tonumber(ln:match("^(%d+):"))))
	if floating_win then
		--print("bef" ..floating_buffer)
		close_floatwin()
		vim.cmd('e ' .. open(ln))
		--print(ln)
	end
	--print('tetetet')
end

function down()
	--vim.cmd("normal! j")
	vim.api.nvim_buf_clear_namespace(floating_buffer, namespace_id, 0, -1)
	current_line = current_line + 1
	if current_line == bufferSize then
		current_line = 0
	end
	vim.api.nvim_win_set_cursor(0, {current_line+1, 0})
	vim.api.nvim_buf_add_highlight(floating_buffer, namespace_id, "MyBold", current_line, 0, -1)
end

function up()
	--vim.cmd("normal! k")
	vim.api.nvim_buf_clear_namespace(floating_buffer, namespace_id, 0, -1)
	current_line = current_line - 1
	if current_line == -1 then
		current_line = bufferSize-1
	end
	vim.api.nvim_win_set_cursor(0, {current_line+1, 0})
	vim.api.nvim_buf_add_highlight(floating_buffer, namespace_id, "MyBold", current_line, 0, -1)
end

function foldtag(_key)
	local lines = vim.api.nvim_buf_get_lines(floating_buffer, 0, -1, false)
	local newlines = {}
	for i in ipairs(lines) do
		lines[i] = removeextra(lines[i])
		if session_data[lines[i]] ~= nil then
			table.insert(newlines, "     --" .. lines[i])
		else
			table.insert(newlines, "            --" .. lines[i])
		end
		if _key == lines[i] then
			local nl = ""
			if i < #lines then
				nl = removeextra(lines[i+1])
			end
			if session_data[nl] ~= nil or nl == "" then
				for s in ipairs(session_data[_key]) do
					table.insert(newlines, "            --" .. session_data[_key][s])
					bufferSize = bufferSize + 1
				end
			end
		end
	end

	current_line = current_line + 1
	vim.api.nvim_buf_set_lines(floating_buffer, 0, -1, false, newlines)
	vim.api.nvim_win_set_cursor(0, {current_line+1, 0})
	vim.api.nvim_buf_add_highlight(floating_buffer, namespace_id, "MyBold", current_line, 0, -1)
end

--function unfoldtag()

function right()
	local ln = removeextra(vim.api.nvim_get_current_line())
	if session_data[ln] ~= nil then
		foldtag(ln)
	end
	--print(ln .. "$")
end

function convert(_s)
	return _s:match(".*\\(.*)")
end

function getvalidebuffers()
	local buffers = vim.api.nvim_list_bufs()
	local myarr = {}
	for _, b in ipairs(buffers) do
		local nm = vim.api.nvim_buf_get_name(b)
		if nm ~= "" then
			if vim.api.nvim_buf_is_loaded(b) then
				table.insert(myarr, convert(nm))-- .. " is loaded")
			else
				table.insert(myarr, convert(nm))-- .. " is not loaded")
			end
			bufferSize = bufferSize + 1
		end
	end
	return myarr
end

function gettags()
	local tags = {}
	for k,v in pairs(session_data) do
		table.insert(tags, k)
		bufferSize = bufferSize + 1
	end
	--print(bufferSize)
	return tags
end

function printinfloating()
	--local buffers = vim.api.nvim_list_bufs()
	current_line = 0
	bufferSize = 0
	--local myarr = getvalidebuffers()
	local myarr = gettags()
	for  k in ipairs(myarr) do
		myarr[k] = "     --" .. myarr[k]-- .. " " .. #myarr[k]
	end
	--for _, b in ipairs(buffers) do
	--	local nm = vim.api.nvim_buf_get_name(b)
	--	if nm ~= "" then
	--		table.insert(myarr, convert(nm))
	--		bufferSize = bufferSize + 1
	--	end
	--end
	--local ln = vim.api.nvim_get_current_line()
	--table.insert(myarr, tostring(tonumber(ln:match("^(%d+):"))))
	--table.insert(myarr, tostring(10))
	vim.api.nvim_buf_set_lines(floating_buffer, 0, -1, false, myarr)
	vim.api.nvim_buf_add_highlight(floating_buffer, namespace_id, "MyBold", current_line, 0, -1)


end

function get_floatwin()
	setbufferexplorerkeymap()
	--old_buffer = vim.api.nvim_get_current_buf()
	local opts = {
      relative = "editor",
      width = 60,
      height = 30,
      row = math.floor(vim.o.lines * 0.3),
      col = math.floor(vim.o.columns * 0.3),
      style = "minimal",
      border = "rounded",
	}
	floating_buffer = vim.api.nvim_create_buf(false, true) --thats mean not listed for 1 st arg, scrach 2 sd which mean not saved
	floating_win = vim.api.nvim_open_win(floating_buffer, true, opts)
	--	vim.cmd('ls')
	--vim.cmd('Explore')
	printinfloating()
end

function close_floatwin()
	local tmp = floating_win
	floating_win = nil
	vim.api.nvim_win_close(tmp, true)
	floating_buffer = -1
	delbufferexplorerkeymap()
end


function texplore()
	if floating_win then
		close_floatwin()
		--checktvoid()
		--print('t from tx')
	else
		get_floatwin()
	end
end

function checkt()
	if vim.bo.filetype == 'netrw' and floating_win then
		vim.cmd('echo "t1"')
	end
	if floating_win then
		--vim.cmd('echo vim.bo.filetype')
		--print(vim.bo.filetype)
		--vim.api.nvim_win_close(floating_win, true)
		--floating_win = nil
		--vim.cmd('edit ' .. vim.fn.expand('<afile>'))
	end
end


function checkt2()
	local cb = vim.api.nvim_get_current_buf()
	if floating_win and vim.api.nvim_buf_get_name(cb) ~= "" then
		local tmp = vim.api.nvim_get_current_buf()
		close_floatwin()
		vim.api.nvim_set_current_buf(tmp)
		--print('fl b')
		--local current_buffer = vim.api.nvim_get_current_buf()
		--print(current_buffer)
	--else
	--	print('at b')

	end
end

function checkt3()
	local bf = vim.api.nvim_get_current_buf()
	local nm = vim.api.nvim_buf_get_name(bf)
	--print(nm)
end

function nextbuffer()
	vim.cmd("bn")
end

function previousbuffer()
	vim.cmd("bp")
end

function beforbuffer()
	vim.cmd("b#")
end

function upmark()
	vim.cmd("normal ['")
end

function downmark()
	vim.cmd("normal ]'")
end

function checktvoid()
	if floating_win and floating_buffer == vim.api.nvim_get_current_buf() and rename_buffer == -1 then
		--print(rename_buffer .. " re")
		--print 
		floating_win = nil
		floating_buffer = -1
		delbufferexplorerkeymap()
	end
end

vim.g.mapleader = " "

--vim.keymap.set('n', '<C-m>', resizeeq, {noremap=true, silent=true})
vim.keymap.set('n', '<C-e>', texplore, {noremap=true, silent=true})
--vim.keymap.set('n', '<C-c>', resizebg, {noremap=true, silent=true})
vim.keymap.set('n', '<Leader>bl', nextbuffer, {noremap=true, silent=true})
vim.keymap.set('n', '<Leader>bb', beforbuffer, {noremap=true, silent=true})
vim.keymap.set('n', '<Leader>bh', previousbuffer, {noremap=true, silent=true})

vim.keymap.set('n', '<Leader>,k', upmark, {noremap=true, silent=true})
vim.keymap.set('n', '<Leader>,j', downmark, {noremap=true, silent=true})

local function file_completion(ArgLead, CmdLine, CmdPos)
    -- Return the list of files in the current directory
    	local tagscmp = {}

	for w in CmdLine:gmatch("%S+") do
		table.insert(tagscmp, w)
	end
    --
    	if #tagscmp == 2 and string.sub(CmdLine, -1) == " " then
		return tags_completion()
	end
	local dir = vim.fn.fnamemodify(ArgLead, ":h")
	if dir == "" then dir = "." end
	--dir = vim.fn.getcwd()
	local files = vim.fn.globpath(dir, '*', 0, 1)  -- Get files in the current directory
	
	local myfiles = {}
	for _, f in ipairs(files) do
		if vim.fn.isdirectory(f) == 1 then
			f = f .. "/"
		end
	        table.insert(myfiles, f)
	        --table.insert(myfiles, convert(f))
	end
	
	return myfiles
end

function tags_completion()

	local res = {}

	for k, v in pairs(session_data) do
		table.insert(res, k)
	end

	return res
end

local lastaddbuffername = ""
local lastaddbuffertag = ""

function isthistagnotadded(s)
	--print(#session_data)
	for k,v in pairs(session_data) do
		if k == s then
			return false
		end
	end
	return true
end


function editwithid(ops)
	local args = vim.split(ops.args, '%s+')
	if args[1] == "" then 
		return
	end
	if #args > 1 and vim.v.this_session ~= "" then
		--print(lastaddbuffername .. "$")
		local s1, s2 = ops.args:match("([^%s]+)%s+(.+)") 
		lastaddbuffername = convert(s1)
		--print("bef " .. s2)
		if session_data[s2] == nil then
			session_data[s2] = {}
		--print("aft " .. s2)
		end
		lastaddbuffertag = s2
	end
	vim.cmd('edit ' .. args[1])
end


function Test()
	--print(floating_buffer)
end

function getdatafilename(s)
	s = convert(s)
	return s:match("^(.-)%.") .. '.data'
end

function savedatasession()
	local ses = vim.v.this_session
	local filedataname = getdatafilename(ses)

	local ng = ""

	local filedata = io.open(filedataname, "w")
	for key, _ in pairs(session_data) do
		if key == "no_group" then
			ng = key .. " = " .. table.concat(session_data[key], " ")
		else
			filedata:write(key .. " = " .. table.concat(session_data[key], " ") .. "\n")
		end
	end
	
	if ng ~= "" then
		filedata:write(ng)
	end

	filedata:close()
end

function loaddatasession()
	local ses = vim.v.this_session
	if ses ~= "" then
		local bfs = vim.api.nvim_list_bufs()

		for _, cb in ipairs(bfs) do
			if vim.api.nvim_buf_get_name(cb) ~= nil then
				vim.api.nvim_create_autocmd("BufDelete", {
						buffer = cb,
						callback = function(args) bufferdelete(args) end,
						})
			end
		end

		local filedataname = getdatafilename(ses)
		local filedata = io.open(filedataname, "r")
		if filedata then
			for line in filedata:lines() do
				local k = line:match("^(.-)%s*=")
				local vs = line:match("=%s*(.+)") 
				local p = {}
				for word in vs:gmatch("%S+") do
					--op = op .. word .. " " --.. tostring(vim.api.nvim_buf_is_loaded(word)) .. " ; " 
					table.insert(p, word)
				end
				session_data[k] = p
				--op = op .. k .. " " ..  table.concat(p, " ")
			end
			filedata:close()
		else
			session_data["no_group"] = getvalidebuffers()
		end
	else
		print('no session')
	end


	local bf = vim.api.nvim_get_current_buf()
	local marks = vim.fn.getmarklist(bf)
	for i,mark in ipairs(marks) do
		if mark.mark:match("%a") ~= nil then 
			local pos = vim.fn.getpos(mark.mark)
			vim.fn.sign_place(0, "myGroup", "ErrorSign", bf, { lnum = pos[2], priority = 10 })
			print(mark.mark)
		end
	end
end

function addbuffertotag(args)
	if next(session_data) == nil then
		return
	end

	local buf_id = args.buf
	local buf_name = args.file

	if buf_name == nil then return end

	buf_name = convert(buf_name)

	local alrsub = vim.api.nvim_get_autocmds({
		        event = "BufDelete",
			buffer = buf_id,
			})

	--print(#alrsub[1])
	if alrsub[1] == nil then 
		--print("is this ? " .. buf_name)
		vim.api.nvim_create_autocmd("BufDelete", {
		buffer = buf_id, 
		callback = function(args) bufferdelete(args) end, } )
	end

	if buf_name == lastaddbuffername then
		table.insert(session_data[lastaddbuffertag], lastaddbuffername)
		lastaddbuffername = ""
		lastaddbuffertag = ""
	else
		if session_data["no_group"] == nil then
			session_data["no_group"] = {}
		end
		table.insert(session_data["no_group"], buf_name)
	end
end

function bufferdelete(args)
	if vim.v.this_session == "" then
		return
	end

	local buf_id = args.buf

	local bfname = convert(args.file)
	if bfname == nil then bfname = args.file end
	for k,v in pairs(session_data) do
		for i,bf in ipairs(v) do
			if bfname == bf then
				table.remove(v, i)
				if next(v) == nil then
					session_data[k] = nil
				end
				return
			end

		end
	end
end

function sessionmake()
	if next(session_data) == nil then
		session_data["no_group"] = getvalidebuffers()
	end
end

function MappingTest()
	local varreg = vim.fn.nr2char(vim.fn.getchar())
	local valreg = vim.fn.nr2char(vim.fn.getchar())
	S_some_line_many_values(varreg, valreg)
end

function YankToRegsNM()
	local rg = vim.fn.nr2char(vim.fn.getchar())

	if rg == '-' then
		rg = vim.fn.nr2char(vim.fn.getchar())
		vim.fn.setreg(rg, "")
		return 
	end

	local wrds = ""
	local bs = ""
	if rg == '+' then
		rg = vim.fn.nr2char(vim.fn.getchar())
		if rg == '+' then
			rg = vim.fn.nr2char(vim.fn.getchar())
			bs = "\n"
		end
		wrds = vim.fn.getreg(rg) .. bs
	end

	local cl = vim.fn.getreg('"')


	for w in string.gmatch(cl, "[^ ,;\n]+") do
		wrds = wrds .. w .. " "
	end

	vim.fn.setreg(rg, wrds)

end

function YankToRegsVM()
	--vim.cmd("normal! gv")
	local rg = vim.fn.nr2char(vim.fn.getchar())
	local regbl = ""
	if rg == '+' then
		rg = vim.fn.nr2char(vim.fn.getchar())
		regbl = vim.fn.getreg(rg) 
	end
	local csrow, cscol = vim.fn.getpos('v')[2], vim.fn.getpos('v')[3]
	local cerow, cecol = vim.fn.getpos('.')[2], vim.fn.getpos('.')[3]
	local sl = vim.fn.getline(csrow, cerow)
	local md =vim.fn.mode()
	for k, l in ipairs(sl) do
		if md == "v" then
			if k == 1 and k == #sl then
				regbl = sl[1]:sub(cscol, cecol)
			elseif k == 1 then
				regbl = sl[1]:sub(cscol) .. " "
			elseif k == #sl then
				regbl = regbl .. sl[k]:sub(1, cecol) 
			else
				regbl = regbl .. sl[k] .. " "
			end
		elseif md == "V" then
			regbl = regbl .. sl[k] .. " "
		else
			regbl = regbl .. string.sub(sl[k], cscol, cecol) .. " "
		end
	end
	vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", true)
	vim.fn.setreg(rg, regbl)
end

function stringToArray(s)
	local ar = {}
	for w in string.gmatch(s, "%S+") do
		table.insert(ar, w)
	end
	return ar
end

function textToMatrix(txt)
	local lines = {}
	for l in string.gmatch(txt, "[^\n]+") do
		table.insert(lines, l)
	end
	local mt = {}
	for i in ipairs(lines) do
		table.insert(mt, stringToArray(lines[i]))
	end

	return mt
end

function S_some_line_many_values(_varreg, _valreg)
	local orline = string.gsub(vim.fn.getreg('"'), "\n", "")
	local vars = stringToArray(vim.fn.getreg(_varreg))
	local mat = textToMatrix(vim.fn.getreg(_valreg))

	local lines = {}

	for i in ipairs(mat[1]) do
		local lin = orline
		for j in ipairs(vars) do
			local rep = mat[j][i]
			lin = string.gsub(lin, vars[j], rep)
		end
		table.insert(lines, lin)
	end
	vim.api.nvim_put(lines, "l", true, true)
end

local window_reg = -1
local buffer_reg = -1

function ReadFromReg(rg)
	local lines = {}

	for l in string.gmatch(rg, "[^\n]+") do
		table.insert(lines, l)
	end

	return lines
end

function EditReg(rg)
	local lines = vim.api.nvim_buf_get_lines(buffer_reg, 0, -1, false)

	vim.fn.setreg(rg, lines)
	vim.api.nvim_win_close(window_reg, true)
	buffer_reg = -1
	window_reg = -1

	vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "i", false)

	vim.keymap.del('i', '<enter>')
end

function OpenRegister()
	local rgc = vim.fn.nr2char(vim.fn.getchar())

	local rg = vim.fn.getreg(rgc)

	buffer_reg = vim.api.nvim_create_buf(false, true)

	local opts = {
	relative = "editor",
	width = 40,
	height = 10,
	row = math.floor(vim.o.lines * 0.3),
	col = math.floor(vim.o.columns * 0.32),
	style = "minimal",
	border = "single",
	}

	window_reg = vim.api.nvim_open_win(buffer_reg, true, opts)
	vim.api.nvim_buf_set_lines(buffer_reg, 0, -1, false, ReadFromReg(rg))
	
	vim.keymap.set('i', '<enter>', function() EditReg(rgc) end, {noremap=true, silent=true})
	vim.api.nvim_feedkeys("i", "n", true)

end

function SaveGlobalMacros()

	local rgc = vim.fn.nr2char(vim.fn.getchar())
	if rgc == 'a' then
		local my_vars_register = vim.fn.nr2char(vim.fn.getchar())
		vim.fn.setreg(my_vars_register, "")
		local my_register = vim.fn.nr2char(vim.fn.getchar())
		local down_arrow = vim.api.nvim_replace_termcodes('<Down>', true, true, true)
		local my_macro = "ye" .. vim.fn.nr2char(25) .. "+" .. my_vars_register .. down_arrow
		--local my_macro = "ye<80><fc>^DY+a<80>kd"
		
		vim.cmd(string.format([[ let @%s = "%s" ]], my_register, my_macro))
	end
end

function RegenerateTagFile(args)
	local s = vim.v.this_session:gsub("mySession.vim", "tags")
	local f=io.open(s,"r")
	if f~=nil then 
		io.close(f)
		os.execute('ctags --options="C:/Users/adnane/.ctags.d/.ctags" -a ' .. args.file)
	end
end

function GoToBuffer()
	local inp = vim.fn.nr2char(vim.fn.getchar())

	if inp:match("%d") then
		vim.cmd("b".. inp)
	elseif inp == "b" then
		vim.cmd("bp")
	end
end

vim.fn.sign_define("ErrorSign", {
	text = "🔖",
	texthl = "Identifier",
      })

function MakeAll()
	vim.cmd("w")
	vim.cmd("make ")
end

function SaveFile()
	vim.cmd("w")
end

function MakeRun()
	local loc = vim.fn.getcwd()
	vim.fn.jobstart("wt -w 0 -d " .. loc .. " make RUN", { detach = true })
end

function Ctags()
	vim.cmd('!ctags -R .')
end

function PRINT()
	print("T")
end

function CreateProject(ops)
	local args = ops.fargs
	print(args[2])
	--print(args[2])
end

vim.api.nvim_create_user_command('TestCom', function() Test() end, {nargs = '*'})
vim.api.nvim_create_user_command('NewProject', function(ops) CreateProject(ops) end, {nargs = '*'})
vim.keymap.set('i', '<C-t>', Test, {noremap=true, silent=true})
vim.keymap.set('n', '<C-s>', MappingTest, { noremap = true, silent = true })
vim.keymap.set('n', '<C-f>', '<C-]>', { noremap = true, silent = true })
vim.keymap.set('n', '<C-y>', YankToRegsNM, { noremap = true, silent = true })
vim.keymap.set('v', '<C-y>', YankToRegsVM, { noremap = true, silent = true })
vim.keymap.set('n', '<C-m>', OpenRegister, { noremap = true, silent = true })
vim.keymap.set('n', '<C-q>', SaveGlobalMacros, { noremap = true, silent = true })
vim.keymap.set('n', '<C-b>', GoToBuffer, { noremap = true, silent = true })
vim.keymap.set('n', '<C-c>', MakeAll, { noremap = true, silent = true })
vim.keymap.set('n', '<C-r>', MakeRun, { noremap = true, silent = true })
vim.keymap.set('n', '<C-w>', SaveFile, { noremap = true, silent = true })
vim.keymap.set('n', "<Leader>t", Ctags, {noremap=true, silent=true})
vim.api.nvim_create_user_command('Eid', function(ops) editwithid(ops) end, {nargs = '+', complete = file_completion})

vim.api.nvim_create_autocmd("BufAdd", {
	    callback = function(args)
				addbuffertotag(args)
				end,
				})

vim.api.nvim_create_autocmd("BufWritePost", {
	    callback = function(args)
				RegenerateTagFile(args)
				end,
				})

vim.cmd [[
	augroup savesess
	autocmd!
	autocmd VimLeavePre * lua savesession()
	augroup end
	]]

vim.cmd [[
	augroup vimEnter
	autocmd!
	autocmd VimEnter * lua loaddatasession()
	augroup end
	]]

vim.cmd [[
	augroup test2
	autocmd!
	autocmd BufLeave * lua checktvoid()
	augroup end
	]]

	--[[
vim.cmd [[
	augroup bufadd
	autocmd!
	autocmd BufAdd * lua addbuffertotag()
	augroup end
	]]
	--]]
	
vim.cmd [[
	augroup sessionmk
	autocmd!
	autocmd SessionWritePost * lua sessionmake()
	augroup end
	]]

--autocmd BufEnter * lua checkt()
--loadsession()

