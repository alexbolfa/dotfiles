local project = vim.fn.expand("~/ws/cese/ownership-interp")

if vim.fn.isdirectory(project) == 0 then
  return {}
end

return {
  {
    dir = project,
    name = "ownership-interp",
    ft = "lang",
  },
}
