module("luci.controller.cups", package.seeall)

local http = require "luci.http"
local sys = require "luci.sys"
local fs = require "nixio.fs"

function index()
	entry({"admin", "services", "cups"}, template("cups/index"), _("打印机管理"), 60).dependent = false
	entry({"admin", "services", "cups", "api"}, call("api")).leaf = true
end

local function shellquote(value)
	return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local function command_output(command)
	return sys.exec(command .. " 2>&1") or ""
end

local function command_ok(command)
	local code = sys.call(command .. " >/dev/null 2>&1")
	return code == 0
end

local function valid_queue(name)
	return type(name) == "string" and #name >= 1 and #name <= 32 and name:match("^[%w_%-]+$") ~= nil
end

local function usb_devices()
	local result = {}
	for line in command_output("lpinfo -v").gmatch("[^\r\n]+") do
		local uri = line:match("^direct%s+(usb://%S+)")
		if uri then
			result[#result + 1] = { uri = uri, label = line }
		end
	end
	return result
end

local function queues()
	local output = command_output("lpstat -p")
	local uri_output = command_output("lpstat -v")
	local uris = {}
	for name, uri in uri_output:gmatch("device for ([%w_%-]+):%s*(%S+)") do
		uris[name] = uri
	end
	local result = {}
	for line in output:gmatch("[^\r\n]+") do
		local name, state = line:match("^printer%s+([%w_%-]+)%s+(.-)%s*$")
		if name then
			result[#result + 1] = { name = name, state = state, uri = uris[name] or "" }
		end
	end
	return result
end

local function reply(data, status)
	http.status(status or 200, status == 200 and "OK" or "Bad Request")
	http.prepare_content("application/json")
	http.write_json(data)
end

function api()
	local action = http.formvalue("action") or http.getenv("REQUEST_METHOD") and "status" or "status"

	if action == "status" then
		local scheduler = command_output("lpstat -r")
		reply({
			running = scheduler:match("scheduler is running") ~= nil,
			scheduler = scheduler:gsub("%s+$", ""),
			devices = usb_devices(),
			queues = queues(),
			jobs = command_output("lpstat -W not-completed -o"),
			log = command_output("tail -n 80 /var/log/cups/error_log")
		})
		return
	end

	if action == "service" then
		local operation = http.formvalue("operation")
		if operation ~= "start" and operation ~= "stop" and operation ~= "restart" then
			reply({ error = "无效的服务操作" }, 400); return
		end
		local ok = command_ok("/etc/init.d/cupsd " .. operation)
		reply({ ok = ok, message = ok and "CUPS 服务操作成功" or "CUPS 服务操作失败" }, ok and 200 or 500)
		return
	end

	if action == "add" then
		local name = http.formvalue("name") or ""
		local uri = http.formvalue("uri") or ""
		local driver = http.formvalue("driver") or "raw"
		if not valid_queue(name) then
			reply({ error = "队列名称只能包含字母、数字、下划线和连字符，长度 1–32" }, 400); return
		end
		if driver ~= "raw" and driver ~= "hp1010" then
			reply({ error = "不支持的驱动选项" }, 400); return
		end
		local found = false
		for _, device in ipairs(usb_devices()) do
			if device.uri == uri then found = true; break end
		end
		if not found then
			reply({ error = "设备 URI 不在当前 USB 设备列表中，请刷新后重试" }, 400); return
		end
		local command = "lpadmin -p " .. shellquote(name) .. " -E -v " .. shellquote(uri)
		if driver == "hp1010" then
			local ppd = "/usr/share/cups/model/HP-LaserJet_1010-PXL1010.ppd"
			if not fs.access(ppd) then
				reply({ error = "未找到 HP LaserJet 1010 PPD，请检查 hp1010-driver 是否安装" }, 400); return
			end
			command = command .. " -P " .. shellquote(ppd)
		else
			command = command .. " -m raw"
		end
		local output = command_output(command)
		local ok = command_ok("lpstat -p " .. shellquote(name))
		reply({ ok = ok, message = ok and "打印队列已创建" or output }, ok and 200 or 500)
		return
	end

	if action == "queue" then
		local name = http.formvalue("name") or ""
		local operation = http.formvalue("operation") or ""
		if not valid_queue(name) then reply({ error = "无效的队列名称" }, 400); return end
		local commands = {
			enable = "cupsenable",
			disable = "cupsdisable",
			accept = "cupsaccept",
			reject = "cupsreject",
			delete = "lpadmin -x"
		}
		local base = commands[operation]
		if not base then reply({ error = "无效的队列操作" }, 400); return end
		local ok = command_ok(base .. " " .. shellquote(name))
		reply({ ok = ok, message = ok and "操作成功" or "操作失败，请检查队列状态和日志" }, ok and 200 or 500)
		return
	end

	if action == "cancel" then
		local job = http.formvalue("job") or ""
		if #job > 64 or not job:match("^[%w_%-]+$") then
			reply({ error = "无效的打印任务编号" }, 400); return
		end
		local ok = command_ok("cancel " .. shellquote(job))
		reply({ ok = ok, message = ok and "打印任务已取消" or "取消任务失败" }, ok and 200 or 500)
		return
	end

	reply({ error = "未知操作" }, 400)
end
