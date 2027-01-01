# dies.awk -- the debug entries of an object, a line each, for the driver gate (1.6.196): the text of `llvm-dwarfdump --debug-info' in,
# each entry's path by the names that hold it, its tag and its attributes, with no address, no offset and no order of a compiler's own;
# sort(1) after it, and two compilers' texts are compared. Left out of both: a compile unit's own words, a string literal's object,
# which clang describes and this compiler does not, and a pointer that clang keeps for a cast alone. With cpp=1, what C++'s two compilers
# say apart too: a virtual table's object and its member, a member function's definition, which stands beside its declaration, a member
# that no line of the program declares, and a constructor's and a destructor's linkage name, `C4' beside no name.
function flush(  i, k, t, s, p, drop) {
    if (tag == "") return
    drop = (tag == "compile_unit" || tag == "pointer_type" || tag == "NULL")
    if (tag == "variable" && !("name" in at) && !("specification" in at)) drop = 1
    if (cpp) {
        if (at["name"] ~ /__clang_vtable|__vtbl_ptr_type/ || ("linkage_name" in at) && at["linkage_name"] ~ /^"_ZT/) drop = 1
        if (tag == "subprogram" && (("specification" in at) || ("artificial" in at) || ("object_pointer" in at))) drop = 1
        if (tag == "subprogram" && ("linkage_name" in at) && (at["linkage_name"] ~ /[CD]4E/)) delete at["linkage_name"]
        if (tag == "variable" && ("specification" in at)) drop = 1
        if (tag == "const_type" || tag == "volatile_type") drop = 1
    }
    held[depth] = (depth > 1 && held[up(depth)]) || (drop && tag == "subprogram") || (drop && tag == "array_type")
    p = path[up(depth)] "/" tag " " at["name"]
    path[depth] = (tag == "compile_unit") ? "" : p
    if (!drop && !held[depth]) {
        s = ""; split("type byte_size bit_size data_bit_offset data_member_location decl_line count const_value encoding external declaration prototyped artificial accessibility virtuality vtable_elem_location containing_type linkage_name explicit enum_class calling_convention location", ks, " ")
        for (i = 1; i in ks; i++) if (ks[i] in at) { t = at[ks[i]]; if (ks[i] == "location") t = "yes"; s = s " " ks[i] "=" t }
        print p s
    }
    delete at; tag = ""
}
function up(d,  i) { for (i = d - 1; i > 0; i--) if (i in path) return i; return 0 }
/^0x[0-9a-f]+: +(DW_TAG_|NULL)/ {
    flush(); match($0, /:[ ]+/); depth = RLENGTH; tag = $2; sub(/^DW_TAG_/, "", tag)
    for (d in path) if (d + 0 >= depth) { delete path[d]; delete held[d] }
    next
}
/^ +DW_AT_/ {
    k = $1; sub(/^DW_AT_/, "", k); v = $0; sub(/^ +DW_AT_[a-zA-Z_0-9]+[ \t]*\(/, "", v); sub(/\)[ \t]*$/, "", v); gsub(/0x[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f] */, "", v)
    at[k] = v
}
END { flush() }
