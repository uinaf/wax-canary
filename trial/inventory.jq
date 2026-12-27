($tags[0] | add) as $refs |
($releases[0] | add) as $published |
if ($refs | type != "array") or ($published | type != "array") then false else
($refs | map(.name) | sort) as $names |
($names == ($names | unique)) and
($names == $local[0]) and
($names == ($published | map(.tag_name) | sort)) and
all($published[]; .immutable == true and .draft == false and .prerelease == false)
end
