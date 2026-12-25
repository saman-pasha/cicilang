exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_cpp_expr.pl'
r(p,"findall(item([], A), member(A, As), Items0), cpp_list_sans_empty(keep, base([], [typedef(T)]), init(Items0), IL), cpp_set_items(IL, base([], [typedef(T)]), IS)","findall(item([], A), member(A, As), Items), cpp_set_items(init(Items), base([], [typedef(T)]), IS)")
r(p,"    ->  findall(item([], A), member(A, As), Items0), cpp_list_sans_empty(keep, T, init(Items0), IL), cpp_set_items(IL, T, IS), E = compound_lit(T, IS)","    ->  findall(item([], A), member(A, As), Items), cpp_set_items(init(Items), T, IS), E = compound_lit(T, IS)")
