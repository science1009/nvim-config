nvim() {
  local nvim_cwd_file nvim_exit_status nvim_target_dir

  nvim_cwd_file="$(mktemp "${TMPDIR:-/tmp}/nvim-cwd.XXXXXXXXXX")" || return

  if NVIM_CWD_FILE="$nvim_cwd_file" command nvim "$@"; then
    nvim_exit_status=0
  else
    nvim_exit_status=$?
  fi

  if IFS= read -r nvim_target_dir < "$nvim_cwd_file" && [ -d "$nvim_target_dir" ]; then
    builtin cd -- "$nvim_target_dir"
  fi

  command rm -f -- "$nvim_cwd_file"
  return "$nvim_exit_status"
}
