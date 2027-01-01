template <class T> struct Opt { T t; template <class U = T> Opt(U &&u) : t(static_cast<U &&>(u)) {} };
struct Hd { Opt<int> o; };
int f() { Hd h = {5}; return h.o.t; }
