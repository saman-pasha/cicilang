import textwrap
P='/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Gt/RULES.md'
L=open(P,encoding='utf-8').read().split('\n')
def isb(i): return i>=len(L) or L[i].startswith(('- ','#')) or not L[i].strip()
def find(h):
    k=[i for i,l in enumerate(L) if l.startswith(h)]
    if len(k)!=1: raise SystemExit('%d starts: %s'%(len(k),h))
    a=k[0]; b=a+1
    while not isb(b): b+=1
    return a,b
def text(a,b): return ' '.join(x.strip() for x in L[a:b])
def drop(h): a,b=find(h); del L[a:b]
def wrap(t): return textwrap.wrap(t,118,subsequent_indent='  ',break_long_words=False,break_on_hyphens=False)
def edit(h,*prs):
    a,b=find(h); t=text(a,b)
    for o,n in prs:
        if t.count(o)!=1: raise SystemExit('%d times: %s'%(t.count(o),o[:90]))
        t=t.replace(o,n)
    L[a:b]=wrap(t)
def add(h,s):   # a sentence before the bullet's closing version
    a,b=find(h); t=text(a,b); L[a:b]=wrap(t+' '+s)
G='`test/c/group196/G/'
# the cut
drop("- ... AND WHAT STANDS BEFORE THE LOST #include IS CHECKED, ITS WORDS SAID (1.6.196;")
edit("- THE PROGRAM ENDS WHERE A FILE IS NOT FOUND (1.6.218;",("`embed3.c`, `cutinc1.c` to `cutinc5.cpp`. (1.6.218)","`embed3.c`, `cutinc1.c` to `cutinc5.cpp`. A LIBRARY HEADER'S #include THAT IS LOST cuts the unit at the program's own #include of the header by the same rule (1.6.196, `pp_miss_note/3`; the bullet of its row `#missing`), and a body whose closing brace the directive follows with no token between says none of the words that wait for its end (`dr_last_fn/2`): "+G+"missinc3.c`, `missinc6.c` to `missinc9.c`. (1.6.196, 1.6.218)"))
# vectors
drop("- ... AMONG THE SPECIFIERS IT IS THE BASE TYPE'S (1.6.196;")
drop("- A VECTOR TYPE'S FAULTS ARE CLANG'S WORDS (1.6.196;")
edit("- A VECTOR'S ATTRIBUTE AMONG THE SPECIFIERS IS THEIR TYPE'S (1.6.196;",("`vec1.c` to `vec3.c`.","A count that no declaration has is `use of undeclared identifier`, a string's or a floating one's `requires an integer constant`, of `ext_vector_type` too, and an attribute after a struct's definition is the type's own, which has none, and says nothing. A count or an element that a template's parameter gives is not asked. `vec1.c` to `vec3.c`; "+G+"vecspec1.c`, `vecbad01.c` to `vecbad14.c`, `vecbad20.cpp`."))
a,b=find("- ... AND THREE NOTES THAT WERE TAKEN WHERE CLANG TAKES NONE (1.6.169):")
edit("- ... AND THREE NOTES THAT WERE TAKEN WHERE CLANG TAKES NONE (1.6.169):",("clang's words of it since 1.6.196, `ccl_vec_fault/4`","clang's words of it since 1.6.196, `ccl_vec_bad/4`"))
# alignment
drop("- AN ALIGNMENT BY A LIBRARY'S ENUMERATOR, AND ONE BELOW THE TYPE'S OWN (1.6.196;")
edit("- AN ALIGNMENT LESS THAN THE TYPE'S OWN (1.6.214;",("`alignless5.c`, `alignless6.cpp`.","`alignless5.c`, `alignless6.cpp`; "+G+"alignunder1.c`, `alignunder2.cpp`. The words of an alignment by a library's enumerator, `_Alignas(PTHREAD_MUTEX_ERRORCHECK_NP + 1)`, are said again by a build that the store serves (`alignenum1.c`). AN INSTANCE'S, which a template's parameter gives (1.6.196; `cpp_inst_member_fault/3`, `ir_align_inst/1`; `aligninst1.cpp` to `aligninst4.cpp`): `alignas(N)` of a member, of the class and of a function template's local over 5 is `requested alignment is not a power of 2` at the template's line with clang++'s notes of the instance, where the instance was laid at 5. (1.6.196, 1.6.214)"))
# the lists
edit("- C++20'S PARENTHESIZED AGGREGATE INITIALIZATION (",("(1.6.196; `cpp_paren_agg_inits/3`), `M() : m(9, 8) {}`","(1.6.196; `cpp_paren_init_line/3`), `M() : m(9, 8) {}`"),(" The reader notes of a mem-initializer's list of several values which it was, braces or parentheses (`ccl_einit_note/4`, `'$ccl_minits'`), and the note nearest the constructor's line whose values are these answers; one value in braces bears its mark. A tie is braces."," The reader notes each parenthesized mem-initializer's name and line below C++20 (`ccl_einit_note/4`, `'$ccl_minits'`)."))
drop("- A MEMBER'S AND A BASE'S BRACED LIST OVER AN AGGREGATE CLASS IS THE OBJECT'S LIST (")
edit("- THE BRACES OF A MEMBER INITIALIZER OVER AN AGGREGATE ARE ITS LIST AT EVERY LEVEL (1.6.196;",("Fixtures `agginit1.cpp` to `agginit5.cpp`. (1.6.196)","A list of several values left the member never set, with no word, below C++20. The copy of a list's object, `m({ 4, 7 })` and `V({ \"b\", 2 })` of a base, is the list, and a value of the class in it, `v({ w })`, its copy, a base's too (`cpp_own_inits/3`). An array member's elements have their braces elided, `s{ 1, 2, 3, 4 }` over `S s[2]`. Fixtures `agginit1.cpp` to `agginit5.cpp`; "+G+"agglist1.cpp`, `agglist3.cpp` to `agglist7.cpp`. (1.6.196)"))
edit("- `T({ a, b })` OF AN AGGREGATE IS THE COPY OF `T{ a, b }` (",("`cpp_paren_list/2`):","`cpp_paren_list/2`, `cpp_paren_list_vars/2`):"))
drop("- THE BRACES OF AN ANONYMOUS STRUCT IN ITS HOLDER'S LIST (")
edit("- AN ANONYMOUS STRUCT'S BRACES IN A LIST ARE ITS OWN, THOUGH ITS MEMBERS ARE ITS CLASS'S (",("The lists' topic `anonbrace`. (1.6.214)","AN ASSIGNED LIST, AN ARGUMENT'S AND THE FAULTS OF AN AGGREGATE'S ITEMS ARE HELD TO THE MEMBERS SO TOO (1.6.196; `cpp_list_grouped/3`, `cpp_agg_placed/4`): `s = { 1, { 2 }, 4 };` was `no viable overloaded '='` and an overload `no matching function`. An item past the anonymous struct's own members is clang++'s `excess elements in struct initializer` (`cpp_lse_mem/5`'s `'$end'`), where it was the next member's with no word; a pointer or a reference member stands in it as elsewhere. The lists' topic `anonbrace`; "+G+"anonbr1.cpp` to `anonbr15.cpp`. (1.6.196, 1.6.214)"))
drop("- AN EMPTY BASE'S ITEM IN A NESTED LIST (")
edit("- AN EMPTY BASE'S ITEM OF A BRACED LIST IS DROPPED AT EVERY LEVEL OF THE LIST, A GLOBAL'S AND A STATIC LOCAL'S TOO (",("The lists' topic `aggempty`. (1.6.214)","A plain union's first member's list, a functional cast's by a class's name or by its type, a placement new's, an array's new-expression's, an assigned list's, a plain struct member's and an initializer_list's items' too (1.6.196). The lists' topic `aggempty`; "+G+"aggbase1.cpp` to `aggbase4.cpp`. (1.6.196, 1.6.214)"))
# <=>
edit("- A DEFAULTED FRIEND `operator<=>` (1.6.196;",("`cpp_defaulted_ordering/5`;","`cpp_defaulted_ordering/4`;"))
# packs
drop("- A CLASS TEMPLATE'S PACK IS ONE ARGUMENT TOO (1.6.196;")
edit("- A CLASS TEMPLATE'S ARGUMENTS FOR ITS PARAMETER PACK ARE ONE ARGUMENT, `J ... E` (1.6.214;",("calls them by asm labels. (1.6.214)","calls them by asm labels, and "+G+"packsym1.cpp` a value pack's, `3SeqIJLi1ELi2EEE`, an empty one's, `3TupIJEE`, a member template's and those of a pattern's words, `3TupIJDpT_EE` and `3SeqIJXspT_EEE`. (1.6.196, 1.6.214)"))
# the ABI's words
edit("- -Wpsabi (1.6.196;",("`ir_psabi_on/0`, `ir_psabi_call/4`, `ir_psabi_def/3`; `vecavx1.c`)","`ir_psabi_def/3`, `ir_tb_wide_said/6`; `vecavx1.c`, `vecavx2.c`, `vecavx2.cpp`)"),("with no avx512f,","with no avx512f and no such target attribute of the function's,"),("after the function's other words, where code is made.","after the function's other words, where code is made; a call's first such argument alone, one past the parameters by its own type, else its result. Where the caller or the callee alone has the feature it is the error of 1.6.214's rule (the machine's builtins)."))
# the unnamed bit-field, the reference members, the struct of no tag
a,b=find("- AN UNNAMED BIT-FIELD IS NO ELEMENT OF AN AGGREGATE (")
edit("- AN UNNAMED BIT-FIELD IS NO ELEMENT OF AN AGGREGATE (",("`unnamedbf4.cpp`.","`unnamedbf4.cpp`. A LIST MADE POSITIONAL HAS NO PLACE FOR ONE EITHER (1.6.196; C17 6.7.9/9; `ccl_init_named/3`, `ir_io_next/3`): `struct { int a; long : 0; int b, d; } g = { 1, 2, .d = 4 };` at file scope, in C and C++, was `excess elements in struct initializer` and its d zero, and an item after a designator into an anonymous struct was the bit-field's. `bfdesig1.c`, `bfdesig2.c`."))
a,b=find("- AN UNNAMED BIT-FIELD IS NO ELEMENT OF AN AGGREGATE (")
L[b:b]=wrap("- A REFERENCE MEMBER THAT NO ITEM GIVES IS REFUSED IN AN OBJECT OF FILE SCOPE AND IN A DESIGNATED LIST TOO ([dcl.init.aggr]/5; 1.6.196; `cpp_agg_placed/4`, `cpp_default_objects/4`): `R q{ 1 };` over `struct R { int a; int &r; };` at file scope, whose members the run time binds, and `R x{ .a = 1, .c = 3 };` were built, the reference bound to nothing; clang++'s `reference member of type 'int &' uninitialized` with its note. "+G+"refagg1.cpp` to `refagg3.cpp`.")+wrap("- A STRUCT OF NO TAG HAS NO NAME TO BE INCOMPLETE (1.6.196; `ir_cpp_tag_spelled/2`): `struct W { div_t q; struct { int a, b; }; };` was `field has incomplete type 'div_t'`, the C library's struct of no tag taken for the program's own of none. "+G+"anonbr16.cpp`.")
open(P,'w',encoding='utf-8').write('\n'.join(L))
