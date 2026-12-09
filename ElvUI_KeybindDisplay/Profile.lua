local KD, E, L, V, P, G = unpack(select(2, ...))

P.kd = {
	binding = {},
	replacements = {},
	shortElvUIText = true,
	noTruncateAll = false,
}

KD.bindingDBKeys = {}

for bar, values in pairs(KD.barDefaults) do
	for i = 1, values.buttons do
		local dbKey = values.binding..i
		local command = E.ActionBars:GetKeyTarget(values.binding, i)
		-- Keep profile keys stable when ElvUI uses different commands across clients.
		KD.bindingDBKeys[command] = dbKey
		P.kd.binding[dbKey] = {
			bar = bar,
			hotKey = -1,
			noTruncate = false,
		}
	end
end
