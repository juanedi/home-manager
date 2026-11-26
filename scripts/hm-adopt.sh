# Some tools edit files with `sed -i` or `mv`, which replaces our symlink into
# the repo with a regular file. That edit never reaches the repo, and the next
# switch refuses to clobber the file. This copies such files back into the repo
# and removes them, so a switch can restore the links.
#
# Expects `repo` and `linked_dirs` ("repo/subdir:home/subdir" pairs) to be set
# by the Nix wrapper.

adopted=0

for pair in "${linked_dirs[@]}"; do
  src=${pair%%:*}
  dst=${pair#*:}

  for repo_file in "$repo/$src"/*; do
    [[ -f $repo_file ]] || continue
    home_file="$HOME/$dst/$(basename "$repo_file")"
    [[ -f $home_file && ! -L $home_file ]] || continue

    cp "$home_file" "$repo_file"
    rm "$home_file"
    echo "adopted ~/$dst/$(basename "$repo_file")"
    adopted=$((adopted + 1))
  done
done

if ((adopted == 0)); then
  echo "nothing to adopt"
else
  echo
  echo "Review with: git -C $repo diff"
  echo "Then restore the links with: home-manager switch --flake $repo#jedi@linux"
fi
