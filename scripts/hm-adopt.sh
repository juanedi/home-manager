# Some tools edit files with `sed -i` or `mv`, which replaces our symlink into
# the repo with a regular file. That edit never reaches the repo, and the next
# switch refuses to clobber the file. This copies such files back into the repo
# and removes them, so a switch can restore the links.
#
# With --check, only lists those files, and exits 1 if there are any.
#
# Expects `repo` and `linked_dirs` ("repo/subdir:home/subdir" pairs) to be set
# by the Nix wrapper.

check=0
[[ ${1:-} == --check ]] && check=1

unlinked=()
for pair in "${linked_dirs[@]}"; do
  src=${pair%%:*}
  dst=${pair#*:}

  for repo_file in "$repo/$src"/*; do
    [[ -f $repo_file ]] || continue
    name=$(basename "$repo_file")
    home_file="$HOME/$dst/$name"
    [[ -f $home_file && ! -L $home_file ]] && unlinked+=("$dst/$name:$repo_file")
  done
done

if ((${#unlinked[@]} == 0)); then
  echo "nothing to adopt"
  exit 0
fi

for entry in "${unlinked[@]}"; do
  rel=${entry%%:*}
  repo_file=${entry#*:}

  if ((check)); then
    echo "~/$rel"
  else
    cp "$HOME/$rel" "$repo_file"
    rm "$HOME/$rel"
    echo "adopted ~/$rel"
  fi
done

if ((check)); then
  exit 1
fi

echo
echo "Review with: git -C $repo diff"
echo "Then restore the links with: home-manager switch --flake $repo#jedi@linux"
