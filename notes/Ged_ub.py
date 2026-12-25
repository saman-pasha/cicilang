exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_ir.pl'
r(p,"ir_xsubst(Body, Raw, Bs, L, C, Sub), ir_xexp(Sub, [N|Act], F, none, X0), ir_xexp(Rest, Act, F, LT, X1), append(X0, X1, Xs).\nir_xexp([T|Ts], Act, F, LT, [T|Xs]) :- ir_xexp(Ts, Act, F, LT, Xs).\n",
"""ir_xsubst(Body, Raw, Bs, L, C, Sub), ir_xexp(Sub, [N|Act], F, none, X00), ( nb_current('$san', on) -> findall(x(L, C, K, V), member(x(_, _, K, V), X00), X0) ; X0 = X00 ), ir_xexp(Rest, Act, F, LT, X1), append(X0, X1, Xs).   % a sanitizer's place in a macro is the macro's name, an argument's token too (clang's getPresumedLoc)
ir_xexp([T|Ts], Act, F, LT, [T|Xs]) :- ir_xexp(Ts, Act, F, LT, Xs).
""")
