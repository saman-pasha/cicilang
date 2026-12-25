// a base by the path of a namespace that the program's own header opens, or a macro (1.6.218)
#include "nsbase1.h"
struct A : lk::s { };
lk::t v;
NS(mk) struct s { int a; }; }
struct B : mk::s { };
namespace al = lk;
struct C : al::s { };
struct D : zz::s { };
