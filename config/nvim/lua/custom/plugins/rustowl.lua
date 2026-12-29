return {
  {
    'cordx56/rustowl',
    version = '*', -- Latest stable version
    build = 'cargo install rustowl --locked',
    lazy = false, -- This plugin is already lazy
    opts = {},
  },
}
