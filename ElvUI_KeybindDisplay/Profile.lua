local KD, E, L, V, P, G = unpack(select(2, ...))

P.kd = {
	binding = {},
	replacements = {},
	shortElvUIText = true,
	noTruncateAll = false,
}

for bar, values in pairs(KD.barDefaults) do
	for i = 1, values.buttons do
		P.kd.binding[values.binding..i] = {
			bar = bar,
			hotKey = -1,
			noTruncate = false,
		}
	end
end
