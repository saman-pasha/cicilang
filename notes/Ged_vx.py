exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
r('library/ccl_syntax.pl',"ccl_var_init(ctor([E])), { E \\= init(_) }, !.","ccl_var_init(ctor([E])), { E \\= init(_), \\+ ( E = id(_), ccl_undecl_sure(E, _) ) }, !.   % (a name that nothing declares is a parameter's type to clang++, the vexing parse)\n%%")
