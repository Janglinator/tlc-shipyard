-- Preview is read-only even before the yard sells the transmitter.
local C={}
local function line(s)
    s=s:gsub("[\r\n]+"," ")
    local cut=utf8.offset(s,50)
    return cut and s:sub(1,cut-1).."..." or s
end

function C.page(b,v,action,lines,level)
    local W=require("sy_wireless")
    local installed=W.ready(b)
    if installed and action=="apply" then W.toggle(b) end
    local enabled=installed and W.on(b)
    local devices=W.preview(b)
    local count=#devices
    local delta=action=="down" and 1 or action=="up" and -1 or 0
    v.receiver=((v.receiver or 1)-1+delta)%math.max(1,count)+1
    local d=devices[v.receiver]
    local ready=0
    for _,item in ipairs(devices) do
        if not item.reason then ready=ready+1 end
    end
    local state=installed and (enabled and "ON" or "OFF") or "PREVIEW"
    local control=level<6 and "Unlock at yard level 6" or "Install at Ship Engineering / 38"
    if installed then control=enabled and "Turn off   [Set]" or "Turn on   [Set]" end
    if not installed and W.mark(b)==1 then control="Build > Shipyard   /   Wireless power" end
    return table.concat({
        ("TRANSMITTER   %s     %d / %d eligible"):format(state,ready,count),
        (W.mount(b) and "12 m from transmitter" or "12 m from front cabin door").."   /   12 kW shared",
        "80% efficient   /   Battery reserve protected",
        "Onboard power inputs only. Cables take priority.",
        "",
        d and ("Up / Down    Receiver %d of %d"):format(v.receiver,count) or "No onboard receivers",
        d and line(d.label) or "",
        d and line(("%.2f m   /   %s"):format(d.metres,d.reason or "Eligible")) or "",
        enabled and line(W.status(b)) or "",
        control
    },"\n"),count>0 and ready/count or 0
end
return C
