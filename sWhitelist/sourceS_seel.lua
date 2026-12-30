local serialList = {
	["90C51C1151880802E2DFB428D9D430F4"] = "Zsebee",
	["37D9F3191E8989EDB380136C21F6F5A2"] = "Zsoltii",
	["F701F1F27AD6AC8A1D068D1E90E09671"] = "star",
	["9EFCC0199B220C2B48291B70BD984A12"] = "Cryvex",
	["A0DA33168982C2289595497E527B2DF4"] = "Martinez",
}

addEventHandler("onPlayerConnect", root, 
	function(playerNick, playerIP, playerUsername, playerSerial)
		if serialList[playerSerial] then
			outputChatBox("[color=shightgreen][SeelMTA]: [color=shightgreen]" .. serialList[playerSerial] .. " #FFFFFFcsatlakozott a szerverre! Serial: [color=shightgreen]" .. playerSerial .. "]", root, 255, 255, 255, true) 
		else
			cancelEvent(true, "A szerver jelenleg fejlesztés alatt áll!")
		end
	end
)
