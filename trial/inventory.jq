# Prints one line for each problem, and nothing for a good history.
($tags[0] | add) as $refs |
($releases[0] | add) as $published |
if ($refs | type != "array") or ($published | type != "array") then "GitHub sent no list of tags or releases" else
($refs | map(.name)) as $names |
($published | map(.tag_name)) as $released |
($names | group_by(.)[] | select(length > 1) | "\(.[0]): GitHub lists this tag twice"),
($released | group_by(.)[] | select(length > 1) | "\(.[0]): the tag has several releases"),
($names - $local[0] | .[] | "\(.): the tag is on GitHub but not in the checkout"),
($local[0] - $names | .[] | "\(.): the tag is in the checkout but not on GitHub"),
($names - $released - $skipped | .[] | "\(.): the tag has no release, and the repository does not call it skipped"),
($released - $names | .[] | "\(.): the release has no tag"),
($published[] | select((.immutable == true and .draft == false and .prerelease == false) | not) |
  "\(.tag_name): the release is not final and immutable")
end
