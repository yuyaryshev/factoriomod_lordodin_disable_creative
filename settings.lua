data:extend({
  {
    type = "string-setting",
    name = "lo-sandbox-allowed",
    setting_type = "startup",
    default_value = "",
    allow_blank = true,
    order = "a"
  },
  {
    type = "bool-setting",
    name = "lo-sandbox-pause",
    setting_type = "startup",
    default_value = true,
    order = "b"
  },
  {
    type = "string-setting",
    name = "lo-sandbox-labs",
    setting_type = "startup",
    allowed_values = {"block", "restrict", "off"},
    default_value = "block",
    order = "c"
  },
  {
    type = "string-setting",
    name = "lo-sandbox-code",
    setting_type = "startup",
    default_value = "31415",
    order = "d"
  },
  {
    type = "string-setting",
    name = "lo-sandbox-unlock",
    setting_type = "runtime-per-user",
    default_value = "",
    allow_blank = true
  }
})
