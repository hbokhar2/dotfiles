hl.layer_rule({
	name = "qsTaskbar-blur",
	match = { namespace = "qsTaskbar" },
	blur = true,
	blur_popups = true,
})

hl.layer_rule({
	name = "qsLauncher-blur",
	match = { namespace = "qsLauncher" },
	blur = true,
	blur_popups = true,
})
